"""Firebase Authentication ID-token verification and ownership enforcement."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Callable, Optional

from firebase_admin import auth as firebase_auth
from firebase_functions import https_fn


@dataclass(frozen=True)
class AuthenticatedUser:
    uid: str
    email: Optional[str] = None
    name: Optional[str] = None


def authenticate_callable_request(req: https_fn.CallableRequest[Any]) -> AuthenticatedUser:
    """Ensure CallableRequest carries a verified Firebase Authentication context."""
    if req.auth is None or not getattr(req.auth, "uid", None):
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            "Authentication required. Please sign in to continue.",
        )

    token = getattr(req.auth, "token", None) or {}
    return AuthenticatedUser(
        uid=req.auth.uid,
        email=token.get("email") if isinstance(token, dict) else None,
        name=token.get("name") if isinstance(token, dict) else None,
    )


def verify_bearer_id_token(
    authorization_header: Optional[str],
    *,
    verifier: Optional[Callable[[str], dict[str, Any]]] = None,
) -> AuthenticatedUser:
    """Verify a raw `Authorization: Bearer <id_token>` header using Firebase Admin Auth."""
    if not authorization_header or not authorization_header.startswith("Bearer "):
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            "Missing or malformed Authorization Bearer token.",
        )

    raw_token = authorization_header[len("Bearer ") :].strip()
    if not raw_token:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            "Empty Firebase ID token.",
        )

    verify_fn = verifier or (lambda tok: firebase_auth.verify_id_token(tok, check_revoked=False))
    try:
        decoded = verify_fn(raw_token)
    except Exception as exc:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            "Invalid or expired authentication token.",
        ) from exc

    uid = decoded.get("uid")
    if not uid:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            "Token missing user identity.",
        )

    return AuthenticatedUser(
        uid=uid,
        email=decoded.get("email"),
        name=decoded.get("name"),
    )


def assert_decision_ownership(authenticated_uid: str, owner_uid: Optional[str]) -> None:
    """Reject cross-user access even if a client supplies another userId or decisionId."""
    if not owner_uid or authenticated_uid != owner_uid:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.PERMISSION_DENIED,
            "You do not have permission to access this decision.",
        )
