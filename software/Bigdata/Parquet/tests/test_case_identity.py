"""Identity contract: the case is registered as Parquet, not as the Spark engine."""

from pathlib import Path

CASE_DIR = Path(__file__).resolve().parents[1]
REPO = CASE_DIR.parents[2]
NAME = "Parquet"


def test_case_identity_is_parquet() -> None:
    assert CASE_DIR.name == NAME
    assert (CASE_DIR / "case.yaml").read_text(encoding="utf-8").splitlines()[0] == f"name: {NAME}"
    readme = (CASE_DIR / "README.md").read_text(encoding="utf-8")
    assert readme.splitlines()[0].startswith(f"# {NAME} ")
    assert "Parquet_test.sh" in readme
    assert "spark_test.sh" not in readme
    registry = (REPO / "config/categories.yaml").read_text(encoding="utf-8")
    assert any(line.strip() == f"- {NAME}" for line in registry.splitlines())
    for workflow in (
        "performance-test.yml",
        "performance-test-blue.yml",
        "development-performance-test.yml",
    ):
        text = (REPO / ".github/workflows" / workflow).read_text(encoding="utf-8")
        assert any(line.strip() == f"- {NAME}" for line in text.splitlines())
    parser = (CASE_DIR / "scripts/results/parse_benchmark.py").read_text(encoding="utf-8")
    assert f'"software": "{NAME}"' in parser
