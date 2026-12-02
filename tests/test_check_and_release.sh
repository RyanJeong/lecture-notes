#!/usr/bin/env bash

# ============================================================================
# Check and Release Tests
# ============================================================================
# Usage:
#   bash tests/test_check_and_release.sh
#
# Description:
#   Verify the content-area threshold, the forbidden-pattern checks, and the
#   release layout of check_and_release.sh. poppler, ImageMagick and marp are
#   stubbed so no real PDF is rendered.
# ============================================================================

set -euo pipefail

readonly REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly FIXTURE="$(mktemp -d)"
trap 'rm -rf "${FIXTURE}"' EXIT

source "${REPO_DIR}/check_and_release.sh"

fail() {
  printf '[FAIL] %s\n' "$1" >&2
  exit 1
}

# TRIMMED_HEIGHTS lists the trimmed height of each page; slides are 768 high.
pdfinfo() { printf 'Pages: %d\n' "$(wc -w <<<"${TRIMMED_HEIGHTS}")"; }
pdftoppm() {
  local n=0 h
  for h in ${TRIMMED_HEIGHTS}; do
    n=$((n + 1))
    printf '768\n' >"${3}-${n}.png"
    printf '%s\n' "${h}" >"${3}-${n}.trim"
  done
}
convert() { cp "${1%.png}.trim" "${6}"; }
identify() { cat "${3}"; }

expect_area() {
  local name="$1" expected="$2" heights="$3" dir
  dir="$(mktemp -d "${FIXTURE}/area.XXXXXX")"
  if (TRIMMED_HEIGHTS="${heights}" check_content_area x.pdf "${dir}") \
    >"${dir}/log" 2>&1; then
    [ "${expected}" = "pass" ] || fail "${name}: accepted"
  else
    [ "${expected}" = "fail" ] || fail "${name}: rejected"
  fi
  printf '[PASS] %s\n' "${name}"
}

expect_area "content area within 77% passes" pass "300 591"
expect_area "content area above 77% fails" fail "300 600"
(TRIMMED_HEIGHTS="700 100 760" check_content_area x.pdf \
  "$(mktemp -d "${FIXTURE}/area.XXXXXX")") >"${FIXTURE}/pages.log" 2>&1 || true
grep -q 'Page 1:' "${FIXTURE}/pages.log" && grep -q 'Page 3:' "${FIXTURE}/pages.log" &&
  ! grep -q 'Page 2:' "${FIXTURE}/pages.log" || fail "over-full pages not reported"
grep -q '2 out of 3 pages' "${FIXTURE}/pages.log" || fail "over-full count wrong"
printf '[PASS] content area reports each over-full page\n'

expect_forbidden() {
  local name="$1" expected="$2" content="$3"
  printf '%s\n' "# Slide" "${content}" >"${FIXTURE}/slides.md"
  if (check_forbidden_patterns "${FIXTURE}/slides.md") >"${FIXTURE}/forbidden.log" 2>&1; then
    [ "${expected}" = "pass" ] || fail "${name}: accepted"
  else
    [ "${expected}" = "fail" ] || fail "${name}: rejected"
  fi
  printf '[PASS] %s\n' "${name}"
}

expect_forbidden "clean markdown passes" pass "int main(void);"
expect_forbidden "guard marker is rejected" fail \
  "#if 0 /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */"
expect_forbidden "empty-file warning is rejected" fail \
  "// Warning: File ./c/00/src/x.c not found; creating empty file."
if (check_forbidden_patterns "${FIXTURE}/absent.md") >/dev/null 2>&1; then
  fail "missing markdown accepted"
fi
printf '[PASS] missing markdown is rejected\n'

marp() { printf 'pptx\n' >"${FIXTURE}/repo/cpp/03/temp.pptx"; }
mkdir -p "${FIXTURE}/repo/cpp/03"
printf 'pdf\n' >"${FIXTURE}/repo/cpp/03/temp.pdf"
(
  cd "${FIXTURE}/repo"
  release_chapter cpp/03/temp.pdf cpp/03 cpp 03 cpp/03/temp.md
) >/dev/null
[ -f "${FIXTURE}/repo/release/cpp/03.pdf" ] || fail "PDF not released"
[ -f "${FIXTURE}/repo/release/cpp/03.pptx" ] || fail "PPTX not released"
[ ! -e "${FIXTURE}/repo/cpp/03/temp.pptx" ] || fail "temp.pptx left behind"
printf '[PASS] release places <course>/<NN>.pdf and .pptx under release/\n'
