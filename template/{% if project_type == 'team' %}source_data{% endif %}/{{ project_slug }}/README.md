# {{ project_name }} — source data

This is the **raw / incoming data landing zone** for `{{ project_slug }}`.

Rules for this folder:
- Treat everything here as **read-only / immutable** once it has landed.
  If a file was wrong, add a corrected copy — don't edit in place.
- No processing happens here. Derived/intermediate/processed data goes in
  `analysis_data/{{ project_slug }}/`, not here.
- Not tracked in git. If you need data versioning, use DVC in the
  `analysis_data/{{ project_slug }}/` folder and point it at this path.

See `analysis_data/{{ project_slug }}/PROJECT.yml` for project metadata
(owner, group, description, sensitivity classification).
{% set extra_mod = [(data_type_other.strip() | lower | replace(' ', '-') | replace('_', '-'))] if ('other' in data_type and data_type_other.strip()) else [] %}
{% set mods = (data_type | reject('equalto', 'other') | list) + extra_mod %}
{% if mods %}
## Layout

One folder per modality:

```
{% for m in mods %}{{ m }}/
  raw/            untouched incoming files
  processed/      scripts/  logs/  output/
  metadata_table  sample/metadata table for this modality
  README.md
{% endfor %}```
{% endif %}
