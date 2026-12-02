#!/usr/bin/env bash

PROJECT_ROOT="$(cd $(dirname "$BASH_SOURCE[0]") && cd .. && pwd)" &> /dev/null

# MotherDuck builds mirror the upstream @duckdb/duckdb-wasm version they are
# based on, plus -md.<n> for the n-th MotherDuck build on top of it:
#   upstream 1.33.1-dev127.0 (duckdb/duckdb-wasm 8963e7ae) -> 1.33.1-dev127.0-md.1
# Moving to a new upstream base: set its version and restart at md.1.
# Republishing changes on the same base: bump md.<n>, since npm rejects a
# version that was published before.
MD_NPM_VERSION="1.33.1-dev127.0-md.1"
echo "VERSION=${MD_NPM_VERSION}"

for PKG in ${PROJECT_ROOT}/packages/* ; do
	cd ${PKG}
	npm version "${MD_NPM_VERSION}"
done

cd ${PROJECT_ROOT}
node ${PROJECT_ROOT}/scripts/sync_versions.mjs
