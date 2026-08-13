#!/usr/bin/env bash
# bootstrap.sh
#
# Entry point for bootstrapping a new project. Run this INSTEAD OF calling
# `copier copy` directly, from wherever you believe /data's root is:
#
#   curl -fsSL https://raw.githubusercontent.com/imsb-uke/copier-template/main/bootstrap.sh | bash
#
# or, if you keep a local copy of this file (e.g. on PATH):
#
#   bootstrap.sh
#
# Why this exists: Copier always asks all of its questions (project type,
# name, ...) BEFORE running anything else — there's no supported way to run
# a check earlier than that from *inside* a copier.yml. So the directory
# sanity check that used to only run as the last step (after you'd already
# answered every question) now runs here, in plain bash, before Copier is
# even invoked. copier.yml still has its own copy of the same check as a
# defensive fallback for anyone who calls `copier copy` directly instead of
# going through this script.

set -euo pipefail

TEMPLATE_URL="${TEMPLATE_URL:-https://github.com/imsb-uke/copier-template.git}"

RED='\033[1;31m'
NC='\033[0m'

found=0
for d in source_data analysis_data reference_data public_data home; do
  [ -d "$d" ] && found=1
done

if [ "$found" -eq 0 ]; then
  printf "${RED}WARNING: none of source_data/, analysis_data/, reference_data/,${NC}\n"
  printf "${RED}public_data/, home/ exist in %s.${NC}\n" "$(pwd)"
  printf "${RED}This does NOT look like the root of the shared data storage.${NC}\n"
  printf "Continue anyway and bootstrap the project (and the standard skeleton) here? [y/N] "
  read -r ans
  case "$ans" in
    y|Y|yes|YES|Yes) ;;
    *)
      echo "Aborted. Nothing was created."
      exit 1
      ;;
  esac
  mkdir -p source_data analysis_data public_data home
  mkdir -p reference_data/genomes reference_data/databases
  mkdir -p reference_data/models/classification \
           reference_data/models/deconvolution \
           reference_data/models/segmentation \
           reference_data/models/llm
fi

exec copier copy --trust "$TEMPLATE_URL" .
