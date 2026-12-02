#!/usr/bin/env bash

# ============================================================================
# Code Font Size Check Tests
# ============================================================================
# Usage:
#   bash tests/test_check_code_font_sizes.sh
#
# Description:
#   Verify code font sizes are consistent across rendered slides.
# ============================================================================

set -euo pipefail

readonly TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly REPO_DIR="$(dirname "${TEST_DIR}")"
readonly FIXTURE="$(mktemp -d)"
trap 'rm -rf "${FIXTURE}"' EXIT

source "${REPO_DIR}/check_and_release.sh"

pdftohtml() {
  cat "${FONT_XML}"
}

readonly PDF="${FIXTURE}/slides.pdf"
readonly MARKDOWN="${FIXTURE}/slides.md"
touch "${PDF}"
cat >"${MARKDOWN}" <<'EOF'
# Slide one

```cpp
first();
```

---

# Slide two

```cpp
second();
```
EOF

cat >"${FIXTURE}/consistent.xml" <<'EOF'
<doc>
<page number="1">
<fontspec id="0" size="18" family="LiberationMono"/>
<fontspec id="1" size="27" family="LiberationMono"/>
<text font="1">inline heading</text>
<text font="0">first()</text>
<text font="0">;</text>
<text font="0">code</text>
</page>
<page number="2">
<fontspec id="2" size="18" family="LiberationMono"/>
<text font="2">second()</text>
</page>
</doc>
EOF

FONT_XML="${FIXTURE}/consistent.xml"
if ! check_code_font_size "${PDF}" "${MARKDOWN}" "${FIXTURE}"; then
  printf '[FAIL] consistent code font sizes were rejected\n' >&2
  exit 1
fi

cat >"${FIXTURE}/mismatch.xml" <<'EOF'
<doc>
<page number="1">
<fontspec id="0" size="18" family="LiberationMono"/>
<text font="0">first()</text>
</page>
<page number="2">
<fontspec id="1" size="12" family="LiberationMono"/>
<text font="1">second()</text>
</page>
</doc>
EOF

FONT_XML="${FIXTURE}/mismatch.xml"
if check_code_font_size "${PDF}" "${MARKDOWN}" "${FIXTURE}" \
  >"${FIXTURE}/mismatch.log" 2>&1; then
  printf '[FAIL] mismatched code font sizes were accepted\n' >&2
  exit 1
fi
grep -q 'Slide 2' "${FIXTURE}/mismatch.log"
printf '[PASS] mismatched code font size identifies the slide\n'
