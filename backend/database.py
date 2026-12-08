"""
SQLite Database module for College PBL:
Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System
Course: Discrete Structures for Computing – UE25CS2301
"""

import sqlite3
import os
import hashlib
import hmac
import secrets
from typing import List, Dict, Any, Optional

DB_FILE = os.path.join(os.path.dirname(__file__), "library.db")


def get_db_connection() -> sqlite3.Connection:
    """Creates a database connection with dict-like row factory."""
    conn = sqlite3.connect(DB_FILE)
    conn.row_factory = sqlite3.Row
    return conn


def init_db(reset: bool = False) -> None:
    """Initializes tables and populates seed data if empty or reset requested."""
    if reset and os.path.exists(DB_FILE):
        try:
            os.remove(DB_FILE)
        except Exception:
            pass

    conn = get_db_connection()
    cursor = conn.cursor()

    # 1. Students table
    cursor.execute("""
    CREATE TABLE IF NOT EXISTS students (
        student_id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        semester INTEGER NOT NULL,
        books_borrowed INTEGER NOT NULL DEFAULT 0,
        has_overdue INTEGER NOT NULL DEFAULT 0,
        fine_amount REAL NOT NULL DEFAULT 0.0,
        is_active INTEGER NOT NULL DEFAULT 1,
        card_id TEXT UNIQUE NOT NULL
    );
    """)

    # 2. Categories table (hierarchical tree for Hasse diagram)
    cursor.execute("""
    CREATE TABLE IF NOT EXISTS categories (
        category_id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        parent_id INTEGER,
        FOREIGN KEY (parent_id) REFERENCES categories (category_id)
    );
    """)

    # 3. Books table
    cursor.execute("""
    CREATE TABLE IF NOT EXISTS books (
        book_id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        copies_total INTEGER NOT NULL,
        copies_available INTEGER NOT NULL,
        demand_score REAL NOT NULL,
        content TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (category_id) REFERENCES categories (category_id)
    );
    """)

    # 4. Transactions table
    cursor.execute("""
    CREATE TABLE IF NOT EXISTS transactions (
        txn_id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id TEXT NOT NULL,
        book_id TEXT NOT NULL,
        action TEXT CHECK(action IN ('issue', 'return', 'reserve')) NOT NULL,
        timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (student_id) REFERENCES students (student_id),
        FOREIGN KEY (book_id) REFERENCES books (book_id)
    );
    """)

    # 5. Users table for Role-Based Authentication (librarian | student)
    cursor.execute("""
    CREATE TABLE IF NOT EXISTS users (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        role TEXT CHECK(role IN ('librarian', 'student')) NOT NULL,
        full_name TEXT NOT NULL,
        student_id TEXT,
        FOREIGN KEY (student_id) REFERENCES students (student_id)
    );
    """)

    # Check if already seeded
    cursor.execute("SELECT COUNT(*) AS cnt FROM students")
    count = cursor.fetchone()["cnt"]

    if count == 0:
        _seed_data(cursor)

    # Seed default users if empty (supports existing DBs)
    cursor.execute("SELECT COUNT(*) AS cnt FROM users")
    user_count = cursor.fetchone()["cnt"]
    if user_count == 0:
        _seed_users(cursor)

    conn.commit()
    conn.close()


def hash_password(password: str) -> str:
    """Hash password with PBKDF2-HMAC-SHA256 and random 16-byte salt."""
    salt = secrets.token_hex(16)
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt.encode("utf-8"), 100_000)
    return f"{salt}${dk.hex()}"


def verify_password(password: str, stored_hash: str) -> bool:
    """Verify plaintext password against stored PBKDF2 hash."""
    try:
        salt, expected_hex = stored_hash.split("$", 1)
    except ValueError:
        return False
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt.encode("utf-8"), 100_000)
    return hmac.compare_digest(dk.hex(), expected_hex)


def _seed_users(cursor: sqlite3.Cursor) -> None:
    admin_hash = hash_password("admin123")
    student_hash = hash_password("student123")
    users = [
        ("admin", admin_hash, "librarian", "Chief Librarian", None),
        ("s101", student_hash, "student", "Aarav Sharma", "S101"),
        ("s102", student_hash, "student", "Diya Patel", "S102"),
        ("s103", student_hash, "student", "Rohan Verma", "S103"),
        ("s104", student_hash, "student", "Ananya Iyer", "S104"),
        ("s105", student_hash, "student", "Vikram Rao", "S105"),
        ("s106", student_hash, "student", "Sneha Kulkarni", "S106"),
        ("s107", student_hash, "student", "Kabir Mehta", "S107"),
        ("s108", student_hash, "student", "Pooja Nair", "S108"),
    ]
    cursor.executemany(
        """INSERT INTO users (username, password_hash, role, full_name, student_id)
           VALUES (?, ?, ?, ?, ?);""",
        users,
    )


def _seed_data(cursor: sqlite3.Cursor) -> None:
    # 1. Seed Categories (Hierarchical POSet)
    categories = [
        (1, "Computer Science", None),
        (2, "Artificial Intelligence", 1),
        (3, "Machine Learning", 2),
        (4, "Deep Learning", 3),
        (5, "Discrete Mathematics", 1),
        (6, "Graph Theory", 5),
        (7, "Combinatorics", 5),
        (8, "Cloud Computing", 1),
        (9, "Distributed Systems", 8)
    ]
    cursor.executemany(
        "INSERT INTO categories (category_id, name, parent_id) VALUES (?, ?, ?);",
        categories
    )

    # 2. Seed Students (real initial state: 0 books_borrowed, no fake transactions)
    students = [
        ("S101", "Aarav Sharma", 3, 0, 0, 0.0, 1, "LIB-C101"),
        ("S102", "Diya Patel", 3, 0, 0, 0.0, 1, "LIB-C102"),
        ("S103", "Rohan Verma", 5, 0, 1, 45.0, 1, "LIB-C103"),
        ("S104", "Ananya Iyer", 5, 0, 0, 0.0, 1, "LIB-C104"),
        ("S105", "Vikram Rao", 7, 0, 0, 0.0, 0, "LIB-C105"),
        ("S106", "Sneha Kulkarni", 3, 0, 0, 0.0, 1, "LIB-C106"),
        ("S107", "Kabir Mehta", 5, 0, 0, 0.0, 1, "LIB-C107"),
        ("S108", "Pooja Nair", 7, 0, 0, 0.0, 1, "LIB-C108")
    ]
    cursor.executemany(
        """INSERT INTO students 
           (student_id, name, semester, books_borrowed, has_overdue, fine_amount, is_active, card_id) 
           VALUES (?, ?, ?, ?, ?, ?, ?, ?);""",
        students
    )

    # 3. Seed Books (copies_available == copies_total initially, with full study content)
    books = [
        (
            "B101", "Introduction to Graph Theory", "Douglas West", 6, 4, 4, 8.5,
            "Chapter 1: Fundamental Concepts — Graphs, subgraphs, paths, cycles, Eulerian circuits, and degree-sum formula (∑ deg(v) = 2|E|).\n"
            "Chapter 2: Trees & Connectivity — Spanning trees, Kruskal/Prim MSTs, articulation points (cut-vertices), bridges, and biconnected blocks.\n"
            "Chapter 3: Coloring & Planarity — Brooks' theorem, chromatic polynomials, Kuratowski's theorem, and Euler's formula (V - E + F = 2)."
        ),
        (
            "B102", "Discrete Mathematics & Applications", "Kenneth Rosen", 5, 2, 2, 9.8,
            "Unit 1: Propositional & Predicate Logic — Truth tables, logical equivalences, DNF/CNF normal forms, and Modus Ponens inference.\n"
            "Unit 2: Counting & Induction — Sum/product rules, permutations, combinations, Binomial theorem, Mathematical Induction, and Well-Ordering Principle.\n"
            "Unit 3: Relations & Posets — Equivalence partitions, zero-one matrices, Pigeonhole Principle, and Hasse diagrams."
        ),
        (
            "B103", "Pattern Recognition & ML", "Christopher Bishop", 3, 3, 3, 9.2,
            "Module 1: Probability & Decision Theory — Bayes' theorem, Gaussian distributions, bias-variance decomposition, and loss minimization.\n"
            "Module 2: Linear Models & Optimization — Gradient descent, Hessian convexity, Newton-Raphson updates, and Lagrange multipliers.\n"
            "Module 3: Kernel Methods & EM — Support vector machines, dual formulation, and Expectation-Maximization."
        ),
        (
            "B104", "Deep Learning", "Ian Goodfellow", 4, 1, 1, 9.5,
            "Part I: Applied Math — Linear algebra, eigendecomposition, multivariable calculus, Jacobian/Hessian matrices, and constrained optimization.\n"
            "Part II: Deep Networks — Backpropagation, activation functions, Adam/SGD convergence, and regularization.\n"
            "Part III: Architectures — Convolutional networks, sequence modeling, and generative models."
        ),
        (
            "B105", "Cloud Computing: Principles", "Thomas Erl", 8, 4, 4, 7.1,
            "Chapter 1: Cloud Fundamentals — Elasticity, multi-tenancy, virtualization, and containerization with Docker.\n"
            "Chapter 2: Cloud Architecture — IaaS, PaaS, SaaS models, load balancing, and auto-scaling on AWS EC2.\n"
            "Chapter 3: Resilience & Security — Fault tolerance, IAM policies, and distributed storage."
        ),
        (
            "B106", "Introductory Combinatorics", "Richard Brualdi", 7, 2, 2, 8.0,
            "Chapter 1: Pigeonhole Principle — Simple & generalized PHP, Ramsey-type bounds, and contention analysis.\n"
            "Chapter 2: Permutations & Combinations — Multisets (stars & bars), Binomial/Multinomial coefficients, and Pascal's identity.\n"
            "Chapter 3: Recurrence Relations — Linear homogeneous/non-homogeneous recurrences and characteristic root solvers."
        ),
        (
            "B107", "Artificial Intelligence: Modern Approach", "Stuart Russell", 2, 5, 5, 9.6,
            "Section 1: Intelligent Agents & Search — BFS, DFS, A* heuristic search, and constraint satisfaction problems.\n"
            "Section 2: Knowledge & Reasoning — Propositional logic, SAT solvers, resolution refutation, and first-order inference.\n"
            "Section 3: Learning & Optimization — Convex optimization, Markov decision processes, and reinforcement learning."
        ),
        (
            "B108", "Distributed Systems Concepts", "Andrew Tanenbaum", 9, 3, 3, 8.2,
            "Chapter 1: Architectures — Layered protocols, REST/RPC communication, and stateless microservices.\n"
            "Chapter 2: Coordination — Logical clocks, vector clocks, Raft consensus, and distributed locking.\n"
            "Chapter 3: Consistency & Replication — CAP theorem, eventual consistency, and fault-tolerant replication."
        ),
    ]
    cursor.executemany(
        """INSERT INTO books 
           (book_id, title, author, category_id, copies_total, copies_available, demand_score, content) 
           VALUES (?, ?, ?, ?, ?, ?, ?, ?);""",
        books
    )

    # 4. Transactions start empty — populated only when students/librarians select books


# Helper query functions
def get_all_students() -> List[Dict[str, Any]]:
    conn = get_db_connection()
    rows = conn.execute("SELECT * FROM students ORDER BY student_id").fetchall()
    conn.close()
    return [dict(r) for r in rows]


def get_student_by_id(student_id: str) -> Optional[Dict[str, Any]]:
    conn = get_db_connection()
    row = conn.execute("SELECT * FROM students WHERE student_id = ?", (student_id,)).fetchone()
    conn.close()
    return dict(row) if row else None


def get_all_books() -> List[Dict[str, Any]]:
    conn = get_db_connection()
    rows = conn.execute("""
        SELECT b.*, c.name AS category_name 
        FROM books b 
        LEFT JOIN categories c ON b.category_id = c.category_id 
        ORDER BY b.book_id
    """).fetchall()
    conn.close()
    return [dict(r) for r in rows]


def get_book_by_id(book_id: str) -> Optional[Dict[str, Any]]:
    conn = get_db_connection()
    row = conn.execute("""
        SELECT b.*, c.name AS category_name 
        FROM books b 
        LEFT JOIN categories c ON b.category_id = c.category_id 
        WHERE b.book_id = ?
    """, (book_id,)).fetchone()
    conn.close()
    return dict(row) if row else None


def get_all_categories() -> List[Dict[str, Any]]:
    conn = get_db_connection()
    rows = conn.execute("SELECT * FROM categories ORDER BY category_id").fetchall()
    conn.close()
    return [dict(r) for r in rows]


def get_all_transactions() -> List[Dict[str, Any]]:
    conn = get_db_connection()
    rows = conn.execute("""
        SELECT t.*, s.name AS student_name, b.title AS book_title 
        FROM transactions t
        JOIN students s ON t.student_id = s.student_id
        JOIN books b ON t.book_id = b.book_id
        ORDER BY t.txn_id DESC
    """).fetchall()
    conn.close()
    return [dict(r) for r in rows]


def get_user_by_username(username: str) -> Optional[Dict[str, Any]]:
    conn = get_db_connection()
    row = conn.execute("SELECT * FROM users WHERE LOWER(username) = LOWER(?)", (username,)).fetchone()
    conn.close()
    return dict(row) if row else None


def get_user_by_id(user_id: int) -> Optional[Dict[str, Any]]:
    conn = get_db_connection()
    row = conn.execute("SELECT * FROM users WHERE user_id = ?", (user_id,)).fetchone()
    conn.close()
    return dict(row) if row else None


def has_active_issue(student_id: str, book_id: str) -> bool:
    """Returns True if student currently holds at least 1 unreturned copy of book_id."""
    conn = get_db_connection()
    issues = conn.execute(
        "SELECT COUNT(*) AS cnt FROM transactions WHERE student_id = ? AND book_id = ? AND action = 'issue'",
        (student_id, book_id),
    ).fetchone()["cnt"]
    returns = conn.execute(
        "SELECT COUNT(*) AS cnt FROM transactions WHERE student_id = ? AND book_id = ? AND action = 'return'",
        (student_id, book_id),
    ).fetchone()["cnt"]
    conn.close()
    return issues > returns


def record_book_issue(student_id: str, book_id: str) -> None:
    conn = get_db_connection()
    conn.execute("INSERT INTO transactions (student_id, book_id, action) VALUES (?, ?, 'issue')", (student_id, book_id))
    conn.execute("UPDATE books SET copies_available = MAX(0, copies_available - 1) WHERE book_id = ?", (book_id,))
    conn.execute("UPDATE students SET books_borrowed = books_borrowed + 1 WHERE student_id = ?", (student_id,))
    conn.commit()
    conn.close()


def record_book_reserve(student_id: str, book_id: str) -> None:
    conn = get_db_connection()
    conn.execute("INSERT INTO transactions (student_id, book_id, action) VALUES (?, ?, 'reserve')", (student_id, book_id))
    conn.commit()
    conn.close()


def record_book_return(student_id: str, book_id: str) -> None:
    conn = get_db_connection()
    conn.execute("INSERT INTO transactions (student_id, book_id, action) VALUES (?, ?, 'return')", (student_id, book_id))
    conn.execute("UPDATE books SET copies_available = MIN(copies_total, copies_available + 1) WHERE book_id = ?", (book_id,))
    conn.execute("UPDATE students SET books_borrowed = MAX(0, books_borrowed - 1) WHERE student_id = ?", (student_id,))
    conn.commit()
    conn.close()


def get_active_borrowed_books(student_id: Optional[str] = None) -> List[Dict[str, Any]]:
    """Returns currently borrowed books (issues > returns) with full book content."""
    conn = get_db_connection()
    params: tuple = ()
    where_clause = ""
    if student_id:
        where_clause = "WHERE t.student_id = ?"
        params = (student_id,)

    rows = conn.execute(f"""
        SELECT
            t.student_id,
            s.name AS student_name,
            b.book_id,
            b.title,
            b.author,
            c.name AS category_name,
            b.content,
            SUM(CASE WHEN t.action = 'issue' THEN 1 WHEN t.action = 'return' THEN -1 ELSE 0 END) AS copies_held
        FROM transactions t
        JOIN students s ON t.student_id = s.student_id
        JOIN books b ON t.book_id = b.book_id
        LEFT JOIN categories c ON b.category_id = c.category_id
        {where_clause}
        GROUP BY t.student_id, b.book_id
        HAVING copies_held > 0
        ORDER BY t.student_id, b.book_id
    """, params).fetchall()
    conn.close()
    return [dict(r) for r in rows]
