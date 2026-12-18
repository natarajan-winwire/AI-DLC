# Unit Test Instructions

From `code/`:
```
python -m tools.validate_diagrams
pytest tests/test_validate_diagrams.py
```

## Expected
- The validator exits 0 with no errors: balanced brackets and subgraphs, no undefined nodes.
- All five sources, the Raw S3 / Fivetran / Redshift layers, and dbt, Soda, MWAA, Tableau and Census appear in the pipeline diagram.
- pytest: all tests pass.

## On failure
Fix the diagram file named in the validator output and re-run.
