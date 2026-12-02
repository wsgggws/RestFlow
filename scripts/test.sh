#!/bin/bash
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"
# This executable harness works with Command Line Tools, which do not ship XCTest.
swift build --product RestFlowChecks
BIN_PATH="$(swift build --show-bin-path)"
codesign --force --sign - "$BIN_PATH/RestFlowChecks"
codesign --verify --strict "$BIN_PATH/RestFlowChecks"
"$BIN_PATH/RestFlowChecks"
