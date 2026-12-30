import csv
import importlib.util
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"


def load(name):
    spec = importlib.util.spec_from_file_location(name, SCRIPTS / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


prepare_import = load("prepare_import")
prepare_driver = load("prepare")


def test_composite_person_to_vendor_columns(tmp_path):
    source = tmp_path / "person_0_0.csv"
    source.write_text(
        "id|firstName|lastName|gender|birthday|creationDate|locationIP|browserUsed|language|email\n"
        '42|Jane|"Smith"|female|0|1234|127.0.0.1|Browser|en;fr|a@x;b@x\n',
        encoding="utf-8",
    )
    target = tmp_path / "person_final.csv"
    prepare_import.convert_table(source, target)
    with target.open(newline="") as stream:
        assert next(csv.reader(stream, delimiter="|")) == [
            "42", "Jane", '"Smith"', "female", "1970-01-01", "1970-01-01T00:00:01.234",
            "127.0.0.1", "Browser", "42", "a@x,b@x", "42", "en,fr",
        ]


def test_creator_join_uses_ids(tmp_path):
    vertices = tmp_path / "post.csv"
    vertices.write_text("5|first post\n33|second post\n")
    authors = tmp_path / "post_hasCreator_person.csv"
    authors.write_text("33|7\n5|11\n")
    output = tmp_path / "post_hasCreator_person_new.csv"
    prepare_import.merge_creator(vertices, authors, output)
    assert output.read_text().splitlines() == ["33|7|33|second post", "5|11|5|first post"]


def test_driver_frequencies_come_only_from_sf10(tmp_path):
    template = tmp_path / "vendor.properties"
    template.write_text(
        "ldbc.snb.interactive.update_interleave=4477\nldbc.snb.interactive.LdbcQuery1_freq=26\n"
        + "".join(f"vendor.operation{i}_enable=true\n" for i in range(29))
    )
    frequency = tmp_path / "sf10.properties"
    frequency.write_text("ldbc.snb.interactive.update_interleave=466\nldbc.snb.interactive.LdbcQuery1_freq=11\n")
    private = tmp_path / "private"
    private.mkdir()
    (private / "password").write_text("example")
    destination = tmp_path / "benchmark.properties"
    prepare_driver.properties(template, frequency, tmp_path, destination, "sf10-r1", "0.56")
    output = destination.read_text()
    assert output.count("ldbc.snb.interactive.update_interleave=") == 1
    assert "ldbc.snb.interactive.update_interleave=466" in output
    assert output.count("LdbcQuery1_freq=") == 1
    assert "LdbcQuery1_freq=11" in output
    assert output.count("_enable=true") == 29
    assert "endpoint=bolt:" not in output
    assert "endpoint=nebula-db:9669" in output
    assert destination.stat().st_mode & 0o777 == 0o600
