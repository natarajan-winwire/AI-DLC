# Execution Plan (Version 2)

## What We'll Build
Version 1 (architecture diagrams, data model, validator) plus dbt code for the Consolidated Claims platform: a dbt-redshift project skeleton with staging models for the five sources, the Consolidated Claims Gold model (Unique Key, Utilization Match Key, match and dispute flags with full match logic), Soda checks on Bronze/Silver/Gold, and one daily MWAA DAG (dbt, then Soda, with retries and failure alerts). Source columns beyond the common and key fields are TODO placeholders (assumption A3).

## Key Features
- dbt project: dbt_project.yml, profiles example, sources, five staging models
- Consolidated Claims model with both keys and match/dispute flags (Rx hash, NDC, NPI within +/-5 days; PBM-from-BRG match without NPI; flags on both sides)
- Soda check files for Bronze, Silver, Gold
- MWAA DAG with retries and failure alerts; Soda failure blocks downstream
- Existing v1 diagrams stay as they are

## Development Approach
1 unit: Consolidated Claims Architecture, extended with a dbt/Soda/MWAA code area. No decomposition needed.

## Success Criteria
- Code traces to specs-2.md
- dbt SQL, YAML and DAG are consistent (model names, sources, keys)
- Assumptions (A3 placeholders) clearly flagged

## Workflow Selection

> Checked = include (EXECUTE). Unchecked = skip.

### Inception (completed)
- [x] Workspace Detection — completed — greenfield, requirement uploaded as a document
- [x] Requirements Analysis — completed — specs-2.md approved with answers

### Inception
- [ ] User Stories — `inception:user_stories` — optional — no end-user features
- [ ] Units Generation — `inception:units_generation` — optional — single unit, no decomposition needed

### Design
- [x] Application Architecture — `design:app_architecture` — required — add dbt/Soda/MWAA component detail
- [x] Functional Design — `design:functional_design` — required — model logic, keys, flags, match rules
- [ ] NFR Requirements — `design:nfr_requirements` — optional — standard practices sufficient
- [ ] NFR Design — `design:nfr_design` — optional — standard practices sufficient
- [ ] Infrastructure Design — `design:infrastructure_design` — optional — no provisioning
- [ ] Figma Designs — `design:figma_designs` — optional — no UI

### Build
- [x] Code Generation — `build:code_generation` — required — dbt, Soda, MWAA code
- [x] Build and Test — `build:build_and_test` — required — dbt parse/compile and Soda/DAG check instructions

### Verify
- [x] Quality Assurance — `verify:quality_assurance` — required — mandatory for Simple workflow

### Release
- [ ] Operations — `release:operations` — optional — nothing to deploy

## Validation
- Mandatory Simple-workflow stages scheduled: Yes
- Risk: Low-Medium (skeleton code with placeholder columns; not runnable on real data until column lists are supplied)
