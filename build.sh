#!/usr/bin/env bash
set -euo pipefail
MACHIN="${MACHIN:-machin}"
"$MACHIN" encode pb.src > pb.mfl
"$MACHIN" build pb.mfl -o machin-protobuf
echo "built ./machin-protobuf"
