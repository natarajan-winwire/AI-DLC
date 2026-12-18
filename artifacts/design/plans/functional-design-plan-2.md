# Functional Design Plan - Version 2 (Consolidated Claims: architecture + dbt code)

## Scope
Combined requirement (specs-2.md): v1 data model, keys, flags and rules, plus dbt-redshift models, Soda checks and one daily MWAA DAG under code/v2/. Single unit, so flat paths.

## Questions
No new questions. Adapter, staging approach, match-logic depth, Soda scope and DAG shape were decided in requirement-verification-questions-2.md and specs-2.md. Unknown source columns stay TODO placeholders (A3).

## Steps
- [x] Read specs-2.md and app-architecture-2.md
- [x] Extend business logic model: model layers, macros, match algorithm, DAG order
- [x] Extend business rules: dbt tests, Soda checks, DAG rules
- [x] Extend domain entities: layered models and their columns
- [x] Check v1 content is kept
