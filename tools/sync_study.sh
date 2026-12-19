#!/usr/bin/env bash
# Single source of truth: /home/hugo/hermenegese (desktop repo).
# This script mirrors lib/ and assets/ into the online study/ tree so
# every web build uses exactly the desktop code. The only online-only
# content is runtime data (the API.Bible catalog NAA/ARC/NASB20, gated
# by `browserStudy` in shared code), plus study_compression.dart and
# corpora/LXX-3.2.zip, which live only in study/ and are preserved.
#
# Safety: if study/lib/ carries an edit that is neither in the desktop
# working tree nor in desktop HEAD, the sync aborts instead of
# silently overwriting it. Move such edits to the desktop tree first.
set -euo pipefail

DESK=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
STUDY="${HERMENEGESE_STUDY:-/home/hugo/hermenegese online/study}"

if [[ ! -d $STUDY/lib ]]; then
    printf 'sync_study: study tree not found at %s (skipping)\n' "$STUDY" >&2
    exit 0
fi

# --- Divergence guard (study-only edits must not be clobbered) ---
diverged=()
while IFS= read -r -d '' file; do
    rel=${file#"$STUDY"/}
    [[ $rel == lib/study_compression.dart ]] && continue
    # Online-only by design: bundled LXX archive and the web-edition
    # wording of the sources file.
    [[ $rel == assets/corpora/LXX-3.2.zip ]] && continue
    [[ $rel == assets/corpora/SOURCES.md ]] && continue
    desk_file="$DESK/$rel"
    if [[ ! -f $desk_file ]]; then
        diverged+=("$rel (only in study)")
        continue
    fi
    if cmp -s "$desk_file" "$file"; then
        continue
    fi
    # Desk working tree differs from study: fine if desk is ahead of
    # HEAD (uncommitted desktop work). If desk matches HEAD, study
    # carries a divergent edit.
    if git -C "$DESK" cat-file -e "HEAD:$rel" 2>/dev/null &&
        git -C "$DESK" show "HEAD:$rel" | cmp -s - "$desk_file"; then
        diverged+=("$rel")
    fi
done < <(find "$STUDY/lib" "$STUDY/assets" -type f -print0 2>/dev/null)

if (( ${#diverged[@]} )); then
    printf 'sync_study: divergent study files (move edits to desktop first):\n' >&2
    printf '  %s\n' "${diverged[@]}" >&2
    exit 1
fi

# --- Mirror desktop -> study ---
rsync -a --delete \
    --exclude='study_compression.dart' \
    --exclude='greek_parcing.dart' \
    --exclude='greek_parsing_backup*.dart' \
    "$DESK/lib/" "$STUDY/lib/"

rsync -a --delete \
    --exclude='corpora/LXX-3.2.zip' \
    --exclude='corpora/SOURCES.md' \
    "$DESK/assets/" "$STUDY/assets/"

cp -- "$DESK/pubspec.yaml" "$STUDY/pubspec.yaml"
cp -- "$DESK/pubspec.lock" "$STUDY/pubspec.lock" 2>/dev/null || true

git -C "$DESK" rev-parse HEAD > "$STUDY/.upstream-revision" 2>/dev/null || true
printf 'sync_study: study/ synced from %s (%s)\n' "$DESK" \
    "$(git -C "$DESK" rev-parse --short HEAD 2>/dev/null || echo '?')"
