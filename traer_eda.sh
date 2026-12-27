#!/usr/bin/env bash
set -euo pipefail
zip=${1:?uso: ./traer_eda.sh archivo.zip}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
unzip -q "$zip" -d "$tmp"

while IFS= read -r f; do
  base=${f##*/}
  dest=$(git ls-files -- "$base" "*/$base")
  if [[ -n $dest && $dest != *$'\n'* ]]; then
    cp "$f" "$dest"
  elif [[ $base == *.sv || $base == *.svh ]]; then
    echo "Revisar a mano: $base"
  fi
done < <(find "$tmp" -type f)

git status --short
