# {{ project_name }}

{{ description }}

- **Owner:** {{ owner }}{% if pi_or_group %} ({{ pi_or_group }}){% endif %}

- **Data sensitivity:** {{ data_sensitivity }}
- **Raw data:** `source_data/{{ project_slug }}/` (read-only landing zone, not versioned here)
- **Data type(s):** {{ (data_type | map('replace', '-', ' ') | list | join(', ')) if data_type else '_none noted_' }}{% if data_type_other %} (other: {{ data_type_other }}){% endif %}
- **Reference data used:** {{ uses_reference_data if uses_reference_data else '_none noted — update PROJECT.yml if that changes_' }}
{% if init_git %}- **Version control:** git{% else %}- **Version control:** none (not initialized — run `git init` here if you change your mind){% endif %}
{% if init_dvc %}- **Data versioning:** DVC{% if dvc_remote_url %} (remote: `{{ dvc_remote_url }}`){% else %} (no remote set yet — `dvc remote add -d storage <url>`){% endif %}{% endif %}
- **Backup (Amanda):** {{ 'yes' if backup else 'no' }} — see `PROJECT.yml`; actual inclusion is driven by `scripts/sync-amanda-excludes.sh` at the `/data` root

See `PROJECT.yml` for the full machine-readable manifest.

## Layout
{% set extra_mod = [(data_type_other.strip() | lower | replace(' ', '-') | replace('_', '-'))] if ('other' in data_type and data_type_other.strip()) else [] %}
{% set mods = (data_type | reject('equalto', 'other') | list) + extra_mod %}
{% if mods %}
One folder per modality, each with a two-stage pipeline skeleton:

```
{% for m in mods %}{{ m }}/
  01_preprocessing/  scripts/  notebooks/  output/  environment/  README.md
  02_quality_control/  README.md
  README.md
{% endfor %}environment/   shared environment / dependency files (requirements.txt, environment.yml, ...)
```

Corresponding raw-data folders were also created under
`source_data/{{ project_slug }}/` (one per modality: `raw/`, `processed/`,
`metadata_table`, `README.md`).
{% else %}
No modality scaffold was requested at bootstrap time — this project starts
as just this README and `PROJECT.yml`. Re-run the bootstrap tool with a
comma-separated `modalities` answer (e.g. `scRNA-seq, spatial`) to add the
per-modality `01_preprocessing/ + 02_quality_control/` skeleton on both
`source_data/{{ project_slug }}/` and `analysis_data/{{ project_slug }}/`,
or just create folders by hand — nothing here enforces a specific layout.
{% endif %}
