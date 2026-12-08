"""
Unit 4 – Recurrence Relations Router:
Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System
Course: Discrete Structures for Computing – UE25CS2301
"""

import math
from typing import List, Dict, Any, Optional
from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
from routers.auth import require_librarian

router = APIRouter(
    prefix="/api/unit4",
    tags=["Unit 4 - Recurrence Relations"],
    dependencies=[Depends(require_librarian)],
)


class FirstOrderParams(BaseModel):
    r: float = Field(default=1.05, description="Growth/decay multiplier r in a_n = r * a_{n-1} + c")
    c: float = Field(default=5.0, description="Constant influx c (e.g., new book arrivals/reservations)")
    a0: float = Field(default=20.0, description="Initial inventory or active reservation count a_0")
    n_periods: int = Field(default=12, ge=2, le=50, description="Number of forecasting periods n")


class SecondOrderParams(BaseModel):
    c1: float = Field(default=1.0, description="Coefficient c1 in a_n = c1 * a_{n-1} + c2 * a_{n-2}")
    c2: float = Field(default=2.0, description="Coefficient c2 in a_n = c1 * a_{n-1} + c2 * a_{n-2}")
    a0: float = Field(default=2.0, description="Initial condition a_0")
    a1: float = Field(default=5.0, description="Initial condition a_1")
    n_periods: int = Field(default=12, ge=2, le=50, description="Number of forecasting periods n")


class RecurrenceForecastRequest(BaseModel):
    first_order: FirstOrderParams = Field(default_factory=FirstOrderParams)
    second_order: SecondOrderParams = Field(default_factory=SecondOrderParams)


class TimeSeriesPoint(BaseModel):
    period: int
    value: float


class FirstOrderSolution(BaseModel):
    recurrence_equation: str
    closed_form_formula: str
    steady_state_or_limit: Optional[str]
    derivation_steps: List[str]
    forecast_series: List[TimeSeriesPoint]


class SecondOrderSolution(BaseModel):
    recurrence_equation: str
    characteristic_equation: str
    discriminant: float
    roots_type: str
    roots: List[str]
    constants: Dict[str, float]
    closed_form_formula: str
    derivation_steps: List[str]
    forecast_series: List[TimeSeriesPoint]


class RecurrenceForecastResponse(BaseModel):
    first_order_result: FirstOrderSolution
    second_order_result: SecondOrderSolution
    library_interpretation: str


@router.post("/forecast", response_model=RecurrenceForecastResponse)
def forecast_recurrence(req: RecurrenceForecastRequest):
    # -------------------------------------------------------------
    # 1. First-Order Non-Homogeneous Linear Recurrence: a_n = r * a_{n-1} + c
    # -------------------------------------------------------------
    p1 = req.first_order
    r = p1.r
    c = p1.c
    a0 = p1.a0
    n_p = p1.n_periods

    fo_steps = [
        f"Recurrence: a_n = {r} · a_{{n-1}} + {c}, with a_0 = {a0}.",
        "General solution for a_n = r · a_{n-1} + c:"
    ]

    fo_series: List[TimeSeriesPoint] = []
    
    if abs(r - 1.0) < 1e-9:
        # Arithmetic progression: a_n = a0 + n * c
        cf_formula = f"a_n = {a0} + {c} · n"
        fo_steps.append(f"Since r = 1, this is an arithmetic progression with constant step c = {c}.")
        fo_steps.append(f"Closed-form formula: {cf_formula}.")
        limit_str = "Linear divergence to infinity" if c > 0 else "Linear divergence to -infinity"
        for n in range(n_p + 1):
            val = a0 + n * c
            fo_series.append(TimeSeriesPoint(period=n, value=round(val, 2)))
    else:
        # a_n = r^n a0 + c * (r^n - 1) / (r - 1) = (a0 - c / (1 - r)) * r^n + c / (1 - r)
        k = c / (1.0 - r)
        A = a0 - k
        cf_formula = f"a_n = {round(A, 4)} · ({r})^n + {round(k, 4)}"
        fo_steps.append(f"Particular solution constant k = c / (1 - r) = {c} / (1 - {r}) = {round(k, 4)}.")
        fo_steps.append(f"Homogeneous solution is A · ({r})^n.")
        fo_steps.append(f"Using initial condition a_0 = {a0}: A + {round(k, 4)} = {a0} ⇒ A = {round(A, 4)}.")
        fo_steps.append(f"Closed-form formula: {cf_formula}.")

        if abs(r) < 1.0:
            limit_str = f"Converges to steady-state capacity k = {round(k, 2)} as n → ∞"
        else:
            limit_str = f"Geometric exponential divergence (rate {r})"

        for n in range(n_p + 1):
            val = A * (r ** n) + k
            fo_series.append(TimeSeriesPoint(period=n, value=round(val, 2)))

    first_order_sol = FirstOrderSolution(
        recurrence_equation=f"a_n = {r} · a_{{n-1}} + {c}",
        closed_form_formula=cf_formula,
        steady_state_or_limit=limit_str,
        derivation_steps=fo_steps,
        forecast_series=fo_series
    )

    # -------------------------------------------------------------
    # 2. Second-Order Homogeneous Linear Recurrence: a_n = c1 * a_{n-1} + c2 * a_{n-2}
    # -------------------------------------------------------------
    p2 = req.second_order
    c1 = p2.c1
    c2 = p2.c2
    a0_2 = p2.a0
    a1_2 = p2.a1
    n_p2 = p2.n_periods

    # Characteristic Equation: r^2 - c1 * r - c2 = 0
    discriminant = (c1 ** 2) + 4.0 * c2

    so_steps = [
        f"Recurrence: a_n = {c1} · a_{{n-1}} + {c2} · a_{{n-2}}, with a_0 = {a0_2}, a_1 = {a1_2}.",
        f"Characteristic Equation: r² - ({c1})r - ({c2}) = 0.",
        f"Discriminant Δ = ({c1})² - 4(1)(-({c2})) = {round(discriminant, 4)}."
    ]

    so_series: List[TimeSeriesPoint] = []
    constants_dict = {}

    if discriminant > 1e-9:
        # Case 1: Distinct Real Roots
        roots_type = "Distinct Real Roots"
        r1 = (c1 + math.sqrt(discriminant)) / 2.0
        r2 = (c1 - math.sqrt(discriminant)) / 2.0
        roots_str = [f"r₁ = {round(r1, 4)}", f"r₂ = {round(r2, 4)}"]
        
        # a_n = A * r1^n + B * r2^n
        # n = 0: A + B = a0
        # n = 1: A * r1 + B * r2 = a1
        A = (a1_2 - a0_2 * r2) / (r1 - r2)
        B = a0_2 - A
        constants_dict = {"A": round(A, 4), "B": round(B, 4)}

        so_steps.append(f"Roots are real and distinct: r₁ = {round(r1, 4)}, r₂ = {round(r2, 4)}.")
        so_steps.append("General Solution: a_n = A · (r₁)^n + B · (r₂)^n.")
        so_steps.append(f"Initial conditions system: A + B = {a0_2},  A({round(r1, 4)}) + B({round(r2, 4)}) = {a1_2}.")
        so_steps.append(f"Solving constants yields A = {round(A, 4)}, B = {round(B, 4)}.")

        cf_2 = f"a_n = ({round(A, 4)}) · ({round(r1, 4)})^n + ({round(B, 4)}) · ({round(r2, 4)})^n"

        for n in range(n_p2 + 1):
            val = A * (r1 ** n) + B * (r2 ** n)
            so_series.append(TimeSeriesPoint(period=n, value=round(val, 2)))

    elif abs(discriminant) <= 1e-9:
        # Case 2: Repeated Real Root
        roots_type = "Repeated Real Root"
        r_rep = c1 / 2.0
        roots_str = [f"r₁ = r₂ = {round(r_rep, 4)}"]

        # a_n = (A + B * n) * r_rep^n
        # n = 0: A = a0
        # n = 1: (A + B) * r_rep = a1 => B = (a1 / r_rep) - a0
        A = a0_2
        if abs(r_rep) > 1e-9:
            B = (a1_2 / r_rep) - A
        else:
            B = 0.0
        constants_dict = {"A": round(A, 4), "B": round(B, 4)}

        so_steps.append(f"Discriminant is zero: single repeated root r = {round(r_rep, 4)}.")
        so_steps.append("General Solution: a_n = (A + B · n) · (r)^n.")
        so_steps.append(f"Initial conditions: a_0 = A = {round(A, 4)}; a_1 = (A + B)·({round(r_rep, 4)}) = {a1_2} ⇒ B = {round(B, 4)}.")

        cf_2 = f"a_n = ({round(A, 4)} + {round(B, 4)} · n) · ({round(r_rep, 4)})^n"

        for n in range(n_p2 + 1):
            val = (A + B * n) * (r_rep ** n)
            so_series.append(TimeSeriesPoint(period=n, value=round(val, 2)))

    else:
        # Case 3: Complex Conjugate Roots
        roots_type = "Complex Conjugate Roots"
        alpha = c1 / 2.0
        beta = math.sqrt(-discriminant) / 2.0
        roots_str = [f"{round(alpha, 4)} ± {round(beta, 4)}i"]

        rho = math.sqrt(alpha ** 2 + beta ** 2)
        theta = math.atan2(beta, alpha)

        # a_n = rho^n * [A * cos(n * theta) + B * sin(n * theta)]
        # n = 0: A = a0
        # n = 1: rho * (A * cos(theta) + B * sin(theta)) = a1
        A = a0_2
        sin_t = math.sin(theta)
        if abs(sin_t) > 1e-9:
            B = ((a1_2 / rho) - A * math.cos(theta)) / sin_t
        else:
            B = 0.0
        constants_dict = {"A": round(A, 4), "B": round(B, 4), "rho": round(rho, 4), "theta_rad": round(theta, 4)}

        so_steps.append(f"Roots are complex: {round(alpha, 4)} ± {round(beta, 4)}i, with modulus ρ = {round(rho, 4)}, angle θ = {round(theta, 4)} rad.")
        so_steps.append("General Solution: a_n = ρ^n · [A · cos(nθ) + B · sin(nθ)].")
        so_steps.append(f"Using initial conditions gives A = {round(A, 4)}, B = {round(B, 4)}.")

        cf_2 = f"a_n = ({round(rho, 4)})^n · [{round(A, 4)} · cos({round(theta, 4)}n) + {round(B, 4)} · sin({round(theta, 4)}n)]"

        for n in range(n_p2 + 1):
            val = (rho ** n) * (A * math.cos(n * theta) + B * math.sin(n * theta))
            so_series.append(TimeSeriesPoint(period=n, value=round(val, 2)))

    second_order_sol = SecondOrderSolution(
        recurrence_equation=f"a_n = {c1} · a_{{n-1}} + {c2} · a_{{n-2}}",
        characteristic_equation=f"r² - ({c1})r - ({c2}) = 0",
        discriminant=round(discriminant, 4),
        roots_type=roots_type,
        roots=roots_str,
        constants=constants_dict,
        closed_form_formula=cf_2,
        derivation_steps=so_steps,
        forecast_series=so_series
    )

    interpretation = (
        "1st-Order Recurrence models cumulative reservation backlogs with net monthly replenishment. "
        "2nd-Order Recurrence models coupled semester-to-semester circulation velocity where current demand "
        "depends on both recent borrowing and historical return friction."
    )

    return RecurrenceForecastResponse(
        first_order_result=first_order_sol,
        second_order_result=second_order_sol,
        library_interpretation=interpretation
    )
