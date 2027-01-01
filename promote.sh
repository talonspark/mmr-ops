#!/usr/bin/env bash
set -euo pipefail

LAYOUT="${1:-}"
BASE_DRIVE="/Users/tdidio/Library/CloudStorage/GoogleDrive-labarca752@gmail.com/My Drive/ModelRailRoad"

case "${LAYOUT}" in
  mge)
    DRIVE_SRC="${BASE_DRIVE}/MGE_Operations_PDFs"
    DEST_DIR="mge/pdfs"
    ;;
  obmr)
    DRIVE_SRC="${BASE_DRIVE}/OBMR_Operations_PDFs"
    DEST_DIR="obmr/pdfs"
    ;;
  future)
    DRIVE_SRC="${BASE_DRIVE}/Future_Operations_PDFs"
    DEST_DIR="future/pdfs"
    ;;
  *)
    echo "Usage: ./promote.sh [mge|obmr|future]"
    exit 1
    ;;
esac

if [[ ! -d "${DRIVE_SRC}" ]]; then
  echo "Error: Folder not found: ${DRIVE_SRC}"
  exit 1
fi

mkdir -p "${DEST_DIR}"
rsync -av --include='*.pdf' --include='*.webp' --exclude='*' "${DRIVE_SRC}/" "${DEST_DIR}/"

# Rename MG&E_Map.webp if present
if [[ "${LAYOUT}" == "mge" && -f "${DEST_DIR}/MG&E_Map.webp" ]]; then
  mv -f "${DEST_DIR}/MG&E_Map.webp" "${DEST_DIR}/MGE_Map.webp"
fi

echo ""
git status --short

read -r -p "Commit and push all changes to origin main? [y/N] " REPLY
if [[ "${REPLY}" =~ ^[Yy]$ ]]; then
  LAYOUT_UPPER="$(echo "${LAYOUT}" | tr '[:lower:]' '[:upper:]')"
  git add .
  git commit -m "Promote ${LAYOUT_UPPER} PDFs ($(date '+%Y-%m-%d'))"
  git push origin main
  echo "Pushed! DigitalOcean App Platform will redeploy shortly."
fi
