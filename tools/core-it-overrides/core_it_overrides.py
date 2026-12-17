#!/usr/bin/env python3
"""Italian overrides for GeoNetwork core UI strings, shipped by the RNDT plugin.

These are NOT RNDT strings. GeoNetwork 4.4 core ships an incomplete Italian
UI translation: many entries of web-ui catalog/locales/it-*.json still hold
the English text. Until core is translated (on Transifex), the RNDT plugin
overrides them through the core hook that merges
META-INF/catalog/locales/<lang>-schema-<schema>.json from the classpath into
the search, editor and admin translation packs.

Source of truth: overrides.json in this folder, by core file:
    {"search": {"key": {"en": "<core English>", "it": "<Italian>"}}, ...}
An entry with "it_core" corrects an Italian text core already has (kept
there to notice when core changes it). "_missing" holds keys that no core
locale file defines (the UI shows the bare key).

Commands:
    build   write the flat file packaged in the plugin jar
    check   compare with a GeoNetwork checkout: overrides that core has
            translated since (drop them), English that changed (review the
            Italian), keys core no longer has (drop them)
"""
import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SOURCE = HERE / "overrides.json"
TARGET = (HERE.parent.parent / "src/main/resources/META-INF/catalog/locales"
          / "it-schema-iso19139.rndt.json")
LOCALES = "web-ui/src/main/resources/catalog/locales"


def load_source():
    with open(SOURCE, encoding="utf-8") as f:
        return json.load(f)


def build(_args):
    flat = {}
    for core_file, entries in load_source().items():
        for key, entry in entries.items():
            if key in flat:
                sys.exit(f"duplicate key {key} ({core_file})")
            # sortByCombo.html puts these labels inside a single-quoted
            # Angular expression: a quote or backslash breaks it
            if key.startswith("sortBy-") and ("'" in entry["it"] or "\\" in entry["it"]):
                sys.exit(f"{key}: no ' or \\ allowed in sortBy- labels")
            flat[key] = entry["it"]
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    with open(TARGET, "w", encoding="utf-8") as f:
        json.dump(dict(sorted(flat.items())), f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"{len(flat)} keys written to {TARGET}")


def same_text(a, b):
    """Equal but for spacing, case and a trailing colon: core's Italian is
    sometimes the English with a space less ("Created:" for "Created: ")."""
    def norm(s):
        return " ".join(str(s).split()).lower().rstrip(":")
    return norm(a) == norm(b)


def check(args):
    locales = Path(args.geonetwork) / LOCALES
    if not locales.is_dir():
        sys.exit(f"not a GeoNetwork checkout: {locales} missing")
    problems = 0
    for core_file, entries in load_source().items():
        if core_file == "_missing":
            defined = set()
            for en_file in locales.glob("en-*.json"):
                defined |= set(json.load(open(en_file, encoding="utf-8")))
            for key in entries:
                if key in defined:
                    problems += 1
                    print(f"_missing/{key}: now defined by core, check it-*.json")
            continue
        en = json.load(open(locales / f"en-{core_file}.json", encoding="utf-8"))
        it = json.load(open(locales / f"it-{core_file}.json", encoding="utf-8"))
        for key, entry in entries.items():
            if key not in en:
                problems += 1
                print(f"{core_file}/{key}: removed from core, drop it")
            elif en[key] != entry["en"]:
                problems += 1
                print(f"{core_file}/{key}: English changed to {en[key]!r}, review")
            elif "it_core" in entry:
                # Correction of an Italian text core already has
                if it.get(key) != entry["it_core"]:
                    problems += 1
                    print(f"{core_file}/{key}: core Italian changed to {it.get(key)!r}, review")
            elif key in it and not same_text(it[key], en[key]):
                problems += 1
                print(f"{core_file}/{key}: translated in core as {it[key]!r}, drop it")
    # Some labels are looked up again as keys (data-translate on a translated
    # facet label or message): an Italian value must not be a key itself
    all_keys = set()
    for en_file in locales.glob("*-*.json"):
        all_keys |= set(json.load(open(en_file, encoding="utf-8")))
    for core_file, entries in load_source().items():
        for key, entry in entries.items():
            if entry["it"] in all_keys:
                problems += 1
                print(f"{core_file}/{key}: Italian value {entry['it']!r} is also a translation key")
    print(f"{problems} override(s) to review" if problems else "all overrides still needed")
    return 1 if problems else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("build").set_defaults(func=build)
    p = sub.add_parser("check")
    p.add_argument("geonetwork", help="path of a core-geonetwork checkout")
    p.set_defaults(func=check)
    args = parser.parse_args()
    sys.exit(args.func(args) or 0)


if __name__ == "__main__":
    main()
