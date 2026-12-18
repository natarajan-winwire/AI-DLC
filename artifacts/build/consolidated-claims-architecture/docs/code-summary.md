# Code Summary - Consolidated Claims Architecture

Generated under `code/`:
- docs/diagrams/pipeline.mmd, data-model.mmd, pipeline-ascii.txt
- tools/validate_diagrams.py (stdlib only) and tools/__init__.py
- tests/test_validate_diagrams.py (pytest)
- requirements.txt, .gitignore, README.md

Static checks: imports resolve (tests import `check_ascii`, `check_components`, `check_mermaid`, `validate`, all defined); only pytest is an external package; no cross-unit contracts. Not executed in this phase; Verify runs the validator and tests.
