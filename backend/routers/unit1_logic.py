"""
Unit 1 – Logic Router:
Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System
Course: Discrete Structures for Computing – UE25CS2301
"""

from fastapi import APIRouter, HTTPException, Depends, status
from pydantic import BaseModel, Field
from typing import List, Dict, Any
import sympy
from sympy.logic.boolalg import to_dnf, to_cnf, simplify_logic

from database import get_student_by_id, get_book_by_id
from routers.auth import get_current_user

router = APIRouter(prefix="/api/unit1", tags=["Unit 1 - Logic"])


class LogicEvaluateRequest(BaseModel):
    student_id: str = Field(default="S101", description="Student ID e.g. S101")
    book_id: str = Field(default="B101", description="Book ID e.g. B101")
    max_borrow_limit: int = Field(default=3, description="Maximum books student can borrow")


class TruthTableRow(BaseModel):
    row_id: int
    P: int
    Q: int
    R: int
    S: int
    issue: int
    reserve: int
    decision: str
    is_current_state: bool


class InferenceStep(BaseModel):
    step: int
    statement: str
    rule: str
    symbolic: str


class LogicEvaluateResponse(BaseModel):
    student_id: str
    student_name: str
    book_id: str
    book_title: str
    propositions: Dict[str, Dict[str, Any]]
    decision: str
    reason: str
    simplified_expressions: Dict[str, str]
    inference_trace: List[InferenceStep]
    truth_table: List[TruthTableRow]


@router.post("/evaluate", response_model=LogicEvaluateResponse)
def evaluate_logic(req: LogicEvaluateRequest, current_user: Dict[str, Any] = Depends(get_current_user)):
    if current_user["role"] == "student" and req.student_id != current_user.get("student_id"):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Students can only evaluate eligibility for their own student ID.",
        )
    student = get_student_by_id(req.student_id)
    if not student:
        raise HTTPException(status_code=404, detail=f"Student '{req.student_id}' not found.")

    book = get_book_by_id(req.book_id)
    if not book:
        raise HTTPException(status_code=404, detail=f"Book '{req.book_id}' not found.")

    # Evaluate propositions
    # P: Student is active
    P_val = bool(student["is_active"] == 1)
    # Q: Book is available
    Q_val = bool(book["copies_available"] > 0)
    # R: Student has no overdue fines or overdue books
    R_val = bool(student["has_overdue"] == 0 and student["fine_amount"] == 0.0)
    # S: Student is under borrow limit
    S_val = bool(student["books_borrowed"] < req.max_borrow_limit)

    # Proposition metadata
    propositions = {
        "P": {
            "name": "Student is Active",
            "value": P_val,
            "fact": f"is_active = {student['is_active']}"
        },
        "Q": {
            "name": "Book Copies Available",
            "value": Q_val,
            "fact": f"copies_available = {book['copies_available']}"
        },
        "R": {
            "name": "No Overdue Books & Zero Fine",
            "value": R_val,
            "fact": f"has_overdue = {student['has_overdue']}, fine_amount = ₹{student['fine_amount']}"
        },
        "S": {
            "name": "Under Maximum Borrow Limit",
            "value": S_val,
            "fact": f"books_borrowed = {student['books_borrowed']} < limit {req.max_borrow_limit}"
        }
    }

    # SymPy Boolean algebra formulation
    P, Q, R, S = sympy.symbols("P Q R S")
    
    # Issue Rule: P ∧ Q ∧ R ∧ S
    issue_rule = P & Q & R & S
    # Reserve Rule: P ∧ ¬Q ∧ R ∧ S
    reserve_rule = P & ~Q & R & S
    # General Eligibility: P ∧ R ∧ S
    eligibility_rule = P & R & S

    simplified_expressions = {
        "issue_rule_dnf": str(to_dnf(issue_rule)),
        "issue_rule_cnf": str(to_cnf(issue_rule)),
        "reserve_rule_dnf": str(to_dnf(reserve_rule)),
        "reserve_rule_simplified": str(simplify_logic(reserve_rule)),
        "eligibility_coverage": str(simplify_logic((issue_rule | reserve_rule)))
    }

    # Evaluate decision
    issue_satisfied = P_val and Q_val and R_val and S_val
    reserve_satisfied = P_val and (not Q_val) and R_val and S_val

    if issue_satisfied:
        decision = "APPROVED_FOR_ISSUE"
        reason = f"All 4 conditions satisfied: Student '{student['name']}' is active, has no overdue, is under limit, and '{book['title']}' has {book['copies_available']} copy/copies available."
    elif reserve_satisfied:
        decision = "ELIGIBLE_FOR_RESERVATION"
        reason = f"Student '{student['name']}' is active and eligible, but '{book['title']}' has 0 copies available (Q is False). Student is queued for reservation."
    else:
        decision = "DENIED"
        failed_props = []
        if not P_val:
            failed_props.append("Student account is inactive (¬P)")
        if not R_val:
            failed_props.append(f"Student has overdue records or unpaid fine of ₹{student['fine_amount']} (¬R)")
        if not S_val:
            failed_props.append(f"Student reached maximum borrow limit of {req.max_borrow_limit} books (¬S)")
        reason = f"Request Denied. Failed conditions: {', '.join(failed_props) if failed_props else 'Unknown failure'}."

    # Rules of Inference Trace (Modus Ponens)
    inference_trace: List[InferenceStep] = []
    
    # Step 1: Axiom / Premise 1
    inference_trace.append(InferenceStep(
        step=1,
        statement="Premise 1 (Library Policy for Issue): If a student is active (P), the book is in stock (Q), has no overdue (R), and is under borrow limit (S), then the book issue must be approved.",
        rule="Policy Rule Definition",
        symbolic="(P ∧ Q ∧ R ∧ S) → ApprovedForIssue"
    ))

    # Step 2: Premise 2 (Evaluated Database Facts)
    fact_str = f"P={int(P_val)}, Q={int(Q_val)}, R={int(R_val)}, S={int(S_val)}"
    inference_trace.append(InferenceStep(
        step=2,
        statement=f"Premise 2 (Empirical State from Database): Real-time values retrieved for {student['name']} and '{book['title']}': {fact_str}.",
        rule="Database Lookup & Proposition Evaluation",
        symbolic=f"P = {P_val}, Q = {Q_val}, R = {R_val}, S = {S_val}"
    ))

    # Step 3: Conjunction Evaluation
    inference_trace.append(InferenceStep(
        step=3,
        statement=f"Evaluate compound antecedent conjunction: P ∧ Q ∧ R ∧ S evaluates to {issue_satisfied}.",
        rule="Conjunction Introduction / Truth Evaluation",
        symbolic=f"({int(P_val)} ∧ {int(Q_val)} ∧ {int(R_val)} ∧ {int(S_val)}) ≡ {issue_satisfied}"
    ))

    # Step 4: Modus Ponens or Branching
    if issue_satisfied:
        inference_trace.append(InferenceStep(
            step=4,
            statement="Applying Modus Ponens: From (P ∧ Q ∧ R ∧ S) → ApprovedForIssue and (P ∧ Q ∧ R ∧ S) is True, we deduce ApprovedForIssue.",
            rule="Modus Ponens: [(A → B) ∧ A] ⊢ B",
            symbolic="[(P ∧ Q ∧ R ∧ S) → Approved] ∧ (P ∧ Q ∧ R ∧ S) ⊢ ApprovedForIssue"
        ))
    else:
        # Check Reservation Rule Premise
        inference_trace.append(InferenceStep(
            step=4,
            statement="Issue antecedent is False. Evaluate Reservation Policy: (P ∧ ¬Q ∧ R ∧ S) → EligibleForReservation.",
            rule="Alternative Policy Evaluation",
            symbolic="(P ∧ ¬Q ∧ R ∧ S) → EligibleForReservation"
        ))
        eval_res_str = f"{int(P_val)} ∧ {int(not Q_val)} ∧ {int(R_val)} ∧ {int(S_val)} ≡ {reserve_satisfied}"
        inference_trace.append(InferenceStep(
            step=5,
            statement=f"Evaluate reservation compound antecedent: P ∧ ¬Q ∧ R ∧ S evaluates to {reserve_satisfied}.",
            rule="Conjunction Truth Evaluation",
            symbolic=eval_res_str
        ))
        if reserve_satisfied:
            inference_trace.append(InferenceStep(
                step=6,
                statement="Applying Modus Ponens: Since antecedent (P ∧ ¬Q ∧ R ∧ S) is True, we infer EligibleForReservation.",
                rule="Modus Ponens: [(A → B) ∧ A] ⊢ B",
                symbolic="[(P ∧ ¬Q ∧ R ∧ S) → Reserve] ∧ (P ∧ ¬Q ∧ R ∧ S) ⊢ EligibleForReservation"
            ))
        else:
            inference_trace.append(InferenceStep(
                step=6,
                statement="Both Issue and Reservation antecedents evaluated to False. By exhaustion, the system issues a denial decision.",
                rule="Rule of Fallback / Negation",
                symbolic="¬(ApprovedForIssue) ∧ ¬(EligibleForReservation) ⊢ DENIED"
            ))

    # Full 16-row Truth Table
    truth_table: List[TruthTableRow] = []
    row_count = 0
    for p in (1, 0):
        for q in (1, 0):
            for r in (1, 0):
                for s in (1, 0):
                    row_count += 1
                    iss = 1 if (p and q and r and s) else 0
                    res = 1 if (p and (not q) and r and s) else 0
                    if iss:
                        dec = "APPROVED_FOR_ISSUE"
                    elif res:
                        dec = "ELIGIBLE_FOR_RESERVATION"
                    else:
                        dec = "DENIED"

                    is_curr = (p == int(P_val) and q == int(Q_val) and r == int(R_val) and s == int(S_val))
                    truth_table.append(TruthTableRow(
                        row_id=row_count,
                        P=p,
                        Q=q,
                        R=r,
                        S=s,
                        issue=iss,
                        reserve=res,
                        decision=dec,
                        is_current_state=is_curr
                    ))

    return LogicEvaluateResponse(
        student_id=req.student_id,
        student_name=student["name"],
        book_id=req.book_id,
        book_title=book["title"],
        propositions=propositions,
        decision=decision,
        reason=reason,
        simplified_expressions=simplified_expressions,
        inference_trace=inference_trace,
        truth_table=truth_table
    )
