# ADR 0001: Fixed Parameterized Tools Instead of Text-to-SQL or Prompt Stuffing

## Status
Accepted

## Context
ShelfCheck queries Health Canada's Drug Product Database (~15,000+ marketed products across multiple normalized tables) combined with live branch inventory and strict regulatory rules (prescription-only schedules and no medical advice).

## Decision
The AI calls a fixed set of parameterized Python SQL functions (`search_product`, `check_stock`, `find_equivalents`) via structured tool calls. The AI never writes SQL, never receives database credentials, and never decides stock quantities or eligibility rules.

## Consequences
- **Positive:** Eliminates SQL syntax errors and prompt-injected query manipulation; guarantees every query hits indexed columns (`DIN`, normalized brand/ingredient); keeps token usage low and predictable.
- **Negative:** Adding a new query pattern requires writing and testing a new Python SQL function rather than relying on ad-hoc LLM queries.