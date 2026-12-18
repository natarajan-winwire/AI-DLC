# Consolidated Claims Architecture Diagrams

Standalone, renderable diagrams of the Consolidated Claims data platform
(Raw S3 -> Fivetran -> Redshift bronze/silver/gold, with dbt, Soda, MWAA,
Tableau and Census) plus a small validator.

## Files
- `docs/diagrams/pipeline.mmd` - pipeline architecture (Mermaid)
- `docs/diagrams/data-model.mmd` - logical data model (Mermaid)
- `docs/diagrams/pipeline-ascii.txt` - pipeline architecture (plain text)

## Render the diagrams
1. Open a `.mmd` file and copy its contents.
2. Paste into https://mermaid.live - the diagram renders immediately.
3. Actions -> download PNG or SVG. Open the PNG in Paint, Word or PowerPoint.

VS Code with a Mermaid preview extension also works. The ASCII file opens in any
text editor (use a monospaced font).

## Validate
```
pip install -r requirements.txt
python -m tools.validate_diagrams
pytest
```
The validator checks bracket and subgraph balance, undefined nodes, and that all
five sources and every pipeline component appear.
