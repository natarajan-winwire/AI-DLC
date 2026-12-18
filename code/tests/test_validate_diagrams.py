import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from tools.validate_diagrams import (  # noqa: E402
    check_ascii,
    check_components,
    check_mermaid,
    validate,
)


def test_real_diagrams_are_valid():
    assert validate() == []


def test_unbalanced_brackets_detected():
    assert "unbalanced square brackets" in check_mermaid("flowchart TB\n A[x --> B[y]")


def test_subgraph_mismatch_detected():
    problems = check_mermaid("flowchart TB\nsubgraph X\n A[a]")
    assert any("subgraph" in p for p in problems)


def test_undefined_node_detected():
    problems = check_mermaid("flowchart TB\n A[a] --> B")
    assert any("undefined node 'B'" in p for p in problems)


def test_missing_flowchart_header():
    assert check_mermaid("graph TB\n A[a]")


def test_components_missing():
    assert check_components("Medicare only", ["Medicare", "Soda"]) == ["Soda"]


def test_ascii_rejects_tabs_and_unicode():
    assert check_ascii("a\tb")
    assert check_ascii("\u2500")
    assert check_ascii("+--+") == []


def test_missing_dir_reports_errors(tmp_path):
    assert len(validate(tmp_path)) == 3
