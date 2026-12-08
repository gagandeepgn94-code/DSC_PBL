"""
Unit 6 – Math for AI & Optimization Router:
Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System
Course: Discrete Structures for Computing – UE25CS2301
"""

import io
import base64
import numpy as np
from typing import List, Dict, Any
from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
import sympy
from sympy import Matrix, symbols, diff, solve, latex
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

from routers.auth import require_librarian

router = APIRouter(
    prefix="/api/unit6",
    tags=["Unit 6 - Math for AI & Optimization"],
    dependencies=[Depends(require_librarian)],
)


class OptimizeRequest(BaseModel):
    learning_rate: float = Field(default=0.08, ge=0.001, le=1.0, description="Gradient descent step size alpha")
    iterations: int = Field(default=35, ge=5, le=200, description="Number of gradient descent iterations")
    initial_x1: float = Field(default=2.0, description="Initial budget allocation for AI/CS books")
    initial_x2: float = Field(default=2.0, description="Initial budget allocation for Discrete Math books")
    budget_constraint: float = Field(default=28.0, ge=5.0, le=100.0, description="Total budget constraint B (x1 + x2 = B)")
    target_d1: float = Field(default=16.0, description="Target optimal demand for AI/CS department")
    target_d2: float = Field(default=12.0, description="Target optimal demand for Discrete Math department")


class TrajectoryPoint(BaseModel):
    iteration: int
    x1: float
    x2: float
    loss: float
    grad_norm: float


class SymbolicAnalysis(BaseModel):
    cost_function_latex: str
    cost_function_str: str
    gradient_vector_latex: str
    hessian_matrix_latex: str
    hessian_eigenvalues: List[float]
    is_strictly_convex: bool
    convexity_interpretation: str


class LagrangeResult(BaseModel):
    constraint_equation: str
    optimal_x1: float
    optimal_x2: float
    lambda_shadow_price: float
    minimum_constrained_cost: float
    derivation_steps: List[str]


class OptimizeResponse(BaseModel):
    symbolic_analysis: SymbolicAnalysis
    lagrange_multipliers: LagrangeResult
    unconstrained_minimum: Dict[str, float]
    gradient_descent: Dict[str, Any]
    convergence_contour_plot_base64: str


@router.post("/optimize", response_model=OptimizeResponse)
def optimize_library_budget(req: OptimizeRequest):
    x1_sym, x2_sym, lam_sym = symbols("x1 x2 lambda")

    # Multivariable Quadratic Cost Function:
    # f(x1, x2) = 2.0*(x1 - d1)^2 + 3.0*(x2 - d2)^2 + 0.8*(x1 - d1)*(x2 - d2)
    # Models penalty for unfulfilled departmental targets + shelf interaction coupling
    d1 = req.target_d1
    d2 = req.target_d2

    cost_expr = 2.0 * (x1_sym - d1)**2 + 3.0 * (x2_sym - d2)**2 + 0.8 * (x1_sym - d1) * (x2_sym - d2)
    cost_simplified = sympy.expand(cost_expr)

    # 1. Symbolic Gradient
    df_dx1 = diff(cost_simplified, x1_sym)
    df_dx2 = diff(cost_simplified, x2_sym)
    grad_vec = Matrix([df_dx1, df_dx2])

    # 2. Symbolic Hessian Matrix
    d2f_dx1x1 = diff(df_dx1, x1_sym)
    d2f_dx1x2 = diff(df_dx1, x2_sym)
    d2f_dx2x1 = diff(df_dx2, x1_sym)
    d2f_dx2x2 = diff(df_dx2, x2_sym)
    hessian = Matrix([[d2f_dx1x1, d2f_dx1x2], [d2f_dx2x1, d2f_dx2x2]])

    # Numerical Hessian & Eigenvalues
    H_num = np.array([
        [float(d2f_dx1x1), float(d2f_dx1x2)],
        [float(d2f_dx2x1), float(d2f_dx2x2)]
    ])
    eigvals = np.linalg.eigvals(H_num)
    sorted_eigs = sorted([round(float(e), 4) for e in eigvals])
    is_convex = all(e > 0 for e in sorted_eigs)

    convexity_desc = (
        f"All eigenvalues of the Hessian matrix are strictly positive (λ₁ = {sorted_eigs[0]}, λ₂ = {sorted_eigs[1]} > 0). "
        f"Therefore, the Hessian is positive-definite, proving that the objective function f(x₁, x₂) is strictly convex "
        f"and has a unique global minimum."
    )

    sym_analysis = SymbolicAnalysis(
        cost_function_latex=latex(cost_simplified),
        cost_function_str=str(cost_simplified),
        gradient_vector_latex=latex(grad_vec),
        hessian_matrix_latex=latex(hessian),
        hessian_eigenvalues=sorted_eigs,
        is_strictly_convex=is_convex,
        convexity_interpretation=convexity_desc
    )

    # 3. Unconstrained Minimum (where grad f = 0)
    unconstrained_sol = solve([df_dx1, df_dx2], (x1_sym, x2_sym))
    uncon_x1 = round(float(unconstrained_sol[x1_sym]), 4)
    uncon_x2 = round(float(unconstrained_sol[x2_sym]), 4)
    uncon_val = round(float(cost_simplified.subs({x1_sym: uncon_x1, x2_sym: uncon_x2})), 4)

    # 4. Constrained Optimization via Lagrange Multipliers
    # Constraint: g(x1, x2) = x1 + x2 - B = 0
    B = req.budget_constraint
    constraint_expr = x1_sym + x2_sym - B
    lagrangian = cost_simplified - lam_sym * constraint_expr

    dL_dx1 = diff(lagrangian, x1_sym)
    dL_dx2 = diff(lagrangian, x2_sym)
    dL_dlam = diff(lagrangian, lam_sym)

    lagrange_sols = solve([dL_dx1, dL_dx2, dL_dlam], (x1_sym, x2_sym, lam_sym))
    opt_x1 = round(float(lagrange_sols[x1_sym]), 4)
    opt_x2 = round(float(lagrange_sols[x2_sym]), 4)
    opt_lam = round(float(lagrange_sols[lam_sym]), 4)
    min_cost = round(float(cost_simplified.subs({x1_sym: opt_x1, x2_sym: opt_x2})), 4)

    lagrange_steps = [
        f"1. Formulate Lagrangian: ℒ(x₁, x₂, λ) = f(x₁, x₂) - λ · (x₁ + x₂ - {B}).",
        f"2. Compute partial derivatives of ℒ: ∂ℒ/∂x₁ = ({df_dx1}) - λ = 0, ∂ℒ/∂x₂ = ({df_dx2}) - λ = 0.",
        f"3. Constraint condition: ∂ℒ/∂λ = - (x₁ + x₂ - {B}) = 0 ⇒ x₁ + x₂ = {B}.",
        f"4. Equating gradients: ∇f(x*) = λ ∇g(x*) yields optimal solution x₁* = {opt_x1}, x₂* = {opt_x2}.",
        f"5. Shadow price (Lagrange multiplier) λ* = {opt_lam}, measuring marginal cost reduction per additional unit of budget."
    ]

    lagrange_res = LagrangeResult(
        constraint_equation=f"x₁ + x₂ = {B}",
        optimal_x1=opt_x1,
        optimal_x2=opt_x2,
        lambda_shadow_price=opt_lam,
        minimum_constrained_cost=min_cost,
        derivation_steps=lagrange_steps
    )

    # 5. Gradient Descent Execution
    alpha = req.learning_rate
    max_iters = req.iterations
    cur_x1 = req.initial_x1
    cur_x2 = req.initial_x2

    # Lambda functions for fast evaluation
    f_num = sympy.lambdify((x1_sym, x2_sym), cost_simplified, "numpy")
    grad1_num = sympy.lambdify((x1_sym, x2_sym), df_dx1, "numpy")
    grad2_num = sympy.lambdify((x1_sym, x2_sym), df_dx2, "numpy")

    trajectory: List[TrajectoryPoint] = []
    loss_history: List[float] = []

    for it in range(max_iters + 1):
        loss_val = float(f_num(cur_x1, cur_x2))
        g1 = float(grad1_num(cur_x1, cur_x2))
        g2 = float(grad2_num(cur_x1, cur_x2))
        gnorm = float(np.sqrt(g1**2 + g2**2))

        trajectory.append(TrajectoryPoint(
            iteration=it,
            x1=round(cur_x1, 4),
            x2=round(cur_x2, 4),
            loss=round(loss_val, 4),
            grad_norm=round(gnorm, 4)
        ))
        loss_history.append(round(loss_val, 4))

        if it < max_iters:
            cur_x1 = cur_x1 - alpha * g1
            cur_x2 = cur_x2 - alpha * g2

    gd_summary = {
        "learning_rate": alpha,
        "iterations": max_iters,
        "initial_point": [req.initial_x1, req.initial_x2],
        "final_point": [round(cur_x1, 4), round(cur_x2, 4)],
        "initial_loss": loss_history[0],
        "final_loss": loss_history[-1],
        "converged": bool(trajectory[-1].grad_norm < 0.05),
        "loss_history": loss_history,
        "trajectory": [t.model_dump() for t in trajectory]
    }

    # 6. Headless Matplotlib Contour & Convergence Plot
    fig, (ax_contour, ax_loss) = plt.subplots(1, 2, figsize=(13, 6), dpi=150)
    fig.patch.set_facecolor('#0f172a')
    ax_contour.set_facecolor('#1e293b')
    ax_loss.set_facecolor('#1e293b')

    # Grid for contours
    traj_x1s = [t.x1 for t in trajectory]
    traj_x2s = [t.x2 for t in trajectory]
    margin = 4.0
    min_x = min(min(traj_x1s), uncon_x1, opt_x1) - margin
    max_x = max(max(traj_x1s), uncon_x1, opt_x1) + margin
    min_y = min(min(traj_x2s), uncon_y if 'uncon_y' in locals() else uncon_x2, opt_x2) - margin
    max_y = max(max(traj_x2s), uncon_x2, opt_x2) + margin

    X = np.linspace(min_x, max_x, 150)
    Y = np.linspace(min_y, max_y, 150)
    X_grid, Y_grid = np.meshgrid(X, Y)
    Z_grid = f_num(X_grid, Y_grid)

    # Contour plot
    cs = ax_contour.contour(X_grid, Y_grid, Z_grid, levels=20, cmap='viridis', alpha=0.7)
    ax_contour.clabel(cs, inline=True, fontsize=7, fmt='%.0f', colors='#94a3b8')

    # Budget constraint line: x1 + x2 = B => x2 = B - x1
    x_line = np.linspace(min_x, max_x, 100)
    y_line = B - x_line
    valid_mask = (y_line >= min_y) & (y_line <= max_y)
    ax_contour.plot(
        x_line[valid_mask], y_line[valid_mask],
        color='#38bdf8', linestyle='--', linewidth=2.0, label=f'Constraint: x₁ + x₂ = {B}'
    )

    # Plot GD Trajectory
    ax_contour.plot(traj_x1s, traj_x2s, color='#f43f5e', marker='o', markersize=4, linewidth=1.5, label='GD Trajectory')
    # Start point
    ax_contour.scatter([traj_x1s[0]], [traj_x2s[0]], color='#fbbf24', s=100, zorder=5, label='Start Point')
    # Unconstrained optimum
    ax_contour.scatter([uncon_x1], [uncon_x2], color='#4ade80', s=120, marker='*', zorder=6, label=f'Global Min ({uncon_x1}, {uncon_x2})')
    # Constrained optimum
    ax_contour.scatter([opt_x1], [opt_x2], color='#a855f7', s=130, marker='D', zorder=6, label=f'Lagrange Opt ({opt_x1}, {opt_x2})')

    ax_contour.set_title("Optimization Landscape & GD Trajectory", color='#f8fafc', fontsize=11, fontweight='bold', pad=10)
    ax_contour.set_xlabel("AI/CS Budget (x₁)", color='#cbd5e1', fontsize=9)
    ax_contour.set_ylabel("Discrete Math Budget (x₂)", color='#cbd5e1', fontsize=9)
    ax_contour.tick_params(colors='#94a3b8', labelsize=8)
    ax_contour.legend(facecolor='#1e293b', edgecolor='#475569', labelcolor='#e2e8f0', fontsize=8, loc='upper left')

    # Loss Curve Plot
    ax_loss.plot(range(len(loss_history)), loss_history, color='#38bdf8', linewidth=2.5, marker='o', markersize=3)
    ax_loss.set_title(f"Loss Convergence (α = {alpha})", color='#f8fafc', fontsize=11, fontweight='bold', pad=10)
    ax_loss.set_xlabel("Iteration", color='#cbd5e1', fontsize=9)
    ax_loss.set_ylabel("Cost Function Value f(x)", color='#cbd5e1', fontsize=9)
    ax_loss.tick_params(colors='#94a3b8', labelsize=8)
    ax_loss.grid(True, linestyle=':', alpha=0.3, color='#64748b')

    plt.tight_layout()
    buf = io.BytesIO()
    plt.savefig(buf, format='png', bbox_inches='tight', facecolor=fig.get_facecolor())
    plt.close(fig)
    buf.seek(0)
    plot_b64 = base64.b64encode(buf.getvalue()).decode('utf-8')

    return OptimizeResponse(
        symbolic_analysis=sym_analysis,
        lagrange_multipliers=lagrange_res,
        unconstrained_minimum={"x1": uncon_x1, "x2": uncon_x2, "cost": uncon_val},
        gradient_descent=gd_summary,
        convergence_contour_plot_base64=plot_b64
    )
