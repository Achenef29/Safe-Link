# SAFE-LINK ETHIOPIA — Flutter starter

This is the initial UI shell for the SAFE-LINK ETHIOPIA mobile application.

## Important safety notice

This is a **non-production prototype**. It does not implement authentication, encryption,
secure local storage, consent enforcement, referral transmission, or panic-exit behavior.
Do not enter real survivor information or deploy this build with real users.

The proposal requires survivor-centered co-design, ethical clearance, a data-governance
agreement, security review, offline-first operation, four languages, consent-driven
agency access, audit trails, and anonymized reporting. These must be implemented and
independently reviewed before pilot deployment.

## Requirements

- Flutter SDK (stable channel)
- Android Studio or Android SDK
- An Android emulator or physical Android device

Check the installation:

```bash
flutter doctor
```

## Run

If you extracted this folder:

```bash
cd safe_link_flutter_starter
flutter pub get
flutter run
```

If Flutter reports that platform folders are missing, create them once:

```bash
flutter create --platforms=android,ios .
```

Then run again:

```bash
flutter run
```

## Current starter screens

- Neutral, discreet home screen
- Service navigation placeholders
- Quick-exit placeholder (not a real safety feature)

## Planned implementation sequence

1. Confirm survivor and provider workflows through approved co-design.
2. Add role-aware authentication and secure session handling.
3. Implement consent records and agency-specific permissions.
4. Implement encrypted local storage and safe offline synchronization.
5. Implement referrals and arrival confirmation.
6. Add the service directory and approved SMS/USSD integration.
7. Add Amharic, Afaan Oromo, Tigrinya and English localization.
8. Add privacy-preserving analytics and independent security testing.
