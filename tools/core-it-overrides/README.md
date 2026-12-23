# Italian overrides for GeoNetwork core UI strings

**These are workarounds for gaps in GeoNetwork core, not RNDT strings.**
They belong in core's Italian translation (managed on Transifex) and should
be removed from here as soon as core has them.

GeoNetwork 4.4 ships an incomplete Italian UI: many entries of
`web-ui/src/main/resources/catalog/locales/it-*.json` still hold the
English text, so an Italian catalogue shows labels like "Discover data",
"Vertical extent" or "Featured searches". The RNDT plugin overrides the
strings of the **search page** (`search`), the **record view** (`v4`), the
**metadata editor** (`editor`) and the strings shared by every page
(`core`); the admin console (`admin`) is left as core has it. It does so
through a core hook: GeoNetwork merges
`META-INF/catalog/locales/<lang>-schema-<schema>.json`, found on the
classpath, into the `search`, `editor` and `admin` translation packs, after
core's own JSON files. The file shipped in the plugin jar is
`src/main/resources/META-INF/catalog/locales/it-schema-iso19139.rndt.json`.
It applies to the whole UI, not only to RNDT records.

Not covered, because the hook cannot reach them: the role and date-type
labels ("Distributor", "Point of contact", "Creation"). The UI takes them
from the codelists of core's iso19115-3.2018 schema, which has no Italian
files, and they are applied after the schema JSON. Only GeoNetwork's
database translations (Admin console, languages) or a core fix change them.

## Files

- `overrides.json`: the source, by core file. Each entry keeps the core
  English it replaces: `{"v4": {"dataPreview": {"en": "Discover data", "it": "..."}}}`.
  `_missing` holds keys that no core locale file defines (the UI shows the
  bare key, e.g. the `Comments` tab of the home page).
  A few entries correct an Italian text core already has, rather than an
  English one; they also keep core's current Italian, as `it_core`
  (`needHelp`: "Bisogno di aiuto" → "Serve aiuto?"). They too should go to
  core's translation.
- `core_it_overrides.py`:
  - `build` writes the flat file for the jar from `overrides.json`;
  - `check <core-geonetwork checkout>` lists the overrides core has
    translated since, those whose English (or, for corrections, Italian)
    changed, and those core removed.

Run `check` when moving the plugin to a new GeoNetwork version, and drop
what core now translates:

```bash
python3 tools/core-it-overrides/core_it_overrides.py check ../core-geonetwork
python3 tools/core-it-overrides/core_it_overrides.py build
```
