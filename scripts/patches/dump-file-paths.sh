#!/bin/sh
# Dump the project-relative full paths of all important source, config and doc
# files (Kotlin, XML, SQL, scripts, docs, etc.) into one index file. File
# contents are NOT included: an AI agent reads this path list first, then opens
# only the files it needs for a specific implementation.
#
# Usage: ./scripts/patches/dump-file-paths.sh <dump-file>

set -eu

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    printf 'Usage: %s <dump-file>\n' "$0" >&2
    exit 2
fi

# The project root is two levels above this script (scripts/patches/); paths in
# the dump are relative to that root, regardless of the caller's directory.
ROOT=$(CDPATH= cd "$(dirname "$0")/../.." && pwd -P)
OUTPUT=$1
OUTPUT_DIR=$(dirname "$OUTPUT")
OUTPUT_NAME=$(basename "$OUTPUT")
mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR=$(CDPATH= cd "$OUTPUT_DIR" && pwd -P)
OUTPUT_PATH=$OUTPUT_DIR/$OUTPUT_NAME

if [ -d "$OUTPUT_PATH" ]; then
    printf 'Error: dump output is a directory: %s\n' "$OUTPUT_PATH" >&2
    exit 2
fi

TMP_LIST=$(mktemp "${TMPDIR:-/tmp}/aicode-paths.XXXXXX")
TMP_REST=$(mktemp "${TMPDIR:-/tmp}/aicode-paths-rest.XXXXXX")
trap 'rm -f "$TMP_LIST" "$TMP_REST" "$TMP_REST.new"' EXIT

# Collect every important text/source file. Generated outputs, binary assets,
# fonts, screenshots, the decompiled repo mirror and old dumps are skipped.
find "$ROOT" \
    \( -type d \( \
        -name .git -o -name .gradle -o -name .idea -o -name .kotlin \
        -o -name .claude -o -name .aicode -o -name build -o -name node_modules \
        -o -name Fonts -o -name prismalrepo -o -name screenshots \
        -o -path "$ROOT/app/src/main/res/font" \
        -o -path "$ROOT/docs-site/docs/public" \
    \) -prune \) \
    -o -type f -print | sed "s|^$ROOT/||" | while IFS= read -r relative; do
    [ -n "$relative" ] || continue
    [ "$ROOT/$relative" = "$OUTPUT_PATH" ] && continue
    case "$relative" in
        chat-ui-dump.txt|dump-ui.txt|*-dump.txt|dump-*.txt) continue ;;
        chatgptconvo*.md) continue ;;
        docs-site/package-lock.json) continue ;;
        .githooks/commit-msg|.gitignore|.gitattributes|gradlew|compiler/aic)
            printf '%s\n' "$relative"; continue ;;
    esac
    case "$relative" in
        *.kt|*.kts|*.java|*.xml|*.sql|*.md|*.sh|*.py|*.yml|*.yaml|*.json|*.toml|*.ts|*.js|*.mjs|*.css|*.vue|*.html|*.properties|*.pro)
            printf '%s\n' "$relative"
            ;;
    esac
done | LC_ALL=C sort -u > "$TMP_LIST"

cp "$TMP_LIST" "$TMP_REST"

{
    printf '# Project file path index (important files only)\n'
    printf '# Root: %s\n' "$ROOT"
    printf '# Generated: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z' 2>/dev/null || date)"
    printf '# Usage: read this list to find files, then open only the files you need.\n'
    printf '# Paths are relative to the project root. Contents are not included.\n'
} > "$OUTPUT_PATH"

emit_section() {
    title=$1
    pattern=$2
    matches=$(grep -E "$pattern" "$TMP_REST" || true)
    [ -n "$matches" ] || return 0
    {
        printf '\n===== %s =====\n' "$title"
        printf '%s\n' "$matches"
    } >> "$OUTPUT_PATH"
    grep -v -E "$pattern" "$TMP_REST" > "$TMP_REST.new" || true
    mv "$TMP_REST.new" "$TMP_REST"
}

# --- App entry, DI and core infrastructure ---
emit_section 'APP ENTRY, DI AND CORE' '^(app/src/main/java/com/aicode/[^/]+\.kt|app/src/main/java/com/aicode/(di|core)/)'

# --- Feature modules ---
emit_section 'ANDROID FEATURE MODULES' '^app/src/main/java/com/aicode/feature/'

# --- Tests ---
emit_section 'ANDROID TESTS' '^app/src/(test|androidTest|debug|beta)/'

# --- Android resources, manifest and assets ---
emit_section 'ANDROID RESOURCES, MANIFEST AND ASSETS' '^(app/src/main/AndroidManifest\.xml|app/src/main/res/|app/src/main/assets/)'

# --- Database schemas ---
emit_section 'DATABASE SCHEMAS' '^app/schemas/'

# --- Terminal modules ---
emit_section 'TERMINAL MODULES' '^(terminal-emulator|terminal-view)/'

# --- Compiler ---
emit_section 'COMPILER' '^compiler/'

# --- Provider data and shared data files ---
emit_section 'DATA FILES' '^data/'

# --- Build and CI configuration ---
emit_section 'BUILD AND CI CONFIG' '^(\.github/|\.githooks/|\.gitignore|\.gitattributes|gradle/|gradlew$|build\.gradle\.kts$|settings\.gradle\.kts$|gradle\.properties$|app/build\.gradle\.kts$|app/proguard-rules\.pro$)'

# --- Documentation ---
emit_section 'DOCUMENTATION' '^(CLAUDE\.md$|README[^/]*\.md$|docs/|docs-site/)'

# --- Scripts ---
emit_section 'SCRIPTS' '^scripts/'

# --- Anything else important ---
if [ -s "$TMP_REST" ]; then
    {
        printf '\n===== OTHER IMPORTANT FILES =====\n'
        cat "$TMP_REST"
    } >> "$OUTPUT_PATH"
fi

printf 'Dump created: %s (%s paths)\n' "$OUTPUT_PATH" "$(wc -l < "$TMP_LIST")"
