#!/bin/bash
set -euo pipefail
[[ $# -ge 2 ]] || { echo "Usage: $0 BINARY ARCH [ARCH...]" >&2; exit 1; }
BINARY="$1"
shift
# -archs works with both Apple's classic lipo and newer LLVM-based versions.
ACTUAL_ARCHS="$(lipo -archs "$BINARY")"
for REQUIRED_ARCH in "$@"; do
    case " $ACTUAL_ARCHS " in
        *" $REQUIRED_ARCH "*) ;;
        *) echo "Missing $REQUIRED_ARCH in $BINARY (found: $ACTUAL_ARCHS)" >&2; exit 1 ;;
    esac
done
