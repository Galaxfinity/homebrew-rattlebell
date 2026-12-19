#!/usr/bin/env bash
# Points Formula/rattlebell.rb at a release of rattlebell on npm.
#
#   scripts/update-formula.sh                   the latest release, unless the formula holds it or a newer one
#   scripts/update-formula.sh 1.2.3             the release 1.2.3
#   scripts/update-formula.sh 1.2.3 <sha256>    the release 1.2.3, and fail unless its tarball has this SHA-256
#
# Prints version, sha256, and changed as key=value lines, the format of $GITHUB_OUTPUT; all else goes to stderr.
# Needs curl, jq, openssl, and shasum.
set -euo pipefail

package=rattlebell
registry=https://registry.npmjs.org
formula="$(cd "$(dirname "$0")/.." && pwd)/Formula/$package.rb"

version="${1:-}"
expected_sha256="${2:-}"

report() {
  printf 'version=%s\nsha256=%s\nchanged=%s\n' "$1" "$2" "$3"
}

current_version="$(sed -n 's|^  url ".*/'"$package"'-\(.*\)\.tgz"$|\1|p' "$formula")"
current_sha256="$(sed -n 's|^  sha256 "\(.*\)"$|\1|p' "$formula")"

if [[ -z "$version" ]]; then
  version="$(curl --fail --silent --show-error --location "$registry/$package/latest" | jq --raw-output .version)"
  # A prerelease, such as 1.2.3-beta.1, never reaches the tap by itself.
  if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "The latest version on npm, $version, is not a release: nothing to do." >&2
    report "$current_version" "$current_sha256" false
    exit 0
  fi
  # Nor does an older release, should the tag latest of npm ever move back.
  newest="$(printf '%s\n%s\n' "$current_version" "$version" | sort --version-sort | tail -n 1)"
  if [[ "$newest" == "$current_version" ]]; then
    echo "The formula holds $current_version, npm has $version: nothing to do." >&2
    report "$current_version" "$current_sha256" false
    exit 0
  fi
elif [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Not a release version of the form 1.2.3: $version" >&2
  exit 1
fi

url="$registry/$package/-/$package-$version.tgz"
manifest="$(curl --fail --silent --show-error --location "$registry/$package/$version")"

# Homebrew reads the version from the URL, so the registry has to serve the tarball under exactly this one.
if [[ "$(jq --raw-output .dist.tarball <<<"$manifest")" != "$url" ]]; then
  echo "npm does not serve $package $version from $url" >&2
  exit 1
fi

tarball="$(mktemp)"
rewritten="$(mktemp)"
trap 'rm -f "$tarball" "$rewritten"' EXIT
curl --fail --silent --show-error --location --output "$tarball" "$url"

# The tarball has to be the one the registry recorded at the publish.
integrity="sha512-$(openssl dgst -sha512 -binary "$tarball" | openssl base64 -A)"
if [[ "$integrity" != "$(jq --raw-output .dist.integrity <<<"$manifest")" ]]; then
  echo "The tarball of $package $version does not match the integrity npm records for it." >&2
  exit 1
fi

sha256="$(shasum -a 256 "$tarball" | cut -d ' ' -f 1)"
if [[ -n "$expected_sha256" && "$sha256" != "$expected_sha256" ]]; then
  echo "The tarball of $package $version has the SHA-256 $sha256, not $expected_sha256." >&2
  exit 1
fi

sed -e 's|^  url ".*"$|  url "'"$url"'"|' -e 's|^  sha256 ".*"$|  sha256 "'"$sha256"'"|' "$formula" >"$rewritten"

# A formula whose two lines changed their form would pass through unchanged, and silently.
if ! grep --quiet --fixed-strings "  url \"$url\"" "$rewritten" ||
  ! grep --quiet --fixed-strings "  sha256 \"$sha256\"" "$rewritten"; then
  echo "Found no url line or no sha256 line to rewrite in $formula" >&2
  exit 1
fi

if cmp -s "$rewritten" "$formula"; then
  echo "The formula holds $package $version already." >&2
  report "$version" "$sha256" false
else
  cat "$rewritten" >"$formula"
  echo "The formula now holds $package $version." >&2
  report "$version" "$sha256" true
fi
