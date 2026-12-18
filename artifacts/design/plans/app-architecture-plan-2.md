# Application Design Plan (Version 2) - Consolidated Claims Data Platform

Scope: architecture of the Consolidated Claims pipeline (Raw S3 to Tableau/Census) as in specs-2.md, plus the v2 code components: a dbt-redshift project, Soda checks and one daily MWAA DAG, built under `code/v2/`. Single unit, Simple workflow. Questions were already answered in requirement-verification-questions-2.md (dbt-redshift, placeholder columns, full match logic, Soda on Bronze/Silver/Gold, one daily DAG), so no new questions are needed.

## Steps
- [x] Analyze specs-2.md (sections 5a and 8 A3)
- [x] Update components-2.md (dbt project, Soda, MWAA code components)
- [x] Update component-methods-2.md (dbt models, macros, tests, Soda checks, DAG tasks)
- [x] Update services-2.md (v2 orchestration order)
- [x] Update component-dependency-2.md
- [x] Update app-architecture-2.md (consolidated, adds code-structure diagrams)
- [x] Validate completeness and consistency
