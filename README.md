# Parallel

*Your future, in parallel.*

Parallel is an AI-guided decision exploration application built with **Flutter**, **Firebase**, and a **Python** Cloud Functions backend powered by a three-agent Gemini architecture. It helps users navigate difficult decisions by clarifying context, exploring branching consequences, comparing scenarios, and reaching a structured verdict.

---

## Technology Stack

- **Frontend (Active):** Flutter (Dart `>=3.3.0 <4.0.0`) with Material Design
- **Backend:** Python 3.14 on Firebase Cloud Functions (2nd Gen)
- **AI Integration:** `google-genai` (Gemini API) with Pydantic schema validation
- **Platform Services:** Firebase Authentication, Cloud Firestore, Cloud Functions, Secret Manager
- **Archived Prototype:** Earlier React/Vite web prototype preserved under `prototype/web/` (not part of the active application)

---

## Repository Structure

```text
parallel/
├── lib/                     # Active Flutter application source code
│   ├── app/                 # App shell, navigation, theme
│   ├── core/                # Constants, utils, shared widgets
│   ├── data/                # Mock data, repositories, Firebase auth service
│   ├── features/            # Feature modules (home, chat, decision, history, insights, profile)
│   ├── models/              # Domain models and enums
│   ├── firebase_options.dart# Generated FlutterFire configuration
│   └── main.dart            # Flutter entry point
├── android/                 # Android platform project (includes app/google-services.json)
├── ios/, linux/, macos/, web/, windows/  # Standard Flutter platform directories
├── test/                    # Flutter widget and unit tests
├── functions/               # Python 3.14 Firebase Cloud Functions backend
│   ├── main.py              # Cloud Functions entry points
│   ├── app/                 # Agents, orchestrator, handlers, models, prompts, repositories, services
│   ├── tests/               # Backend pytest suite
│   ├── requirements.txt     # Production Python dependencies
│   ├── requirements-dev.txt # Development/testing Python dependencies
│   ├── pytest.ini           # pytest configuration
│   ├── .env.example         # Backend environment variable template
│   └── README.md            # Detailed backend setup and deployment guide
├── prototype/
│   └── web/                 # Archived React/Vite prototype (read-only reference)
├── firebase.json            # Firebase project, FlutterFire, Functions, and Firestore config
├── .firebaserc              # Default Firebase project alias
├── firestore.rules          # Cloud Firestore security rules
├── firestore.indexes.json   # Cloud Firestore indexes
├── pubspec.yaml             # Flutter package manifest
├── pubspec.lock             # Flutter dependency lockfile
├── analysis_options.yaml    # Dart analyzer and lint rules
└── .env.example             # Root environment variable template
```

---

## Flutter Setup

### Prerequisites
- Flutter SDK compatible with Dart `>=3.3.0 <4.0.0`
- Android Studio / Android SDK (or another supported Flutter target)

### Install Dependencies & Run
```powershell
flutter pub get
flutter run
```

---

## Firebase Configuration Requirements

The repository references Firebase project **`parallel-fa2b0`** in `.firebaserc` and `firebase.json`:

- **FlutterFire config:** `lib/firebase_options.dart` and `android/app/google-services.json` are referenced by `firebase.json`.
- **Cloud Firestore:** Security rules and indexes are configured at `firestore.rules` and `firestore.indexes.json`.
- **Cloud Functions:** Configured to deploy from `functions/` using runtime `python314` (`tests/`, `venv/`, `__pycache__/`, etc. are ignored during deployment).
- **Secrets:** Never commit `.env` files or service account keys. Provide `GEMINI_API_KEY` via Firebase Secret Manager for deployed functions or `functions/.env` (copied from `functions/.env.example`) for local emulator use.

> **Note:** This README does not claim that cloud deployment or live Firebase/Gemini end-to-end integration has been verified. Enable Authentication (Email/Password), Cloud Firestore, and required GCP APIs on the Blaze plan before deploying.

---

## Python Backend Setup

See [functions/README.md](functions/README.md) for full backend architecture and deployment steps.

### Local Environment Setup
```powershell
cd functions
python -m venv venv
.\venv\Scripts\python.exe -m pip install -r requirements-dev.txt
```

For optional local emulator usage:
1. Copy `functions/.env.example` to `functions/.env`.
2. Set `GEMINI_API_KEY` in `functions/.env`.
3. Run `firebase emulators:start --only functions,firestore,auth`.

---

## Testing

### Flutter
```powershell
flutter pub get
flutter analyze
flutter test
```

### Python Backend
```powershell
cd functions
.\venv\Scripts\python.exe -m pytest -v
```
