# Parallel AI Backend (Python 3.14 + Firebase Cloud Functions 2nd Gen)

## Architecture Overview

- **Shared Gemini Service** (`app/services/gemini_service.py`): Single `google-genai` client using `GEMINI_API_KEY` from Google Cloud / Firebase Secret Manager (`GEMINI_MODEL` configurable, defaulting to `gemini-3.8-flash`), enforced Pydantic JSON schemas, timeouts, bounded retries, and token usage tracking.
- **Three Specialized Agents**:
  1. **Understanding Agent** (`app/agents/understanding_agent.py`): Builds a structured `DecisionProfile` and up to 1–3 high-value clarification questions.
  2. **Consequence Agent** (`app/agents/consequence_agent.py`): Evaluates relevant dimensions, uncertainties, assumptions, and realistic alternatives (`ConsequenceReport`).
  3. **Decision Agent** (`app/agents/decision_agent.py`): Synthesizes `DecisionProfile`, `ConsequenceReport`, and user updates into one of the five allowed verdicts (`DecisionVerdictReport`) plus Stage 3 `final_report`.
- **Deterministic Orchestrator** (`app/orchestrator/decision_orchestrator.py`): Coordinates Stage 1 initial assessments, Stage 2 selective-rerun follow-ups, Stage 3 final reports, idempotency, and structured execution logs (`ExecutionLog`).

## Local Setup & Testing

```powershell
cd D:\parallel\functions
C:\Python314\python.exe -m venv venv
.\venv\Scripts\python.exe -m pip install -r requirements-dev.txt
.\venv\Scripts\python.exe -m pytest -v
```

For local emulator testing (optional):
1. Copy `functions\.env.example` to `functions\.env` (never commit `.env`).
2. Set `GEMINI_API_KEY` in `functions\.env`.
3. Run `firebase emulators:start --only functions,firestore,auth`.

## Production Deployment Steps (`parallel-fa2b0`)

Prerequisites:
- Project `parallel-fa2b0` must be on the **Blaze** plan with Cloud Functions, Cloud Run, Cloud Build, Artifact Registry, Eventarc, and Secret Manager APIs enabled.
- Enable **Email/Password** sign-in in Firebase Console → Authentication → Sign-in method.
- Create the Cloud Firestore database in `parallel-fa2b0` if not yet initialized.

1. Set your Gemini API key in Firebase Secret Manager (you will be prompted securely, never stored in code):
   ```powershell
   firebase functions:secrets:set GEMINI_API_KEY --project=parallel-fa2b0
   ```
2. Deploy Firestore security rules & indexes:
   ```powershell
   firebase deploy --only firestore:rules,firestore:indexes --project=parallel-fa2b0
   ```
3. Deploy Python 2nd-gen Cloud Functions:
   ```powershell
   firebase deploy --only functions --project=parallel-fa2b0
   ```
4. Verify health endpoint:
   ```powershell
   Invoke-RestMethod https://us-central1-parallel-fa2b0.cloudfunctions.net/health_check
   ```
