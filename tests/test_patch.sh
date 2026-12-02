#!/usr/bin/env bash

# ============================================================================
# Patch Tests
# ============================================================================
# Usage:
#   bash tests/test_patch.sh
#
# Description:
#   Verify patch.sh option parsing, component selection, and the
#   skip/install/update decision. sudo and apt-get are stubbed, so nothing is
#   installed.
# ============================================================================

set -euo pipefail

readonly REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly FIXTURE="$(mktemp -d)"
trap 'rm -rf "${FIXTURE}"' EXIT
readonly ALL="base toolchain java maven node jplag marp browser locale fonts tools vscode"

fail() {
  printf '[FAIL] %s\n' "$1" >&2
  exit 1
}

# Print "<selected>|<update-all>|<components wanting update>" for the options.
plan() {
  (
    source "${REPO_DIR}/patch.sh"
    parse_args "$@"
    local name wanted=""
    for name in $(selected_components); do
      wants_update "${name}" && wanted="${wanted} ${name}"
    done
    printf '%s|%s|%s' "$(selected_components | tr '\n' ' ' | sed 's/ $//')" \
      "${UPDATE_ALL}" "${wanted# }"
  )
}

expect_plan() {
  local name="$1" expected="$2" actual
  shift 2
  actual="$(plan "$@")"
  [ "${actual}" = "${expected}" ] || fail "${name}: got '${actual}', want '${expected}'"
  printf '[PASS] %s\n' "${name}"
}

expect_plan "default installs every component without updating" "${ALL}|false|"
expect_plan "--only narrows the run" "marp fonts|false|" --only fonts,marp
expect_plan "--only= form" "node|false|" --only=node
expect_plan "--update without list updates everything" "${ALL}|true|${ALL}" --update
expect_plan "--update LIST processes and updates only LIST" \
  "node marp|false|node marp" --update node,marp
expect_plan "--update= form" "jplag|false|jplag" --update=jplag
expect_plan "--update before another option takes no list" \
  "fonts|true|fonts" -u --only fonts
expect_plan "--only and --update LIST combine" \
  "node marp fonts|false|marp" --only node,fonts --update marp

for args in "--only nope" "--update node,nope" "--bogus" "--only"; do
  # shellcheck disable=SC2086
  if plan ${args} >/dev/null 2>&1; then
    fail "accepted invalid arguments: ${args}"
  fi
done
printf '[PASS] unknown components, options, and missing lists are rejected\n'

# Run main() with every component stubbed; log sudo calls and the actions.
run_main() {
  (
    source "${REPO_DIR}/patch.sh"
    apt-get() { return 0; }
    sudo() { printf 'SUDO %s\n' "$*"; }
    local name
    for name in ${ALL}; do
      eval "is_installed_${name}() { in_list ${name} \"\${INSTALLED}\"; }"
      eval "install_${name}() { printf 'INSTALL ${name}\n'; }"
      eval "update_${name}() { printf 'UPDATE ${name}\n'; }"
    done
    main "$@"
  )
}

out="$(INSTALLED="${ALL}" run_main)"
! grep -qE '^(INSTALL|UPDATE)|apt-get (update|upgrade)' <<<"${out}" ||
  fail "installed components were not skipped: ${out}"
printf '[PASS] installed components are skipped without touching apt\n'

out="$(INSTALLED="${ALL% vscode}" run_main --only java,vscode)"
[ "$(grep -E '^(INSTALL|UPDATE)' <<<"${out}")" = "INSTALL vscode" ] ||
  fail "only the missing component should be installed: ${out}"
printf '[PASS] only missing components are installed\n'

out="$(INSTALLED="${ALL}" run_main --update node)"
[ "$(grep -E '^(INSTALL|UPDATE)' <<<"${out}")" = "UPDATE node" ] ||
  fail "selective update: ${out}"
! grep -q 'apt-get upgrade' <<<"${out}" || fail "selective update upgraded the system"
printf '[PASS] --update LIST upgrades only the listed components\n'

out="$(INSTALLED="${ALL}" run_main --update)"
grep -q '^SUDO apt-get upgrade' <<<"${out}" || fail "full update skipped apt-get upgrade"
[ "$(grep -c '^UPDATE ' <<<"${out}")" -eq 12 ] || fail "full update missed components"
printf '[PASS] --update upgrades the system and every component\n'
