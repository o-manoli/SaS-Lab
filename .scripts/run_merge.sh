#!/usr/bin/env bash
# Builds the Docker image (if needed) and runs the merge with your lab report first.
# Usage: ./run_merge.sh REPORT.pdf [SAFETY_LAB_DIR] [extra merge options, e.g. -f]
#   REPORT.pdf       your filled-in lab sheet (placed first in the merged PDF)
#   SAFETY_LAB_DIR   folder containing Project00_Backup ... Project05_Reload (default: .)
# Output: <SAFETY_LAB_DIR>/Lab_Report_Complete.pdf
set -euo pipefail
export MSYS_NO_PATHCONV=1   # Git Bash on Windows: don't mangle /data paths

IMAGE=labmerge
HERE=$(cd "$(dirname "$0")" && pwd)

[ $# -ge 1 ] || { sed -n '2,6p' "$0"; exit 2; }
REPORT=$1; ROOT=${2:-.}; shift $(( $# >= 2 ? 2 : 1 ))

command -v docker >/dev/null || { echo "Docker is not installed or not in PATH."; exit 2; }
docker info >/dev/null 2>&1 || { echo "Docker daemon is not running."; exit 2; }
[ -f "$REPORT" ] || { echo "Report not found: $REPORT"; exit 2; }
[ -d "$ROOT" ]   || { echo "Directory not found: $ROOT"; exit 2; }

REPORT_ABS=$(cd "$(dirname "$REPORT")" && pwd)/$(basename "$REPORT")
ROOT_ABS=$(cd "$ROOT" && pwd)

# Build once (re-runs are cached and fast)
docker build -q -t "$IMAGE" "$HERE" >/dev/null

# Check first, so a missing file is reported before anything is merged
if ! "$HERE/check_files.sh" "$ROOT_ABS"; then
  echo
  echo "Some files are missing. Fix them, or re-run with -f at the end to merge anyway:"
  echo "  ./run_merge.sh \"$REPORT\" \"$ROOT\" -f"
  case " $* " in *" -f "*) echo "(-f given, continuing)";; *) exit 1;; esac
fi

docker run --rm \
  -v "$ROOT_ABS":/data \
  -v "$REPORT_ABS":/report/report.pdf:ro \
  "$IMAGE" -r /report/report.pdf "$@" /data

echo "Result: $ROOT_ABS/Lab_Report_Complete.pdf"
