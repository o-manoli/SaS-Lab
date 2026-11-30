#!/usr/bin/env bash
# Checks that all 23 required PDFs from section 5.5.3 exist (and are non-empty).
# Usage: ./check_files.sh [ROOT_DIR]     (ROOT_DIR = your Safety_Lab folder, default: .)
# Exit code: 0 = all present, 1 = something missing
ROOT=${1:-.}
[ -d "$ROOT" ] || { echo "Directory not found: $ROOT"; exit 2; }

FILES=(
  Project00_Backup/PATH1_Previous_Text.PDF
  Project00_Backup/PATH1_Previous_Graphic.PDF
  Project00_Backup/PATH2_Previous_Config.PDF
  Project01_Default/PATH1_Default_Text.PDF
  Project01_Default/PATH1_Default_Graphic.PDF
  Project01_Default/PATH2_Default_Config_NonVal.PDF
  Project01_Default/PATH2_Default_Config.PDF
  Project02_NewApp/PATH1_NewApp_Text.PDF
  Project02_NewApp/PATH1_NewApp_Graphic.PDF
  Project02_NewApp/PATH2_NewApp_Config.PDF
  Project03_AddDev/PATH1_AddDev_Text.PDF
  Project03_AddDev/PATH1_AddDev_Graphic.PDF
  Project03_AddDev/PATH2_AddDev_Config.PDF
  Project04_EnhApp/PATH1_EnhApp_2_Text.PDF
  Project04_EnhApp/PATH1_EnhApp_2_Graphic.PDF
  Project04_EnhApp/PATH2_EnhApp_2_Config.PDF
  Project04_EnhApp/PATH1_EnhApp_3_Text.PDF
  Project04_EnhApp/PATH1_EnhApp_3_Graphic.PDF
  Project04_EnhApp/PATH2_EnhApp_3_Config.PDF
  Project04_EnhApp/PATH1_EnhApp_4_Text.PDF
  Project04_EnhApp/PATH1_EnhApp_4_Graphic.PDF
  Project04_EnhApp/PATH2_EnhApp_4_Config.PDF
  Project05_Reload/PATH2_Reload_Config.PDF
)

ok=0; missing=0
for rel in "${FILES[@]}"; do
  f=$(find "$ROOT/$(dirname "$rel")" -maxdepth 1 -type f -iname "$(basename "$rel")" 2>/dev/null | head -n1)
  if [ -n "$f" ] && [ -s "$f" ]; then
    printf '[ OK ]  %s\n' "$rel"; ok=$((ok+1))
  elif [ -n "$f" ]; then
    printf '[EMPTY] %s\n' "$rel"; missing=$((missing+1))
  else
    printf '[MISS]  %s\n' "$rel"; missing=$((missing+1))
  fi
done

echo "----------------------------------------"
echo "Present: $ok / ${#FILES[@]}   Missing/empty: $missing"
[ $missing -eq 0 ] && { echo "All files are there."; exit 0; } || exit 1
