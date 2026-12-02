#!/usr/bin/env bash

PROJECT_ROOT="$(cd $(dirname "$BASH_SOURCE[0]") && cd .. && pwd)" &> /dev/null

# Prerelease everything else
git describe --tags --long  
export VERSION=`git describe --tags --abbrev=0 | tr -d "v"`
export DEV=`git describe --tags --long | cut -f2 -d-`
echo "VERSION=${VERSION}"
echo "DEV=${DEV}"

# Mark MotherDuck builds with -md and the branch they come from, so that two
# branches at the same commit count never publish the same version.
# A version only allows [0-9A-Za-z-] between dots: td/2.0.1 -> td-2-0-1
BRANCH="${GITHUB_REF_NAME:-$(git rev-parse --abbrev-ref HEAD)}"
BRANCH_ID=$(echo "${BRANCH}" | sed -e 's/[^0-9A-Za-z-]/-/g' -e 's/--*/-/g' -e 's/^-//' -e 's/-$//')
SUFFIX="md"
if [[ -n "${BRANCH_ID}" && "${BRANCH_ID}" != "HEAD" ]] ; then
	SUFFIX="md.${BRANCH_ID}"
fi
echo "SUFFIX=${SUFFIX}"

# Is release?
if [[ "${DEV}" = "0" ]] ; then
	for PKG in ${PROJECT_ROOT}/packages/* ; do
		cd ${PKG}
		npm version ${VERSION}
		# Mark MotherDuck builds: 1.33.0 -> 1.33.0-md.<branch>
		npm version "${VERSION}-${SUFFIX}"
	done
else
	for PKG in ${PROJECT_ROOT}/packages/* ; do
		cd ${PKG}
		npm version ${VERSION}
		npm version prerelease --preid="dev"${DEV}
		# Mark MotherDuck builds: 1.33.1-dev128.0 -> 1.33.1-dev128.0-md.<branch>
		npm version "$(node -p "require('./package.json').version")-${SUFFIX}"
	done
fi
echo "TAG=${TAG}"

cd ${PROJECT_ROOT}
node ${PROJECT_ROOT}/scripts/sync_versions.mjs
