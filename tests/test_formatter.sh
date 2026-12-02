#!/usr/bin/env bash

# ============================================================================
# Formatter Tests
# ============================================================================
# Usage:
#   bash tests/test_formatter.sh
#
# Description:
#   Verify each course formatter.sh passes the right sources and style to
#   clang-format (stubbed), honours the DIR argument, and fails cleanly
#   without clang-format.
# ============================================================================

set -euo pipefail

readonly REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly FIXTURE="$(mktemp -d)"
trap 'rm -rf "${FIXTURE}"' EXIT

fail() {
  printf '[FAIL] %s\n' "$1" >&2
  exit 1
}

mkdir -p "${FIXTURE}/bin" "${FIXTURE}/nobin"
cat >"${FIXTURE}/bin/clang-format" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"${CALLS}"
EOF
chmod +x "${FIXTURE}/bin/clang-format"
export CALLS="${FIXTURE}/calls"

# "course|formatted extensions|ignored extension|style file"
for spec in "c|c h|cc|.clang-format-knr" "cpp|cc hpp|c|.clang-format" \
  "mep|cc hpp|c|.clang-format"; do
  IFS='|' read -r course exts ignored style <<<"${spec}"
  dir="${FIXTURE}/${course}"
  mkdir -p "${dir}/00/src" "${dir}/01/src"
  cp "${REPO_DIR}/${course}/formatter.sh" "${dir}/formatter.sh"
  for ext in ${exts} ${ignored}; do
    touch "${dir}/00/src/a.${ext}" "${dir}/01/src/b.${ext}"
  done

  : >"${CALLS}"
  PATH="${FIXTURE}/bin:${PATH}" bash "${dir}/formatter.sh" >/dev/null 2>&1 ||
    fail "${course}/formatter.sh exited non-zero"
  for ext in ${exts}; do
    grep -q "00/src/a.${ext}\$" "${CALLS}" || fail "${course}: a.${ext} not formatted"
    grep -q "01/src/b.${ext}\$" "${CALLS}" || fail "${course}: b.${ext} not formatted"
    [ "$(stat -c '%a' "${dir}/00/src/a.${ext}" 2>/dev/null ||
      stat -f '%Lp' "${dir}/00/src/a.${ext}")" = "755" ] ||
      fail "${course}: a.${ext} permissions not set to 755"
  done
  ! grep -q "\.${ignored}\$" "${CALLS}" || fail "${course}: .${ignored} was formatted"
  grep -q -- "--style=file:${HOME}/clang-format/${style} " "${CALLS}" ||
    fail "${course}: wrong clang-format style"
  printf '[PASS] %s/formatter.sh formats .%s with %s\n' "${course}" \
    "${exts// /, .}" "${style}"

  : >"${CALLS}"
  PATH="${FIXTURE}/bin:${PATH}" bash "${dir}/formatter.sh" 01 >/dev/null 2>&1
  ! grep -q '/00/' "${CALLS}" || fail "${course}: DIR argument ignored"
  PATH="${FIXTURE}/bin:${PATH}" bash "${dir}/formatter.sh" 99 >/dev/null 2>&1 ||
    fail "${course}: missing DIR should exit 0"
  printf '[PASS] %s/formatter.sh limits to DIR and tolerates a missing one\n' "${course}"

  # Hide every clang-format on PATH, keeping the tools the script relies on.
  for tool in bash find sort basename dirname awk chmod; do
    ln -sf "$(command -v "${tool}")" "${FIXTURE}/nobin/${tool}"
  done
  if PATH="${FIXTURE}/nobin" bash "${dir}/formatter.sh" \
    >"${FIXTURE}/missing.log" 2>&1; then
    fail "${course}: ran without clang-format"
  fi
  grep -q 'clang-format not found' "${FIXTURE}/missing.log"
  printf '[PASS] %s/formatter.sh reports a missing clang-format\n' "${course}"
done
