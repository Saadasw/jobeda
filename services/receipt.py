"""
Receipt number generation service.
Generates receipt numbers in the format PAY-{YEAR}-{SEQ:04d}.
"""
from database import supabase


def generate_receipt_no() -> str:
    """
    Generate the next receipt number via the PostgreSQL sequence.
    Falls back to a Python-based approach if the RPC fails.
    """
    try:
        resp = supabase.rpc("generate_receipt_no").execute()
        if resp.data:
            return resp.data
    except Exception:
        pass

    # Fallback: count existing payments and increment
    from datetime import datetime
    year = datetime.utcnow().year
    count_resp = supabase.table("payments").select("id", count="exact").execute()
    seq = (count_resp.count or 0) + 1
    return f"PAY-{year}-{seq:04d}"
