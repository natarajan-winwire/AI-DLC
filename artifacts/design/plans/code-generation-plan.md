# Code Generation Plan - Consolidated Claims Architecture (single unit)

## Unit Context
- Unit: Consolidated Claims Architecture (single unit, greenfield, Python tooling).
- Source design: specs.md, app-architecture.md, business-logic-model.md, business-rules.md, domain-entities.md.
- Stories: none (User Stories stage skipped). Traceability uses the approved requirement in specs.md: "Consolidated Claims architecture diagram (Mermaid and ASCII) with data model, assumptions and open items".
- Dependencies: none. No other units.
- Approach (Simple, minimal depth, full craftsmanship): ship the diagrams as standalone, renderable files in `code/docs/diagrams/` plus a small Python validator that checks the diagrams for syntax sanity and consistency with the spec (all five sources, all layers, all tools present). Build and Test instructions and Verify run the validator.

## Steps
- [ ] **Step 1 - Foundation: diagram source files and project config.** Standalone pipeline and data-model Mermaid files, ASCII diagram, requirements.txt, .gitignore.
- [ ] **Step 2 - Validator and tests.** `validate_diagrams.py` (bracket/subgraph balance, node-reference checks, required-component consistency checks) and its pytest tests.
- [ ] **Step 3 - Documentation.** README (how to render/validate, mermaid.live and PNG export steps) and the unit summary in artifacts.

## Integrity checks (static, by reading)
- Validator imports only the Python standard library; pytest is the only listed package.
- Tests import `tools.validate_diagrams` by its real exported names.
- No frontend/backend calls, no cross-unit contracts.

## File to User Story Map

| File path | User stories |
|-----------|--------------|
| code/docs/diagrams/pipeline.mmd | Consolidated Claims architecture diagram (specs.md) |
| code/docs/diagrams/data-model.mmd | Consolidated Claims architecture diagram (specs.md) |
| code/docs/diagrams/pipeline-ascii.txt | Consolidated Claims architecture diagram (specs.md) |
| code/requirements.txt | Consolidated Claims architecture diagram (specs.md) |
| code/.gitignore | Consolidated Claims architecture diagram (specs.md) |
| code/tools/__init__.py | Consolidated Claims architecture diagram (specs.md) |
| code/tools/validate_diagrams.py | Consolidated Claims architecture diagram (specs.md) |
| code/tests/test_validate_diagrams.py | Consolidated Claims architecture diagram (specs.md) |
| code/README.md | Consolidated Claims architecture diagram (specs.md) |

Planned `code/` files: 9. Distinct paths in map: 9.
