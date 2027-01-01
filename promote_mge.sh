#!/usr/bin/env bash
set -euo pipefail

# --- Configuration ---
# Update DRIVE_SRC if your Google Drive mount path differs
DRIVE_SRC="/Users/tdidio/Library/CloudStorage/GoogleDrive-labarca752@gmail.com/My Drive/ModelRailRoad/MGE_Operations_PDFs"
DEST_DIR="mge/pdfs"

if [[ -z "${DRIVE_SRC}" || ! -d "${DRIVE_SRC}" ]]; then
  echo "Error: Could not find MGE_Operations_PDFs in ~/Library/CloudStorage."
  echo "Set DRIVE_SRC manually at the top of this script."
  exit 1
fi

echo "Source:      ${DRIVE_SRC}"
echo "Destination: ${DEST_DIR}"

mkdir -p "${DEST_DIR}"

# Copy all PDFs and webp map from Drive to mge/pdfs/
# --update skips unchanged files; remove --delete if you keep extra files in mge/pdfs/
rsync -av --include='*.pdf' --include='*.webp' --exclude='*' "${DRIVE_SRC}/" "${DEST_DIR}/"

# Rename MG&E_Map.webp -> MGE_Map.webp if present (safer for URLs)
if [[ -f "${DEST_DIR}/MG&E_Map.webp" ]]; then
  mv -f "${DEST_DIR}/MG&E_Map.webp" "${DEST_DIR}/MGE_Map.webp"
fi

# Show what changed
echo ""
git status --short "${DEST_DIR}"

# Optional: commit & push to trigger DigitalOcean App Platform deploy
read -r -p "Commit and push these changes to origin main? [y/N] " REPLY
if [[ "${REPLY}" =~ ^[Yy]$ ]]; then
  git add .
  git commit -m "Promote MG&E PDFs ($(date '+%Y-%m-%d'))"
  git push origin main
  echo "Pushed! DigitalOcean App Platform will redeploy shortly."
else
  echo "Files copied locally. Run git add/commit/push when ready."
fi
