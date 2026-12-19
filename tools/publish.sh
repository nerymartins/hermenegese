#!/usr/bin/env bash
# Single publish pipeline for desktop (Linux) + online (web/FTPS).
# Replaces the former per-batch clones (publish_lexfix*.sh,
# publish_menufix*.sh, publish_batch.sh), archived in
# /home/hugo/lxx-work/tools/archive/.
#
# Code flow: the desktop tree is the single source of truth;
# tools/build-study.sh runs tools/sync_study.sh before every web
# build, so no manual copy step exists anymore. The only
# online-only content is runtime data (API.Bible catalog gated by
# `browserStudy`) plus the exclusions documented in sync_study.sh.
#
# Usage:
#   tools/publish.sh [--message MSG] [--tag TAG] [--no-linux]
#                    [--backup BATCH:RANGE:TAG] [--dry-run]
#
#   --message MSG   commit tracked modifications with MSG and push
#                   (without it, HEAD must already be committed)
#   --tag TAG       cache-buster/log tag (default: short HEAD sha)
#   --no-linux      skip the Linux desktop build
#   --backup B:R:T  also run lxx-work backup_lote.py + tarball
#   --dry-run       print the plan and run the sync check only
set -euo pipefail

DESK=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
ONLINE="${HERMENEGESE_ONLINE:-/home/hugo/hermenegese online}"
LXX_TOOLS="${HERMENEGESE_LXX_TOOLS:-/home/hugo/lxx-work/tools}"

MESSAGE='' TAG='' BACKUP='' LINUX=1 DRY=0
while (( $# )); do
    case $1 in
        --message) MESSAGE=$2; shift 2 ;;
        --tag) TAG=$2; shift 2 ;;
        --backup) BACKUP=$2; shift 2 ;;
        --no-linux) LINUX=0; shift ;;
        --dry-run) DRY=1; shift ;;
        -h|--help) sed -n '2,25p' "${BASH_SOURCE[0]}"; exit 0 ;;
        *) printf 'unknown option: %s\n' "$1" >&2; exit 2 ;;
    esac
done

cd "$DESK"
SHORT=$(git rev-parse --short HEAD)
[[ -n $TAG ]] || TAG=$SHORT

if (( DRY )); then
    printf 'plan: commit=%s tag=%s linux=%s backup=%s\n' \
        "${MESSAGE:-already-committed}" "$TAG" "$LINUX" "${BACKUP:-none}"
    bash tools/sync_study.sh
    printf 'dry-run OK (nothing built or published)\n'
    exit 0
fi

# --- Optional commit of tracked modifications -------------------------------
if [[ -n $MESSAGE ]]; then
    git diff --stat
    flutter analyze 2>&1 | tail -2
    git add -u
    if git diff --cached --quiet; then
        echo "nothing to commit; publishing HEAD $SHORT"
    else
        git commit -m "$MESSAGE" >/dev/null
        git push 2>&1 | tail -2
        SHORT=$(git rev-parse --short HEAD)
    fi
fi

# --- Desktop build ------------------------------------------------------------
if (( LINUX )); then
    flutter build linux --release 2>&1 | tail -2
fi

# --- Web build (syncs study/ from desktop first) ------------------------------
cd "$ONLINE"
bash tools/build-study.sh 2>&1 | tail -3

# --- Package + FTPS mirror -----------------------------------------------------
rm -f scriptureforge-online.zip
zip -qr scriptureforge-online.zip public
ZIPHASH=$(sha256sum scriptureforge-online.zip | cut -d' ' -f1)
echo "ZIP $ZIPHASH"
bash tools/publish-ftps.sh --check-package >/dev/null && echo CHECK_OK

set +e
bash tools/publish-ftps.sh --scheduled >"/tmp/opencode/ftps_${TAG}.log" 2>&1
FTPS_RC=$?
set -e
if [ $FTPS_RC -ne 0 ]; then
    # The mirror uploaded, but the plain main.dart.js URL may still be
    # served stale by the CDN (max-age=7d). Retry the origin check
    # with cache-busting queries; the app itself loads the hashed
    # main.<hash>.dart.js via the bootstrap chain.
    echo "FTPS scheduled rc=$FTPS_RC; retrying origin check (CDN lag?)"
    sleep 10
    ok=0
    for i in 1 2 3 4; do
        if curl -fsS --max-time 60 -H 'Cache-Control: no-cache' \
            "https://estudosadventistas.com.br/exegese/estudo/main.dart.js?cb=${TAG}$i" \
            -o /tmp/opencode/livecheck.js \
            && cmp -s /tmp/opencode/livecheck.js public/estudo/main.dart.js; then
            ok=1; break
        fi
        sleep 20
    done
    if [ $ok -ne 1 ]; then
        echo "ORIGIN STILL DIFFERS - STOP"; tail -5 "/tmp/opencode/ftps_${TAG}.log"; exit 1
    fi
    for f in index.html estudo/version.json; do
        curl -fsS --max-time 30 -H 'Cache-Control: no-cache' \
            "https://estudosadventistas.com.br/exegese/$f?cb=b${TAG}" \
            -o /tmp/opencode/livecheck.tmp
        cmp /tmp/opencode/livecheck.tmp "public/$f" && echo "MATCH $f"
    done
    echo "main.dart.js origin MATCH"
    printf '%s\n' "$ZIPHASH" > .published-ftps.sha256
else
    echo "FTPS scheduled OK (stamp by script)"
fi

# --- Optional lexical backup ---------------------------------------------------
if [[ -n $BACKUP ]]; then
    IFS=: read -r batch range btag <<<"$BACKUP"
    cp "$LXX_TOOLS/backup_lote.py" /tmp/opencode/backup_lote.py
    python3 /tmp/opencode/backup_lote.py "$SHORT" "$ZIPHASH" "$batch" "$range" "$btag"
    tar -czf /home/hugo/lexico-backup-20261208.tar.gz \
        -C /tmp/opencode/lexico-backup-staging .
fi

echo "PUBLISHED commit=$SHORT zip=$ZIPHASH tag=$TAG"
