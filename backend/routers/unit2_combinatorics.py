"""
Unit 2 – Counting & Combinatorics Router:
Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System
Course: Discrete Structures for Computing – UE25CS2301
"""

import math
from typing import List, Dict, Any
from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
import sympy
from sympy import binomial, Symbol, expand
from routers.auth import require_librarian

router = APIRouter(
    prefix="/api/unit2",
    tags=["Unit 2 - Counting & Combinatorics"],
    dependencies=[Depends(require_librarian)],
)


class CombinatoricsRequest(BaseModel):
    n_books: int = Field(default=8, ge=1, le=50, description="Total pool of books/resources n")
    k_select: int = Field(default=3, ge=1, le=20, description="Number of books to select/arrange k")
    categories_count: List[int] = Field(
        default=[4, 3, 5], 
        description="Book counts in disjoint departments/categories for Sum & Product rules"
    )
    induction_n: int = Field(default=10, ge=1, le=1000, description="Integer n to verify induction formula")
    booked_slots: List[int] = Field(
        default=[1, 2, 3, 5, 6, 8], 
        description="Currently reserved time slot IDs for Well Ordering Principle demo"
    )


class BinomialTerm(BaseModel):
    index: int
    coeff: int
    term_str: str


class InductionProofStep(BaseModel):
    phase: str
    description: str
    algebraic_form: str
    verified: bool


class CombinatoricsResponse(BaseModel):
    # Basic counting rules
    sum_rule: Dict[str, Any]
    product_rule: Dict[str, Any]
    permutations_P_n_k: Dict[str, Any]
    combinations_C_n_k: Dict[str, Any]
    combinations_with_repetition: Dict[str, Any]
    # Binomial theorem
    binomial_expansion: Dict[str, Any]
    # Mathematical induction
    mathematical_induction: Dict[str, Any]
    # Well Ordering Principle
    well_ordering_principle: Dict[str, Any]


@router.post("/analyze", response_model=CombinatoricsResponse)
def analyze_combinatorics(req: CombinatoricsRequest):
    n = req.n_books
    k = req.k_select

    # 1. Sum Rule: Pick 1 book from any of the disjoint categories
    cats = req.categories_count if req.categories_count else [3, 4, 5]
    sum_val = sum(cats)
    sum_rule = {
        "categories": cats,
        "formula": " |A ∪ B ∪ ...| = |A| + |B| + ... (for pairwise disjoint sets)",
        "explanation": f"Selecting 1 book from disjoint departmental shelves with {cats} items gives {sum_val} mutually exclusive choices.",
        "result": sum_val
    }

    # 2. Product Rule: Pick 1 book from each category
    prod_val = math.prod(cats)
    product_rule = {
        "categories": cats,
        "formula": " |A × B × ...| = |A| · |B| · ... ",
        "explanation": f"Selecting a curriculum bundle containing 1 book from each of the {len(cats)} categories yields {prod_val} distinct combinations.",
        "result": prod_val
    }

    # 3. Permutations P(n, k)
    if k <= n:
        perm_val = math.perm(n, k)
        perm_formula = f"P({n},{k}) = {n}! / ({n}-{k})! = {perm_val}"
    else:
        perm_val = 0
        perm_formula = f"P({n},{k}) = 0 (since k > n)"
    permutations_info = {
        "n": n,
        "k": k,
        "formula": "P(n, k) = n! / (n - k)!",
        "evaluated_formula": perm_formula,
        "result": perm_val,
        "interpretation": f"Arranging {k} borrowed books in order of reading priority from a set of {n} candidates."
    }

    # 4. Combinatorics C(n, k)
    if k <= n:
        comb_val = math.comb(n, k)
        comb_formula = f"C({n},{k}) = {n}! / ({k}! · ({n}-{k})!) = {comb_val}"
    else:
        comb_val = 0
        comb_formula = f"C({n},{k}) = 0 (since k > n)"
    combinations_info = {
        "n": n,
        "k": k,
        "formula": "C(n, k) = n! / (k! · (n - k)!)",
        "evaluated_formula": comb_formula,
        "result": comb_val,
        "interpretation": f"Selecting an unordered batch of {k} books from {n} available titles."
    }

    # 5. Combinations with repetition: (n + k - 1) C k
    stars_and_bars_val = math.comb(n + k - 1, k)
    comb_rep_info = {
        "n": n,
        "k": k,
        "formula": "C(n + k - 1, k) = (n + k - 1)! / (k! · (n - 1)!)",
        "evaluated_formula": f"C({n + k - 1}, {k}) = {stars_and_bars_val}",
        "result": stars_and_bars_val,
        "interpretation": f"Selecting {k} book requests across {n} different subject genres where genres can be chosen repeatedly."
    }

    # 6. Binomial Theorem Expansion using SymPy: (x + y)^k
    x, y = sympy.symbols("x y")
    binomial_expr = (x + y) ** k
    expanded = expand(binomial_expr)

    terms_list: List[BinomialTerm] = []
    for i in range(k + 1):
        c = int(binomial(k, i))
        x_power = k - i
        y_power = i
        term_parts = []
        if c != 1 or (x_power == 0 and y_power == 0):
            term_parts.append(str(c))
        if x_power > 0:
            term_parts.append(f"x^{x_power}" if x_power > 1 else "x")
        if y_power > 0:
            term_parts.append(f"y^{y_power}" if y_power > 1 else "y")
        term_str = " · ".join(term_parts) if term_parts else "1"
        terms_list.append(BinomialTerm(index=i, coeff=c, term_str=term_str))

    binomial_info = {
        "power_k": k,
        "theorem_statement": "(x + y)^k = ∑_{i=0}^k C(k, i) · x^(k-i) · y^i",
        "symbolic_expansion": str(expanded),
        "latex_form": sympy.latex(expanded),
        "terms": [t.model_dump() for t in terms_list]
    }

    # 7. Mathematical Induction: Sum_{i=1}^n i = n(n + 1)/2
    ind_n = req.induction_n
    lhs_sum = sum(range(1, ind_n + 1))
    rhs_val = (ind_n * (ind_n + 1)) // 2
    match = (lhs_sum == rhs_val)

    # Formal induction proof steps
    k_sym = Symbol("k", integer=True, positive=True)
    sk = k_sym * (k_sym + 1) / 2
    sk_plus_1 = sk + (k_sym + 1)
    target_form = (k_sym + 1) * (k_sym + 2) / 2
    step_check = sympy.simplify(sk_plus_1 - target_form) == 0

    induction_steps = [
        InductionProofStep(
            phase="Proposition Statement",
            description="Let P(n) be the proposition that the sum of the first n positive integers is given by S(n) = n(n+1)/2.",
            algebraic_form="P(n): ∑_{i=1}^n i = n(n + 1) / 2",
            verified=True
        ),
        InductionProofStep(
            phase="Base Step (n = 1)",
            description="Evaluate for n = 1: LHS = 1. RHS = 1(1 + 1)/2 = 2/2 = 1. Since LHS = RHS, P(1) is True.",
            algebraic_form="LHS = 1, RHS = 1(2)/2 = 1 ⇒ LHS = RHS",
            verified=True
        ),
        InductionProofStep(
            phase="Inductive Hypothesis",
            description="Assume P(k) holds for an arbitrary positive integer k: S(k) = 1 + 2 + ... + k = k(k+1)/2.",
            algebraic_form="S(k) = k(k + 1) / 2 (Assumed True)",
            verified=True
        ),
        InductionProofStep(
            phase="Inductive Step (n = k + 1)",
            description="We prove P(k+1): S(k+1) = S(k) + (k+1) = [k(k+1)/2] + (k+1) = (k+1)[k/2 + 1] = (k+1)(k+2)/2. SymPy algebraic verification confirms difference is identically 0.",
            algebraic_form="S(k) + (k+1) = (k+1)(k+2)/2",
            verified=step_check
        ),
        InductionProofStep(
            phase=f"Empirical Verification for User n = {ind_n}",
            description=f"Direct iterative sum ∑_{{i=1}}^{{{ind_n}}} i = {lhs_sum}. Closed-form formula = {ind_n}·{ind_n + 1}/2 = {rhs_val}. Difference = {lhs_sum - rhs_val}.",
            algebraic_form=f"LHS({ind_n}) = {lhs_sum} == RHS({ind_n}) = {rhs_val}",
            verified=match
        )
    ]

    induction_info = {
        "statement": "∑_{i=1}^n i = n(n + 1) / 2",
        "tested_n": ind_n,
        "lhs_direct_sum": lhs_sum,
        "rhs_closed_form": rhs_val,
        "is_verified": match,
        "proof_steps": [s.model_dump() for s in induction_steps]
    }

    # 8. Well Ordering Principle (WOP) Demonstration
    # Finding the earliest available reservation slot from booked_slots list
    booked_set = set(req.booked_slots)
    max_search = max(booked_set) + 5 if booked_set else 10
    all_positive_slots = [s for s in range(1, max_search + 1)]
    available_slots = [s for s in all_positive_slots if s not in booked_set]
    earliest_slot = min(available_slots) if available_slots else (max_search + 1)

    wop_info = {
        "principle_statement": "The Well Ordering Principle (WOP) asserts that every non-empty subset of non-negative integers contains a unique least element.",
        "booked_slots": sorted(req.booked_slots),
        "available_slots_sample": available_slots[:8],
        "earliest_available_slot": earliest_slot,
        "wop_application": (
            f"Let S = {{t ∈ ℤ⁺ | t ∉ booked_slots}} be the set of free library booking slots. "
            f"Since S is a non-empty subset of ℤ⁺, by WOP, there exists a unique minimum element min(S). "
            f"The library scheduler reliably allocates slot #{earliest_slot} without collision."
        )
    }

    return CombinatoricsResponse(
        sum_rule=sum_rule,
        product_rule=product_rule,
        permutations_P_n_k=permutations_info,
        combinations_C_n_k=combinations_info,
        combinations_with_repetition=comb_rep_info,
        binomial_expansion=binomial_info,
        mathematical_induction=induction_info,
        well_ordering_principle=wop_info
    )
