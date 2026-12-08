"""
Main FastAPI Application:
"Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System"
Course: Discrete Structures for Computing – UE25CS2301
"""

import sys
import os
from contextlib import asynccontextmanager
from typing import Dict, Any, List, Optional

from fastapi import FastAPI, Request, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import HTMLResponse, FileResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field

# Ensure backend directory in python path
current_dir = os.path.dirname(os.path.abspath(__file__))
if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

from database import (
    init_db,
    get_all_students,
    get_all_books,
    get_all_categories,
    get_all_transactions,
    get_student_by_id,
    get_book_by_id,
    has_active_issue,
    record_book_issue,
    record_book_reserve,
    record_book_return,
    get_active_borrowed_books,
)
from routers import (
    auth,
    unit1_logic,
    unit2_combinatorics,
    unit3_relations,
    unit4_recurrence,
    unit5_graph,
    unit6_optimization
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Initialize SQLite database with seed data on startup
    init_db(reset=False)
    yield


app = FastAPI(
    title="Intelligent Library Management System – Mathematical Modelling & AI",
    description=(
        "Full-stack college PBL backend for Discrete Structures for Computing (UE25CS2301). "
        "Provides 6 discrete math & AI optimization modules: Logic, Combinatorics, Relations/Functions, "
        "Recurrence Relations, Graph Theory, and Math for AI & Optimization."
    ),
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan
)

# Enable CORS for all origins (supporting Flutter Web & Android emulators/devices)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include Modular Routers
app.include_router(auth.router)
app.include_router(unit1_logic.router)
app.include_router(unit2_combinatorics.router)
app.include_router(unit3_relations.router)
app.include_router(unit4_recurrence.router)
app.include_router(unit5_graph.router)
app.include_router(unit6_optimization.router)

# Mount Static Files
static_dir = os.path.join(current_dir, "static")
if os.path.exists(static_dir):
    app.mount("/static", StaticFiles(directory=static_dir), name="static")


# Interactive Web Dashboard Endpoint
@app.get("/app", response_class=HTMLResponse, tags=["Web UI"])
def serve_web_app():
    index_file = os.path.join(static_dir, "index.html")
    if os.path.exists(index_file):
        with open(index_file, "r", encoding="utf-8") as f:
            return HTMLResponse(content=f.read())
    return HTMLResponse(content="<h2>Web UI index not found</h2>")


# Root Health & Metadata Endpoint
@app.get("/", tags=["System"])
def root_status():
    return {
        "project": "Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System",
        "course": "Discrete Structures for Computing (UE25CS2301)",
        "status": "online",
        "version": "1.0.0",
        "docs": "/docs",
        "units": [
            "Unit 1: Propositional Logic & Inference (Modus Ponens, Truth Tables, SymPy Boolean Simplification)",
            "Unit 2: Counting & Combinatorics (Permutations, Combinations, Binomial Theorem, Mathematical Induction, WOP)",
            "Unit 3: Relations & Functions (Zero-One Matrix, Equivalence Partitions, Bijective Mapping, Pigeon-Hole Principle, Hasse Diagram)",
            "Unit 4: Recurrence Relations (1st-Order & 2nd-Order Characteristic Solutions with Forecasting)",
            "Unit 5: Graph Theory (Library Network, Articulation Points, Bridges, Blocks, Huffman Prefix Coding)",
            "Unit 6: Math for AI & Optimization (Symbolic Gradient, Hessian, Convexity, Lagrange Multipliers, Gradient Descent)"
        ]
    }


# Overview Response Model
class LibraryOverviewResponse(BaseModel):
    counts: Dict[str, int]
    students: List[Dict[str, Any]]
    books: List[Dict[str, Any]]
    categories: List[Dict[str, Any]]
    transactions: List[Dict[str, Any]]
    borrowed_books: List[Dict[str, Any]] = []


# 1. Overview Endpoint: GET /api/library/overview
@app.get("/api/library/overview", response_model=LibraryOverviewResponse, tags=["Library Overview"])
def get_library_overview(current_user: Dict[str, Any] = Depends(auth.get_current_user)):
    students = get_all_students()
    books = get_all_books()
    categories = get_all_categories()
    transactions = get_all_transactions()

    # Role-based scoping: students only see their own student record & transactions
    if current_user["role"] == "student":
        sid = current_user.get("student_id")
        students = [s for s in students if s["student_id"] == sid]
        transactions = [t for t in transactions if t["student_id"] == sid]
        borrowed_books = get_active_borrowed_books(student_id=sid)
    else:
        borrowed_books = get_active_borrowed_books()

    active_issues = sum(1 for b in borrowed_books for _ in range(b["copies_held"]))
    active_reserves = sum(1 for t in transactions if t["action"] == "reserve")

    return LibraryOverviewResponse(
        counts={
            "total_students": len(students),
            "total_books": len(books),
            "total_categories": len(categories),
            "total_transactions": len(transactions),
            "active_issues": active_issues,
            "active_reserves": active_reserves
        },
        students=students,
        books=books,
        categories=categories,
        transactions=transactions,
        borrowed_books=borrowed_books,
    )


class BookSelectRequest(BaseModel):
    book_id: str = Field(..., description="Book ID to issue or reserve")
    student_id: Optional[str] = Field(default=None, description="Target student ID (librarian only)")
    max_borrow_limit: int = Field(default=3, description="Maximum concurrent books allowed")


class BookActionResponse(BaseModel):
    status: str
    decision: str
    student_id: str
    book_id: str
    message: str


@app.post("/api/library/books/select", response_model=BookActionResponse, tags=["Library Overview"])
def select_book(req: BookSelectRequest, current_user: Dict[str, Any] = Depends(auth.get_current_user)):
    """Allows a student (or librarian on behalf of a student) to select/borrow/reserve a real book."""
    if current_user["role"] == "student":
        target_sid = current_user.get("student_id")
        if req.student_id and req.student_id != target_sid:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Students can only select books for their own account.",
            )
    else:
        target_sid = req.student_id or "S101"

    student = get_student_by_id(target_sid)
    if not student:
        raise HTTPException(status_code=404, detail=f"Student '{target_sid}' not found.")
    book = get_book_by_id(req.book_id)
    if not book:
        raise HTTPException(status_code=404, detail=f"Book '{req.book_id}' not found.")

    p_active = bool(student["is_active"] == 1)
    q_avail = bool(book["copies_available"] > 0)
    r_no_overdue = bool(student["has_overdue"] == 0 and student["fine_amount"] == 0.0)
    s_under_limit = bool(student["books_borrowed"] < req.max_borrow_limit)

    if p_active and q_avail and r_no_overdue and s_under_limit:
        record_book_issue(target_sid, req.book_id)
        return BookActionResponse(
            status="issued",
            decision="APPROVED_FOR_ISSUE",
            student_id=target_sid,
            book_id=req.book_id,
            message=f"Issued '{book['title']}' to {student['name']} ({target_sid}).",
        )
    elif p_active and (not q_avail) and r_no_overdue and s_under_limit:
        record_book_reserve(target_sid, req.book_id)
        return BookActionResponse(
            status="reserved",
            decision="ELIGIBLE_FOR_RESERVATION",
            student_id=target_sid,
            book_id=req.book_id,
            message=f"0 copies left — '{book['title']}' reserved for {student['name']} ({target_sid}).",
        )
    else:
        reasons = []
        if not p_active:
            reasons.append("account inactive")
        if not r_no_overdue:
            reasons.append(f"overdue fine ₹{student['fine_amount']}")
        if not s_under_limit:
            reasons.append(f"borrow limit {req.max_borrow_limit} reached")
        return BookActionResponse(
            status="denied",
            decision="DENIED",
            student_id=target_sid,
            book_id=req.book_id,
            message=f"Denied for {student['name']}: {', '.join(reasons) or 'not eligible'}.",
        )


@app.post("/api/library/books/return", response_model=BookActionResponse, tags=["Library Overview"])
def return_book(req: BookSelectRequest, current_user: Dict[str, Any] = Depends(auth.get_current_user)):
    """Returns a currently borrowed book and increments available copies."""
    if current_user["role"] == "student":
        target_sid = current_user.get("student_id")
        if req.student_id and req.student_id != target_sid:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Students can only return their own books.",
            )
    else:
        target_sid = req.student_id or "S101"

    student = get_student_by_id(target_sid)
    if not student:
        raise HTTPException(status_code=404, detail=f"Student '{target_sid}' not found.")
    book = get_book_by_id(req.book_id)
    if not book:
        raise HTTPException(status_code=404, detail=f"Book '{req.book_id}' not found.")

    if not has_active_issue(target_sid, req.book_id):
        raise HTTPException(status_code=400, detail=f"{target_sid} does not currently hold '{book['title']}'.")

    record_book_return(target_sid, req.book_id)
    return BookActionResponse(
        status="returned",
        decision="RETURNED",
        student_id=target_sid,
        book_id=req.book_id,
        message=f"Returned '{book['title']}' from {student['name']} ({target_sid}).",
    )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
