# Mathematical Modelling & AI-Based Optimization of an Intelligent Library Management System

**Course:** Discrete Structures for Computing (`UE25CS2301`)  
**Project Type:** College Project-Based Learning (PBL) Full-Stack Monorepo Application  
**Repository:** [gagandeepgn94-code/DSC_PBL](https://github.com/gagandeepgn94-code/DSC_PBL)

---

## 1. High-Level System Architecture

The system is a full-stack monorepo combining a **FastAPI + SQLite** mathematical/AI engine with two synchronized clients: a **Flutter Material 3** app (Web & Android) and a built-in **HTML/Chart.js** web interface served at `/app`.

```mermaid
flowchart TD
    subgraph Clients["Client Layer"]
        FL["Flutter App (Web :3000 / Android)"]
        WEB["Built-in Web UI (/app)"]
        SWAG["Swagger UI (/docs) & ReDoc (/redoc)"]
    end

    subgraph API["FastAPI Backend (:8000)"]
        AUTH["Auth & RBAC Router (/api/auth)"]
        OV["Overview & Book Actions (main.py)"]
        U1["Unit 1: Propositional Logic (/api/unit1)"]
        U2["Unit 2: Combinatorics & Induction (/api/unit2)"]
        U3["Unit 3: Relations & Posets (/api/unit3)"]
        U4["Unit 4: Recurrence Forecasting (/api/unit4)"]
        U5["Unit 5: Graph Theory & Huffman (/api/unit5)"]
        U6["Unit 6: AI Math & Optimization (/api/unit6)"]
    end

    subgraph Engines["Mathematical & Visualization Engines"]
        SYM["SymPy (Boolean DNF/CNF, Binomial, Gradient, Hessian, Lagrange)"]
        NX["NetworkX (Transitive Reduction, Articulation Points, Bridges, Blocks)"]
        NP["NumPy & Matplotlib Agg (Eigenvalues, Gradient Descent, Base64 PNGs)"]
    end

    DB[("SQLite (library.db)\nstudents | categories | books | transactions | users")]

    FL -->|"HTTP + Bearer JWT"| API
    WEB -->|"fetch + Bearer JWT"| API
    SWAG --> API

    AUTH --> DB
    OV --> DB
    U1 --> DB
    U1 --> SYM
    U2 --> SYM
    U3 --> DB
    U3 --> NX
    U3 --> NP
    U4 --> NP
    U5 --> DB
    U5 --> NX
    U5 --> NP
    U6 --> SYM
    U6 --> NP
```

### Monorepo Structure

```text
DSC_PBL/
├── README.md
├── PROJECT_DOCUMENTATION.md
├── backend/
│   ├── database.py                 # SQLite schema & seed data (students, categories, books, users, txns)
│   ├── main.py                     # FastAPI entrypoint, CORS, Overview, Book Select/Return, /app Web UI
│   ├── requirements.txt            # FastAPI, Uvicorn, SymPy, NumPy, SciPy, NetworkX, Matplotlib, Pytest
│   ├── Dockerfile                  # Python 3.12-slim container for AWS EC2 deployment
│   ├── static/
│   │   └── index.html              # Built-in obsidian-glass Web UI served at /app
│   ├── routers/
│   │   ├── auth.py                 # PBKDF2 + HMAC-SHA256 Bearer auth & RBAC (librarian / student)
│   │   ├── unit1_logic.py          # Unit 1: Propositional Logic, SymPy DNF/CNF, Modus Ponens, Truth Table
│   │   ├── unit2_combinatorics.py  # Unit 2: Counting, Binomial Theorem, Induction & Well-Ordering
│   │   ├── unit3_relations.py      # Unit 3: Zero-One Matrix, Equivalence, Bijection, PHP & Hasse Diagram
│   │   ├── unit4_recurrence.py     # Unit 4: 1st & 2nd-Order Recurrence Solvers & Forecasting
│   │   ├── unit5_graph.py          # Unit 5: NetworkX Topology, Cut-Points, Bridges, Blocks & Huffman
│   │   └── unit6_optimization.py   # Unit 6: Symbolic Gradient, Hessian, Lagrange & Gradient Descent
│   └── tests/
│       └── test_endpoints.py       # 12 automated pytest tests (auth, RBAC, book actions, Units 1–6)
│
└── frontend/                       # Flutter Material 3 application (Web + Android)
    ├── pubspec.yaml                # http, fl_chart, provider, intl, cupertino_icons
    ├── analysis_options.yaml       # Analyzer rules
    ├── web/                        # Web runner & PWA manifest
    ├── android/                    # Android Gradle & Manifest config
    ├── test/
    │   └── widget_test.dart        # Flutter widget smoke test
    └── lib/
        ├── main.dart
        ├── theme/app_theme.dart
        ├── services/api_service.dart
        ├── providers/library_provider.dart
        ├── models/                 # Auth, Overview/BorrowedBook, and Units 1–6 models
        ├── widgets/                # KpiCard, SectionHeader, Base64ImageViewer
        └── screens/                # LoginScreen, MainNavigationScaffold, Dashboard + Units 1–6
```

---

## 2. End-to-End User & Book Selection Workflow

The workflow below traces how authentication, role-based access control (RBAC), Unit 1 propositional logic evaluation, and live book content unlocking interact in real time.

```mermaid
sequenceDiagram
    actor User as Student / Librarian
    participant UI as Flutter / Web UI
    participant Auth as /api/auth (auth.py)
    participant API as FastAPI (main.py)
    participant DB as SQLite (library.db)

    User->>UI: Enter credentials (admin or s101-s108)
    UI->>Auth: POST /api/auth/login
    Auth->>DB: Verify PBKDF2-HMAC-SHA256 hash
    DB-->>Auth: User record (role, student_id)
    Auth-->>UI: HMAC-SHA256 Bearer Token + UserProfile

    alt Role == student
        UI->>UI: Show Dashboard + Unit 1 Logic Desk (lock student_id)
    else Role == librarian
        UI->>UI: Show Dashboard + Units 1 to 6
    end

    UI->>API: GET /api/library/overview (Bearer Token)
    API->>DB: Fetch books, categories, scoped students/txns, borrowed_books
    DB-->>API: Active borrowed books + full study content
    API-->>UI: Overview JSON (counts, catalog, borrowed_books, transactions)

    User->>UI: Click "Select / Borrow" on Book B101
    UI->>API: POST /api/library/books/select {book_id: B101}
    API->>API: Evaluate Unit 1 Propositions (P, Q, R, S)
    alt P and Q and R and S
        API->>DB: INSERT 'issue', copies_available - 1, books_borrowed + 1
        API-->>UI: status="issued", decision="APPROVED_FOR_ISSUE"
        UI->>API: Refresh GET /api/library/overview
        UI-->>User: Unlock Book Content & Study Notes on Dashboard
    else P and not Q and R and S
        API->>DB: INSERT 'reserve'
        API-->>UI: status="reserved", decision="ELIGIBLE_FOR_RESERVATION"
    else Any of P, R, S is False
        API-->>UI: status="denied", decision="DENIED" (with reason)
    end
```

---

## 3. Book Borrowing & Stock State Machine

Every book copy and student request transitions deterministically according to the Unit 1 propositional rules and transaction actions:

```mermaid
stateDiagram-v2
    [*] --> Available: "copies_available > 0"
    Available --> CheckingEligibility: "Student clicks Select / Borrow"
    CheckingEligibility --> Issued: "P=1, Q=1, R=1, S=1 (Approved)"
    CheckingEligibility --> Denied: "P=0 or R=0 or S=0 (Inactive / Fine / Limit)"
    Issued --> Available: "Student or Librarian clicks Return (copies_available + 1)"
    Issued --> OutOfStock: "Last copy issued (copies_available == 0)"
    OutOfStock --> Reserved: "Eligible student clicks Reserve (Q=0)"
    OutOfStock --> Available: "Any holder returns a copy"
```

---

## 4. Database Schema (`backend/database.py`)

`library.db` initializes automatically on startup with 5 relational tables. On a fresh database, `transactions` starts **empty** (`0` fake records), `books_borrowed = 0` for all students, and `copies_available == copies_total` for all books.

```mermaid
erDiagram
    CATEGORIES ||--o{ CATEGORIES : "parent_id"
    CATEGORIES ||--o{ BOOKS : "categorizes"
    STUDENTS ||--o{ TRANSACTIONS : "performs"
    BOOKS ||--o{ TRANSACTIONS : "referenced_in"
    STUDENTS ||--o| USERS : "linked_to"

    STUDENTS {
        TEXT student_id PK
        TEXT name
        INTEGER semester
        INTEGER books_borrowed
        INTEGER has_overdue
        REAL fine_amount
        INTEGER is_active
        TEXT card_id UK
    }

    CATEGORIES {
        INTEGER category_id PK
        TEXT name
        INTEGER parent_id FK
    }

    BOOKS {
        TEXT book_id PK
        TEXT title
        TEXT author
        INTEGER category_id FK
        INTEGER copies_total
        INTEGER copies_available
        REAL demand_score
        TEXT content
    }

    TRANSACTIONS {
        INTEGER txn_id PK
        TEXT student_id FK
        TEXT book_id FK
        TEXT action
        DATETIME timestamp
    }

    USERS {
        INTEGER user_id PK
        TEXT username UK
        TEXT password_hash
        TEXT role
        TEXT full_name
        TEXT student_id FK
    }
```

---

## 5. Role-Based Access Control (RBAC) Matrix

| Feature / Endpoint | Unauthenticated | `student` (`s101`–`s108`) | `librarian` (`admin`) |
| :--- | :---: | :---: | :---: |
| `POST /api/auth/login` | Allowed | Allowed | Allowed |
| `GET /api/auth/me` | `401` | Allowed | Allowed |
| `GET /api/library/overview` | `401` | Scoped to own `student_id` & `borrowed_books` | Full catalog, all students & transactions |
| `POST /api/library/books/select` | `401` | Own `student_id` only (`403` for others) | Any `student_id` |
| `POST /api/library/books/return` | `401` | Own `student_id` only (`403` for others) | Any `student_id` |
| `POST /api/unit1/evaluate` | `401` | Own `student_id` only (`403` for others) | Any `student_id` |
| `POST /api/unit2/analyze` | `401` | `403 Forbidden` | Allowed |
| `GET /api/unit3/analyze` | `401` | `403 Forbidden` | Allowed |
| `POST /api/unit4/forecast` | `401` | `403 Forbidden` | Allowed |
| `GET /api/unit5/network` | `401` | `403 Forbidden` | Allowed |
| `POST /api/unit6/optimize` | `401` | `403 Forbidden` | Allowed |

**Demo Credentials:**
- **Librarian:** `admin` / `admin123`
- **Active Student:** `s101` / `student123` *(Aarav Sharma, Semester 3)*
- **Overdue Student:** `s103` / `student123` *(Rohan Verma, ₹45.0 fine — demonstrates `DENIED`)*
- **Inactive Student:** `s105` / `student123` *(Vikram Rao, `is_active = 0` — demonstrates `DENIED`)*

---

## 6. Deep-Dive: The 6 Discrete Structures & AI Units

### Unit 1 – Propositional Logic & Inference ([unit1_logic.py](backend/routers/unit1_logic.py))
- **Atomic Propositions:**
  - $P$: Student account is active (`is_active == 1`)
  - $Q$: Book is in stock (`copies_available > 0`)
  - $R$: No overdue books and zero fine (`has_overdue == 0` and `fine_amount == 0.0`)
  - $S$: Under borrow limit (`books_borrowed < max_borrow_limit`)
- **Rules & SymPy Simplification:**
  - Issue Rule: $P \land Q \land R \land S \to \text{APPROVED\_FOR\_ISSUE}$
  - Reserve Rule: $P \land \neg Q \land R \land S \to \text{ELIGIBLE\_FOR\_RESERVATION}$
  - Uses `sympy.logic.boolalg` (`to_dnf`, `to_cnf`, `simplify_logic`) to simplify expressions and combines eligibility coverage.
- **Outputs:** Decision badge, step-by-step **Modus Ponens** trace $[(A \to B) \land A] \vdash B$, and full **16-row Truth Table** with the active row highlighted.

### Unit 2 – Counting & Combinatorics ([unit2_combinatorics.py](backend/routers/unit2_combinatorics.py))
- **Counting Principles:** Sum Rule ($\sum c_i$), Product Rule ($\prod c_i$), Permutations $P(n,k)$, Combinations $C(n,k)$, and Combinations with Repetition $C(n+k-1, k)$.
- **Binomial Theorem:** Expands $(x + y)^k$ symbolically via `sympy.expand` and `sympy.binomial`.
- **Mathematical Induction Verifier:** Formally verifies $\sum_{i=1}^n i = \frac{n(n+1)}{2}$ (Proposition, Base Step $n=1$, Inductive Hypothesis, SymPy-checked Inductive Step $n=k+1$, and empirical evaluation for `induction_n`).
- **Well Ordering Principle (WOP):** Computes the unique minimum free reservation slot $\min(S)$ from a `booked_slots` list.

### Unit 3 – Relations, Functions & Order Theory ([unit3_relations.py](backend/routers/unit3_relations.py))
- **Zero-One Matrix ($M_R$):** Student $\times$ Book matrix where $M_{ij} = 1$ for active `issue` or `reserve` transactions.
- **Equivalence Relation:** Evaluates Reflexive, Symmetric, Antisymmetric, and Transitive properties on the same-semester relation and outputs quotient equivalence classes $S/R$.
- **Bijective Mapping:** Verifies 1-to-1, onto, and bijective properties of `student_id ↔ card_id` and returns $f^{-1}$.
- **Pigeon-Hole Principle (PHP):** Flags books where active reservations $p$ exceed available copies $h$, computing contention ratio and $\lceil p / h \rceil$.
- **Hasse Diagram:** Computes `networkx.transitive_closure` followed by `networkx.transitive_reduction` on the `categories` hierarchy and renders a Base64 PNG.

### Unit 4 – Recurrence Relations ([unit4_recurrence.py](backend/routers/unit4_recurrence.py))
- **1st-Order Linear Recurrence:** Solves $a_n = r \cdot a_{n-1} + c$ (handling both $r = 1$ arithmetic progression and $r \neq 1$ geometric form with steady-state limit).
- **2nd-Order Homogeneous Recurrence:** Solves $a_n = c_1 a_{n-1} + c_2 a_{n-2}$ via $r^2 - c_1 r - c_2 = 0$, explicitly handling:
  - Distinct Real Roots ($\Delta > 0$)
  - Repeated Real Root ($\Delta = 0$)
  - Complex Conjugate Roots ($\Delta < 0$)
- **Outputs:** Closed-form formula strings, derivation steps, and time-series arrays rendered in `fl_chart` / Chart.js.

### Unit 5 – Graph Theory & Huffman Coding ([unit5_graph.py](backend/routers/unit5_graph.py))
- **Library Network (`NetworkX`):** Connects sections, books, authors, and students.
- **Topological Metrics:** Node/edge counts, connectedness, degree sequence, average degree, top hubs, shortest path sample, **cut-points (articulation points)**, **bridges**, and **biconnected components (blocks)**.
- **Visualizations:** Generates 3 Base64 PNG plots (Main Library Network, Block Graph, Cut-Points & Bridges).
- **Huffman Prefix Coding:** Min-heap prefix encoder weighted by `demand_score`, computing Shannon entropy $H(X)$, average codeword length $L_{\text{avg}}$, compression efficiency, and prefix-free verification.

### Unit 6 – Math for AI & Optimization ([unit6_optimization.py](backend/routers/unit6_optimization.py))
- **Objective Cost Function:**
  $$f(x_1, x_2) = 2(x_1 - d_1)^2 + 3(x_2 - d_2)^2 + 0.8(x_1 - d_1)(x_2 - d_2)$$
- **SymPy & NumPy Calculus:** Computes symbolic gradient $\nabla f$, Hessian matrix $H$, and eigenvalues ($\lambda_1, \lambda_2 > 0$) proving strict convexity.
- **Lagrange Multipliers:** Solves constrained budget allocation $x_1 + x_2 = B$ via $\nabla \mathcal{L}(x_1, x_2, \lambda) = 0$, returning optimal $(x_1^*, x_2^*)$ and shadow price $\lambda^*$.
- **Gradient Descent:** Iterates with user-supplied `learning_rate` ($\alpha$) and `iterations`, returning `loss_history` and a dual-panel 2D contour + loss convergence Base64 PNG.

---

## 7. Frontend & UI Architecture

| Layer | Files | Responsibility |
| :--- | :--- | :--- |
| **Theme** | [app_theme.dart](frontend/lib/theme/app_theme.dart) | Obsidian-slate (`#060913`) Material 3 theme with translucent hairline borders and electric cyan/emerald accents. |
| **API & State** | [api_service.dart](frontend/lib/services/api_service.dart), [library_provider.dart](frontend/lib/providers/library_provider.dart) | Central HTTP client with Bearer token injection, configurable `baseUrl`, and reactive `ChangeNotifier` state. |
| **Auth & Nav** | [login_screen.dart](frontend/lib/screens/login_screen.dart), [main_navigation_scaffold.dart](frontend/lib/screens/main_navigation_scaffold.dart) | Role-based sign-in with demo chips; responsive `NavigationRail` / `Drawer` filtering Units 2–6 to Librarians. |
| **Dashboard** | [dashboard_screen.dart](frontend/lib/screens/dashboard_screen.dart) | KPI cards, **My Borrowed Books & Content** reader, live book search, stock progress bars, Borrow/Reserve/Return actions, and Transactions log. |
| **Unit Screens** | `unit1_logic_screen.dart` – `unit6_optimization_screen.dart` | Interactive controls, `fl_chart` graphs, zoomable `Base64ImageViewer` plots, truth tables, and derivation cards. |
| **Web UI** | [index.html](backend/static/index.html) | Self-contained obsidian-glass Web UI served at `/app` with Chart.js and identical RBAC + Book Reader features. |

---

## 8. Setup, Running & Verification

### 1. Backend (FastAPI + SQLite)
```powershell
cd backend
python -m venv venv
.\venv\Scripts\activate          # Windows (Linux/macOS: source venv/bin/activate)
pip install -r requirements.txt

python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```
- **Built-in Web UI:** [http://127.0.0.1:8000/app](http://127.0.0.1:8000/app)
- **Swagger API Docs:** [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)
- **ReDoc:** [http://127.0.0.1:8000/redoc](http://127.0.0.1:8000/redoc)

### 2. Frontend (Flutter Web / Android)
```powershell
cd frontend
flutter pub get
flutter run -d chrome --web-port 3000
# Or for Android emulator/device (set BaseURL to http://10.0.2.2:8000 in AppBar settings):
flutter run -d android
```

### 3. Automated Tests
```powershell
# Backend tests (12 passed)
python -m pytest backend/tests/test_endpoints.py -v

# Flutter static analysis & widget test
cd frontend
flutter analyze
flutter test
```

### 4. Docker & AWS EC2 Deployment
```bash
cd backend
docker build -t library-optimizer-backend .
docker run -d -p 8000:8000 --name library-api library-optimizer-backend
```
Expose TCP port `8000` in your EC2 Security Group and open `http://<EC2-PUBLIC-IP>:8000/app` or `/docs`.
