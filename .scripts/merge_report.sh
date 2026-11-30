#!/usr/bin/env bash
# Collects the 23 required attachments (lab sheet, section 5.5.3), checks that
# all of them exist, stamps "ProjectXX_Name/FILE.PDF" top-right on each page
# and merges them (optionally behind your lab report) into one PDF.
#
# Usage: merge_report.sh [-r report.pdf] [-o output.pdf] [-f] [-d] [ROOT_DIR]
#   ROOT_DIR  Safety_Lab folder (default: current dir, in Docker: /data)
#   -r FILE   your scanned/filled lab report; placed first in the merged PDF
#   -o FILE   output name (default: ROOT_DIR/Lab_Report_Complete.pdf)
#   -f        force: continue even if files are missing (they are skipped)
#   -d        dry run: only check which files exist
set -uo pipefail

REPORT=""; OUT=""; FORCE=0; DRY=0
while getopts "r:o:fdh" opt; do
  case $opt in
    r) REPORT=$OPTARG ;; o) OUT=$OPTARG ;; f) FORCE=1 ;; d) DRY=1 ;;
    *) sed -n '2,12p' "$0"; exit 0 ;;
  esac
done
shift $((OPTIND-1))
ROOT=${1:-.}
ROOT=$(cd "$ROOT" && pwd) || { echo "Root dir not found"; exit 2; }
[ -z "$OUT" ] && OUT="$ROOT/Lab_Report_Complete.pdf"
HERE=$(cd "$(dirname "$0")" && pwd)

# Required files, relative to ROOT, in the order of section 5.5.3
FILES=(
  # Task 1
  Project00_Backup/PATH1_Previous_Text.PDF
  Project00_Backup/PATH1_Previous_Graphic.PDF
  Project00_Backup/PATH2_Previous_Config.PDF
  Project01_Default/PATH1_Default_Text.PDF
  Project01_Default/PATH1_Default_Graphic.PDF
  Project01_Default/PATH2_Default_Config_NonVal.PDF
  Project01_Default/PATH2_Default_Config.PDF
  # Task 2
  Project02_NewApp/PATH1_NewApp_Text.PDF
  Project02_NewApp/PATH1_NewApp_Graphic.PDF
  Project02_NewApp/PATH2_NewApp_Config.PDF
  # Task 3
  Project03_AddDev/PATH1_AddDev_Text.PDF
  Project03_AddDev/PATH1_AddDev_Graphic.PDF
  Project03_AddDev/PATH2_AddDev_Config.PDF
  # Task 4
  Project04_EnhApp/PATH1_EnhApp_2_Text.PDF
  Project04_EnhApp/PATH1_EnhApp_2_Graphic.PDF
  Project04_EnhApp/PATH2_EnhApp_2_Config.PDF
  Project04_EnhApp/PATH1_EnhApp_3_Text.PDF
  Project04_EnhApp/PATH1_EnhApp_3_Graphic.PDF
  Project04_EnhApp/PATH2_EnhApp_3_Config.PDF
  Project04_EnhApp/PATH1_EnhApp_4_Text.PDF
  Project04_EnhApp/PATH1_EnhApp_4_Graphic.PDF
  Project04_EnhApp/PATH2_EnhApp_4_Config.PDF
  # Task 5
  Project05_Reload/PATH2_Reload_Config.PDF
)

# Case-insensitive lookup (.PDF / .pdf, different capitalisation on Windows)
find_ci() {
  local dir base found
  dir=$(dirname "$1"); base=$(basename "$1")
  found=$(find "$ROOT/$dir" -maxdepth 1 -type f -iname "$base" 2>/dev/null | head -n1)
  printf '%s' "$found"
}

declare -A PATHS
MISSING=(); FOUND=0
echo "Checking ${#FILES[@]} required files in: $ROOT"
for rel in "${FILES[@]}"; do
  p=$(find_ci "$rel")
  if [ -n "$p" ] && [ -s "$p" ]; then
    PATHS[$rel]=$p; FOUND=$((FOUND+1)); printf '  [ OK ] %s\n' "$rel"
  else
    MISSING+=("$rel");                  printf '  [MISS] %s\n' "$rel"
  fi
done
echo "Found $FOUND / ${#FILES[@]}"

if [ ${#MISSING[@]} -gt 0 ]; then
  echo; echo "Missing files:"; printf '  - %s\n' "${MISSING[@]}"
  if [ $FORCE -eq 0 ]; then
    echo "Aborting. Fix the files or re-run with -f to merge what exists."; exit 1
  fi
  echo "Continuing because of -f (missing files are skipped)."
fi
[ $DRY -eq 1 ] && { echo "Dry run finished."; exit 0; }

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
LIST=()
i=0
for rel in "${FILES[@]}"; do
  [ -n "${PATHS[$rel]:-}" ] || continue
  i=$((i+1))
  stamped=$(printf '%s/%02d.pdf' "$TMP" "$i")
  # label uses the *specified* relative path, with forward slash
  if ! python3 "$HERE/stamp_pdf.py" "${PATHS[$rel]}" "$stamped" "$rel"; then
    echo "Stamping failed for $rel"; exit 3
  fi
  LIST+=("$stamped")
done

ARGS=()
if [ -n "$REPORT" ]; then
  [ -f "$REPORT" ] || { echo "Report not found: $REPORT"; exit 2; }
  ARGS+=("$(cd "$(dirname "$REPORT")" && pwd)/$(basename "$REPORT")")
fi
ARGS+=("${LIST[@]}")

qpdf --empty --pages "${ARGS[@]}" -- "$OUT" || { echo "qpdf merge failed"; exit 4; }

# Bookmarks (outline): one per attachment, so you can jump to each file
OFFSET=0
[ -n "$REPORT" ] && OFFSET=$(qpdf --show-npages "$REPORT")
BM=()
n=0
for rel in "${FILES[@]}"; do
  [ -n "${PATHS[$rel]:-}" ] || continue
  n=$((n+1))
  BM+=("$rel|$OFFSET")
  OFFSET=$((OFFSET + $(qpdf --show-npages "${LIST[$((n-1))]}")))
done
python3 - "$OUT" "${BM[@]}" <<'PY'
import sys
from pypdf import PdfWriter
out, items = sys.argv[1], sys.argv[2:]
w = PdfWriter(clone_from=out)
for it in items:
    title, page = it.rsplit("|", 1)
    w.add_outline_item(title=title, page_number=int(page))
w.write(out)
PY

echo; echo "Done: $OUT ($(qpdf --show-npages "$OUT") pages)"
