#!/usr/bin/env bash

# List standalone image contexts. With a base commit, limit the list to changed
# contexts and images that copy files from a changed base image.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
base=${1:---all}
if [[ "$base" != --all ]]; then
    base=$(git merge-base "$base" HEAD)
fi

changed() {
    [[ "$base" == --all ]] || ! git diff --quiet "$base" HEAD -- "$1"
}

for context in assessment_module_manager modules/*/* playground; do
    dockerfile="$context/Dockerfile"
    [[ -f "$dockerfile" ]] || continue

    if changed docker-compose.yml || changed .github/scripts/athena_images-to-build.sh ||
        changed .github/workflows/athena_build-and-push-docker.yml || changed "$context" ||
        { changed athena && grep -Eq '^COPY --from=athena[[:space:]]' "$dockerfile"; } ||
        { changed llm_core && grep -Eq '^COPY --from=llm_core[[:space:]]' "$dockerfile"; }; then
        printf '%s\n' "$context"
    fi
done
