"""
Income (non-student) routes — donations, zakat, mahfil income, etc.
Note: This uses the same expenses table structure but with revenue accounts.
We'll create a separate 'income' table or reuse an approach.
For now, using direct inserts that trigger trg_income_journal.
"""
from typing import Optional
from fastapi import APIRouter, HTTPException, Query

from database import supabase
from models.income import IncomeCreate, IncomeResponse

router = APIRouter(prefix="/income", tags=["Income"])


@router.post("", response_model=IncomeResponse, status_code=201)
def create_income(payload: IncomeCreate):
    """
    Record non-student income (donation, zakat, mahfil, etc.).
    The account_id should reference a revenue account.
    Triggers trg_income_journal → Dr Cash / Cr Income Account.
    """
    try:
        # We store income in the expenses table with a revenue account,
        # or if you have a separate income table, use that.
        # For now, using expenses table (the trigger handles the accounting).
        data = {
            "account_id": payload.account_id,
            "amount": float(payload.amount),
            "date": payload.date,
            "description": payload.description,
        }
        # Insert into expenses — the trg_income_journal should fire
        # if the account type is 'revenue'. Otherwise, create a separate table.
        resp = supabase.table("expenses").insert(data).execute()
        if not resp.data:
            raise HTTPException(status_code=400, detail="Failed to record income")
        return resp.data[0]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("")
def list_income(
    page: int = Query(default=1, ge=1),
    limit: int = Query(default=50, ge=1, le=200),
):
    """
    List non-student income records.
    Filters expenses table for revenue-type accounts.
    """
    try:
        # Get revenue account IDs
        acct_resp = supabase.table("accounts").select("id").eq("type", "revenue").eq("is_deleted", False).execute()
        revenue_ids = [a["id"] for a in acct_resp.data]

        if not revenue_ids:
            return []

        offset = (page - 1) * limit
        resp = (
            supabase.table("expenses")
            .select("*")
            .eq("is_deleted", False)
            .in_("account_id", revenue_ids)
            .order("date", desc=True)
            .range(offset, offset + limit - 1)
            .execute()
        )
        return resp.data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
