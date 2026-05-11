-- ============================================================================
-- SEED DATA for Jobeda Madrasa ERP
-- ============================================================================
-- Run AFTER all migrations (001-006).
-- Insert order follows foreign key + trigger dependencies.
--
-- CRITICAL: The trigger functions (add_journal_line) look up accounts BY NAME.
-- Account names must EXACTLY match what the triggers expect:
--   - 'Cash'
--   - 'Accounts Receivable'
--   - 'Tuition Fees'
--   - 'Unearned Revenue'
--   - 'Salary Expense'
-- If any of these are missing, fee/payment/expense inserts will FAIL.
-- ============================================================================


-- ============================================================================
-- STEP 0: CLEAN SLATE
-- Delete ALL existing data (children first, parents last) to respect FKs.
-- Then reset SERIAL sequences to 1 so hardcoded IDs are correct.
-- ============================================================================

-- Delete in FK-safe order (children → parents)
DELETE FROM payment_allocations;
DELETE FROM salary_payments;
DELETE FROM expenses;
DELETE FROM payments;
DELETE FROM fee_assignments;
DELETE FROM fee_types;
DELETE FROM journal_lines;
DELETE FROM journal_entries;
DELETE FROM students;
DELETE FROM employees;
DELETE FROM sections;
DELETE FROM classes;
DELETE FROM academic_years;
DELETE FROM accounts;

-- Reset all sequences so IDs start from 1
ALTER SEQUENCE accounts_id_seq RESTART WITH 1;
ALTER SEQUENCE journal_entries_id_seq RESTART WITH 1;
ALTER SEQUENCE journal_lines_id_seq RESTART WITH 1;
ALTER SEQUENCE students_id_seq RESTART WITH 1;
ALTER SEQUENCE employees_id_seq RESTART WITH 1;
ALTER SEQUENCE fee_types_id_seq RESTART WITH 1;
ALTER SEQUENCE fee_assignments_id_seq RESTART WITH 1;
ALTER SEQUENCE payments_id_seq RESTART WITH 1;
ALTER SEQUENCE payment_allocations_id_seq RESTART WITH 1;
ALTER SEQUENCE salary_payments_id_seq RESTART WITH 1;
ALTER SEQUENCE expenses_id_seq RESTART WITH 1;
ALTER SEQUENCE academic_years_id_seq RESTART WITH 1;
ALTER SEQUENCE classes_id_seq RESTART WITH 1;
ALTER SEQUENCE sections_id_seq RESTART WITH 1;


-- ============================================================================
-- STEP 1: ACCOUNTS (Chart of Accounts)
-- Must be first — everything references accounts.
-- Triggers use add_journal_line() which looks up accounts by EXACT name.
-- ============================================================================

-- Assets
INSERT INTO accounts (name, type, parent_id) VALUES ('Assets', 'asset', NULL);
INSERT INTO accounts (name, type, parent_id) VALUES ('Cash', 'asset', 1);
INSERT INTO accounts (name, type, parent_id) VALUES ('Bank', 'asset', 1);
INSERT INTO accounts (name, type, parent_id) VALUES ('Accounts Receivable', 'asset', 1);

-- Liabilities
INSERT INTO accounts (name, type, parent_id) VALUES ('Liabilities', 'liability', NULL);
INSERT INTO accounts (name, type, parent_id) VALUES ('Unearned Revenue', 'liability', 5);

-- Equity
INSERT INTO accounts (name, type, parent_id) VALUES ('Equity', 'equity', NULL);
INSERT INTO accounts (name, type, parent_id) VALUES ('Opening Balance', 'equity', 7);

-- Revenue
INSERT INTO accounts (name, type, parent_id) VALUES ('Revenue', 'revenue', NULL);
INSERT INTO accounts (name, type, parent_id) VALUES ('Tuition Fees', 'revenue', 9);
INSERT INTO accounts (name, type, parent_id) VALUES ('Exam Fees', 'revenue', 9);
INSERT INTO accounts (name, type, parent_id) VALUES ('Hostel Fees', 'revenue', 9);
INSERT INTO accounts (name, type, parent_id) VALUES ('Donation Income', 'revenue', 9);
INSERT INTO accounts (name, type, parent_id) VALUES ('Zakat Income', 'revenue', 9);

-- Expenses
INSERT INTO accounts (name, type, parent_id) VALUES ('Expenses', 'expense', NULL);
INSERT INTO accounts (name, type, parent_id) VALUES ('Salary Expense', 'expense', 15);
INSERT INTO accounts (name, type, parent_id) VALUES ('Utilities Expense', 'expense', 15);
INSERT INTO accounts (name, type, parent_id) VALUES ('Boarding Expense', 'expense', 15);
INSERT INTO accounts (name, type, parent_id) VALUES ('Maintenance Expense', 'expense', 15);
INSERT INTO accounts (name, type, parent_id) VALUES ('Stationery Expense', 'expense', 15);
INSERT INTO accounts (name, type, parent_id) VALUES ('Transport Expense', 'expense', 15);


-- ============================================================================
-- STEP 2: ACADEMIC STRUCTURE
-- No FK dependencies except sections → classes.
-- ============================================================================

-- Academic Years
INSERT INTO academic_years (name, start_date, end_date, is_current)
VALUES ('2025', '2025-01-01', '2025-12-31', FALSE);
INSERT INTO academic_years (name, start_date, end_date, is_current)
VALUES ('2026', '2026-01-01', '2026-12-31', TRUE);

-- Classes (typical madrasa structure)
INSERT INTO classes (name) VALUES ('Nazera-1');
INSERT INTO classes (name) VALUES ('Nazera-2');
INSERT INTO classes (name) VALUES ('Hifz-1');
INSERT INTO classes (name) VALUES ('Hifz-2');
INSERT INTO classes (name) VALUES ('Hifz-3');

-- Sections
INSERT INTO sections (class_id, name) VALUES (1, 'A');
INSERT INTO sections (class_id, name) VALUES (1, 'B');
INSERT INTO sections (class_id, name) VALUES (2, 'A');
INSERT INTO sections (class_id, name) VALUES (3, 'A');
INSERT INTO sections (class_id, name) VALUES (3, 'B');
INSERT INTO sections (class_id, name) VALUES (4, 'A');
INSERT INTO sections (class_id, name) VALUES (5, 'A');


-- ============================================================================
-- STEP 3: STUDENTS
-- References: classes, sections, academic_years (all optional FKs)
-- ============================================================================

INSERT INTO students (name, class, class_id, section_id, academic_year_id)
VALUES ('Ahmed Hossain', 'Hifz-1', 3, 4, 2);
INSERT INTO students (name, class, class_id, section_id, academic_year_id)
VALUES ('Yusuf Rahman', 'Hifz-1', 3, 5, 2);
INSERT INTO students (name, class, class_id, section_id, academic_year_id)
VALUES ('Khadija Akter', 'Nazera-1', 1, 1, 2);
INSERT INTO students (name, class, class_id, section_id, academic_year_id)
VALUES ('Ibrahim Khan', 'Hifz-2', 4, 6, 2);
INSERT INTO students (name, class, class_id, section_id, academic_year_id)
VALUES ('Fatima Begum', 'Nazera-2', 2, 3, 2);
INSERT INTO students (name, class, class_id, section_id, academic_year_id)
VALUES ('Hamza Ali', 'Hifz-3', 5, 7, 2);
INSERT INTO students (name, class, class_id, section_id, academic_year_id)
VALUES ('Aisha Sultana', 'Nazera-1', 1, 2, 2);
INSERT INTO students (name, class, class_id, section_id, academic_year_id)
VALUES ('Omar Faruk', 'Hifz-1', 3, 4, 2);


-- ============================================================================
-- STEP 4: EMPLOYEES
-- No FK dependencies.
-- ============================================================================

INSERT INTO employees (name, role, phone, salary)
VALUES ('Maulana Abdul Karim', 'teacher', '01711111111', 15000.00);
INSERT INTO employees (name, role, phone, salary)
VALUES ('Hafiz Nurul Islam', 'teacher', '01722222222', 12000.00);
INSERT INTO employees (name, role, phone, salary)
VALUES ('Jamal Uddin', 'staff', '01733333333', 8000.00);
INSERT INTO employees (name, role, phone, salary)
VALUES ('Rahim Sheikh', 'admin', '01744444444', 18000.00);


-- ============================================================================
-- STEP 5: FEE TYPES
-- References: accounts (account_id)
-- ============================================================================

-- Tuition fee type → linked to 'Tuition Fees' account (id=10)
INSERT INTO fee_types (name, is_recurring, account_id) VALUES ('Tuition', TRUE, 10);
-- Exam fee type → linked to 'Exam Fees' account (id=11)
INSERT INTO fee_types (name, is_recurring, account_id) VALUES ('Exam Fee', FALSE, 11);
-- Hostel fee type → linked to 'Hostel Fees' account (id=12)
INSERT INTO fee_types (name, is_recurring, account_id) VALUES ('Hostel', TRUE, 12);


-- ============================================================================
-- STEP 6: FEE ASSIGNMENTS
-- References: students, fee_types, accounts
-- ⚡ TRIGGER: trg_fee_assignment_journal fires on each INSERT
--    → Creates journal: Dr Accounts Receivable / Cr Tuition Fees
--    → REQUIRES accounts named 'Accounts Receivable' (id=4) and 'Tuition Fees' (id=10)
-- 🔒 UNIQUE(student_id, fee_type_id, month) — no duplicate fees
-- ============================================================================

-- Student 1 (Ahmed) — Tuition for Jan-May 2026
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (1, '2026-01-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (1, '2026-02-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (1, '2026-03-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (1, '2026-04-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (1, '2026-05-01', 2000.00, 10, 1);

-- Student 2 (Yusuf) — Tuition for Jan-May 2026
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (2, '2026-01-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (2, '2026-02-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (2, '2026-03-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (2, '2026-04-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (2, '2026-05-01', 2000.00, 10, 1);

-- Student 3 (Khadija) — Tuition for Jan-Apr 2026
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (3, '2026-01-01', 1500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (3, '2026-02-01', 1500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (3, '2026-03-01', 1500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (3, '2026-04-01', 1500.00, 10, 1);

-- Student 4 (Ibrahim) — Tuition + Hostel for Jan-Mar 2026
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (4, '2026-01-01', 2500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (4, '2026-02-01', 2500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (4, '2026-03-01', 2500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (4, '2026-01-01', 1000.00, 12, 3);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (4, '2026-02-01', 1000.00, 12, 3);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (4, '2026-03-01', 1000.00, 12, 3);

-- Student 5 (Fatima) — Tuition for Jan-Feb + Exam Fee
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (5, '2026-01-01', 1500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (5, '2026-02-01', 1500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (5, '2026-03-01', 500.00, 11, 2);

-- Students 6-8 — Tuition for Jan-Feb 2026
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (6, '2026-01-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (6, '2026-02-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (7, '2026-01-01', 1500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (7, '2026-02-01', 1500.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (8, '2026-01-01', 2000.00, 10, 1);
INSERT INTO fee_assignments (student_id, month, amount, account_id, fee_type_id)
VALUES (8, '2026-02-01', 2000.00, 10, 1);


-- ============================================================================
-- STEP 7: PAYMENTS
-- References: students, accounts (cash_account_id)
-- ⚡ TRIGGER: trg_payment_advance_journal fires on INSERT
--    → If no allocations exist yet, treats FULL amount as advance
--    → Creates journal: Dr Cash / Cr Unearned Revenue
--    → REQUIRES accounts named 'Cash' (id=2) and 'Unearned Revenue' (id=6)
-- NOTE: receipt_no must be UNIQUE
-- ============================================================================

-- Ahmed: paid Jan-Apr fully (8000), owes May (2000)
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (1, 4000.00, '2026-01-15', 'cash', 'completed', 'PAY-2026-0001', 2);
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (1, 4000.00, '2026-03-10', 'cash', 'completed', 'PAY-2026-0002', 2);

-- Yusuf: paid Jan-Feb (4000), owes Mar-May (6000)
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (2, 4000.00, '2026-01-20', 'cash', 'completed', 'PAY-2026-0003', 2);

-- Khadija: paid everything (6000), zero due
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (3, 3000.00, '2026-01-10', 'cash', 'completed', 'PAY-2026-0004', 2);
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (3, 3000.00, '2026-03-05', 'bank', 'completed', 'PAY-2026-0005', 3);

-- Ibrahim: paid tuition only (7500), hostel unpaid (3000 due)
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (4, 5000.00, '2026-01-18', 'cash', 'completed', 'PAY-2026-0006', 2);
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (4, 2500.00, '2026-03-01', 'cash', 'completed', 'PAY-2026-0007', 2);

-- Fatima: paid 2000, owes 1500 (tuition Feb + exam)
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (5, 2000.00, '2026-01-25', 'cash', 'completed', 'PAY-2026-0008', 2);

-- Hamza: paid nothing (4000 due)
-- (no payment rows)

-- Aisha: paid Jan only (1500), owes Feb (1500)
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (7, 1500.00, '2026-01-12', 'cash', 'completed', 'PAY-2026-0009', 2);

-- Omar: overpaid (paid 5000 for 4000 fee = 1000 advance)
INSERT INTO payments (student_id, amount, date, method, status, receipt_no, cash_account_id)
VALUES (8, 5000.00, '2026-01-30', 'cash', 'completed', 'PAY-2026-0010', 2);


-- ============================================================================
-- STEP 8: PAYMENT ALLOCATIONS
-- References: payments, fee_assignments
-- ⚡ TRIGGER: trg_payment_allocation_journal fires on INSERT
--    → Creates journal: Dr Cash / Cr Accounts Receivable
--    → REQUIRES accounts named 'Cash' (id=2) and 'Accounts Receivable' (id=4)
-- NOTE: SUM(allocations) for a payment should not exceed payment.amount
-- NOTE: SUM(allocations) for a fee should not exceed fee.amount
-- ============================================================================

-- Ahmed (student 1): payment 1 (4000) → covers Jan+Feb fees (2000 each)
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (1, 1, 2000.00);
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (1, 2, 2000.00);
-- Ahmed: payment 2 (4000) → covers Mar+Apr fees (2000 each)
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (2, 3, 2000.00);
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (2, 4, 2000.00);
-- Ahmed: May fee (id=5) → NOT allocated = 2000 due

-- Yusuf (student 2): payment 3 (4000) → covers Jan+Feb fees
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (3, 6, 2000.00);
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (3, 7, 2000.00);
-- Yusuf: Mar(8), Apr(9), May(10) → NOT allocated = 6000 due

-- Khadija (student 3): payment 4 (3000) → Jan+Feb
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (4, 11, 1500.00);
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (4, 12, 1500.00);
-- Khadija: payment 5 (3000) → Mar+Apr
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (5, 13, 1500.00);
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (5, 14, 1500.00);
-- Khadija: fully paid, zero due

-- Ibrahim (student 4): payment 6 (5000) → Jan+Feb tuition (2500 each)
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (6, 15, 2500.00);
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (6, 16, 2500.00);
-- Ibrahim: payment 7 (2500) → Mar tuition (2500)
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (7, 17, 2500.00);
-- Ibrahim: Hostel fees (18,19,20) → NOT allocated = 3000 due

-- Fatima (student 5): payment 8 (2000) → Jan tuition (1500) + partial Feb (500)
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (8, 21, 1500.00);
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (8, 22, 500.00);
-- Fatima: Feb remaining (1000) + Exam (500) = 1500 due

-- Hamza (student 6): no payments, no allocations = 4000 due

-- Aisha (student 7): payment 9 (1500) → Jan tuition (fee id=26)
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (9, 26, 1500.00);
-- Aisha: Feb (id=27) → NOT allocated = 1500 due

-- Omar (student 8): payment 10 (5000) → covers Jan(id=28)+Feb(id=29) = 4000 allocated, 1000 advance
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (10, 28, 2000.00);
INSERT INTO payment_allocations (payment_id, fee_assignment_id, amount) VALUES (10, 29, 2000.00);
-- Omar: 5000 paid - 4000 fees = 1000 advance


-- ============================================================================
-- STEP 9: SALARY PAYMENTS
-- References: employees
-- ⚡ TRIGGER: trg_salary_journal fires on INSERT
--    → Creates journal: Dr Salary Expense / Cr Cash
--    → REQUIRES accounts named 'Salary Expense' (id=16) and 'Cash' (id=2)
-- ============================================================================

-- January salaries
INSERT INTO salary_payments (employee_id, amount, date) VALUES (1, 15000.00, '2026-01-31');
INSERT INTO salary_payments (employee_id, amount, date) VALUES (2, 12000.00, '2026-01-31');
INSERT INTO salary_payments (employee_id, amount, date) VALUES (3, 8000.00, '2026-01-31');
INSERT INTO salary_payments (employee_id, amount, date) VALUES (4, 18000.00, '2026-01-31');

-- February salaries
INSERT INTO salary_payments (employee_id, amount, date) VALUES (1, 15000.00, '2026-02-28');
INSERT INTO salary_payments (employee_id, amount, date) VALUES (2, 12000.00, '2026-02-28');
INSERT INTO salary_payments (employee_id, amount, date) VALUES (3, 8000.00, '2026-02-28');
INSERT INTO salary_payments (employee_id, amount, date) VALUES (4, 18000.00, '2026-02-28');


-- ============================================================================
-- STEP 10: EXPENSES
-- References: accounts (account_id) — must be an expense-type account
-- ⚡ TRIGGER: trg_expense_journal fires on INSERT
--    → Creates journal: Dr [expense account] / Cr Cash
--    → REQUIRES 'Cash' account AND the expense account name to exist
-- ============================================================================

INSERT INTO expenses (account_id, amount, date, description)
VALUES (17, 5000.00, '2026-01-15', 'January electricity bill');

INSERT INTO expenses (account_id, amount, date, description)
VALUES (18, 12000.00, '2026-01-20', 'January boarding food supplies');

INSERT INTO expenses (account_id, amount, date, description)
VALUES (19, 3000.00, '2026-02-05', 'Roof repair');

INSERT INTO expenses (account_id, amount, date, description)
VALUES (20, 1500.00, '2026-02-10', 'Notebooks and pens for students');

INSERT INTO expenses (account_id, amount, date, description)
VALUES (21, 2000.00, '2026-03-01', 'Student transport for field trip');

INSERT INTO expenses (account_id, amount, date, description)
VALUES (17, 4500.00, '2026-02-15', 'February electricity bill');


-- ============================================================================
-- EXPECTED STATE AFTER SEEDING
-- ============================================================================
-- 
-- STUDENT DUE SUMMARY (what student_due_summary view should return):
-- ┌────────┬──────────────────┬───────────┬────────────┬────────┬─────────┐
-- │ id     │ name             │ total_fee │ total_paid │ due    │ advance │
-- ├────────┼──────────────────┼───────────┼────────────┼────────┼─────────┤
-- │ 1      │ Ahmed Hossain    │ 10000     │ 8000       │ 2000   │ 0       │
-- │ 2      │ Yusuf Rahman     │ 10000     │ 4000       │ 6000   │ 0       │
-- │ 3      │ Khadija Akter    │ 6000      │ 6000       │ 0      │ 0       │
-- │ 4      │ Ibrahim Khan     │ 10500     │ 7500       │ 3000   │ 0       │
-- │ 5      │ Fatima Begum     │ 3500      │ 2000       │ 1500   │ 0       │
-- │ 6      │ Hamza Ali        │ 4000      │ 0          │ 4000   │ 0       │
-- │ 7      │ Aisha Sultana    │ 3000      │ 1500       │ 1500   │ 0       │
-- │ 8      │ Omar Faruk       │ 4000      │ 5000       │ 0      │ 1000    │
-- └────────┴──────────────────┴───────────┴────────────┴────────┴─────────┘
--
-- ACCOUNTS (21 accounts in chart of accounts)
-- ACADEMIC (2 years, 5 classes, 7 sections)
-- STUDENTS (8 students across various classes)
-- EMPLOYEES (4 staff: 2 teachers, 1 staff, 1 admin)
-- FEE TYPES (3: Tuition, Exam Fee, Hostel)
-- FEE ASSIGNMENTS (29 fee records across 8 students)
-- PAYMENTS (10 payments with unique receipt numbers)
-- ALLOCATIONS (20 allocation records)
-- SALARY PAYMENTS (8 records — 4 employees × 2 months)
-- EXPENSES (6 expense records across 4 expense categories)
-- JOURNAL ENTRIES (auto-created by triggers — ~64 entries)
-- JOURNAL LINES (auto-created — ~128 lines)
