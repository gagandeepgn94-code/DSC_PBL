# Mathematical Modelling & AI-Based Optimization of an Intelligent Library Management System
**Course:** Discrete Structures for Computing (UE25CS2301)  
**Project Type:** College Project-Based Learning (PBL) Monorepo Application  

---

## 🏛️ Project Architecture Overview

This monorepo contains a complete, production-grade full-stack system bridging the core pillars of **Discrete Mathematics** with modern **Applied AI and Numerical Optimization**:

```
DSC_PBL/
├── backend/
│   ├── database.py             # SQLite library.db seeded across students, categories, books, txns
│   ├── main.py                 # FastAPI ASGI entrypoint with CORS, Swagger UI & Overview API
│   ├── requirements.txt        # Python dependencies (FastAPI, SymPy, NumPy, SciPy, NetworkX, Matplotlib)
│   ├── Dockerfile              # Containerized Docker build ready for AWS EC2 / ECS deployment
│   ├── routers/
│   │   ├── unit1_logic.py          # Unit 1: Propositional Logic & Inference (Modus Ponens, Truth Tables)
│   │   ├── unit2_combinatorics.py  # Unit 2: Counting, Combinatorics, Binomial Theorem, Induction & WOP
│   │   ├── unit3_relations.py      # Unit 3: Relations, Functions, Equivalence Partitions, PHP & Hasse Diagram
│   │   ├── unit4_recurrence.py     # Unit 4: 1st & 2nd-Order Recurrence Solvers & Circulation Forecasting
│   │   ├── unit5_graph.py          # Unit 5: Graph Theory, Cut-Points, Bridges, Blocks & Huffman Coding
│   │   └── unit6_optimization.py   # Unit 6: Multivariable Calculus, Hessian Convexity, Lagrange & GD
│   └── tests/
│       └── test_endpoints.py       # Automated 10-test suite verifying HTTP 200 & mathematical outputs
│
└── frontend/                   # Responsive Flutter application (Android + Web)
    ├── pubspec.yaml            # Flutter packages: http, fl_chart, provider, intl
    ├── web/                    # Web runner & PWA manifest
    ├── android/                # Android manifest & permissions
    └── lib/
        ├── main.dart
        ├── theme/app_theme.dart
        ├── services/api_service.dart
        ├── providers/library_provider.dart
        ├── models/             # Strongly-typed data models for all 6 units
        ├── widgets/            # KPI cards, section headers, Base64 image viewers
        └── screens/            # 7 interactive screens (Dashboard + Units 1 to 6)
```

---

## 📐 Discrete Mathematics Mapping (6 Course Units)

| Unit | Syllabus Core Topic | Library Management Application | Mathematical Engine |
| :--- | :--- | :--- | :--- |
| **Unit 1** | **Propositional Logic & Inference** | Automated borrowing & reservation eligibility policy | Evaluates $P$ (active), $Q$ (in stock), $R$ (no overdue), $S$ (under limit). SymPy simplifies Boolean expressions into DNF/CNF. Solves 16-row Truth Table and traces step-by-step Modus Ponens $[(A \to B) \land A] \vdash B$. |
| **Unit 2** | **Counting & Combinatorics** | Inventory allocation, acquisitions & proof verification | Computes Sum & Product rules, $P(n,k)$, $C(n,k)$, combinations with repetition $\binom{n+k-1}{k}$, SymPy Binomial expansion $(x+y)^k$. Validates Mathematical Induction $\sum_{i=1}^n i = \frac{n(n+1)}{2}$ and demonstrates Well Ordering Principle for earliest slot scheduling. |
| **Unit 3** | **Relations, Functions & Posets** | Student-Book interaction, student partitions & subject poset | Computes Student $\times$ Book Zero-One matrix. Validates Reflexivity, Symmetry, Antisymmetry, Transitivity on same-semester equivalence relation. Verifies Bijective Card mapping $f$ and $f^{-1}$. Detects Pigeon-Hole Principle bottlenecks ($N > k$). Renders Hasse Diagram of category poset using `networkx.transitive_reduction`. |
| **Unit 4** | **Recurrence Relations** | Long-term inventory accumulation & circulation velocity | Solves 1st-order linear recurrence $a_n = r a_{n-1} + c$. Solves 2nd-order linear homogeneous recurrence $a_n = c_1 a_{n-1} + c_2 a_{n-2}$ via characteristic equations ($r^2 - c_1 r - c_2 = 0$) handling distinct, repeated, and complex roots. Renders interactive `fl_chart` time-series. |
| **Unit 5** | **Graph Theory & Huffman Coding** | Library network topology, vulnerabilities & data compression | Builds NetworkX graph (Books, Authors, Students, Sections). Calculates degree sequences, connectedness, cut-points (articulation points), bridges, and biconnected components (blocks). Generates Base64 plots for main network, blocks, and vulnerabilities. Implements greedy Huffman Binary Prefix Coding with entropy calculation. |
| **Unit 6** | **Math for AI & Optimization** | Budget allocation & acquisition score optimization | Formulates multivariable quadratic cost function $f(x_1, x_2)$. SymPy computes symbolic Gradient $\nabla f$ and Hessian $H$. Calculates eigenvalues to guarantee strict convexity ($\lambda_i > 0$). Solves constrained allocation via Lagrange Multipliers ($\nabla \mathcal{L} = 0$). Executes Gradient Descent with loss history curve and contour trajectory plot. |

---

## 🚀 Backend Setup & Execution

### 1. Local Environment
```bash
cd backend
python -m venv venv
# Windows:
.\venv\Scripts\activate
# Linux/macOS:
source venv/bin/activate

pip install -r requirements.txt
```

### 2. Run ASGI Server (Uvicorn)
```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```
- Interactive Swagger UI: [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)
- Interactive ReDoc: [http://127.0.0.1:8000/redoc](http://127.0.0.1:8000/redoc)
- System Status: [http://127.0.0.1:8000/](http://127.0.0.1:8000/)

### 3. Run Automated Pytest Suite
```bash
pytest backend/tests/test_endpoints.py -v
```
All 10 tests across all 7 endpoints execute with 100% pass rate.

---

## 🐳 Docker & AWS EC2 Deployment

### 1. Build & Run Docker Container
```bash
cd backend
docker build -t library-optimizer-backend .
docker run -d -p 8000:8000 --name library-api library-optimizer-backend
```

### 2. Deploy to AWS EC2
1. Launch an Ubuntu 22.04 / Amazon Linux 2023 EC2 instance (t3.small or t3.medium).
2. Configure Security Group inbound rules: Allow TCP Port `8000` (or `80`/`443` via Nginx reverse proxy).
3. Clone repository and run `docker build` & `docker run` as shown above.
4. Access live API at `http://<EC2-PUBLIC-IP>:8000/docs`.

---

## 📱 Flutter Frontend Setup & Execution

The frontend is built with Flutter (Material 3), supporting Web, Android, and Desktop.

### 1. Run Flutter Web
```bash
cd frontend
flutter pub get
flutter run -d chrome
```

### 2. Run Android App / Emulator
```bash
cd frontend
flutter run -d android
```
*(Note: To connect the Android Emulator to local backend, tap the Settings icon in the AppBar and set BaseURL to `http://10.0.2.2:8000`).*
