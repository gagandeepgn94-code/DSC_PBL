# Project Documentation: Mathematical Modelling and AI-Based Optimization of an Intelligent Library Management System

**Course:** Discrete Structures for Computing (`UE25CS2301`)  
**Project Type:** Project-Based Learning (PBL) Full-Stack Application  

---

## 1. System Architecture

The project is organized as a monorepo with a **FastAPI + SQLite** mathematical/AI backend and a **Flutter (Material 3)** cross-platform frontend, plus a built-in **HTML/Chart.js** web client served directly by FastAPI at `/app`.

```text
DSC_PBL/
├── README.md
├── PROJECT_DOCUMENTATION.md
├── backend/
│   ├── main.py                        # FastAPI app, CORS, lifespan DB init, /api/library/overview, /app
│   ├── database.py                    # SQLite schema & automatic seed data (library.db)
│   ├── requirements.txt               # Python dependencies
│   ├── Dockerfile                     # Python 3.12-slim container for AWS EC2 deployment
│   ├── static/
│   │   └── index.html                 # Built-in interactive Web UI served at /app
│   ├── routers/
│   │   ├── unit1_logic.py             # Unit 1: Propositional Logic & Inference
│   │   ├── unit2_combinatorics.py     # Unit 2: Counting, Combinatorics, Induction & WOP
│   │   ├── unit3_relations.py         # Unit 3: Relations, Functions, PHP & Hasse Diagram
│   │   ├── unit4_recurrence.py        # Unit 4: 1st & 2nd-Order Recurrence Forecasting
│   │   ├── unit5_graph.py             # Unit 5: Graph Theory, Blocks, Cut-Points & Huffman
│   │   └── unit6_optimization.py      # Unit 6: Multivariable Calculus, Lagrange & Gradient Descent
│   └── tests/
│       └── test_endpoints.py          # Automated pytest suite (10 test cases)
└── frontend/
    ├── pubspec.yaml                   # http, fl_chart, provider, intl, cupertino_icons
    ├── analysis_options.yaml          # Dart/Flutter analyzer configuration
    ├── web/                           # Web entry & PWA manifest
    ├── android/                       # Android Gradle & Manifest configuration
    ├── test/
    │   └── widget_test.dart           # Flutter widget smoke test
    └── lib/
        ├── main.dart                  # MultiProvider entrypoint (IntelligentLibraryApp)
        ├── theme/app_theme.dart       # Material 3 dark theme
        ├── services/api_service.dart  # Central HTTP client (default http://127.0.0.1:8000)
        ├── providers/library_provider.dart # ChangeNotifier state management
        ├── models/                    # Typed JSON models (overview + units 1–6)
        ├── widgets/                   # KpiCard, SectionHeader, Base64ImageViewer
        └── screens/                   # MainNavigationScaffold + 7 feature screens
```

---

## 2. Shared SQLite Database (`backend/database.py`)

`init_db()` creates `library.db` and automatically seeds 4 relational tables on startup if empty:

| Table | Columns | Seeded Records | Purpose |
| :--- | :--- | :--- | :--- |
| `students` | `student_id`, `name`, `semester`, `books_borrowed`, `has_overdue`, `fine_amount`, `is_active`, `card_id` | 8 students (`S101`–`S108`) | Models active/inactive patrons, borrow limits, overdue fines, semesters (3, 5, 7), and unique library cards (`LIB-C101`–`LIB-C108`). |
| `categories` | `category_id`, `name`, `parent_id` | 9 categories | Hierarchical taxonomy tree (`Computer Science` → `AI` → `ML` → `Deep Learning`; `Discrete Mathematics` → `Graph Theory`, `Combinatorics`; `Cloud Computing` → `Distributed Systems`) used for Hasse diagrams. |
| `books` | `book_id`, `title`, `author`, `category_id`, `copies_total`, `copies_available`, `demand_score` | 8 books (`B101`–`B108`) | Includes out-of-stock titles (`B102`, `B104` with `copies_available = 0`) and demand scores (`7.1`–`9.8`) for reservation logic, PHP contention, and Huffman weights. |
| `transactions` | `txn_id`, `student_id`, `book_id`, `action` (`issue`/`return`/`reserve`), `timestamp` | 15 transactions | Simulates active issues, returns, and overlapping reservations on out-of-stock books. |

---

## 3. Backend API & Discrete Mathematics Modules

CORS is enabled for all origins (`allow_origins=["*"]`), Swagger UI is exposed at `/docs`, ReDoc at `/redoc`, and all Matplotlib plots render headlessly via `matplotlib.use("Agg")` as Base64-encoded PNG strings.

### Overview & System Endpoints (`backend/main.py`)
- **`GET /`**: Returns project metadata, version, and list of the 6 mathematical units.
- **`GET /api/library/overview`**: Returns aggregate `counts` (`total_students`, `total_books`, `total_categories`, `total_transactions`, `active_issues`, `active_reserves`) along with full `students`, `books`, `categories`, and `transactions` lists.
- **`GET /app`**: Serves the built-in interactive HTML/Chart.js web client (`backend/static/index.html`).

### Unit 1 – Propositional Logic & Inference (`backend/routers/unit1_logic.py`)
- **Endpoint:** `POST /api/unit1/evaluate` (`student_id`, `book_id`, `max_borrow_limit=3`)
- **Propositions:**
  - $P$: Student is active (`is_active == 1`)
  - $Q$: Book has available copies (`copies_available > 0`)
  - $R$: Student has no overdue books and zero fine
  - $S$: Student is under `max_borrow_limit`
- **Implementation:**
  - Uses `sympy` (`to_dnf`, `to_cnf`, `simplify_logic`) to simplify the issue rule ($P \land Q \land R \land S$), reservation rule ($P \land \neg Q \land R \land S$), and combined eligibility coverage.
  - Returns decision (`APPROVED_FOR_ISSUE`, `ELIGIBLE_FOR_RESERVATION`, or `DENIED`), a step-by-step **Modus Ponens** inference trace, and the complete **16-row truth table** with `is_current_state` flagged.

### Unit 2 – Counting & Combinatorics (`backend/routers/unit2_combinatorics.py`)
- **Endpoint:** `POST /api/unit2/analyze` (`n_books`, `k_select`, `categories_count`, `induction_n`, `booked_slots`)
- **Implementation:**
  - **Sum & Product Rules:** Disjoint shelf choice sum and cross-category curriculum bundle product.
  - **Permutations & Combinations:** $P(n,k)$, $C(n,k)$, and combinations with repetition $C(n+k-1, k)$.
  - **Binomial Theorem:** Symbolic expansion of $(x+y)^k$ using `sympy.expand` and `sympy.binomial`, returning LaTeX and individual term coefficients.
  - **Mathematical Induction Verifier:** Verifies $\sum_{i=1}^n i = \frac{n(n+1)}{2}$ across proposition statement, base step ($n=1$), inductive hypothesis, SymPy-checked inductive step ($n=k+1$), and empirical check for `induction_n`.
  - **Well Ordering Principle (WOP):** Computes the unique minimum available slot $\min(S)$ from `booked_slots`.

### Unit 3 – Relations & Functions (`backend/routers/unit3_relations.py`)
- **Endpoint:** `GET /api/unit3/analyze`
- **Implementation:**
  - **Zero-One Matrix:** Student $\times$ Book binary matrix for active `issue` and `reserve` relations.
  - **Equivalence Relation & Partitions:** Evaluates Reflexive, Symmetric, Antisymmetric, and Transitive properties on the same-semester relation and outputs semester equivalence classes.
  - **Function Analysis:** Verifies injective, surjective, and bijective properties of `student_id ↔ card_id` and returns the inverse mapping $f^{-1}$.
  - **Pigeon-Hole Principle (PHP):** Flags books where active reservations exceed `copies_available` and computes contention ratio and $\lceil p/h \rceil$.
  - **Hasse Diagram:** Uses `networkx.transitive_closure` and `networkx.transitive_reduction` on `categories` to render a layered poset Hasse diagram (Base64 PNG).

### Unit 4 – Recurrence Relations (`backend/routers/unit4_recurrence.py`)
- **Endpoint:** `POST /api/unit4/forecast` (`first_order`, `second_order`)
- **Implementation:**
  - **1st-Order Linear Recurrence:** Solves $a_n = r \cdot a_{n-1} + c$ (handling both $r = 1$ arithmetic progression and $r \neq 1$ closed form with steady-state limit).
  - **2nd-Order Homogeneous Linear Recurrence:** Solves $a_n = c_1 a_{n-1} + c_2 a_{n-2}$ via characteristic equation $r^2 - c_1 r - c_2 = 0$, explicitly handling **Distinct Real Roots** ($\Delta > 0$), **Repeated Real Root** ($\Delta = 0$), and **Complex Conjugate Roots** ($\Delta < 0$).
  - Returns closed-form formula strings, derivation steps, and period-by-period forecast series.

### Unit 5 – Graph Theory & Huffman Coding (`backend/routers/unit5_graph.py`)
- **Endpoint:** `GET /api/unit5/network`
- **Implementation:**
  - **Library Network (`NetworkX`):** Connects sections (`categories`), books, authors, and students (via transactions and study-group edges).
  - **Graph Metrics:** Node/edge counts, connectedness, connected components, degree sequence, average degree, top hubs, shortest path sample, **articulation points (cut-points)**, **bridges**, and **biconnected components (blocks)**.
  - **Visualizations:** Generates 3 Base64 PNG plots: Main Library Network, Block Decomposition Graph, and Cut-Points & Bridges Vulnerability Graph.
  - **Huffman Prefix Code Generator:** Builds a min-heap Huffman tree weighted by `demand_score`, returning conflict-free binary prefix codes, Shannon entropy $H(X)$, average codeword length $L_{\text{avg}}$, compression efficiency, and prefix-free verification.

### Unit 6 – Math for AI & Optimization (`backend/routers/unit6_optimization.py`)
- **Endpoint:** `POST /api/unit6/optimize` (`learning_rate`, `iterations`, `initial_x1`, `initial_x2`, `budget_constraint`, `target_d1`, `target_d2`)
- **Implementation:**
  - **Cost Function:** $f(x_1, x_2) = 2(x_1 - d_1)^2 + 3(x_2 - d_2)^2 + 0.8(x_1 - d_1)(x_2 - d_2)$.
  - **Symbolic Calculus (`SymPy` & `NumPy`):** Computes symbolic gradient $\nabla f$, Hessian matrix $H$, and Hessian eigenvalues to verify strict convexity ($\lambda_i > 0$).
  - **Lagrange Multipliers:** Solves constrained allocation $x_1 + x_2 = B$ via $\nabla \mathcal{L}(x_1, x_2, \lambda) = 0$, returning optimal $(x_1^*, x_2^*)$, shadow price $\lambda^*$, and derivation steps.
  - **Gradient Descent:** Executes iterative optimization for `learning_rate` ($\alpha$) and `iterations`, returning the trajectory, `loss_history`, and a side-by-side 2D contour + loss convergence Base64 PNG.

---

## 4. Flutter Frontend (`frontend/`)

Built with Material 3 (`AppTheme.darkTheme`), `Provider` (`LibraryProvider`), `http` (`ApiService`), and `fl_chart`:

- **Responsive Navigation (`MainNavigationScaffold`):** Uses `NavigationRail` on wide screens ($\ge 900\text{px}$) and a `Drawer` on mobile, with an AppBar dialog to configure `ApiService.baseUrl` (default `http://127.0.0.1:8000`; `http://10.0.2.2:8000` for Android Emulator).
- **7 Screens:**
  1. `DashboardScreen` — KPI cards (`KpiCard`), books catalog table, and registered students table.
  2. `Unit1LogicScreen` — Student/book/limit selectors, decision banner, proposition cards, SymPy expressions, Modus Ponens trace, and 16-row truth table.
  3. `Unit2CombinatoricsScreen` — Interactive sliders for $n$, $k$, and induction $n$, counting cards, WOP earliest-slot banner, binomial term chips, and induction proof steps.
  4. `Unit3RelationsScreen` — PHP contention alerts, relation property chips, equivalence partitions, zoomable Hasse diagram (`Base64ImageViewer`), zero-one matrix, and bijective card mapping card.
  5. `Unit4RecurrenceScreen` — Parameter inputs for 1st/2nd-order recurrences, closed-form derivation cards, `fl_chart` multi-line chart, and numerical table.
  6. `Unit5GraphScreen` — Segmented toggle across Network / Block / Cut-Point plots, resilience metrics, articulation points/bridges chips, and Huffman prefix code table.
  7. `Unit6OptimizationScreen` — Learning rate & iteration sliders, budget & target inputs, symbolic Gradient/Hessian card, Lagrange multipliers card, contour plot viewer, and `fl_chart` loss curve.

---

## 5. Build & Verification Status

| Component | Command / Artifact | Status |
| :--- | :--- | :--- |
| **Backend Tests** | `python -m pytest backend/tests/test_endpoints.py -v` | **Passed** (`10 passed`) |
| **Backend Server** | `python -m uvicorn main:app --host 0.0.0.0 --port 8000` | **Running** on port `8000` |
| **Flutter Static Analysis** | `flutter analyze` | **Passed** (`No issues found!`) |
| **Flutter Widget Test** | `flutter test` (`frontend/test/widget_test.dart`) | **Passed** (`1/1` test passed) |
| **Flutter Web Release** | `flutter build web --release` (`frontend/build/web`) | **Built** |
| **Flutter Android APK** | `flutter build apk --release` (using cached `gradle-9.6.0-bin`) | **Failed** (`ndk;28.2.13676358` missing; `sdkmanager.bat` failed to download manifest) |
| **Backend Docker Image** | `backend/Dockerfile` | **Ready for build** (`docker` CLI not installed locally) |

---

## 6. Deployment & Run Commands

### Run Backend Locally
```powershell
cd "c:\Users\Gagandeep G\Dropbox\DSC_PBL\backend"
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```
- Web UI: `http://127.0.0.1:8000/app`
- Swagger Docs: `http://127.0.0.1:8000/docs`

### Deploy Backend on AWS EC2 (Docker)
```bash
cd backend
docker build -t library-optimizer-backend .
docker run -d -p 8000:8000 --name library-api library-optimizer-backend
```

### Run Flutter Frontend
```powershell
cd "c:\Users\Gagandeep G\Dropbox\DSC_PBL\frontend"
flutter pub get
flutter run -d chrome
# Or for Android:
flutter run -d android
```
