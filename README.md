# Personal Budgeting System

A full-stack web application to plan, track, and analyze personal finances. Users create monthly budgets by category, record income and expenses, manage fixed obligations, and review their spending through interactive reports that can be exported to PDF.

The business logic lives in the database: **MySQL stored procedures, functions, and triggers** enforce the rules, a **Java REST API** exposes them, and a **Vue 3** frontend presents the data.

<!-- Add a screenshot of the dashboard or a report here -->
<!-- ![Dashboard](docs/dashboard.png) -->

## Features

- **Secure login** by ID number, with passwords hashed using **PBKDF2**.
- **Full CRUD** for users, categories, subcategories, budgets, budget lines, fixed obligations, and transactions.
- **Multi-step operations in a single call:** create a budget with all of its lines at once, or record a transaction together with its budget impact.
- **Four reports** with charts and PDF export:
  1. Income vs. expenses
  2. Spending distribution by category
  3. Budget compliance by category and subcategory
  4. Status of fixed obligations
- **Business rules in the database:** validation, calculations, and default data are handled by stored procedures, functions, and triggers. The API translates `SIGNAL SQLSTATE` errors into the right HTTP status codes.
- **Realistic seed data** for testing and demos.

## Tech stack

| Layer | Technology |
|---|---|
| Database | MySQL 8: stored procedures, functions, triggers |
| Backend | Java 21, Javalin 6.7, JDBC, Jackson |
| Frontend | Vue 3 (Composition API), Vite, Pinia, Vue Router, Axios |
| Charts and PDF | Chart.js, jsPDF |

## Architecture

```
Vue 3 frontend  ──HTTP/JSON──▶  Javalin REST API  ──CallableStatement──▶  MySQL
 (views, services)               (routes → controllers → repositories)    (procedures, functions, triggers)
```

```
Budgeting_SystemLDLV/
├── database/
│   ├── DDL/           Tables and relationships
│   ├── functions/     Calculations (executed amount, % executed, monthly projection, ...)
│   ├── procedures/    CRUD procedures, business logic, login, and reports
│   ├── triggers/      Default subcategory creation
│   └── test_data/     Seed scripts
├── backend/           Java REST API (see backend/README.md)
├── frontend/          Vue 3 web app (see frontend/README.md)
└── docs/              Database diagram (DBML + image)
```

### Database diagram

![Database diagram](docs/DiagramaProyectoTBD1_2026-08-19T05_15_18.197Z.jpeg)

## Getting started

### Requirements

- MySQL 8
- Java 21 and Maven
- Node.js 22.18+ or 24.12+

### 1. Set up the database

Create a database named `budget_system`, then run the scripts in this order:

1. `database/DDL/` (tables first, then the login table)
2. `database/functions/`
3. `database/procedures/`
4. `database/triggers/`
5. `database/test_data/` (optional seed data)

### 2. Run the backend

Set the connection details as environment variables:

```bash
export DB_URL=jdbc:mysql://localhost/budget_system
export DB_USER=your_user
export DB_PASSWORD=your_password
```

Then start the API:

```bash
cd backend
mvn compile exec:java -Dexec.mainClass=org.example.Main
```

The API runs at <http://localhost:7070>.

### 3. Run the frontend

```bash
cd frontend
npm install
npm run dev
```

Open the URL that Vite prints (by default <http://localhost:5173>). The backend must be running at the same time.

## API overview

All endpoints are under `/api`.

| Resource | Endpoints |
|---|---|
| Auth | `POST /login` |
| Users | `/usuarios`, `/usuarios/{id}`, `/usuarios/{id}/presupuestos`, `/usuarios/{id}/obligaciones` |
| Categories | `/categorias`, `/categorias/{id}`, `/categorias/{id}/subcategorias` |
| Subcategories | `/subcategorias`, `/subcategorias/{id}` |
| Budgets | `/presupuestos`, `/presupuestos/{id}`, `/presupuestos/completo`, `/presupuestos/{id}/presupuestos_detalles` |
| Budget lines | `/presupuestos_detalles`, `/presupuestos_detalles/{id}` |
| Obligations | `/obligaciones`, `/obligaciones/{id}` |
| Transactions | `/transacciones`, `/transacciones/{id}`, `/transacciones/completa`, `/transacciones/{id}/presupuesto` |
| Reports | `POST /reporteria/reporte1` – `/reporteria/reporte4`, backed by the `sp_reporte1`–`sp_reporte4` procedures |

## Author

**Leonardo López**, Computer Systems Engineering student at UNITEC (Honduras).
Built for the Database Theory I course.
