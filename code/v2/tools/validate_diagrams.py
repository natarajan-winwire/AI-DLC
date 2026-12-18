"""Validate the Consolidated Claims architecture diagrams (stdlib only)."""
import re
import sys
from pathlib import Path

DIAGRAM_DIR = Path(__file__).resolve().parent.parent / "docs" / "diagrams"

REQUIRED_SOURCES = ["Medicare", "Medicaid", "TRICARE", "PBM", "BRG"]
REQUIRED_COMPONENTS = [
    "Raw S3", "Fivetran", "Staging S3", "Pre-Bronze", "Bronze", "Silver",
    "Gold", "dbt", "Soda", "MWAA", "Tableau", "Census",
]

_NODE_DEF = re.compile(r"\b([A-Za-z_][A-Za-z0-9_]*)\s*\[")
_EDGE = re.compile(
    r"\b([A-Za-z_][A-Za-z0-9_]*)(?:\[[^\]]*\])?\s*(?:-->|-\.->)\s*"
    r"([A-Za-z_][A-Za-z0-9_]*)"
)


def check_mermaid(text):
    """Return a list of problems found in a Mermaid flowchart."""
    problems = []
    lines = [ln.strip() for ln in text.splitlines() if ln.strip()]
    if not lines or not lines[0].startswith("flowchart"):
        problems.append("first line must start with 'flowchart'")
    if text.count("[") != text.count("]"):
        problems.append("unbalanced square brackets")
    opens = sum(1 for ln in lines if ln.startswith("subgraph"))
    ends = sum(1 for ln in lines if ln == "end")
    if opens != ends:
        problems.append("subgraph/end mismatch (%d vs %d)" % (opens, ends))
    defined = set(_NODE_DEF.findall(text))
    for src, dst in _EDGE.findall(text):
        for node in (src, dst):
            if node not in defined:
                problems.append("edge references undefined node '%s'" % node)
    return sorted(set(problems))


def check_components(text, required):
    """Return the required names missing from text (case-insensitive)."""
    low = text.lower()
    return [name for name in required if name.lower() not in low]


def check_ascii(text):
    """Return problems found in the ASCII diagram."""
    problems = []
    if "\t" in text:
        problems.append("contains tab characters")
    if any(ord(ch) > 127 for ch in text):
        problems.append("contains non-ASCII characters")
    return problems


def validate(diagram_dir=DIAGRAM_DIR):
    """Validate all diagram files; return a list of error strings."""
    diagram_dir = Path(diagram_dir)
    errors = []
    files = {
        "pipeline.mmd": diagram_dir / "pipeline.mmd",
        "data-model.mmd": diagram_dir / "data-model.mmd",
        "pipeline-ascii.txt": diagram_dir / "pipeline-ascii.txt",
    }
    texts = {}
    for name, path in files.items():
        if not path.exists():
            errors.append("%s: file not found" % name)
        else:
            texts[name] = path.read_text(encoding="utf-8")
    for name in ("pipeline.mmd", "data-model.mmd"):
        if name in texts:
            errors += ["%s: %s" % (name, p) for p in check_mermaid(texts[name])]
    if "pipeline.mmd" in texts:
        missing = check_components(
            texts["pipeline.mmd"], REQUIRED_SOURCES + REQUIRED_COMPONENTS[:0]
        )
        errors += ["pipeline.mmd: missing '%s'" % m for m in missing]
        missing = check_components(
            texts["pipeline.mmd"],
            ["Raw S3", "Fivetran", "Staging S3", "Pre-Bronze", "bronze",
             "silver", "gold", "dbt", "Soda", "MWAA", "Tableau", "Census"],
        )
        errors += ["pipeline.mmd: missing '%s'" % m for m in missing]
    if "pipeline-ascii.txt" in texts:
        errors += ["pipeline-ascii.txt: %s" % p
                   for p in check_ascii(texts["pipeline-ascii.txt"])]
        missing = check_components(
            texts["pipeline-ascii.txt"], REQUIRED_SOURCES + REQUIRED_COMPONENTS
        )
        errors += ["pipeline-ascii.txt: missing '%s'" % m for m in missing]
    return errors


def main():
    errors = validate()
    if errors:
        for err in errors:
            print("FAIL:", err)
        return 1
    print("OK: all diagrams valid")
    return 0


if __name__ == "__main__":
    sys.exit(main())
