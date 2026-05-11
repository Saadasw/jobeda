"""
Jobeda Madrasa ERP — FastAPI Application
Main entry point. Registers all route modules.
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from routes import auth, academic, students, employees, accounts
from routes import fees, payments, salary, expenses, income
from routes import reports, journal

app = FastAPI(
    title="Jobeda Madrasa ERP API",
    description=(
        "Industry-grade Madrasa management system with double-entry accounting.\n\n"
        "**Modules:** Students, Employees, Fees, Payments, Salary, Expenses, "
        "Income, Accounts, Reports, Journal.\n\n"
        "All financial transactions automatically generate journal entries via DB triggers."
    ),
    version="2.0.0",
)

# CORS — allow all origins during development
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ─── Register Routers ────────────────────────────────────────────────────────

app.include_router(auth.router)
app.include_router(academic.router)
app.include_router(students.router)
app.include_router(employees.router)
app.include_router(accounts.router)
app.include_router(fees.router)
app.include_router(payments.router)
app.include_router(salary.router)
app.include_router(expenses.router)
app.include_router(income.router)
app.include_router(reports.router)
app.include_router(journal.router)


@app.get("/", tags=["Root"])
def read_root():
    """API health check and welcome message."""
    return {
        "message": "Jobeda Madrasa ERP API v2.0",
        "docs": "/docs",
        "modules": [
            "auth", "academic", "students", "employees", "accounts",
            "fees", "payments", "salary", "expenses", "income",
            "reports", "journal",
        ],
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
