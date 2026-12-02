#!/usr/bin/env bash

# ============================================================================
# patch.sh
# ============================================================================
# Usage:
#   ./patch.sh [OPTIONS]
#
# Description:
#   Install the Ubuntu dependencies for lecture-notes: compilers, Java,
#   Maven, Node.js, JPlag (with report viewer), Marp, a browser for Marp,
#   fonts, and the PDF tooling used by check_and_release.sh.
#
#   Components that are already installed are skipped, so the script is safe
#   to re-run. Pass --update to upgrade components that are already present.
#
# Options:
#   -h, --help              Show this help message
#   -l, --list              List the components in install order
#   -o, --only LIST         Process only these components (comma-separated)
#   -u, --update [LIST]     Upgrade installed components. Without LIST every
#                           component is upgraded and the system packages are
#                           upgraded too (apt-get upgrade). With LIST only
#                           those components are processed and upgraded.
#
# Examples:
#   ./patch.sh                      # install whatever is missing
#   ./patch.sh --only marp,fonts    # install just these when missing
#   ./patch.sh --update             # full upgrade, including apt-get upgrade
#   ./patch.sh --update node,marp   # upgrade only Node.js and Marp
#
# Dependencies:
#   sudo, and a Debian/Ubuntu system with apt-get
#
# ============================================================================

set -euo pipefail
# Inherit the ERR trap into functions so on_error() reports their failures.
set -E

color_red() { printf '\033[31m'; }
color_green() { printf '\033[32m'; }
color_yellow() { printf '\033[33m'; }
color_cyan() { printf '\033[36m'; }
color_bold() { printf '\033[1m'; }
color_reset() { printf '\033[0m'; }

info() { printf '%s\n' "$(color_green)[INFO]$(color_reset) ${1:-}"; }
warn() { printf '%s\n' "$(color_yellow)[WARN]$(color_reset) ${1:-}"; }
error() { printf '%s\n' "$(color_red)[ERROR]$(color_reset) ${1:-}" >&2; }
step() { printf '%s\n' "$(color_cyan)[STEP]$(color_reset) $(color_bold)${1:-}$(color_reset)"; }

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly JAVA_VERSION_REQUIRED=25
readonly MAVEN_VERSION_REQUIRED=3.9.11
readonly NODE_VERSION_REQUIRED=22
readonly WANT_LOCALE="en_US.UTF-8"
readonly JPLAG_DIR="${HOME}/jplag"
readonly JPLAG_JAR_GLOB="${JPLAG_DIR}/cli/target/jplag-*-jar-with-dependencies.jar"

# "name|description", in install order: later components rely on earlier ones
# (jplag needs java and maven, marp needs node).
readonly COMPONENTS=(
  "base|curl, git, wget, gnupg and CA certificates"
  "toolchain|gcc, g++, clang, make, clang-format (check_syntax.sh, formatter.sh)"
  "java|Temurin JDK ${JAVA_VERSION_REQUIRED} (required by JPlag 6.x)"
  "maven|Apache Maven ${MAVEN_VERSION_REQUIRED} (builds JPlag)"
  "node|Node.js ${NODE_VERSION_REQUIRED}"
  "jplag|JPlag with report viewer, built in ${JPLAG_DIR}"
  "marp|marp-cli (global) and engine.js plugins (repository-local)"
  "browser|Marp render backend: Google Chrome on amd64, Firefox elsewhere"
  "locale|${WANT_LOCALE} locale"
  "fonts|Noto/Nanum/Un fonts with Korean glyphs"
  "tools|poppler-utils, imagemagick, unzip (check_and_release.sh, unzip.sh)"
  "vscode|VS Code extensions (optional; skipped without the code CLI)"
)

readonly BASE_PKGS=(curl git wget gnupg ca-certificates apt-transport-https)
# "command:package" pairs. Detection is by command so a compiler or
# clang-format installed outside apt (e.g. pip, LLVM tarball) is respected.
readonly TOOLCHAIN=(gcc:gcc g++:g++ clang++:clang make:make clang-format:clang-format)
readonly FONT_PKGS=(
  fonts-noto
  fonts-noto-cjk
  fonts-noto-cjk-extra
  fonts-nanum
  fonts-unfonts-core
  fonts-unfonts-extra
)
readonly TOOL_PKGS=(poppler-utils imagemagick unzip)
readonly MARP_LOCAL_PKGS=(@marp-team/marp-core markdown-it-shiki)

# Note: make IDs in lowercase; `code --list-extensions` reports them that way.
readonly VSCODE_EXTENSIONS=(
  "davidanson.vscode-markdownlint"
  "dzylikecode.md-paste-enhanced"
  "emeraldwalk.runonsave"
  "mathematic.vscode-pdf"
)

# Option state, filled by parse_args().
ONLY_LIST=""   # space-separated components given with --only
UPDATE_LIST="" # space-separated components given with --update LIST
UPDATE_ALL="false"
APT_UPDATED="false"

show_help() {
  awk '/^# =====/{delim++; if(delim==3) exit; next} delim==2 && /^# /{sub(/^# /, ""); print}' "$0"
}

error_exit() {
  error "$1"
  exit "${2:-1}"
}

on_error() {
  local exit_code="$?"
  error "Failed at line ${BASH_LINENO[0]}: ${BASH_COMMAND} (exit ${exit_code})"
  exit "$exit_code"
}

# -- Option parsing ------------------------------------------------------------

component_names() {
  local entry
  for entry in "${COMPONENTS[@]}"; do
    printf '%s\n' "${entry%%|*}"
  done
}

list_components() {
  local entry
  for entry in "${COMPONENTS[@]}"; do
    printf '  %-10s %s\n' "${entry%%|*}" "${entry#*|}"
  done
}

# Turn "a,b c" into "a b c", rejecting names that are not components.
normalize_list() {
  local raw="$1" name out=""
  local known
  known=" $(component_names | tr '\n' ' ')"
  for name in ${raw//,/ }; do
    case "${known}" in
    *" ${name} "*) out="${out} ${name}" ;;
    *) error_exit "Unknown component: ${name} (see --list)" ;;
    esac
  done
  [ -n "${out}" ] || error_exit "Empty component list"
  printf '%s' "${out# }"
}

parse_args() {
  while [ "$#" -gt 0 ]; do
    case "$1" in
    -h | --help)
      show_help
      exit 0
      ;;
    -l | --list)
      list_components
      exit 0
      ;;
    -o | --only)
      [ "$#" -ge 2 ] || error_exit "--only requires a component list"
      ONLY_LIST="$(normalize_list "$2")" || exit 1
      shift
      ;;
    --only=*)
      ONLY_LIST="$(normalize_list "${1#*=}")" || exit 1
      ;;
    -u | --update)
      # The list is optional: take the next word only if it is not an option.
      if [ "$#" -ge 2 ] && [ "${2#-}" = "$2" ]; then
        UPDATE_LIST="$(normalize_list "$2")" || exit 1
        shift
      else
        UPDATE_ALL="true"
      fi
      ;;
    --update=*)
      UPDATE_LIST="$(normalize_list "${1#*=}")" || exit 1
      ;;
    *)
      error "Unknown option: $1"
      show_help
      exit 1
      ;;
    esac
    shift
  done
}

in_list() {
  case " $2 " in
  *" $1 "*) return 0 ;;
  esac
  return 1
}

# Components to process: --only and --update LIST together narrow the run;
# with neither, every component is processed.
selected_components() {
  local name
  for name in $(component_names); do
    if [ -z "${ONLY_LIST}${UPDATE_LIST}" ] ||
      in_list "${name}" "${ONLY_LIST} ${UPDATE_LIST}"; then
      printf '%s\n' "${name}"
    fi
  done
}

wants_update() {
  [ "${UPDATE_ALL}" = "true" ] || in_list "$1" "${UPDATE_LIST}"
}

# -- Helpers -------------------------------------------------------------------

apt_update_once() {
  [ "${APT_UPDATED}" = "false" ] || return 0
  sudo apt-get update
  APT_UPDATED="true"
}

pkgs_installed() {
  local pkg
  for pkg in "$@"; do
    dpkg -s "${pkg}" >/dev/null 2>&1 || return 1
  done
}

apt_install_missing() {
  local -a missing=()
  local pkg
  for pkg in "$@"; do
    pkgs_installed "${pkg}" || missing+=("${pkg}")
  done
  [ "${#missing[@]}" -gt 0 ] || return 0
  apt_update_once
  sudo apt-get install -y "${missing[@]}"
}

apt_upgrade() {
  apt_update_once
  sudo apt-get install -y --only-upgrade "$@"
}

append_once_to_bashrc() {
  local line="$1"
  if grep -Fqx "$line" "$HOME/.bashrc" 2>/dev/null; then
    info "bashrc already contains: $line"
  else
    printf '%s\n' "$line" >>"$HOME/.bashrc"
    info "Added to bashrc: $line"
  fi
}

os_codename() {
  # shellcheck disable=SC1091
  (. /etc/os-release && printf '%s' "${VERSION_CODENAME}")
}

add_apt_repo() {
  local name="$1" key_url="$2" repo_line="$3"
  sudo install -d -m 0755 /etc/apt/keyrings
  curl -fsSL "${key_url}" | sudo gpg --dearmor --yes -o "/etc/apt/keyrings/${name}.gpg"
  printf '%s\n' "${repo_line}" | sudo tee "/etc/apt/sources.list.d/${name}.list" >/dev/null
  APT_UPDATED="false"
}

# Extract the FEATURE Java version (e.g. 25 from "javac 25.0.3", 21 from
# 'openjdk version "21.0.7"') from a java/javac binary. Returns "" on failure.
java_major_of() {
  local v
  v="$("$1" -version 2>&1 | head -n1 | grep -oE '[0-9]+(\.[0-9]+)*' | head -n1 || true)"
  printf '%s' "${v%%.*}"
}

resolve_java_home() {
  local want="$1" home major best="" best_major=0
  shopt -s nullglob
  for home in /usr/lib/jvm/temurin-"${want}"-jdk* /usr/lib/jvm/*; do
    [ -x "$home/bin/javac" ] || continue
    major="$(java_major_of "$home/bin/javac")"
    [ -n "$major" ] || continue
    if [ "$major" -ge "$want" ] && [ "$major" -gt "$best_major" ]; then
      best="$home"
      best_major="$major"
    fi
  done
  shopt -u nullglob
  printf '%s' "$best"
}

# Succeed when version $1 >= version $2.
version_ge() {
  [ "$(printf '%s\n' "$2" "$1" | sort -V | tail -n1)" = "$1" ]
}

# -- Components ----------------------------------------------------------------
# Each component <c> provides is_installed_<c>, install_<c> and update_<c>.

is_installed_base() { pkgs_installed "${BASE_PKGS[@]}"; }
install_base() { apt_install_missing "${BASE_PKGS[@]}"; }
update_base() { apt_upgrade "${BASE_PKGS[@]}"; }

# Print the packages of toolchain commands that are missing (or, with "apt",
# of those that apt installed and can therefore upgrade).
toolchain_pkgs() {
  local pair
  for pair in "${TOOLCHAIN[@]}"; do
    if [ "$1" = "missing" ]; then
      command -v "${pair%%:*}" >/dev/null 2>&1 || printf '%s\n' "${pair#*:}"
    else
      pkgs_installed "${pair#*:}" && printf '%s\n' "${pair#*:}"
    fi
  done
  return 0
}

is_installed_toolchain() { [ -z "$(toolchain_pkgs missing)" ]; }
# shellcheck disable=SC2046
install_toolchain() { apt_install_missing $(toolchain_pkgs missing); }

update_toolchain() {
  local -a pkgs
  read -ra pkgs <<<"$(toolchain_pkgs apt | tr '\n' ' ')"
  [ "${#pkgs[@]}" -eq 0 ] || apt_upgrade "${pkgs[@]}"
}

is_installed_fonts() { pkgs_installed "${FONT_PKGS[@]}"; }
install_fonts() { apt_install_missing "${FONT_PKGS[@]}"; }
update_fonts() { apt_upgrade "${FONT_PKGS[@]}"; }

is_installed_tools() { pkgs_installed "${TOOL_PKGS[@]}"; }
install_tools() { apt_install_missing "${TOOL_PKGS[@]}"; }
update_tools() { apt_upgrade "${TOOL_PKGS[@]}"; }

is_installed_java() { [ -n "$(resolve_java_home "${JAVA_VERSION_REQUIRED}")" ]; }

install_java() {
  add_apt_repo adoptium \
    https://packages.adoptium.net/artifactory/api/gpg/key/public \
    "deb [signed-by=/etc/apt/keyrings/adoptium.gpg] https://packages.adoptium.net/artifactory/deb $(os_codename) main"
  apt_update_once
  sudo apt-get install -y "temurin-${JAVA_VERSION_REQUIRED}-jdk"
  configure_java
}

update_java() {
  if pkgs_installed "temurin-${JAVA_VERSION_REQUIRED}-jdk"; then
    apt_upgrade "temurin-${JAVA_VERSION_REQUIRED}-jdk"
  else
    warn "JDK was not installed by this script; update it with its own installer."
  fi
  configure_java
}

# Make the resolved JDK the system default so every tool (incl. mvn) uses it.
configure_java() {
  JAVA_HOME="$(resolve_java_home "${JAVA_VERSION_REQUIRED}")"
  [ -n "${JAVA_HOME}" ] ||
    error_exit "No JDK with javac >= ${JAVA_VERSION_REQUIRED} found under /usr/lib/jvm."
  export JAVA_HOME
  export PATH="${JAVA_HOME}/bin:${PATH}"

  sudo update-alternatives --install /usr/bin/java java "${JAVA_HOME}/bin/java" 2000
  sudo update-alternatives --install /usr/bin/javac javac "${JAVA_HOME}/bin/javac" 2000
  sudo update-alternatives --set java "${JAVA_HOME}/bin/java"
  sudo update-alternatives --set javac "${JAVA_HOME}/bin/javac"

  append_once_to_bashrc "export JAVA_HOME=${JAVA_HOME}"
  append_once_to_bashrc 'export PATH=$JAVA_HOME/bin:$PATH'
  info "Using JAVA_HOME=${JAVA_HOME} ($(java_major_of "${JAVA_HOME}/bin/javac"))"
}

maven_version() {
  command -v mvn >/dev/null 2>&1 || return 0
  mvn --version 2>/dev/null | head -n1 | awk '{print $3}' || true
}

is_installed_maven() {
  local current
  current="$(maven_version)"
  [ -n "${current}" ] && version_ge "${current}" "${MAVEN_VERSION_REQUIRED}"
}

install_maven() {
  local tgz="apache-maven-${MAVEN_VERSION_REQUIRED}-bin.tar.gz"
  local work
  work="$(mktemp -d)"
  wget -q -O "${work}/${tgz}" \
    "https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION_REQUIRED}/binaries/${tgz}"
  tar -xzf "${work}/${tgz}" -C "${work}"
  sudo rm -rf /opt/maven
  sudo mv "${work}/apache-maven-${MAVEN_VERSION_REQUIRED}" /opt/maven
  rm -rf "${work}"
  if pkgs_installed maven; then
    sudo apt-get remove --purge -y maven
  fi
  export M2_HOME=/opt/maven
  export PATH="${M2_HOME}/bin:${PATH}"
  append_once_to_bashrc 'export M2_HOME=/opt/maven'
  append_once_to_bashrc 'export PATH=$M2_HOME/bin:$PATH'
}

# Maven is pinned: there is nothing newer to fetch until the pin is raised.
update_maven() {
  info "Maven $(maven_version) satisfies the pin ${MAVEN_VERSION_REQUIRED}; raise MAVEN_VERSION_REQUIRED to upgrade."
}

is_installed_node() {
  command -v node >/dev/null 2>&1 || return 1
  local major
  major="$(node --version 2>/dev/null | sed 's/^v//' | cut -d. -f1)"
  [ -n "${major}" ] && [ "${major}" -ge "${NODE_VERSION_REQUIRED}" ]
}

install_node() {
  if pkgs_installed nodejs; then
    sudo apt-get remove -y nodejs
  fi
  curl -fsSL "https://deb.nodesource.com/setup_${NODE_VERSION_REQUIRED}.x" | sudo -E bash -
  APT_UPDATED="true"
  sudo apt-get install -y nodejs
}

update_node() {
  if pkgs_installed nodejs; then
    apt_upgrade nodejs
  else
    warn "Node.js was not installed via apt; update it with its own installer."
  fi
}

is_installed_jplag() { compgen -G "${JPLAG_JAR_GLOB}" >/dev/null; }

install_jplag() {
  if [ -d "${JPLAG_DIR}/.git" ]; then
    git -C "${JPLAG_DIR}" pull --ff-only
  else
    rm -rf "${JPLAG_DIR}"
    git clone https://github.com/jplag/jplag.git "${JPLAG_DIR}"
  fi
  build_jplag
}

update_jplag() { install_jplag; }

build_jplag() {
  command -v mvn >/dev/null 2>&1 || error_exit "mvn not found; run with --only maven first."
  JAVA_HOME="${JAVA_HOME:-$(resolve_java_home "${JAVA_VERSION_REQUIRED}")}"
  # javac below the required release rejects "invalid target release: 25".
  [ -n "${JAVA_HOME}" ] ||
    error_exit "JPlag requires JDK >= ${JAVA_VERSION_REQUIRED}; run with --only java first."

  (
    cd "${JPLAG_DIR}"
    JAVA_HOME="${JAVA_HOME}" PATH="${JAVA_HOME}/bin:${PATH}" \
      mvn -P with-report-viewer clean package assembly:single \
      -pl cli,core,language-api,language-antlr-utils,languages/c,languages/cpp \
      -am -DskipTests
  )

  local jar
  jar="$(compgen -G "${JPLAG_JAR_GLOB}" | head -n1 || true)"
  [ -n "${jar}" ] || error_exit "JPlag build finished but no jar was produced."
  "${JAVA_HOME}/bin/java" -jar "${jar}" --help >/dev/null 2>&1 ||
    error_exit "JPlag jar is not runnable: ${jar}"
}

# engine.js resolves its plugins from the repository root, so they are
# installed there regardless of where this script is invoked from.
is_installed_marp() {
  command -v marp >/dev/null 2>&1 &&
    [ -d "${SCRIPT_DIR}/node_modules/@marp-team/marp-core" ] &&
    [ -d "${SCRIPT_DIR}/node_modules/markdown-it-shiki" ]
}

install_marp() {
  command -v npm >/dev/null 2>&1 || error_exit "npm not found; run with --only node first."
  command -v marp >/dev/null 2>&1 || sudo npm install -g @marp-team/marp-cli
  (cd "${SCRIPT_DIR}" && npm install --no-audit --no-fund "${MARP_LOCAL_PKGS[@]}")
}

update_marp() {
  command -v npm >/dev/null 2>&1 || error_exit "npm not found; run with --only node first."
  sudo npm install -g @marp-team/marp-cli@latest
  (cd "${SCRIPT_DIR}" && npm install --no-audit --no-fund \
    "${MARP_LOCAL_PKGS[@]/%/@latest}")
}

# Google publishes Chrome for amd64 only; on other architectures marp-cli
# falls back to Firefox, so that is installed instead.
browser_package() {
  if [ "$(dpkg --print-architecture)" = "amd64" ]; then
    printf 'google-chrome-stable'
  else
    printf 'firefox'
  fi
}

is_installed_browser() { pkgs_installed "$(browser_package)"; }

install_browser() {
  if [ "$(browser_package)" = "google-chrome-stable" ]; then
    add_apt_repo google-chrome \
      https://dl.google.com/linux/linux_signing_key.pub \
      "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main"
  else
    # Ubuntu's own firefox package is a snap shim; Mozilla's repo ships a deb.
    add_apt_repo packages.mozilla.org \
      https://packages.mozilla.org/apt/repo-signing-key.gpg \
      "deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.gpg] https://packages.mozilla.org/apt mozilla main"
    printf '%s\n' 'Package: firefox*' 'Pin: origin packages.mozilla.org' \
      'Pin-Priority: 1001' | sudo tee /etc/apt/preferences.d/mozilla >/dev/null
  fi
  apt_update_once
  sudo apt-get install -y "$(browser_package)"
}

update_browser() { apt_upgrade "$(browser_package)"; }

is_installed_locale() {
  locale -a 2>/dev/null | grep -qiE '^en_US\.utf-?8$'
}

install_locale() {
  apt_install_missing locales
  if ! grep -qE '^\s*en_US\.UTF-8\s+UTF-8\b' /etc/locale.gen 2>/dev/null; then
    echo 'en_US.UTF-8 UTF-8' | sudo tee -a /etc/locale.gen >/dev/null
  fi
  sudo locale-gen
  sudo update-locale LANG="${WANT_LOCALE}" LC_ALL="${WANT_LOCALE}"
}

update_locale() { info "Locale has nothing to update."; }

# The VS Code CLI is optional and must never abort an otherwise good run.
missing_vscode_extensions() {
  local installed ext
  installed="$(code --list-extensions 2>/dev/null || true)"
  for ext in "${VSCODE_EXTENSIONS[@]}"; do
    printf '%s\n' "${installed}" | grep -Fqx "${ext}" || printf '%s\n' "${ext}"
  done
}

is_installed_vscode() {
  # Without the CLI there is nothing to do, so report it as satisfied.
  command -v code >/dev/null 2>&1 || return 0
  [ -z "$(missing_vscode_extensions)" ]
}

install_vscode() {
  local ext
  for ext in $(missing_vscode_extensions); do
    code --install-extension "${ext}" || warn "Failed to install extension: ${ext}"
  done
}

update_vscode() {
  command -v code >/dev/null 2>&1 || return 0
  local ext
  for ext in "${VSCODE_EXTENSIONS[@]}"; do
    code --install-extension "${ext}" --force || warn "Failed to update extension: ${ext}"
  done
}

# -- Driver --------------------------------------------------------------------

run_component() {
  local name="$1"
  step "${name}"
  if ! "is_installed_${name}"; then
    info "${name}: installing ..."
    "install_${name}"
  elif wants_update "${name}"; then
    info "${name}: updating ..."
    "update_${name}"
  else
    info "${name}: already installed. Skipping (use --update ${name} to upgrade)."
  fi
}

main() {
  parse_args "$@"

  command -v apt-get >/dev/null 2>&1 || error_exit "apt-get not found; this script supports Debian/Ubuntu only."
  trap on_error ERR

  # Keep apt from opening dialogs (service restarts, config conflicts) so an
  # unattended run cannot hang waiting for input.
  export DEBIAN_FRONTEND=noninteractive

  if [ "${UPDATE_ALL}" = "true" ]; then
    apt_update_once
    sudo apt-get upgrade --with-new-pkgs -y
  fi

  local name
  for name in $(selected_components); do
    run_component "${name}"
  done

  sudo apt-get clean
  info "Done."
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  main "$@"
fi
