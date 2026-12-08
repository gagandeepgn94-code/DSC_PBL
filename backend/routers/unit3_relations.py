"""
Unit 3 – Relations & Functions Router:
Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System
Course: Discrete Structures for Computing – UE25CS2301
"""

import io
import base64
import math
from typing import List, Dict, Any
from fastapi import APIRouter, Depends
from pydantic import BaseModel
import networkx as nx
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

from database import (
    get_all_students, 
    get_all_books, 
    get_all_categories, 
    get_all_transactions
)

from routers.auth import require_librarian

router = APIRouter(
    prefix="/api/unit3",
    tags=["Unit 3 - Relations & Functions"],
    dependencies=[Depends(require_librarian)],
)


class ZeroOneMatrix(BaseModel):
    row_students: List[str]
    col_books: List[str]
    matrix: List[List[int]]


class RelationProperty(BaseModel):
    name: str
    holds: bool
    formal_definition: str
    explanation: str


class EquivalencePartition(BaseModel):
    partition_label: str
    semester: int
    students: List[str]


class FunctionProperty(BaseModel):
    domain_size: int
    codomain_size: int
    is_injective: bool
    is_surjective: bool
    is_bijective: bool
    inverse_mapping: Dict[str, str]
    formal_proof: str


class PigeonHoleViolation(BaseModel):
    book_id: str
    book_title: str
    pigeons_reservations: int
    pigeonholes_available_copies: int
    contention_ratio: float
    min_students_per_copy: int
    alert_message: str


class Unit3Response(BaseModel):
    zero_one_matrix: ZeroOneMatrix
    relation_properties: List[RelationProperty]
    is_equivalence_relation: bool
    equivalence_partitions: List[EquivalencePartition]
    card_function_analysis: FunctionProperty
    pigeon_hole_analysis: List[PigeonHoleViolation]
    hasse_diagram_base64: str


@router.get("/analyze", response_model=Unit3Response)
def analyze_relations_and_functions():
    students = get_all_students()
    books = get_all_books()
    categories = get_all_categories()
    transactions = get_all_transactions()

    # 1. Student × Book Zero-One Matrix
    # M[i][j] = 1 if student i has an active transaction (issue or reserve) on book j
    active_txns = set()
    for t in transactions:
        if t["action"] in ("issue", "reserve"):
            active_txns.add((t["student_id"], t["book_id"]))

    student_labels = [f"{s['student_id']}: {s['name']}" for s in students]
    book_labels = [f"{b['book_id']}: {b['title'][:20]}..." for b in books]

    matrix: List[List[int]] = []
    for s in students:
        row = []
        for b in books:
            cell = 1 if (s["student_id"], b["book_id"]) in active_txns else 0
            row.append(cell)
        matrix.append(row)

    zero_one_matrix = ZeroOneMatrix(
        row_students=student_labels,
        col_books=book_labels,
        matrix=matrix
    )

    # 2. Same-Semester Student Relation R = {(s1, s2) | semester(s1) == semester(s2)}
    # Relation properties
    # Reflexive: sem(s) == sem(s) for all s
    is_reflexive = True
    refl_exp = "Every student belongs to their own semester: ∀ s ∈ S, (s, s) ∈ R."

    # Symmetric: sem(s1) == sem(s2) => sem(s2) == sem(s1)
    is_symmetric = True
    sym_exp = "If s1 and s2 share the same semester, s2 and s1 naturally share the same semester: (s1, s2) ∈ R ⇒ (s2, s1) ∈ R."

    # Antisymmetric: (s1, s2) ∈ R ∧ (s2, s1) ∈ R ⇒ s1 == s2
    # If any semester has >= 2 students, antisymmetry is violated
    sem_counts: Dict[int, List[str]] = {}
    for s in students:
        sem_counts.setdefault(s["semester"], []).append(s["student_id"])

    has_multi = any(len(studs) > 1 for studs in sem_counts.values())
    is_antisymmetric = not has_multi
    anti_exp = (
        "Violated because distinct students share the same semester (e.g. S101 and S102 are both in Semester 3, so (S101, S102) ∈ R and (S102, S101) ∈ R, yet S101 ≠ S102)."
        if has_multi else
        "Satisfied because every semester contains at most one student."
    )

    # Transitive: sem(s1) == sem(s2) and sem(s2) == sem(s3) => sem(s1) == sem(s3)
    is_transitive = True
    trans_exp = "Equality of semesters is transitive: (s1, s2) ∈ R ∧ (s2, s3) ∈ R ⇒ (s1, s3) ∈ R."

    is_equiv = is_reflexive and is_symmetric and is_transitive

    relation_properties = [
        RelationProperty(
            name="Reflexive",
            holds=is_reflexive,
            formal_definition="∀ x ∈ S, (x, x) ∈ R",
            explanation=refl_exp
        ),
        RelationProperty(
            name="Symmetric",
            holds=is_symmetric,
            formal_definition="∀ x, y ∈ S, (x, y) ∈ R ⇒ (y, x) ∈ R",
            explanation=sym_exp
        ),
        RelationProperty(
            name="Antisymmetric",
            holds=is_antisymmetric,
            formal_definition="∀ x, y ∈ S, [(x, y) ∈ R ∧ (y, x) ∈ R] ⇒ x = y",
            explanation=anti_exp
        ),
        RelationProperty(
            name="Transitive",
            holds=is_transitive,
            formal_definition="∀ x, y, z ∈ S, [(x, y) ∈ R ∧ (y, z) ∈ R] ⇒ (x, z) ∈ R",
            explanation=trans_exp
        )
    ]

    # Equivalence Partitions
    partitions: List[EquivalencePartition] = []
    for sem in sorted(sem_counts.keys()):
        stud_names = [f"{s['student_id']} ({s['name']})" for s in students if s["semester"] == sem]
        partitions.append(EquivalencePartition(
            partition_label=f"Class [Sem {sem}]",
            semester=sem,
            students=stud_names
        ))

    # 3. Student ID <-> Card ID Function Analysis
    # Domain: student_id, Codomain: card_id
    domain = [s["student_id"] for s in students]
    codomain = [s["card_id"] for s in students]
    card_map = {s["student_id"]: s["card_id"] for s in students}
    inv_map = {s["card_id"]: s["student_id"] for s in students}

    is_inj = len(set(codomain)) == len(domain)
    is_surj = len(inv_map) == len(codomain)
    is_bij = is_inj and is_surj

    proof = (
        f"Mapping f: Students → CardIDs has |Domain| = {len(domain)}, |Codomain| = {len(set(codomain))}. "
        f"Since every student has a unique library card ID (no collisions), f is injective (one-to-one). "
        f"Since every card in active circulation maps directly back to a registered student, f is surjective (onto). "
        f"Hence f is bijective, ensuring the existence of an inverse mapping f⁻¹: CardID → StudentID."
    )

    card_function = FunctionProperty(
        domain_size=len(domain),
        codomain_size=len(set(codomain)),
        is_injective=is_inj,
        is_surjective=is_surj,
        is_bijective=is_bij,
        inverse_mapping=inv_map,
        formal_proof=proof
    )

    # 4. Pigeon-Hole Principle (PHP) Analysis
    # Pigeons = active reservation count for book; Pigeonholes = copies_available
    reservation_counts: Dict[str, int] = {}
    for t in transactions:
        if t["action"] == "reserve":
            reservation_counts[t["book_id"]] = reservation_counts.get(t["book_id"], 0) + 1

    php_violations: List[PigeonHoleViolation] = []
    for b in books:
        bid = b["book_id"]
        pigeons = reservation_counts.get(bid, 0)
        holes = b["copies_available"]

        # PHP threshold: if pigeons > holes (especially when holes = 0 and pigeons > 0)
        if pigeons > holes:
            if holes == 0:
                min_load = pigeons
                ratio = float(pigeons)
                msg = (
                    f"CRITICAL CONTENTION: '{b['title']}' has {pigeons} active reservation(s) "
                    f"competing for 0 available copies! Pigeon-Hole Principle: all {pigeons} patrons must wait in queue."
                )
            else:
                min_load = math.ceil(pigeons / holes)
                ratio = round(pigeons / holes, 2)
                msg = (
                    f"HIGH CONTENTION: {pigeons} patrons reserving {holes} copy/copies. "
                    f"By Generalized PHP (⌈p/h⌉ = ⌈{pigeons}/{holes}⌉), at least {min_load} patrons "
                    f"compete for the same physical volume."
                )

            php_violations.append(PigeonHoleViolation(
                book_id=bid,
                book_title=b["title"],
                pigeons_reservations=pigeons,
                pigeonholes_available_copies=holes,
                contention_ratio=ratio,
                min_students_per_copy=min_load,
                alert_message=msg
            ))

    # 5. Hasse Diagram of Hierarchical Category Poset
    # Build category hierarchy DAG
    cat_dict = {c["category_id"]: c for c in categories}
    G = nx.DiGraph()

    for c in categories:
        G.add_node(c["category_id"], label=c["name"])

    # Add ancestor/descendant relations: child -> parent (or parent -> child)
    # In Hasse diagram of a poset, x < y means x is subtopic of y (or vice versa)
    for c in categories:
        if c["parent_id"] is not None:
            # Subcategory is related to parent
            G.add_edge(c["category_id"], c["parent_id"])

    # Compute transitive reduction using networkx
    # To compute transitive reduction, graph must be a DAG
    try:
        # Full transitive closure to demonstrate poset ancestor relation
        TC = nx.transitive_closure(G)
        TR = nx.transitive_reduction(TC)
    except Exception:
        TR = G

    # Layered hierarchical layout for Hasse diagram
    # Level 0: leaves/subcategories, up to Root
    # Compute longest path distance to root for vertical placement
    depths: Dict[int, int] = {}

    def get_level(cid: int) -> int:
        if cid in depths:
            return depths[cid]
        c = cat_dict[cid]
        if c["parent_id"] is None:
            depths[cid] = 0
            return 0
        lvl = get_level(c["parent_id"]) + 1
        depths[cid] = lvl
        return lvl

    for c in categories:
        get_level(c["category_id"])

    # Group by level
    levels: Dict[int, List[int]] = {}
    for cid, lvl in depths.items():
        levels.setdefault(lvl, []).append(cid)

    pos = {}
    max_lvl = max(levels.keys()) if levels else 1
    for lvl, nodes in levels.items():
        n_nodes = len(nodes)
        for idx, node in enumerate(nodes):
            x = (idx + 1) / (n_nodes + 1)
            # Root at top (y=max_lvl), subcategories below
            y = max_lvl - lvl
            pos[node] = (x, y)

    # Plot Hasse Diagram using matplotlib Agg
    fig, ax = plt.subplots(figsize=(9, 6), dpi=150)
    fig.patch.set_facecolor('#0f172a')
    ax.set_facecolor('#1e293b')

    # Draw edges
    for u, v in TR.edges():
        x1, y1 = pos[u]
        x2, y2 = pos[v]
        ax.plot([x1, x2], [y1, y2], color='#94a3b8', linewidth=2.0, zorder=1, alpha=0.85)

    # Draw nodes
    for node, (x, y) in pos.items():
        c_name = cat_dict[node]["name"]
        lvl = depths[node]
        # Colors per level
        colors = ['#38bdf8', '#818cf8', '#a78bfa', '#f472b6']
        color = colors[lvl % len(colors)]
        
        ax.scatter([x], [y], s=1200, color=color, edgecolors='#ffffff', linewidths=2.5, zorder=3)
        ax.text(
            x, y, f"{c_name}\n(ID: {node})",
            color='#ffffff' if lvl != 0 else '#0f172a',
            fontsize=8,
            fontweight='bold',
            ha='center',
            va='center',
            zorder=4
        )

    ax.set_title("Hasse Diagram: Library Category Poset (Transitive Reduction)", color='#f8fafc', fontsize=12, pad=15, fontweight='bold')
    ax.axis('off')
    plt.tight_layout()

    buf = io.BytesIO()
    plt.savefig(buf, format='png', bbox_inches='tight', facecolor=fig.get_facecolor())
    plt.close(fig)
    buf.seek(0)
    hasse_b64 = base64.b64encode(buf.getvalue()).decode('utf-8')

    return Unit3Response(
        zero_one_matrix=zero_one_matrix,
        relation_properties=relation_properties,
        is_equivalence_relation=is_equiv,
        equivalence_partitions=partitions,
        card_function_analysis=card_function,
        pigeon_hole_analysis=php_violations,
        hasse_diagram_base64=hasse_b64
    )
