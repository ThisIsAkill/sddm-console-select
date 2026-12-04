#!/bin/bash
# tools/shot.sh <seconds> "<script>" [w h outs] — preview.sh with a time limit, errors only.
t=$1; shift
CS_TIMEOUT=$t "$(dirname "$0")/preview.sh" "$@" 2>&1 | grep -v -E 'Reading from|Loading theme|Loading file|Adding view|atspi|qt.qpa.services|High-DPI|SIGTERM|no receivers' | cut -c1-300 | head -${CS_LINES:-25}
