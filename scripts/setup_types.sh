#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

rm -rf .types/wow-api
mkdir -p .types

git clone --depth 1 --filter=blob:none --sparse https://github.com/Ketho/vscode-wow-api.git .types/wow-api
git -C .types/wow-api sparse-checkout set Annotations
rm -rf .types/wow-api/.git

rm -rf .types/wow-api/Annotations/FrameXML
git clone --depth 1 --branch forever --single-branch https://github.com/NumyAddon/FramexmlAnnotations.git .types/wow-api/Annotations/FrameXML
rm -rf .types/wow-api/Annotations/FrameXML/.git
