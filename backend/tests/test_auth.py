from types import SimpleNamespace
from uuid import UUID

from fastapi.testclient import TestClient

from app.main import app
from app.core.security import get_authenticated_user
from app.core.database import get_db


client = TestClient(app)

TEST_ID = "00000000-0000-0000-0000-000000000001"


class FakeDatabase:
    def __init__(self, profile=None):
        self.profile = profile

    def get(self, model, user_id):
        assert user_id == UUID(TEST_ID)
        return self.profile


def override_authenticated_user():
    return {
        "id": TEST_ID,
        "email": "test@example.com",
    }


def test_auth_me_rejects_missing_token():
    response = client.get("/auth/me")

    assert response.status_code == 401
    assert response.json()["detail"] == "Authentication required."


def test_auth_me_returns_database_profile():
    profile = SimpleNamespace(
        id=UUID(TEST_ID),
        display_name="Test User",
        role="survivor",
        is_active=True,
    )

    app.dependency_overrides[get_authenticated_user] = (
        override_authenticated_user
    )
    app.dependency_overrides[get_db] = lambda: FakeDatabase(profile)

    try:
        response = client.get("/auth/me")

        assert response.status_code == 200
        assert response.json()["user"]["role"] == "survivor"
        assert response.json()["user"]["display_name"] == "Test User"
        assert response.json()["user"]["is_active"] is True
    finally:
        app.dependency_overrides.clear()


def test_auth_me_rejects_missing_profile():
    app.dependency_overrides[get_authenticated_user] = (
        override_authenticated_user
    )
    app.dependency_overrides[get_db] = lambda: FakeDatabase(None)

    try:
        response = client.get("/auth/me")

        assert response.status_code == 403
        assert response.json()["detail"] == (
            "User profile has not been provisioned."
        )
    finally:
        app.dependency_overrides.clear()


def test_auth_me_rejects_inactive_profile():
    profile = SimpleNamespace(
        id=UUID(TEST_ID),
        display_name="Inactive User",
        role="survivor",
        is_active=False,
    )

    app.dependency_overrides[get_authenticated_user] = (
        override_authenticated_user
    )
    app.dependency_overrides[get_db] = lambda: FakeDatabase(profile)

    try:
        response = client.get("/auth/me")

        assert response.status_code == 403
        assert response.json()["detail"] == "This account is inactive."
    finally:
        app.dependency_overrides.clear()


def test_auth_me_rejects_invalid_token(monkeypatch):
    from app.core import security

    class FakeResponse:
        status_code = 401

    def fake_get(*args, **kwargs):
        return FakeResponse()

    monkeypatch.setattr(security.httpx, "get", fake_get)

    response = client.get(
        "/auth/me",
        headers={"Authorization": "Bearer invalid-test-token"},
    )

    assert response.status_code == 401
    assert response.json()["detail"] == "Invalid or expired access token."
