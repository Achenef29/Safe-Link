import re
from uuid import UUID

import httpx
from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field, field_validator
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.database import get_db
from app.core.security import get_authenticated_user
from app.models.entities import UserProfile


router = APIRouter(prefix="/auth", tags=["Authentication"])


class EmailRequest(BaseModel):
    email: str = Field(min_length=5, max_length=254)

    @field_validator("email")
    @classmethod
    def validate_email(cls, value: str) -> str:
        value = value.strip().lower()

        if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", value):
            raise ValueError("Enter a valid email address.")

        return value


class RegistrationRequest(EmailRequest):
    display_name: str = Field(min_length=2, max_length=150)

    @field_validator("display_name")
    @classmethod
    def validate_display_name(cls, value: str) -> str:
        value = value.strip()

        if len(value) < 2:
            raise ValueError("Enter your full name.")

        return value


class OtpVerificationRequest(EmailRequest):
    code: str = Field(pattern=r"^\d{6}$")


def _supabase_headers():
    settings = get_settings()

    return {
        "apikey": settings.supabase_publishable_key,
        "Content-Type": "application/json",
    }


def _send_otp(email: str, create_user: bool, display_name: str | None = None):
    settings = get_settings()

    payload = {
        "email": email,
        "create_user": create_user,
    }

    if display_name:
        payload["data"] = {"display_name": display_name}

    try:
        response = httpx.post(
            f"{settings.supabase_url}/auth/v1/otp",
            headers=_supabase_headers(),
            json=payload,
            timeout=15.0,
        )
    except httpx.RequestError:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="The email authentication service is temporarily unavailable.",
        )

    if response.status_code >= 400:
        if response.status_code == 429:
            raise HTTPException(
                status_code=429,
                detail="Too many requests. Please wait before trying again.",
            )

        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Unable to send the verification code. Check the email address and try again.",
        )

    return {
        "message": "If the address is eligible, a verification code will be sent.",
        "email": email,
    }


@router.post("/otp/register")
def register_account(request: RegistrationRequest):
    """Register a public survivor account. Role is assigned by the database."""
    return _send_otp(
        email=request.email,
        create_user=True,
        display_name=request.display_name,
    )


@router.post("/otp/request")
def request_sign_in_code(request: EmailRequest):
    """Request an OTP without creating a new account."""
    return _send_otp(
        email=request.email,
        create_user=False,
    )


@router.post("/otp/verify")
def verify_email_code(
    request: OtpVerificationRequest,
    db: Session = Depends(get_db),
):
    settings = get_settings()

    try:
        verification = httpx.post(
            f"{settings.supabase_url}/auth/v1/verify",
            headers=_supabase_headers(),
            json={
                "email": request.email,
                "token": request.code,
                "type": "email",
            },
            timeout=15.0,
        )
    except httpx.RequestError:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="The authentication service is temporarily unavailable.",
        )

    if verification.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="The verification code is invalid or expired.",
        )

    try:
        session = verification.json()
        access_token = session["access_token"]
        refresh_token = session["refresh_token"]
    except (ValueError, KeyError, TypeError):
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="The authentication service returned an invalid response.",
        )

    # Ask Supabase to verify the issued access token and identify its owner.
    try:
        user_response = httpx.get(
            f"{settings.supabase_url}/auth/v1/user",
            headers={
                **_supabase_headers(),
                "Authorization": f"Bearer {access_token}",
            },
            timeout=15.0,
        )
    except httpx.RequestError:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Unable to verify the authenticated account.",
        )

    if user_response.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Unable to verify the authenticated account.",
        )

    try:
        authenticated_user = user_response.json()
        user_id = UUID(authenticated_user["id"])
    except (ValueError, KeyError, TypeError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid authenticated user identity.",
        )

    # The role comes exclusively from the database profile.
    profile = db.get(UserProfile, user_id)

    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="User profile has not been provisioned.",
        )

    if not profile.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="This account is inactive.",
        )

    return {
        "authenticated": True,
        "user": {
            "id": str(profile.id),
            "email": authenticated_user.get("email"),
            "display_name": profile.display_name,
            "role": profile.role,
            "is_active": profile.is_active,
        },
        "session": {
            "access_token": access_token,
            "refresh_token": refresh_token,
            "expires_in": session.get("expires_in"),
            "token_type": session.get("token_type", "bearer"),
        },
    }


@router.get("/me")
def get_current_user(
    authenticated_user: dict = Depends(get_authenticated_user),
    db: Session = Depends(get_db),
):
    try:
        user_id = UUID(authenticated_user["id"])
    except (ValueError, TypeError, KeyError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid authenticated user identity.",
        )

    profile = db.get(UserProfile, user_id)

    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="User profile has not been provisioned.",
        )

    if not profile.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="This account is inactive.",
        )

    return {
        "authenticated": True,
        "user": {
            "id": str(profile.id),
            "email": authenticated_user.get("email"),
            "display_name": profile.display_name,
            "role": profile.role,
            "is_active": profile.is_active,
        },
    }
