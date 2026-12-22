#!/usr/bin/env bash
# tools/notices.sh check|generate <chart directory>
#
# check:    fails if a dependency of the chart has no license recorded in licenses/dependencies.yaml
# generate: writes NOTICE.md and LICENSES/ into the chart, so that the package carries the licenses of what it embeds
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
mode="${1:?usage: notices.sh check|generate <chart directory>}"
chart="${2:?usage: notices.sh check|generate <chart directory>}"
known="${root}/licenses/dependencies.yaml"

licenses=(MIT)
rows=""
while read -r name; do
  version="$(yq ".dependencies[] | select(.name == \"${name}\") | .version" "${chart}/Chart.yaml")"
  license="$(yq ".\"${name}\".license // \"\"" "${known}")"
  if [ -z "${license}" ]; then
    echo "${chart}: the dependency ${name} has no license in licenses/dependencies.yaml" >&2
    exit 1
  fi
  [ -f "${root}/licenses/${license}.txt" ] || { echo "licenses/${license}.txt is missing" >&2; exit 1; }
  source="$(yq ".\"${name}\".source" "${known}")"
  note="$(yq ".\"${name}\".note // \"\"" "${known}")"
  licenses+=("${license}")
  rows+="| ${name} | ${version} | ${license} | <${source}> | ${note} |"$'\n'
done < <(yq '.dependencies[].name' "${chart}/Chart.yaml")

[ "${mode}" = generate ] || exit 0

mkdir -p "${chart}/LICENSES"
for license in $(printf '%s\n' "${licenses[@]}" | sort -u); do
  cp "${root}/licenses/${license}.txt" "${chart}/LICENSES/${license}.txt"
done
{
  echo "# Licenses"
  echo
  echo "$(yq '.name' "${chart}/Chart.yaml") is licensed under the MIT license (LICENSES/MIT.txt)."
  echo
  echo "It embeds the following charts unmodified, each under its own license. The text of each license is in LICENSES/."
  echo "The charts only refer to container images, they do not contain them, so the licenses of the images are not part of"
  echo "this package."
  echo
  echo "| Chart | Version | License | Source | Note |"
  echo "| --- | --- | --- | --- | --- |"
  printf '%s' "${rows}"
} > "${chart}/NOTICE.md"
