"""
Comprehensive Automated Test Suite for All Endpoints + Role-Based Auth
Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System
Course: Discrete Structures for Computing – UE25CS2301
"""

import sys
import os
from fastapi.testclient import TestClient

backend_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if backend_dir not in sys.path:
    sys.path.insert(0, backend_dir)

from main import app
from database import init_db

init_db(reset=True)
client = TestClient(app)


def _login(username: str, password: str) -> dict:
    res = client.post("/api/auth/login", json={"username": username, "password": password})
    assert res.status_code == 200
    data = res.json()
    return {"headers": {"Authorization": f"Bearer {data['access_token']}"}, "user": data["user"]}


def test_root_endpoint():
    """Verify system health and metadata."""
    res = client.get("/")
    assert res.status_code == 200
    data = res.json()
    assert data["status"] == "online"
    assert len(data["units"]) == 6


def test_auth_login_and_rbac():
    """Verify login, /me, 401 without token, and 403 for student on librarian endpoints."""
    # Unauthenticated request rejected
    assert client.get("/api/library/overview").status_code == 401
    assert client.get("/api/auth/me").status_code == 401

    # Invalid credentials rejected
    bad = client.post("/api/auth/login", json={"username": "admin", "password": "wrong"})
    assert bad.status_code == 401

    # Librarian login
    admin_auth = _login("admin", "admin123")
    assert admin_auth["user"]["role"] == "librarian"
    me_admin = client.get("/api/auth/me", headers=admin_auth["headers"])
    assert me_admin.status_code == 200
    assert me_admin.json()["role"] == "librarian"

    # Student login
    stud_auth = _login("s101", "student123")
    assert stud_auth["user"]["role"] == "student"
    assert stud_auth["user"]["student_id"] == "S101"

    # Student overview is scoped to their own record
    ov = client.get("/api/library/overview", headers=stud_auth["headers"])
    assert ov.status_code == 200
    assert len(ov.json()["students"]) == 1
    assert ov.json()["students"][0]["student_id"] == "S101"

    # Student can evaluate Unit 1 for themselves, but NOT for S102
    ok_u1 = client.post(
        "/api/unit1/evaluate",
        json={"student_id": "S101", "book_id": "B101"},
        headers=stud_auth["headers"],
    )
    assert ok_u1.status_code == 200

    denied_u1 = client.post(
        "/api/unit1/evaluate",
        json={"student_id": "S102", "book_id": "B101"},
        headers=stud_auth["headers"],
    )
    assert denied_u1.status_code == 403

    # Student blocked from Librarian-only Units 2-6
    assert client.post("/api/unit2/analyze", json={}, headers=stud_auth["headers"]).status_code == 403
    assert client.get("/api/unit3/analyze", headers=stud_auth["headers"]).status_code == 403
    assert client.post("/api/unit4/forecast", json={}, headers=stud_auth["headers"]).status_code == 403
    assert client.get("/api/unit5/network", headers=stud_auth["headers"]).status_code == 403
    assert client.post("/api/unit6/optimize", json={}, headers=stud_auth["headers"]).status_code == 403


def test_library_overview_endpoint():
    """Verify GET /api/library/overview starts clean with 0 fake transactions."""
    headers = _login("admin", "admin123")["headers"]
    res = client.get("/api/library/overview", headers=headers)
    assert res.status_code == 200
    data = res.json()
    assert data["counts"]["total_students"] >= 6
    assert data["counts"]["total_books"] >= 6
    assert data["counts"]["total_categories"] >= 6
    assert data["counts"]["total_transactions"] == 0
    assert all(s["books_borrowed"] == 0 for s in data["students"])
    assert all(b["copies_available"] == b["copies_total"] for b in data["books"])


def test_student_book_selection_issue_reserve_return():
    """Verify real student book selection: issue -> 0 copies -> reserve -> PHP alert -> return."""
    s101_headers = _login("s101", "student123")["headers"]
    s102_headers = _login("s102", "student123")["headers"]
    s103_headers = _login("s103", "student123")["headers"]

    # B104 has 1 copy total -> S101 borrows it
    r1 = client.post("/api/library/books/select", json={"book_id": "B104"}, headers=s101_headers)
    assert r1.status_code == 200
    assert r1.json()["status"] == "issued"

    # Now B104 has 0 copies left -> S102 gets reserved
    r2 = client.post("/api/library/books/select", json={"book_id": "B104"}, headers=s102_headers)
    assert r2.status_code == 200
    assert r2.json()["status"] == "reserved"

    # S103 has overdue fine -> denied
    r3 = client.post("/api/library/books/select", json={"book_id": "B101"}, headers=s103_headers)
    assert r3.status_code == 200
    assert r3.json()["status"] == "denied"

    # S101 cannot select a book for S102
    r_forbid = client.post(
        "/api/library/books/select",
        json={"book_id": "B101", "student_id": "S102"},
        headers=s101_headers,
    )
    assert r_forbid.status_code == 403

    # S101 returns B104 -> copies_available goes back to 1
    r_ret = client.post("/api/library/books/return", json={"book_id": "B104"}, headers=s101_headers)
    assert r_ret.status_code == 200
    assert r_ret.json()["status"] == "returned"


def test_unit1_logic_approved_for_issue():
    headers = _login("admin", "admin123")["headers"]
    res = client.post(
        "/api/unit1/evaluate",
        json={"student_id": "S101", "book_id": "B101", "max_borrow_limit": 3},
        headers=headers,
    )
    assert res.status_code == 200
    data = res.json()
    assert data["decision"] == "APPROVED_FOR_ISSUE"
    assert len(data["truth_table"]) == 16
    assert len(data["inference_trace"]) >= 4


def test_unit1_logic_eligible_for_reservation():
    headers = _login("admin", "admin123")["headers"]
    # Borrow both copies of B102 first so copies_available == 0
    client.post("/api/library/books/select", json={"student_id": "S107", "book_id": "B102"}, headers=headers)
    client.post("/api/library/books/select", json={"student_id": "S108", "book_id": "B102"}, headers=headers)
    res = client.post(
        "/api/unit1/evaluate",
        json={"student_id": "S101", "book_id": "B102", "max_borrow_limit": 3},
        headers=headers,
    )
    assert res.status_code == 200
    data = res.json()
    assert data["decision"] == "ELIGIBLE_FOR_RESERVATION"
    assert data["propositions"]["Q"]["value"] is False


def test_unit1_logic_denied_inactive_or_overdue():
    headers = _login("admin", "admin123")["headers"]
    res1 = client.post("/api/unit1/evaluate", json={"student_id": "S103", "book_id": "B101"}, headers=headers)
    assert res1.status_code == 200
    assert res1.json()["decision"] == "DENIED"

    res2 = client.post("/api/unit1/evaluate", json={"student_id": "S105", "book_id": "B101"}, headers=headers)
    assert res2.status_code == 200
    assert res2.json()["decision"] == "DENIED"


def test_unit2_combinatorics_analyze():
    headers = _login("admin", "admin123")["headers"]
    payload = {
        "n_books": 8,
        "k_select": 3,
        "categories_count": [4, 3, 5],
        "induction_n": 10,
        "booked_slots": [1, 2, 3, 5, 6, 8],
    }
    res = client.post("/api/unit2/analyze", json=payload, headers=headers)
    assert res.status_code == 200
    data = res.json()
    assert data["sum_rule"]["result"] == 12
    assert data["product_rule"]["result"] == 60
    assert data["permutations_P_n_k"]["result"] == 336
    assert data["combinations_C_n_k"]["result"] == 56
    assert data["combinations_with_repetition"]["result"] == 120
    assert data["mathematical_induction"]["is_verified"] is True
    assert data["well_ordering_principle"]["earliest_available_slot"] == 4


def test_unit3_relations_analyze():
    headers = _login("admin", "admin123")["headers"]
    # Create a real reservation on out-of-stock B102 so PHP contention is triggered
    client.post("/api/library/books/select", json={"student_id": "S101", "book_id": "B102"}, headers=headers)
    res = client.get("/api/unit3/analyze", headers=headers)
    assert res.status_code == 200
    data = res.json()
    props = {p["name"]: p["holds"] for p in data["relation_properties"]}
    assert props["Reflexive"] is True
    assert props["Symmetric"] is True
    assert props["Antisymmetric"] is False
    assert props["Transitive"] is True
    assert data["is_equivalence_relation"] is True
    assert data["card_function_analysis"]["is_bijective"] is True
    assert len(data["pigeon_hole_analysis"]) >= 1
    assert len(data["hasse_diagram_base64"]) > 500


def test_unit4_recurrence_forecast():
    headers = _login("admin", "admin123")["headers"]
    payload = {
        "first_order": {"r": 1.05, "c": 5.0, "a0": 20.0, "n_periods": 10},
        "second_order": {"c1": 1.0, "c2": 2.0, "a0": 2.0, "a1": 5.0, "n_periods": 10},
    }
    res = client.post("/api/unit4/forecast", json=payload, headers=headers)
    assert res.status_code == 200
    data = res.json()
    assert len(data["first_order_result"]["forecast_series"]) == 11
    assert data["second_order_result"]["roots_type"] == "Distinct Real Roots"


def test_unit5_graph_network():
    headers = _login("admin", "admin123")["headers"]
    res = client.get("/api/unit5/network", headers=headers)
    assert res.status_code == 200
    data = res.json()
    assert data["total_nodes"] > 10
    assert data["huffman_encoding"]["is_prefix_free"] is True
    assert len(data["network_plot_base64"]) > 500


def test_unit6_optimization_optimize():
    headers = _login("admin", "admin123")["headers"]
    res = client.post(
        "/api/unit6/optimize",
        json={
            "learning_rate": 0.08,
            "iterations": 30,
            "initial_x1": 2.0,
            "initial_x2": 2.0,
            "budget_constraint": 28.0,
            "target_d1": 16.0,
            "target_d2": 12.0,
        },
        headers=headers,
    )
    assert res.status_code == 200
    data = res.json()
    assert data["symbolic_analysis"]["is_strictly_convex"] is True
    assert data["gradient_descent"]["final_loss"] < data["gradient_descent"]["initial_loss"]
    assert len(data["convergence_contour_plot_base64"]) > 500
