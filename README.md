# Lab storage project bootstrap (Copier template)

Scaffolds a new project into the group's `/data` storage layout:

- **team project** → creates both `source_data/<slug>/` (raw, read-only landing
  zone) and `analysis_data/<slug>/` (your working project, optionally git +
  DVC)
- **personal / exploratory** → creates `home/<you>/<slug>/` only, nothing on
  shared storage

Git and DVC are both optional and independent of each other. Git is
recommended but never required; DVC can be initialized with `--no-scm` if
git is off.

## One-time setup (per user)

```bash
pip install --user copier          # or: pipx install copier
```

## Bootstrap a new project

Run this from `/data` (i.e. the parent of `source_data/`, `analysis_data/`,
`home/`, etc.) — the template writes into that tree:

```bash
cd /data
copier copy --trust gh:<your-org>/<this-template-repo> .
```

(`--trust` is required because the template runs a couple of housekeeping
tasks after copying: `git init`/`git commit`, and `dvc init` if you asked
for it. Read `copier.yml` before trusting any template you didn't write
yourself — that's the point of the flag.)

You'll be asked:

| Question | Notes |
|---|---|
| project type | `team` (source_data + analysis_data) or `personal` (home/) |
| project name | human-readable |
| project slug | auto-derived, lowercase-hyphenated folder name |
| owner | your username, matches your `home/<user>` folder |
| PI / group | team projects only |
| description | one-liner, ends up in the README and manifest |
| data sensitivity | public / internal / patient-related — team projects only |
| reference data used | free text note, purely documentation |
| data type(s) | multi-select from common omics/imaging types (below) — also drives the modality scaffold, see below. Blank = minimal project |
| init git | default yes |
| init DVC | default no |
| DVC remote URL | only if DVC is on; can be set later too |
| backup | should Amanda pick this up? default yes for team, no for personal |

Data type choices offered (pick any that apply, or "other" + free text):
scRNA-seq/snRNA-seq, spatial transcriptomics (Visium/Xenium/MERFISH/CosMx),
scATAC-seq, bulk RNA-seq, WGS/WES, long-read sequencing (ONT/PacBio),
proteomics (mass spec), flow cytometry/CyTOF, DNA methylation
(bisulfite/EM-seq), Hi-C/chromatin conformation, whole-slide histology
(H&E/IHC), multiplex imaging (CODEX/PhenoCycler/Xenium/MERFISH imaging),
confocal/light-sheet microscopy, MRI/CT/PET (DICOM), cryo-EM.

## What you get

Every project (team or personal) gets:
- `README.md` — human-readable, filled in from your answers
- `PROJECT.yml` — the same info as structured YAML, so it's greppable /
  scriptable across the whole `/data` tree later (e.g. to build an index of
  what's out there, or to check who owns what and how sensitive it is)
- `notebooks/`, `scripts/` (+ `results/`, `env/` for team projects)
- `.gitignore` tuned for the folder

Team projects additionally get `source_data/<slug>/` as a documented,
untouched landing zone for raw/incoming files, kept separate from
`analysis_data/<slug>/` (which is what you'd actually put under git/DVC).

## Modality scaffold

There's no separate "modalities" question — the `data_type` multi-select
*is* the modality list. By default (nothing selected) a project is just
`README.md` + `PROJECT.yml`. Pick one or more data types and each one
becomes a modality folder:

```
source_data/<slug>/<data-type-slug>/
  raw/            untouched incoming files
  processed/      scripts/  logs/  output/
  metadata_table  sample/metadata table for this modality
  README.md

analysis_data/<slug>/<data-type-slug>/
  01_preprocessing/  scripts/  notebooks/  output/  environment/  README.md
  02_quality_control/  README.md
  README.md

analysis_data/<slug>/environment/   (shared, project-wide)
```

The folder name is the slug from the `data_type` choices (e.g.
`spatial-transcriptomics`, `scrna-seq`). If you pick "Other / not listed"
and fill in `data_type_other`, that free text is slugified into its own
modality folder too (`data_type_other` isn't itself a modality slug, so
"other" alone contributes nothing — you need the free-text answer for it
to produce a folder).

`02_quality_control/` only gets a README by default — add scripts/,
notebooks/, output/, environment/ under it by hand if you want the same
sub-structure as 01_preprocessing; that wasn't specified precisely enough
in the source layout to assume it automatically.

Because Copier can't loop a single templated path over an arbitrary-length
answer, this part isn't done via path templating like the rest of the
template — it's a shell loop in `_tasks` that runs before `git init`, so
the modality tree is present in the very first commit.

## Are you even in the right directory?

The very first thing the bootstrap does — before creating anything for your
specific project — is check whether this looks like the root of the shared
`/data` storage at all. It looks for whichever of `source_data/`,
`analysis_data/`, `reference_data/`, `public_data/`, `home/` your current
project run doesn't itself create (e.g. for a team project, it checks for
`reference_data/`, `public_data/`, `home/`, since `source_data/` and
`analysis_data/` are about to be created regardless).

If none of those exist, it prints a warning **in red** and asks you to
confirm before doing anything else:

```
WARNING: none of source_data/, analysis_data/, reference_data/,
public_data/, home/ exist in /some/random/dir.
This does NOT look like the root of the shared data storage.
Continue anyway and create the project (and the standard skeleton) here? [y/N]
```

- **Anything other than y/yes** aborts: it removes the project files that
  had just been written (`source_data/<slug>/`, `analysis_data/<slug>/`, or
  `home/<owner>/<slug>/` depending on project type) and exits with an
  error — so a wrong-directory run doesn't leave anything behind.
- **y/yes** creates the full standard skeleton (all five top-level folders,
  including the nested `reference_data/genomes/`, `reference_data/
  databases/`, `reference_data/models/{classification,deconvolution,
  segmentation,llm}/`) and continues normally.
- If there's no interactive terminal to answer from (e.g. a script running
  with stdin redirected from `/dev/null`), the read gets nothing and it
  takes the safe path — abort and clean up — rather than silently creating
  structure somewhere unexpected.

Note the cleanup only undoes what *this run* just created — it can't
un-write anything from a previous run, and it doesn't touch pre-existing
files if you happened to run it in a directory that already had unrelated
content.

## Backup (Amanda)

Each project's `PROJECT.yml` gets a `backup: true|false` flag, and — if
`true` — an empty `.backup` file (gitignored everywhere by default). That
file is **not** an Amanda-native mechanism; it's a plain log file meant for
whatever wraps `amdump` on your side to append one line to per successful
run, so a project directory itself shows its own backup history at a
glance. Amanda never writes to it on its own.

Actual inclusion/exclusion in Amanda works differently, because of how
Amanda is structured:

- Amanda backs up whole **disklist entries (DLEs)** — configured
  server-side in `disklist`/`amanda.conf`, typically one DLE per top-level
  directory (e.g. `/data/analysis_data` as one DLE, `/data/source_data` as
  another, plus one per `home/<user>`). Amanda has no concept of "scan this
  tree and figure out what changed" beyond that DLE boundary.
- What it *does* support at the DLE level is a single **exclude list**
  file, read from the root of that DLE, in GNU-tar `--exclude-from` format
  (paths relative to the DLE root, starting with `./`) — configured via
  `exclude list ".amanda.excludes"` in the dumptype (see `amanda.conf(5)`).

So the practical mapping is: one exclude file per DLE root
(`analysis_data/.amanda.excludes`, `source_data/.amanda.excludes`,
`home/<user>/.amanda.excludes`), each listing the immediate subfolders to
skip, e.g. `./some-project`. `scripts/sync-amanda-excludes.sh` regenerates
those files by scanning every `PROJECT.yml` under `/data` for `backup:
false` — run it from `/data` (by hand, or from cron before each `amdump`):

```bash
scripts/sync-amanda-excludes.sh /data
```

On the Amanda server side, that just means each relevant dumptype needs:

```
define dumptype lab-standard {
    ...
    exclude list ".amanda.excludes"
}
```

That's a one-time config change on whoever administers Amanda; this repo
only owns keeping the exclude files themselves current.

## Updating projects later (why Copier over Cookiecutter)

Cookiecutter is fire-and-forget: once a project is generated, there's no
supported way to pull in template improvements. Copier tracks which
template + version + answers were used to generate a project, so later you
can run:

```bash
cd analysis_data/<slug>
copier update --trust
```

...to pull in structural changes made to this template (e.g. if the group
decides to add a `manuscripts/` folder to every project, or tighten the
`.gitignore`) into projects that already exist, via a 3-way merge instead of
manual copy-paste.

## Files in this repo

```
copier.yml           <- questions + validators + post-gen tasks
                         starts with `_subdirectory: template`, which tells
                         Copier "the actual template content lives one
                         folder down" — see below.
template/
  {% if project_type == 'team' %}source_data{% endif %}/{{ project_slug }}/...
  {% if project_type == 'team' %}analysis_data{% endif %}/{{ project_slug }}/...
  {% if project_type == 'personal' %}home{% endif %}/{% if project_type == 'personal' %}{{ owner }}{% endif %}/{{ project_slug }}/...
scripts/
  sync-amanda-excludes.sh   <- admin tool, run at the /data root, not per-project
```

The `{% if ... %}` folder names are Copier's way of conditionally including
whole subtrees — a segment that renders to an empty string is skipped
entirely, which is how one template produces either the team layout or the
personal layout depending on your answer.

`copier.yml` sits at the repo root (not inside `template/`) specifically so
that `scripts/` and this `README.md` are *not* part of what gets copied
into a new project — only whatever `_subdirectory` points at is. Without
that split, running Copier against the repo root would copy `scripts/` and
this file verbatim into every new project, which isn't what you want.

## Distributing this to the group — no local clone needed

Push this repo to wherever the group can reach it (internal GitLab/GitHub
works, so does a plain path on shared storage). People then run Copier
straight against that source — Copier fetches it internally (into its own
cache, not a folder you manage), so nobody needs to `git clone` it
themselves first:

```bash
cd /data
copier copy --trust gh:<org>/<repo> .          # GitHub shorthand
# or
copier copy --trust https://gitlab.example.org/group/lab-project-template.git .
# or, from a local/shared-storage path, also without any manual clone step:
copier copy --trust /data/reference_data/templates/lab-project-template .
```

Two things worth knowing about how that fetch behaves:
- Copier does its own shallow git checkout under the hood into a local
  cache directory it manages (not visible as a normal clone in your working
  directory) — that's expected and not something to clean up by hand.
- By default it checks out the latest git tag on the repo (sorted as a
  version number), not necessarily the tip of the default branch. Tag
  releases (`git tag v1.1.0 && git push --tags`) if you want people to get
  a specific, reproducible version; use `--vcs-ref=HEAD` (or a branch/commit)
  to always get the latest, untagged state instead.
