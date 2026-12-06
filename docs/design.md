# ShelfCheck (`blister`) — System Design

## Users & Problem
**Users:** Retail pharmacy customers checking item availability across New Brunswick (Fredericton, Moncton, Saint John) and branch pharmacy staff managing shelf counts.  
**Problem:** Customers need accurate branch-level stock and safe over-the-counter equivalents without exposing medical advice or hallucinated inventory numbers. Staff need fast stock updates strictly isolated to their own pharmacy branch.

## Architecture Options Considered

1. **Deterministic Tool-Calling Sandwich + PostgreSQL RLS (Chosen)**
   - **How it works:** FastAPI exposes fixed, parameterized Python SQL functions (`search_product`, `check_stock`, `find_equivalents`) as tools to Groq (`openai/gpt-oss-120b`). Prescription schedules and medical-advice refusals run in deterministic code, and PostgreSQL RLS enforces branch isolation on staff writes.
   - **Trade-offs:** More upfront SQL schema, migration, and role setup than a prototype, but zero SQL-injection risk, auditable transactions, and portable deployment across Docker/WSL2 and Azure.

2. **Text-to-SQL with Read-Only Database Role**
   - **How it works:** Pass the Postgres schema to the LLM and execute its generated `SELECT` statements.
   - **Trade-offs:** Fast to wire up initially, but fragile on multi-table DPD joins (`drug` + `ingred` + `form` + `schedule`), harder to enforce prescription/medical filters consistently, and prone to slow unindexed queries.

3. **Full Catalogue Stuffed into the LLM Context Window**
   - **How it works:** Serialize drug rows and stock levels directly into the system prompt.
   - **Trade-offs:** No SQL queries needed, but ~15,000+ marketed Canadian drugs exceed practical prompt budgets, burn high per-request token costs, and cannot support real-time multi-branch staff updates.