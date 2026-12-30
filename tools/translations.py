
 #!/usr/bin/env python3
"""Extract, validate, and package the widget's gettext translations."""

import argparse
import ast
import gettext
import json
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

METADATA_CONTEXTS = {"Name": "widget picker name", "Description": "widget picker description"}
LOCALE_PATTERN = re.compile(r"[a-z]{2,3}(?:_[A-Z]{2})?(?:@[a-zA-Z0-9_-]+)?")
TOKEN_PATTERN = re.compile(r"\{(?:number|current|next)\}")
HOUR_TOKEN_PATTERN = re.compile(r"\{(?:current|next)\}")


def locate_project(start):
    """Find a KDE package and its project root from metadata.json and contents/."""
    for root in (start, *start.parents):
        candidates = []
        if (root / "metadata.json").is_file() and (root / "contents").is_dir():
            candidates.append(root)
        if root.is_dir():
            candidates.extend(
                child for child in root.iterdir()
                if child.is_dir()
                and (child / "metadata.json").is_file()
                and (child / "contents").is_dir()
            )
        if len(candidates) > 1:
            raise ValueError(f"multiple KDE packages found under {root}")
        if candidates:
            return root, candidates[0], candidates[0] / "metadata.json"
    raise ValueError(f"could not find KDE package metadata from {start}")


ROOT, PACKAGE, METADATA_PATH = locate_project(Path(__file__).resolve().parent)
TRANSLATIONS = ROOT / "translations"
TEMPLATE = TRANSLATIONS / "template.pot"
STRING_PROVIDER = PACKAGE / "contents" / "ui" / "Strings.qml"


def run(*args, **kwargs):
    subprocess.run(args, check=True, **kwargs)


def metadata():
    return json.loads(METADATA_PATH.read_text(encoding="utf-8"))


def extract(output):
    plugin = metadata()["KPlugin"]
    with tempfile.TemporaryDirectory(prefix="gettext-extract-") as directory:
        fake_source = Path(directory) / "metadata.cpp"
        lines = [
            f'i18nc({json.dumps(context)}, {json.dumps(plugin[key], ensure_ascii=False)});'
            for key, context in METADATA_CONTEXTS.items()
        ]
        fake_source.write_text("\n".join(lines) + "\n", encoding="utf-8")
        sources = sorted(
            path for path in (PACKAGE / "contents").rglob("*")
            if path.suffix in (".qml", ".js")
        )
        arguments = [
            "xgettext", "--language=C++", "--from-code=UTF-8",
            "--keyword=i18nc:1c,2", "--keyword=i18ncp:1c,2,3",
            "--add-comments=i18n", "--add-location=file",
            f"--package-name={plugin['Name']}",
            f"--package-version={plugin['Version']}",
        ]
        if plugin.get("BugReportUrl"):
            arguments.append(f"--msgid-bugs-address={plugin['BugReportUrl']}")
        arguments.extend([
            "-o", str(output), *(str(path.relative_to(ROOT)) for path in sources),
            str(fake_source),
        ])
        run(
            *arguments, cwd=ROOT,
        )
    text = output.read_text(encoding="utf-8")
    text = text.replace(str(fake_source), METADATA_PATH.relative_to(ROOT).as_posix())
    text = re.sub(r'"POT-Creation-Date: [^"]*\\n"\n', "", text)
    text = text.replace("charset=CHARSET", "charset=UTF-8")
    output.write_text(text, encoding="utf-8")


def read_po(path):
    """Read singular entries, retaining fuzzy flags; msgfmt validates PO syntax."""
    entries = {}
    entry = {}
    field = None
    fuzzy = False

    def finish():
        if "msgctxt" in entry and "msgid" in entry:
            entries[(entry["msgctxt"], entry["msgid"])] = (
                entry.get("msgstr", ""), fuzzy
            )

    for line in path.read_text(encoding="utf-8").splitlines() + [""]:
        if not line:
            finish()
            entry = {}
            field = None
            fuzzy = False
        elif line.startswith("#,"):
            fuzzy |= "fuzzy" in {flag.strip() for flag in line[2:].split(",")}
        elif line.startswith("#"):
            continue
        elif line.startswith(("msgctxt ", "msgid ", "msgstr ")):
            field, value = line.split(" ", 1)
            entry[field] = ast.literal_eval(value)
        elif line.startswith('"') and field:
            entry[field] += ast.literal_eval(line)
        else:
            field = None
    return entries


def validate_catalog(path, template_entries):
    with tempfile.TemporaryDirectory(prefix="gettext-catalog-") as directory:
        compiled = Path(directory) / "catalog.mo"
        run("msgfmt", "--check", "-o", str(compiled), str(path))

    entries = read_po(path)
    for (context, source), (value, fuzzy) in entries.items():
        if value and not fuzzy:
            placeholders = r"(?<!%)%[1-9][0-9]*"
            if sorted(re.findall(placeholders, source)) != sorted(re.findall(placeholders, value)):
                raise ValueError(f"{path.name}: incorrect placeholders in {context}")
    clock = {key for key in template_entries if key[0].startswith("clock ")}
    translated = {
        key: entries[key][0] for key in clock
        if key in entries and entries[key][0] and not entries[key][1]
    }
    if translated and len(translated) != len(clock):
        missing = sorted(key[0] for key in clock - translated.keys())
        raise ValueError(f"{path.name}: incomplete clock translation: {', '.join(missing)}")
    for (context, _), value in translated.items():
        stripped = TOKEN_PATTERN.sub("", value)
        if "{" in stripped or "}" in stripped:
            raise ValueError(f"{path.name}: invalid token in {context}")
        if context in (
            "clock hour singular", "clock hour plural",
            "clock minute singular", "clock minute plural",
        ):
            if value.count("{number}") != 1 or HOUR_TOKEN_PATTERN.search(value):
                raise ValueError(f"{path.name}: invalid unit token in {context}")
        elif context.startswith("clock template "):
            if not HOUR_TOKEN_PATTERN.search(value):
                raise ValueError(f"{path.name}: missing hour token in {context}")
            needs_number = context in ("clock template after", "clock template before")
            if ("{number}" in value) != needs_number:
                raise ValueError(f"{path.name}: invalid number token in {context}")
            if context == "clock template exact hour" and (
                "{next}" in value or "{current}" not in value
            ):
                raise ValueError(f"{path.name}: exact hour must use only {{current}}")
        elif TOKEN_PATTERN.search(value):
            raise ValueError(f"{path.name}: clock word contains a token in {context}")


def catalogs():
    for path in sorted(TRANSLATIONS.glob("*.po")):
        if not LOCALE_PATTERN.fullmatch(path.stem):
            raise ValueError(f"invalid locale filename: {path.name}")
        yield path


def check_source(source):
    text = source.read_text(encoding="utf-8")
    if re.search(
        r"\b(?:i18n|i18np|i18nd|i18ndp|i18ndc|i18ndcp|qsTr|qsTrId|qsTranslate)\s*\(",
        text,
    ):
        raise ValueError(f"{source}: use contextual Ki18n calls")
    if source != STRING_PROVIDER and re.search(r"\bi18n(?:c|cp)\s*\(", text):
        raise ValueError(f"{source}: put contextual Ki18n calls in Strings.qml")


def check():
    for source in (PACKAGE / "contents").rglob("*"):
        if source.suffix in (".qml", ".js"):
            check_source(source)
    with tempfile.TemporaryDirectory(prefix="gettext-check-") as directory:
        fresh = Path(directory) / "template.pot"
        extract(fresh)
        if not TEMPLATE.exists() or TEMPLATE.read_bytes() != fresh.read_bytes():
            raise ValueError("translation template is out of date; run translations.py update")
    template_entries = read_po(TEMPLATE)
    for path in catalogs():
        validate_catalog(path, template_entries)


def update():
    TRANSLATIONS.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="gettext-update-") as directory:
        fresh = Path(directory) / "template.pot"
        extract(fresh)
        TEMPLATE.write_bytes(fresh.read_bytes())
    for path in catalogs():
        run("msgmerge", "--update", "--backup=none", "--no-fuzzy-matching",
            "--no-wrap", str(path), str(TEMPLATE))


def build(output=None):
    check()
    data = metadata()
    plugin = data["KPlugin"]
    domain = "plasma_applet_" + plugin["Id"]
    if output is None:
        output = ROOT / "build" / f"{plugin['Id']}.plasmoid"
    with tempfile.TemporaryDirectory(prefix="gettext-build-") as directory:
        temporary = Path(directory)
        translations = {}
        for path in catalogs():
            compiled = temporary / (path.stem + ".mo")
            run("msgfmt", "--check", "-o", str(compiled), str(path))
            with compiled.open("rb") as source:
                catalog = gettext.GNUTranslations(source)
            for key, context in METADATA_CONTEXTS.items():
                english = plugin[key]
                translated = catalog.pgettext(context, english)
                if translated != english:
                    plugin[f"{key}[{path.stem}]"] = translated
            translations[path.stem] = compiled.read_bytes()

        output = output.resolve()
        output.parent.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED) as archive:
            archive.writestr("metadata.json", json.dumps(data, ensure_ascii=False, indent=4) + "\n")
            for path in sorted((PACKAGE / "contents").rglob("*")):
                if path.is_file() and "locale" != path.relative_to(PACKAGE / "contents").parts[0]:
                    archive.write(path, path.relative_to(PACKAGE).as_posix())
            for locale, contents in translations.items():
                archive.writestr(f"contents/locale/{locale}/LC_MESSAGES/{domain}.mo", contents)
    print(f"Built {output}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)
    subparsers.add_parser("update", help="refresh the template and merge existing catalogs")
    subparsers.add_parser("check", help="validate the template and all catalogs")
    build_parser = subparsers.add_parser("build", help="build a translated plasmoid archive")
    build_parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    try:
        if args.command == "update":
            update()
        elif args.command == "check":
            check()
        else:
            build(args.output)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"translations: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
