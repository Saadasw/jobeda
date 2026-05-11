"""
Auth routes.
Minimal — Supabase handles authentication. We only expose /me.
"""
from fastapi import APIRouter, HTTPException

from database import supabase

router = APIRouter(prefix="", tags=["Auth"])


@router.get("/me")
def get_me():
    """
    Returns current user info.
    In production, extract user from Supabase JWT in the Authorization header.
    For now, returns a placeholder confirming the API is reachable.
    """
    try:
        # When auth is wired up, this would decode the JWT:
        # user = supabase.auth.get_user(token)
        return {"message": "Auth endpoint ready. Wire up Supabase JWT to get user info."}
    except Exception as e:
        raise HTTPException(status_code=401, detail=str(e))
