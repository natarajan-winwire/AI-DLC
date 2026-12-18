# Build Instructions

## Prerequisites
- Python 3.9+
- pip

## Setup
From the `code/` folder:
```
pip install -r requirements.txt
```
(Only pytest is required; the validator uses the standard library.)

## Build
There is no compile step. The deliverables are diagram files:
- `docs/diagrams/pipeline.mmd`
- `docs/diagrams/data-model.mmd`
- `docs/diagrams/pipeline-ascii.txt`

## Render check
Paste each `.mmd` file into https://mermaid.live and confirm it renders with no syntax error. Download PNG/SVG if needed.

## Single unit
No multi-unit wiring; nothing else needs to be started.
