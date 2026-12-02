#!/usr/bin/env bash

# ============================================================================
# Release Temporary Image Tests
# ============================================================================
# Usage:
#   bash tests/test_check_release_temp_images.sh
#
# Description:
#   Verify font analysis does not extract images beside the input PDF.
# ============================================================================

set -euo pipefail

readonly REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly FIXTURE="$(mktemp -d)"
trap 'rm -rf "${FIXTURE}"' EXIT
mkdir -p "${FIXTURE}/chapter with spaces" "${FIXTURE}/scratch"

source "${REPO_DIR}/check_and_release.sh"

pdftohtml() {
  local ignore_images=0
  local arg input=""
  for arg in "$@"; do
    case "${arg}" in
    -i) ignore_images=1 ;;
    *.pdf) input="${arg}" ;;
    esac
  done
  if [ "${ignore_images}" -eq 0 ]; then
    touch "${input%.pdf}-1_1.png"
  fi
  if [ "${PDFTOHTML_FAIL:-0}" -eq 1 ]; then
    return 1
  fi
  cat <<'EOF'
<doc>
<page number="1">
<fontspec id="0" size="18" family="LiberationMono"/>
<text font="0">code</text>
</page>
</doc>
EOF
}

readonly PDF="${FIXTURE}/chapter with spaces/temp.pdf"
readonly MARKDOWN="${FIXTURE}/chapter with spaces/temp.md"
touch "${PDF}"
printf '%s\n' '```cpp' 'code' '```' >"${MARKDOWN}"

check_code_font_size "${PDF}" "${MARKDOWN}" "${FIXTURE}/scratch"
if [ -e "${PDF%.pdf}-1_1.png" ]; then
  printf '[FAIL] font analysis extracted an image beside the PDF\n' >&2
  exit 1
fi
printf '[PASS] font analysis does not extract images\n'

if PDFTOHTML_FAIL=1 check_code_font_size "${PDF}" "${MARKDOWN}" \
  "${FIXTURE}/scratch" >"${FIXTURE}/failure.log" 2>&1; then
  printf '[FAIL] font extraction failure was ignored\n' >&2
  exit 1
fi
grep -q 'Could not extract font sizes' "${FIXTURE}/failure.log"
test ! -e "${PDF%.pdf}-1_1.png"
printf '[PASS] font extraction failure is reported without extracting images\n'
