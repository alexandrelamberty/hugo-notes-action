#!/bin/sh -l

set -eu

echo "[+] Action start"

if [ "$#" -ne 2 ]; then
  echo "[!] Usage: entrypoint.sh <source> <destination>" >&2
  exit 64
fi

SOURCE_DIRECTORY="${1}"
DESTINATION_DIRECTORY="${2}"

if [ ! -d "$SOURCE_DIRECTORY" ]; then
  echo "[!] Source directory does not exist: $SOURCE_DIRECTORY" >&2
  exit 65
fi

SOURCE_REALPATH=$(realpath "$SOURCE_DIRECTORY")
DEST_REALPATH=$(realpath -m "$DESTINATION_DIRECTORY")

# Avoid writing output inside the source tree to prevent recursive copies
case "$DEST_REALPATH" in
  "$SOURCE_REALPATH"/*)
    echo "[!] Destination must not be inside the source directory: $DESTINATION_DIRECTORY" >&2
    exit 66
    ;;
esac

echo " - Source directory: $SOURCE_REALPATH"
echo " - Destination directory: $DEST_REALPATH"

echo "[+] Create destination folder"
mkdir -p "$DEST_REALPATH"

echo "[+] Copy content"
NB_NOTES=0
NB_NOTES_FILE=$(mktemp)

find "$SOURCE_REALPATH" \
  \( -path "$SOURCE_REALPATH/.git" -o -path "$SOURCE_REALPATH/.github" -o -path "$SOURCE_REALPATH/.vscode" -o -path "$DEST_REALPATH" \) -prune -o \
  -type f -name "README.md" -print | while read -r FILE_NAME; do
    NOTE_DIR=$(dirname "$FILE_NAME")
    DIR_NAME=$(basename "$NOTE_DIR")

    if [ "$DIR_NAME" = "." ]; then
      echo "  - Skipping root README.md at $FILE_NAME"
      continue
    fi

    NOTE_DEST="$DEST_REALPATH/$DIR_NAME"
    echo "  - Create note: $DIR_NAME"
    echo "           from: $NOTE_DIR"

    mkdir -p "$NOTE_DEST"

    # Preserve nested assets while excluding the README itself
    rsync -a --exclude 'README.md' "$NOTE_DIR"/ "$NOTE_DEST"/

    cp "$FILE_NAME" "$NOTE_DEST/index.md"

    NB_NOTES=$((NB_NOTES + 1))
    echo "$NB_NOTES" >"$NB_NOTES_FILE"
  done

if [ -s "$NB_NOTES_FILE" ]; then
  NB_NOTES=$(cat "$NB_NOTES_FILE")
  rm "$NB_NOTES_FILE"
else
  rm "$NB_NOTES_FILE"
  echo "[!] No notes found (README.md files) under $SOURCE_REALPATH" >&2
  exit 67
fi

echo "[v] $NB_NOTES notes have been created."
