# {{ project_name }} (personal)

{{ description }}

Personal / exploratory work for {{ owner }} — not on shared storage.
If this grows into something the group should share, re-run the bootstrap
with "team project" and move things into `analysis_data/`.

{% if init_git %}Version control: git{% else %}Version control: none{% endif %}{% if init_dvc %}, DVC{% endif %}
Backup (Amanda): {{ 'yes' if backup else 'no' }}
