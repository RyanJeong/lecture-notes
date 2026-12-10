# tests

Unit tests for the repository shell scripts. Each `test_*.sh` is a standalone
bash script that builds its fixtures in a temporary directory and stubs heavy
tools (marp, poppler, ImageMagick, clang-format, sudo/apt-get), so nothing in
the working tree is modified and nothing is installed.

## Running

```bash
# one test
bash tests/test_clean.sh

# all tests
for t in tests/test_*.sh; do bash "$t" || echo "FAILED: $t"; done
```

`./ci.sh` and the `tests` job in `.github/workflows/build.yml` run every
`tests/test_*.sh` the same way. A test passes when it exits 0; each check
prints a `[PASS]` line, and the first failure prints `[FAIL]` and exits
non-zero.

Requirements: bash, plus `gcc`, `g++`, `clang++` and `make` for the tests that
compile code.

## Coverage

| Test                                 | Script under test                                |
| ------------------------------------ | ------------------------------------------------ |
| `test_build_range_guards.sh`         | `build.sh` (guarded `--from`/`--to` ranges)      |
| `test_build_temp_paths.sh`           | `build.sh`, `<course>/check_syntax.sh`           |
| `test_check_and_release.sh`          | `check_and_release.sh` (area, patterns, release) |
| `test_check_code_font_sizes.sh`      | `check_and_release.sh` (code font sizes)         |
| `test_check_release_temp_images.sh`  | `check_and_release.sh` (scratch images)          |
| `test_ci_scope.sh`                   | `ci.sh`                                          |
| `test_clean.sh`                      | `clean.sh`, `<course>/clean.sh`                  |
| `test_formatter.sh`                  | `<course>/formatter.sh`                          |
| `test_patch.sh`                      | `patch.sh` (options and skip/install/update)     |
| `test_inline_odr.sh`                 | `cpp/02/src/05_inline_odr.hpp` (lecture example) |

`assignment/*.sh` and `mep/diagrams/draw.sh` are not covered.

## Writing a test

- Name it `tests/test_<topic>.sh` so the runners pick it up.
- Start with `set -euo pipefail`, create a fixture with `mktemp -d`, and
  remove it with `trap ... EXIT`.
- Either copy the script into the fixture and run it there, or `source` it
  (every script guards `main` behind `BASH_SOURCE`) and call its functions.
  Run functions that may `exit` inside a `( ... )` subshell.
- Stub external tools with shell functions or executables on `PATH`.
