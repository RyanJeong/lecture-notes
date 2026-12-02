#!/usr/bin/env bash

# ============================================================================
# Clean Tests
# ============================================================================
# Usage:
#   bash tests/test_clean.sh
#
# Description:
#   Verify every course clean.sh removes generated files only, and that the
#   root clean.sh dispatches to each course.
# ============================================================================

set -euo pipefail

readonly REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly FIXTURE="$(mktemp -d)"
trap 'rm -rf "${FIXTURE}"' EXIT

fail() {
  printf '[FAIL] %s\n' "$1" >&2
  exit 1
}

make_course() {
  local course_dir="$1"
  mkdir -p "${course_dir}/00/src/proj"
  cp "${REPO_DIR}/$(basename "${course_dir}")/clean.sh" "${course_dir}/clean.sh"

  touch "${course_dir}/00/temp.md" "${course_dir}/00/temp.pdf" \
    "${course_dir}/00/temp.pptx" "${course_dir}/00/src/a.out" \
    "${course_dir}/00/src/proj/main.o" "${course_dir}/error_file_lists.txt"
  printf 'binary\n' >"${course_dir}/00/src/proj/proj"
  chmod +x "${course_dir}/00/src/proj/proj"

  printf 'source\n' >"${course_dir}/00/README.md"
  printf 'int main(void) { return 0; }\n' >"${course_dir}/00/src/proj/main.c"
  printf 'FROM scratch\n' >"${course_dir}/00/Dockerfile"
  printf 'notes\n' >"${course_dir}/00/NOTES"
  printf 'clean:\n\ttouch cleaned\n' >"${course_dir}/00/src/proj/Makefile"
}

for course in c cpp mep; do
  dir="${FIXTURE}/repo/${course}"
  make_course "${dir}"
  bash "${dir}/clean.sh" >"${FIXTURE}/${course}.log" 2>&1 ||
    fail "${course}/clean.sh exited non-zero"

  for gone in 00/temp.md 00/temp.pdf 00/temp.pptx 00/src/a.out \
    00/src/proj/main.o 00/src/proj/proj error_file_lists.txt; do
    [ ! -e "${dir}/${gone}" ] || fail "${course}/clean.sh kept ${gone}"
  done
  for kept in 00/README.md 00/src/proj/main.c 00/Dockerfile 00/NOTES \
    00/src/proj/Makefile clean.sh; do
    [ -e "${dir}/${kept}" ] || fail "${course}/clean.sh removed ${kept}"
  done
  [ -e "${dir}/00/src/proj/cleaned" ] || fail "${course}/clean.sh skipped make clean"
  printf '[PASS] %s/clean.sh removes outputs and keeps sources\n' "${course}"
done

for course in c cpp; do
  make_course "${FIXTURE}/root/${course}"
done
cp "${REPO_DIR}/clean.sh" "${FIXTURE}/root/clean.sh"
bash "${FIXTURE}/root/clean.sh" >"${FIXTURE}/root.log" 2>&1 ||
  fail "root clean.sh exited non-zero"
for course in c cpp; do
  [ ! -e "${FIXTURE}/root/${course}/00/temp.pdf" ] ||
    fail "root clean.sh skipped ${course}"
done
printf '[PASS] root clean.sh runs every course clean.sh\n'

mkdir -p "${FIXTURE}/empty"
cp "${REPO_DIR}/clean.sh" "${FIXTURE}/empty/clean.sh"
if bash "${FIXTURE}/empty/clean.sh" >"${FIXTURE}/empty.log" 2>&1; then
  fail "root clean.sh accepted a tree without courses"
fi
grep -q 'No course clean.sh found' "${FIXTURE}/empty.log"
printf '[PASS] root clean.sh fails without any course\n'
