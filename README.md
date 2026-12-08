# Mathematical Modelling & AI-Based Optimization of an Intelligent Library Management System

**Course:** Discrete Structures for Computing (`UE25CS2301`)  
**Project Type:** College Project-Based Learning (PBL) Full-Stack Monorepo Application  

---

## 🏛️ Project Architecture

This monorepo connects the core pillars of **Discrete Mathematics** with **Applied AI & Numerical Optimization** across a FastAPI + SQLite backend, a responsive Flutter (Web + Android) frontend, and a built-in HTML/Chart.js web client (`/app`).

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

## 🔐 Roles, Login & Real Book Selection

The system enforces **Role-Based Access Control (RBAC)** using PBKDF2-HMAC-SHA256 hashed passwords and HMAC-SHA256 Bearer tokens (`/api/auth/login`, `/api/auth/me`):

| Role | Username | Password | Capabilities |
| :--- | :--- | :--- | :--- |
| **Librarian** | `admin` | `admin123` | Full Dashboard (all students, transactions, issued book content), issue/reserve/return books for any student, and access to all **Units 1–6**. |
| **Student** | `s101`–`s108` *(e.g. `s101`, `s103`)* | `student123` | Scoped Dashboard (own profile, transactions, **My Borrowed Books & Content** reader), select/borrow/reserve/return books, and **Unit 1: Logic Desk** (locked to own `student_id`). Blocked (`403 Forbidden`) from Units 2–6. |

- **Zero Fake Transactions:** `transactions` starts empty on fresh DB initialization (`books_borrowed = 0`, `copies_available == copies_total`).
- **Book Selection & Content Unlock:** Selecting a book (`POST /api/library/books/select`) runs Unit 1 logic ($P \land Q \land R \land S$). Approved borrows decrement `copies_available` and unlock the book's full study notes (`content`) directly on the student's Dashboard. Returning a book (`POST /api/library/books/return`) restores stock.

---

## 📐 Discrete Mathematics Mapping (6 Course Units)

| Unit | Syllabus Topic | Library Application | Mathematical Engine |
| :--- | :--- | :--- | :--- |
| **Unit 1** | **Propositional Logic & Inference** | Borrowing & reservation eligibility | Evaluates $P$ (active), $Q$ (in stock), $R$ (no overdue/fines), $S$ (under limit). `SymPy` simplifies DNF/CNF expressions, traces **Modus Ponens**, and generates the 16-row truth table. |
| **Unit 2** | **Counting & Combinatorics** | Inventory & slot scheduling | Sum & Product rules, $P(n,k)$, $C(n,k)$, combinations with repetition, `SymPy` Binomial expansion $(x+y)^k$, **Mathematical Induction** ($\sum_{i=1}^n i = \frac{n(n+1)}{2}$), and **Well-Ordering Principle** earliest slot finder. |
| **Unit 3** | **Relations, Functions & Posets** | Patron-book matrix & category hierarchy | Student $\times$ Book Zero-One matrix, same-semester equivalence classes, `student_id ↔ card_id` bijection check, **Pigeon-Hole Principle** contention alerts, and `networkx.transitive_reduction` **Hasse Diagram**. |
| **Unit 4** | **Recurrence Relations** | Inventory & circulation forecasting | Solves 1st-order ($a_n = r a_{n-1} + c$) and 2nd-order ($a_n = c_1 a_{n-1} + c_2 a_{n-2}$) recurrences via characteristic equations (distinct, repeated, complex roots) with `fl_chart` / Chart.js plots. |
| **Unit 5** | **Graph Theory & Huffman Coding** | Network resilience & prefix codes | `NetworkX` graph connecting books, authors, students, and sections; computes degree sequence, cut-points, bridges, biconnected blocks, and **Huffman Prefix Codes** with Shannon entropy $H(X)$. |
| **Unit 6** | **Math for AI & Optimization** | Budget allocation & loss minimization | `SymPy` symbolic gradient $\nabla f$ and Hessian $H$, eigenvalue convexity check, **Lagrange Multipliers** constrained optimum, and **Gradient Descent** with 2D contour & convergence plots. |

---

## 🚀 Setup & Running Locally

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

---

## 🧪 Verification

```powershell
# Backend tests (12 passed)
python -m pytest backend/tests/test_endpoints.py -v

# Flutter static analysis & widget test
cd frontend
flutter analyze
flutter test
```

---

## 🐳 Docker & AWS EC2 Deployment

```bash
cd backend
docker build -t library-optimizer-backend .
docker run -d -p 8000:8000 --name library-api library-optimizer-backend
```
Expose TCP port `8000` in your EC2 Security Group and open `http://<EC2-PUBLIC-IP>:8000/app` or `/docs`.
