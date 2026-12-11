#!/usr/bin/env bash
# Creates blister's roadmap as GitHub issues, one label per version.
# Run from inside your blister repo:  bash create_issues.sh
# Needs the GitHub CLI logged in:     gh auth login
set -euo pipefail

labels=(phase-0 v0.1 v0.2 v0.3 v0.4 v0.5 v0.6 v0.7 v0.8 upgrade)
for l in "${labels[@]}"; do
  gh label create "$l" --color "5319e7" --force >/dev/null
done

issue() {  # issue <label> <title> <body> [done]
  url=$(gh issue create --label "$1" --title "$2" --body "$3")
  echo "created: $2"
  if [[ "${4:-}" == "done" ]]; then
    gh issue close "$url" --comment "Done." >/dev/null
    echo "  closed (already done)"
  fi
}

# ---------- Phase 0: decide before coding ----------
issue phase-0 "Write docs/design.md" \
"One page: problem, 3-5 example questions, what it must never do (medical advice/dosing, AI-written SQL, invented drug data), data source, rough flow, how we'll know it works."
issue phase-0 "Write ADR 0001: AI calls fixed read-only functions, never writes SQL" \
"Decision, why (injection risk, testability), cost (less flexible)."

# ---------- v0.1: get real data into Postgres ----------
issue v0.1 "Run Postgres 17 in Docker Compose (bound to 127.0.0.1)" \
"docker-compose.yml with db service, pgdata volume, healthcheck, port bound to localhost only." done
issue v0.1 "Get the DPD marketed extract and document how" \
"Manual browser download of allfiles.zip (marketed) into data/raw/. Old hc-sc.gc.ca URL serves stale 2018 data, never use it. README explains the steps. data/raw/ is gitignored." done
issue v0.1 "Load drug.txt into dpd_drug with COPY" \
"No header row. DIN stays TEXT. Empty strings become NULL. dpd_metadata stores extract date 2026-12-01. Check: row count, Tylenol rows, DINs keep leading zeros."
issue v0.1 "Load ingred, form, status, schedule tables" \
"Inspect the first line of each file first. Same rules as drug.txt."
issue v0.1 "Write first JOIN: drug + ingredients by DIN" \
"Hand-written SQL that answers: what's in DIN 00015229?"

# ---------- v0.2: schema done properly ----------
issue v0.2 "Move schema into Alembic migrations" \
"Tables created by migrations, not ad-hoc SQL. Loader only loads data."
issue v0.2 "Add indexes and prove them with EXPLAIN ANALYZE" \
"Index on DIN and brand name. Record before/after timings."
issue v0.2 "Create a read-only database role for the app" \
"App connects as read-only. Nothing granted to PUBLIC."

# ---------- v0.3: AI that can only use safe tools ----------
issue v0.3 "Write fixed, parameterized query functions" \
"e.g. get_drug_by_din, search_by_brand, get_ingredients, get_status. Plain Python + SQL, fully tested."
issue v0.3 "Connect Groq tool calling to those functions only" \
"The model picks a tool and arguments; code runs the query. The model never sees or writes SQL."
issue v0.3 "Route every LLM call through one llm_call() function" \
"So tracing, retries and cost tracking can be added in one place later."

# ---------- v0.4: guardrails ----------
issue v0.4 "Verify every DIN/number in the answer came from tool results" \
"If not, replace the answer with a safe fallback built from the data."
issue v0.4 "Refuse medical advice and dosing" \
"Clear message pointing to a pharmacist or doctor."
issue v0.4 "Add prompt-injection test cases" \
"Questions that try to make it ignore rules or run other queries."

# ---------- v0.5: API and page ----------
issue v0.5 "FastAPI /ask and /health routes" \
"Input length limit. Customer questions are not logged."
issue v0.5 "Simple front page with 'Data as of' date" \
"One-line explanation, example questions, extract date shown."
issue v0.5 "Rate limiting on /ask" \
"Protects the Groq key and budget."

# ---------- v0.6: staff side and database security ----------
issue v0.6 "Staff login and stock/availability table" \
"Staff update availability; updates use database transactions."
issue v0.6 "audit_log of every staff change" \
"Who changed what, when."
issue v0.6 "Row-level security and three roles" \
"Owner / staff read-write / app read-only. FORCE ROW LEVEL SECURITY, SET LOCAL per transaction."

# ---------- v0.7: evals ----------
issue v0.7 "Build an eval set of 30+ questions with expected answers" \
"Include unknown drugs, dosing questions (must refuse) and injections."
issue v0.7 "Compare gpt-oss-120b vs 20b: accuracy, latency, cost" \
"Table in the README."
issue v0.7 "Run evals in CI" \
"Fails the build if quality drops."

# ---------- v0.8: ship it ----------
issue v0.8 "Deploy to Azure with the student credit" \
"App + Postgres. Tear down anything unused."
issue v0.8 "README: architecture, cost, eval results, failure log" \
"Include the stale-2018-data story."

# ---------- upgrades (home server) ----------
issue upgrade "Langfuse tracing of every LLM and tool call" "Cost, latency, tokens per request."
issue upgrade "Nightly eval run on the home server" "Save scores to a file and chart quality over time."
issue upgrade "Uptime Kuma check on /health" "Alert when the app is down."

echo "All done. Open the Issues tab and filter by label."