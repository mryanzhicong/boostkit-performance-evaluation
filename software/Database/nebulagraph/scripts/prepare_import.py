#!/usr/bin/env python3
"""Map official SNB LongDateFormatter inputs to the vendor connector's importer schema."""
import argparse
import csv
from datetime import datetime, timezone
from itertools import zip_longest
import os
from pathlib import Path
import re
import subprocess


def timestamps(row, names):
    for column, name in enumerate(names):
        if name in {"creationDate", "joinDate", "birthday"} and row[column]:
            value = row[column]
            if re.fullmatch(r"-?\d+", value):
                dt = datetime.fromtimestamp(int(value) / 1000, timezone.utc)
                row[column] = dt.date().isoformat() if name == "birthday" else dt.isoformat(timespec="milliseconds")[:-6]
            elif name != "birthday":
                row[column] = datetime.fromisoformat(value).replace(tzinfo=None).isoformat(timespec="milliseconds")
    return row


def rows(source):
    # Hadoop's pipe-delimited files have a header and literal double quotes.
    return csv.reader(source, delimiter="|", quoting=csv.QUOTE_NONE)


def convert_table(source, destination):
    with source.open(newline="", encoding="utf-8") as input_file, destination.open("w", newline="", encoding="utf-8") as output_file:
        reader = rows(input_file)
        header = next(reader)
        writer = csv.writer(output_file, delimiter="|", lineterminator="\n")
        for row in reader:
            if len(row) != len(header):
                raise ValueError(f"{source.name}: expected {len(header)} fields, got {len(row)} on line {reader.line_num}")
            timestamps(row, header)
            if destination.name == "person_final.csv":
                if header[-2:] != ["language", "email"]:
                    raise ValueError("expected embedded language and email columns in person CSV")
                row = row[:8] + [row[0], row[9].replace(";", ","), row[0], row[8].replace(";", ",")]
            writer.writerow(row)


def merge_creator(vertices, authors, output):
    def sorted_table(path):
        sorted_path = path.with_suffix(".sorted")
        subprocess.run(["sort", "-s", "-t", "|", "-k1,1", "--output", sorted_path, path],
                       env={**os.environ, "LC_ALL": "C"}, check=True)
        return sorted_path

    # Datagen's vertex and author streams need not share record order.
    vertex_sorted = sorted_table(vertices)
    author_sorted = sorted_table(authors)
    with vertex_sorted.open(newline="", encoding="utf-8") as v, author_sorted.open(newline="", encoding="utf-8") as a, output.open("w", newline="", encoding="utf-8") as out:
        writer = csv.writer(out, delimiter="|", lineterminator="\n")
        reader_v, reader_a = csv.reader(v, delimiter="|"), csv.reader(a, delimiter="|")
        for vertex, author in zip_longest(reader_v, reader_a):
            if vertex is None or author is None or vertex[0] != author[0] or len(author) != 2:
                raise ValueError(f"{vertices.name}: message IDs differ from creator CSV")
            writer.writerow(author + vertex)
    vertex_sorted.unlink()
    author_sorted.unlink()
    authors.unlink()


def schema(template):
    text = template.read_text(encoding="utf-8")
    match = re.search(r"^    commands: \|\n(.*?)^    afterPeriod:", text, re.M | re.S)
    if match is None:
        raise ValueError("vendor schema section changed")
    statements = [line.strip() for line in match[1].splitlines() if line.strip()]
    if len(statements) != 31 or not statements[0].startswith("CREATE SPACE"):
        raise ValueError("expected 31 vendor schema commands")
    statements[0] = statements[0].replace("REPLICA_FACTOR =3", "REPLICA_FACTOR =1")
    return "\n".join(statements).replace("{{space_name}}", "snb_sf10")


def prepare(source, destination, template, output, password):
    options = template.read_text(encoding="utf-8")
    paths = re.findall(r"^  - path: {{data_folder}}/(social_network/[^\s]+)", options, re.M)
    if len(paths) != 31 or len(set(paths)) != 31:
        raise ValueError("expected 31 input mappings in the vendor template")
    for item in paths:
        target = destination / item
        target.parent.mkdir(parents=True, exist_ok=True)
        name = target.stem
        if name.endswith("_new"):
            continue
        if name == "person_final":
            name = "person"
        convert_table(source / target.parent.name / f"{name}_0_0.csv", target)
    for kind in ("post", "comment"):
        directory = destination / "social_network/dynamic"
        creator = f"{kind}_hasCreator_person"
        authors = directory / f"{creator}.csv"
        convert_table(source / "dynamic" / f"{creator}_0_0.csv", authors)
        merge_creator(directory / f"{kind}.csv", authors, directory / f"{creator}_new.csv")

    # The launcher applies the DDL separately and waits for it before importing.
    options, count = re.subn(r"^  postStart:\n.*?^logPath:", "logPath:", options, flags=re.M | re.S)
    if count != 1 or not re.fullmatch(r"[0-9a-f]{24}", password):
        raise ValueError("unexpected importer template or invalid password")
    options = options.replace("{{space_name}}", "snb_sf10").replace("{{graph_addresses}}", "nebula-db:9669")
    options = options.replace("{{data_folder}}", str(destination)).replace("password: nebula", f'password: "{password}"')
    options = options.replace("./err/", f"{destination.parent}/import-errors/")
    with open(output, "x", opener=lambda path, flags: os.open(path, flags, 0o600)) as stream:
        stream.write(options)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    schema_command = commands.add_parser("schema")
    schema_command.add_argument("template", type=Path)
    prepare_command = commands.add_parser("prepare")
    for argument in ("source", "destination", "template", "output", "password_file"):
        prepare_command.add_argument(argument, type=Path)
    args = parser.parse_args()
    if args.command == "schema":
        print(schema(args.template))
    else:
        prepare(args.source, args.destination, args.template, args.output, args.password_file.read_text().strip())
