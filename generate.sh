#!/usr/bin/env bash
#
# Render every template in templates/ with the colors from palette.toml.
#
#   templates/<path>.tpl  ->  <path>
#
# e.g. templates/omarchy/theme/foot.ini.tpl -> omarchy/theme/foot.ini
#
# Placeholders: {{ name }} -> #rrggbb, {{ name_strip }} -> rrggbb,
# {{ name_rgb }} -> r,g,b, {{ name_ansi }} -> r;g;b (for ANSI 38;2;r;g;b),
# where name is a key in palette.toml.
# A placeholder with no matching key is an error, and nothing is written.
#
# Usage: ./generate.sh [output-dir]
#   output-dir   write the rendered tree there instead of into the repo
#                (check.sh uses this to see whether the repo is up to date)

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${1:-$REPO}"
TEMPLATES="$REPO/templates"

# Read `name = "#rrggbb"` lines from palette.toml.
declare -A COLORS
while IFS= read -r line; do
  if [[ $line =~ ^[[:space:]]*([A-Za-z0-9_]+)[[:space:]]*=[[:space:]]*\"#([0-9A-Fa-f]{6})\" ]]; then
    COLORS[${BASH_REMATCH[1]}]="${BASH_REMATCH[2],,}"
  fi
done <"$REPO/palette.toml"

(( ${#COLORS[@]} > 0 )) || { echo "generate.sh: no colors found in palette.toml" >&2; exit 1; }

# One sed script covering the four forms of every color.
sed_script="$(mktemp)"
trap 'rm -f "$sed_script"' EXIT
for name in "${!COLORS[@]}"; do
  hex="${COLORS[$name]}"
  r=$((16#${hex:0:2})) g=$((16#${hex:2:2})) b=$((16#${hex:4:2}))
  printf 's|{{ %s }}|#%s|g\ns|{{ %s_strip }}|%s|g\ns|{{ %s_rgb }}|%s|g\ns|{{ %s_ansi }}|%s|g\n' \
    "$name" "$hex" "$name" "$hex" "$name" "$r,$g,$b" "$name" "$r;$g;$b" >>"$sed_script"
done

# Render everything first, then write, so a bad template leaves no
# half-updated tree behind.
declare -A RENDERED
status=0
while IFS= read -r -d '' tpl; do
  rel="${tpl#"$TEMPLATES"/}"
  rel="${rel%.tpl}"
  rendered="$(sed -f "$sed_script" "$tpl"; printf x)"
  rendered="${rendered%x}"
  if leftover="$(grep -o '{{[^}]*}}' <<<"$rendered" | sort -u | tr '\n' ' ')" && [[ -n $leftover ]]; then
    echo "generate.sh: templates/$rel.tpl: unknown placeholder(s): $leftover" >&2
    status=1
  fi
  RENDERED[$rel]="$rendered"
done < <(find "$TEMPLATES" -type f -name '*.tpl' -print0 | sort -z)

(( status == 0 )) || exit "$status"

for rel in "${!RENDERED[@]}"; do
  mkdir -p "$(dirname "$OUT/$rel")"
  printf '%s' "${RENDERED[$rel]}" >"$OUT/$rel"
done

[[ $OUT == "$REPO" ]] && printf '%s\n' "${!RENDERED[@]}" | sort | sed 's/^/wrote   /'
exit 0
