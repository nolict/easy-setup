#!/usr/bin/env bash
# easy-setup installer
# Installs the easy-setup Agent Skill into one or more local AI coding CLI skill directories.
set -euo pipefail

VERSION="1.0.0"
SKILL_NAME="easy-setup"
REPO="${EASY_SETUP_REPO:-nolict/easy-setup}"
BRANCH="${EASY_SETUP_BRANCH:-main}"
TARBALL_URL="${EASY_SETUP_TARBALL_URL:-https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz}"

MODE="install"
ALL=0
DRY_RUN=0
LIST_ONLY=0
CLI_LIST=""
NO_COLOR_FLAG="${NO_COLOR:-}"

TMP_ROOT=""
CURSOR_HIDDEN=0
TTY_DEVICE=""
SCRIPT_DIR=""

# ---------------------------------------------------------------------------
# Output helpers
# ---------------------------------------------------------------------------

setup_colors() {
  if [ -t 1 ] && [ -z "${NO_COLOR_FLAG:-}" ] && [ "${TERM:-dumb}" != "dumb" ]; then
    BOLD=$'\033[1m'
    DIM=$'\033[2m'
    RED=$'\033[31m'
    GREEN=$'\033[32m'
    YELLOW=$'\033[33m'
    CYAN=$'\033[36m'
    RESET=$'\033[0m'
  else
    BOLD=""; DIM=""; RED=""; GREEN=""; YELLOW=""; CYAN=""; RESET=""
  fi
}

die() {
  printf '%sError:%s %s\n' "$RED" "$RESET" "$*" >&2
  exit 1
}

warn() {
  printf '%sWarning:%s %s\n' "$YELLOW" "$RESET" "$*" >&2
}

info() {
  printf '%s>%s %s\n' "$CYAN" "$RESET" "$*"
}

ok() {
  printf '%s+%s %s\n' "$GREEN" "$RESET" "$*"
}

cleanup() {
  if [ "$CURSOR_HIDDEN" = 1 ] && [ -t 1 ]; then
    printf '\033[?25h'
  fi
  if [ -n "$TMP_ROOT" ] && [ -d "$TMP_ROOT" ]; then
    rm -rf "$TMP_ROOT"
  fi
}

usage() {
  cat <<EOF
easy-setup installer v${VERSION}

Usage:
  install.sh [options]

Options:
  --all               Install for every detected CLI (non-interactive)
  --cli <ids>         Install for specific CLIs, comma-separated
                      ids: omp, opencode, claude, codex, cursor, gemini, copilot
  --dry-run, -n       Show what would change without writing files
  --uninstall         Remove easy-setup from the selected CLIs
  --list              List supported CLIs, detection status, and destinations
  --no-color          Disable colored output
  -v, --version       Print version
  -h, --help          Show this help

Examples:
  curl -fsSL https://raw.githubusercontent.com/${REPO}/${BRANCH}/install.sh | bash
  curl -fsSL https://raw.githubusercontent.com/${REPO}/${BRANCH}/install.sh | bash -s -- --all
  curl -fsSL https://raw.githubusercontent.com/${REPO}/${BRANCH}/install.sh | bash -s -- --cli omp,opencode
  curl -fsSL https://raw.githubusercontent.com/${REPO}/${BRANCH}/install.sh | bash -s -- --uninstall --cli omp
EOF
}

# ---------------------------------------------------------------------------
# Target definitions
# ---------------------------------------------------------------------------

target_ids() {
  printf '%s\n' omp opencode claude codex cursor gemini copilot
}

is_target() {
  case "$1" in
    omp|opencode|claude|codex|cursor|gemini|copilot) return 0 ;;
    *) return 1 ;;
  esac
}

target_label() {
  case "$1" in
    omp) printf '%s' "OMP" ;;
    opencode) printf '%s' "OpenCode" ;;
    claude) printf '%s' "Claude Code" ;;
    codex) printf '%s' "Codex CLI" ;;
    cursor) printf '%s' "Cursor" ;;
    gemini) printf '%s' "Gemini CLI" ;;
    copilot) printf '%s' "GitHub Copilot CLI" ;;
  esac
}

target_commands() {
  case "$1" in
    omp) printf '%s' "omp" ;;
    opencode) printf '%s' "opencode" ;;
    claude) printf '%s' "claude" ;;
    codex) printf '%s' "codex" ;;
    cursor) printf '%s' "cursor|cursor-agent" ;;
    gemini) printf '%s' "gemini" ;;
    copilot) printf '%s' "copilot" ;;
  esac
}

target_dirs() {
  case "$1" in
    omp) printf '%s' "$HOME/.omp" ;;
    opencode) printf '%s' "$HOME/.config/opencode" ;;
    claude) printf '%s' "$HOME/.claude" ;;
    codex) printf '%s' "$HOME/.codex|$HOME/.agents" ;;
    cursor) printf '%s' "$HOME/.cursor" ;;
    gemini) printf '%s' "$HOME/.gemini" ;;
    copilot) printf '%s' "$HOME/.copilot" ;;
  esac
}

target_dest() {
  case "$1" in
    omp) printf '%s' "$HOME/.omp/agent/skills/$SKILL_NAME" ;;
    opencode) printf '%s' "$HOME/.config/opencode/skills/$SKILL_NAME" ;;
    claude) printf '%s' "$HOME/.claude/skills/$SKILL_NAME" ;;
    codex) printf '%s' "$HOME/.agents/skills/$SKILL_NAME" ;;
    cursor) printf '%s' "$HOME/.cursor/skills/$SKILL_NAME" ;;
    gemini) printf '%s' "$HOME/.gemini/skills/$SKILL_NAME" ;;
    copilot) printf '%s' "$HOME/.copilot/skills/$SKILL_NAME" ;;
  esac
}

display_path() {
  case "$1" in
    "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

# Sets DETECT_CMD and DETECT_DIR for a target id; returns 0 when detected.
detect_target() {
  local id="$1" cmd_entry dir_entry old_ifs
  DETECT_CMD=""
  DETECT_DIR=""

  old_ifs=$IFS
  IFS='|'
  for cmd_entry in $(target_commands "$id"); do
    if command -v "$cmd_entry" >/dev/null 2>&1; then
      DETECT_CMD="$cmd_entry"
      break
    fi
  done
  for dir_entry in $(target_dirs "$id"); do
    if [ -d "$dir_entry" ]; then
      DETECT_DIR="$dir_entry"
      break
    fi
  done
  IFS=$old_ifs

  [ -n "$DETECT_CMD" ] || [ -n "$DETECT_DIR" ]
}

detection_note() {
  local id="$1"
  if detect_target "$id"; then
    if [ -n "$DETECT_CMD" ] && [ -n "$DETECT_DIR" ]; then
      printf 'binary: %s, config: %s' "$DETECT_CMD" "$(display_path "$DETECT_DIR")"
    elif [ -n "$DETECT_CMD" ]; then
      printf 'binary: %s' "$DETECT_CMD"
    else
      printf 'config: %s' "$(display_path "$DETECT_DIR")"
    fi
  else
    printf 'not detected'
  fi
}

# ---------------------------------------------------------------------------
# Skill source handling
# ---------------------------------------------------------------------------

locate_script_dir() {
  local src="${BASH_SOURCE[0]:-}"
  if [ -n "$src" ] && [ -f "$src" ]; then
    SCRIPT_DIR=$(cd "$(dirname "$src")" && pwd)
  fi
}

resolve_source() {
  if [ -n "${EASY_SETUP_SOURCE_DIR:-}" ] && [ -f "${EASY_SETUP_SOURCE_DIR}/SKILL.md" ]; then
    SRC_DIR="$EASY_SETUP_SOURCE_DIR"
    return 0
  fi

  if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/SKILL.md" ] && [ -d "$SCRIPT_DIR/references" ]; then
    SRC_DIR="$SCRIPT_DIR"
    return 0
  fi

  command -v curl >/dev/null 2>&1 || die "curl is required to download easy-setup"
  command -v tar >/dev/null 2>&1 || die "tar is required to unpack easy-setup"

  TMP_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/easy-setup.XXXXXX")
  info "Downloading easy-setup from ${REPO} (${BRANCH})..."
  if ! curl -fsSL --retry 2 "$TARBALL_URL" | tar -xz -C "$TMP_ROOT"; then
    die "Download failed: $TARBALL_URL"
  fi

  local found
  found=$(find "$TMP_ROOT" -maxdepth 2 -type f -name SKILL.md -print -quit 2>/dev/null || true)
  [ -n "$found" ] || die "Downloaded archive does not contain SKILL.md"
  SRC_DIR=$(dirname "$found")
  [ -f "$SRC_DIR/SKILL.md" ] || die "Invalid easy-setup archive"
}

is_ours() {
  [ -f "$1/SKILL.md" ] && grep -Eq "^name:[[:space:]]*[\"']?${SKILL_NAME}[\"']?[[:space:]]*$" "$1/SKILL.md" 2>/dev/null
}

install_one() {
  local label="$1" dest="$2" stage action
  if [ -e "$dest" ]; then
    if is_ours "$dest"; then
      action="updated"
    else
      warn "Refusing to overwrite $(display_path "$dest") (not an ${SKILL_NAME} skill)"
      return 1
    fi
  else
    action="installed"
  fi

  stage="${dest}.tmp.$$"
  rm -rf "$stage"
  mkdir -p "$stage/references" "$stage/assets"

  if ! cp "$SRC_DIR/SKILL.md" "$stage/SKILL.md" \
    || ! cp "$SRC_DIR"/references/*.md "$stage/references/" \
    || ! cp "$SRC_DIR"/assets/AGENTS.md.template "$stage/assets/" \
    || ! cp "$SRC_DIR"/assets/ADR.template.md "$stage/assets/" \
    || ! cp "$SRC_DIR"/assets/README.template.md "$stage/assets/" \
    || ! cp "$SRC_DIR"/assets/SKILL.template.md "$stage/assets/"; then
    rm -rf "$stage"
    warn "Failed to stage files for $(display_path "$dest")"
    return 1
  fi

  if ! is_ours "$stage"; then
    rm -rf "$stage"
    warn "Source does not look like an ${SKILL_NAME} skill"
    return 1
  fi

  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  if ! mv "$stage" "$dest"; then
    rm -rf "$stage"
    warn "Failed to move files into $(display_path "$dest")"
    return 1
  fi

  local count
  count=$(find "$dest" -type f | wc -l | tr -d ' ')
  ok "${label} ${action}: $(display_path "$dest") (${count} files)"
}

uninstall_one() {
  local label="$1" dest="$2"
  if [ ! -e "$dest" ]; then
    printf '%s- %s not installed at %s%s\n' "$DIM" "$label" "$(display_path "$dest")" "$RESET"
    return 0
  fi
  if ! is_ours "$dest"; then
    warn "Refusing to remove $(display_path "$dest") (not an ${SKILL_NAME} skill)"
    return 1
  fi
  rm -rf "$dest"
  ok "${label} removed: $(display_path "$dest")"
}

# Add easy-setup to OMP's includeSkills allowlist when the config restricts skills.
ensure_omp_allowlist() {
  local cfg="$HOME/.omp/agent/config.yml"
  [ -f "$cfg" ] || return 0
  if ! grep -Eq '^[[:space:]]*includeSkills[[:space:]]*:' "$cfg"; then
    return 0
  fi
  if grep -Eq "^[[:space:]]*-[[:space:]]*${SKILL_NAME}[[:space:]]*$" "$cfg"; then
    return 0
  fi

  local tmp
  tmp=$(mktemp "${TMPDIR:-/tmp}/easy-setup-config.XXXXXX")
  if ! awk '
    { lines[NR] = $0 }
    END {
      # Inline empty list: includeSkills: []
      for (i = 1; i <= NR; i++) {
        if (lines[i] ~ /^[[:space:]]*includeSkills[[:space:]]*:[[:space:]]*\[\][[:space:]]*$/) {
          match(lines[i], /^[[:space:]]*/)
          ind = substr(lines[i], 1, RLENGTH)
          for (k = 1; k < i; k++) print lines[k]
          print ind "includeSkills:"
          print ind "  - easy-setup"
          for (j = i + 1; j <= NR; j++) print lines[j]
          found = 1
          exit
        }
      }
      if (found) exit

      key = 0
      for (i = 1; i <= NR; i++) {
        if (lines[i] ~ /^[[:space:]]*includeSkills[[:space:]]*:[[:space:]]*$/) {
          key = i
          break
        }
      }
      if (key == 0) {
        for (i = 1; i <= NR; i++) print lines[i]
        exit
      }

      match(lines[key], /^[[:space:]]*/)
      keyind = RLENGTH
      insert = key
      listind = -1
      for (i = key + 1; i <= NR; i++) {
        if (lines[i] ~ /^[[:space:]]*$/) continue
        if (lines[i] ~ /^[[:space:]]*#/) continue
        if (lines[i] ~ /^[[:space:]]*-[[:space:]]+/) {
          if (listind < 0) {
            match(lines[i], /^[[:space:]]*/)
            listind = RLENGTH
          }
          insert = i
          continue
        }
        break
      }
      if (listind < 0) listind = keyind + 2

      for (i = 1; i <= NR; i++) {
        print lines[i]
        if (i == insert) {
          sp = ""
          for (k = 0; k < listind; k++) sp = sp " "
          print sp "- easy-setup"
        }
      }
    }
  ' "$cfg" > "$tmp"; then
    rm -f "$tmp"
    warn "Could not update OMP includeSkills automatically; add '- easy-setup' under skills.includeSkills in $(display_path "$cfg")"
    return 0
  fi

  if [ -s "$tmp" ] && grep -Eq '^[[:space:]]*-[[:space:]]*easy-setup[[:space:]]*$' "$tmp"; then
    cat "$tmp" > "$cfg"
    rm -f "$tmp"
    ok "OMP allowlist updated: added easy-setup to skills.includeSkills"
  else
    rm -f "$tmp"
    warn "Could not update OMP includeSkills automatically; add '- easy-setup' under skills.includeSkills in $(display_path "$cfg")"
  fi
}

# ---------------------------------------------------------------------------
# Selection
# ---------------------------------------------------------------------------

SELECTED_IDS=()

add_selected() {
  local id="$1" existing
  for existing in ${SELECTED_IDS[@]+"${SELECTED_IDS[@]}"}; do
    [ "$existing" = "$id" ] && return 0
  done
  SELECTED_IDS[${#SELECTED_IDS[@]}]="$id"
}

select_from_cli_list() {
  local list="$1" id old_ifs
  old_ifs=$IFS
  IFS=','
  for id in $list; do
    id=$(printf '%s' "$id" | tr -d '[:space:]')
    [ -n "$id" ] || continue
    is_target "$id" || die "Unknown CLI id: $id (valid: omp, opencode, claude, codex, cursor, gemini, copilot)"
    add_selected "$id"
  done
  IFS=$old_ifs
  [ "${#SELECTED_IDS[@]}" -gt 0 ] || die "No CLI ids given to --cli"
}

select_all_detected() {
  local id
  while IFS= read -r id; do
    if detect_target "$id"; then
      add_selected "$id"
    fi
  done <<EOF
$(target_ids)
EOF
  [ "${#SELECTED_IDS[@]}" -gt 0 ] || die "No supported CLI detected. Use --cli <ids> to install explicitly."
}

read_key() {
  local k rest
  if ! IFS= read -rsn1 k <&3; then
    printf 'EOF'
    return 0
  fi
  case "$k" in
    "")
      printf 'ENTER' ;;
    $'\r'|$'\n')
      printf 'ENTER' ;;
    ' ')
      printf 'SPACE' ;;
    a|A)
      printf 'ALL' ;;
    q|Q)
      printf 'QUIT' ;;
    $'\x1b')
      IFS= read -rsn2 -t 1 rest <&3 || rest=""
      case "$rest" in
        "[A"|"OA") printf 'UP' ;;
        "[B"|"OB") printf 'DOWN' ;;
        *) printf 'ESC' ;;
      esac ;;
    *)
      printf 'OTHER' ;;
  esac
}

interactive_select() {
  if [ -z "$TTY_DEVICE" ]; then
    die "No interactive terminal available. Use --all or --cli <ids>."
  fi

  local detected=() id
  while IFS= read -r id; do
    detected[${#detected[@]}]="$id"
  done <<EOF
$(target_ids)
EOF

  local n=${#detected[@]} selected=() idx=0 i key msg="" lines=0 first=1 all_on count cols label_w label_max avail note note_show tag tag_color rem
  for ((i = 0; i < n; i++)); do
    selected[$i]=0
  done

  printf '\n'
  printf '  %s%sSelect target CLIs%s  %sspace toggle · enter confirm · a all · q cancel%s\n\n' "$BOLD" "$CYAN" "$RESET" "$DIM" "$RESET"

  exec 3<"$TTY_DEVICE" || die "Cannot open terminal for interactive selection"
  printf '\033[?25l'
  CURSOR_HIDDEN=1

  while :; do
    cols=$(terminal_columns)
    label_w=18
    [ "$cols" -lt 66 ] && label_w=12
    label_max=$((cols - 11))
    [ "$label_max" -lt "$label_w" ] && label_w=$label_max
    [ "$label_w" -lt 6 ] && label_w=6
    avail=$((cols - 12 - label_w))
    [ "$avail" -lt 0 ] && avail=0

    if [ "$first" = 1 ]; then
      first=0
    else
      printf '\033[%dA\r' "$lines"
    fi
    lines=0

    for ((i = 0; i < n; i++)); do
      local did label row_color label_color mark mark_color cursor installed
      did="${detected[$i]}"
      label=$(target_label "$did")
      note=$(detection_note "$did")
      if [ "${selected[$i]}" = 1 ]; then
        mark="[x]"
        mark_color="$GREEN"
      else
        mark="[ ]"
        mark_color="$DIM"
      fi
      if [ "$i" = "$idx" ]; then
        cursor=">"
        row_color="${CYAN}${BOLD}"
        label_color="$BOLD"
      else
        cursor=" "
        row_color=""
        label_color=""
      fi

      label="${label:0:$label_w}"
      while [ "${#label}" -lt "$label_w" ]; do
        label="${label} "
      done

      printf '\033[2K  %s%s%s %s%s%s %s%s%s' \
        "$row_color" "$cursor" "$RESET" \
        "$mark_color" "$mark" "$RESET" \
        "$label_color" "$label" "$RESET"

      installed=0
      if is_installed_target "$did"; then
        installed=1
      fi

      if [ "$installed" = 1 ]; then
        tag="installed"
        tag_color="$GREEN"
      else
        tag="not installed"
        tag_color="$DIM"
      fi

      if [ "$avail" -gt 0 ]; then
        if [ "${#tag}" -le "$avail" ]; then
          printf '   %s%s%s' "$tag_color" "$tag" "$RESET"
          rem=$((avail - ${#tag}))
          if [ "$rem" -ge 4 ]; then
            note_show="${note:0:$((rem - 3))}"
            printf '%s · %s%s' "$DIM" "$note_show" "$RESET"
          fi
        else
          printf '   %s%s%s' "$tag_color" "${tag:0:$avail}" "$RESET"
        fi
      fi

      printf '\n'
      lines=$((lines + 1))
    done

    if [ -n "$msg" ]; then
      printf '\033[2K  %s%s%s\n' "$YELLOW" "$msg" "$RESET"
    else
      printf '\033[2K\n'
    fi
    lines=$((lines + 1))

    key=$(read_key)
    msg=""

    case "$key" in
      UP)
        [ "$idx" -gt 0 ] && idx=$((idx - 1))
        ;;
      DOWN)
        [ "$idx" -lt $((n - 1)) ] && idx=$((idx + 1))
        ;;
      SPACE)
        if [ "${selected[$idx]}" = 1 ]; then
          selected[$idx]=0
        else
          selected[$idx]=1
        fi
        ;;
      ALL)
        all_on=1
        for ((i = 0; i < n; i++)); do
          [ "${selected[$i]}" = 1 ] || all_on=0
        done
        for ((i = 0; i < n; i++)); do
          if [ "$all_on" = 1 ]; then
            selected[$i]=0
          else
            selected[$i]=1
          fi
        done
        ;;
      ENTER)
        count=0
        for ((i = 0; i < n; i++)); do
          [ "${selected[$i]}" = 1 ] && count=$((count + 1))
        done
        if [ "$count" -eq 0 ]; then
          msg="Select at least one CLI (space to toggle)."
          continue
        fi
        break
        ;;
      QUIT|EOF)
        printf '\033[?25h'
        CURSOR_HIDDEN=0
        exec 3<&-
        printf '\n'
        die "Cancelled."
        ;;
    esac
  done

  printf '\033[?25h'
  CURSOR_HIDDEN=0
  exec 3<&-
  printf '\n'

  for ((i = 0; i < n; i++)); do
    if [ "${selected[$i]}" = 1 ]; then
      add_selected "${detected[$i]}"
    fi
  done
}

is_installed_target() {
  local dest
  dest=$(target_dest "$1")
  [ -e "$dest" ] && is_ours "$dest"
}

terminal_columns() {
  local cols=""
  if [ -n "$TTY_DEVICE" ]; then
    cols=$(stty size <"$TTY_DEVICE" 2>/dev/null | awk '{print $2}' || true)
  fi
  if [ -z "$cols" ]; then
    cols=$(tput cols 2>/dev/null || true)
  fi
  case "$cols" in
    ''|*[!0-9]*) cols="${COLUMNS:-80}" ;;
  esac
  [ "$cols" -ge 20 ] 2>/dev/null || cols=80
  printf '%s' "$cols"
}

detection_brief() {
  local id="$1"
  if detect_target "$id"; then
    if [ -n "$DETECT_CMD" ] && [ -n "$DETECT_DIR" ]; then
      printf 'binary + config'
    elif [ -n "$DETECT_CMD" ]; then
      printf 'binary'
    else
      printf 'config'
    fi
  else
    printf '-'
  fi
}

print_target_list() {
  printf '%-10s %-20s %-16s %-14s %s\n' "ID" "CLI" "DETECTED" "STATUS" "DESTINATION"
  local id status status_color
  while IFS= read -r id; do
    if is_installed_target "$id"; then
      status="installed"
      status_color="$GREEN"
    else
      status="not installed"
      status_color=""
    fi
    printf '%-10s %-20s %-16s %s%-14s%s %s\n' "$id" "$(target_label "$id")" "$(detection_brief "$id")" "$status_color" "$status" "$RESET" "$(display_path "$(target_dest "$id")")"
  done <<EOF
$(target_ids)
EOF
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      -h|--help)
        usage
        exit 0
        ;;
      -v|--version)
        printf 'easy-setup %s\n' "$VERSION"
        exit 0
        ;;
      --all)
        ALL=1
        ;;
      --cli)
        [ $# -ge 2 ] || die "--cli requires a comma-separated value"
        CLI_LIST="$2"
        shift
        ;;
      --cli=*)
        CLI_LIST="${1#*=}"
        ;;
      --dry-run|-n)
        DRY_RUN=1
        ;;
      --uninstall)
        MODE="uninstall"
        ;;
      --list)
        LIST_ONLY=1
        ;;
      --no-color)
        NO_COLOR_FLAG=1
        ;;
      *)
        die "Unknown option: $1 (try --help)"
        ;;
    esac
    shift
  done
}

main() {
  parse_args "$@"
  setup_colors
  trap cleanup EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM

  [ -n "${HOME:-}" ] || die "HOME is not set"
  locate_script_dir

  if [ -r /dev/tty ] && [ -w /dev/tty ] && ( exec < /dev/tty ) 2>/dev/null; then
    TTY_DEVICE=/dev/tty
  fi

  if [ "$LIST_ONLY" = 1 ]; then
    print_target_list
    return 0
  fi

  printf '%s%s easy-setup %s%s %sinstaller%s\n' "$BOLD" "$CYAN" "" "$RESET" "$DIM" "$RESET"
  printf '%sProject foundations for AI coding agents%s\n\n' "$DIM" "$RESET"

  if [ -n "$CLI_LIST" ]; then
    select_from_cli_list "$CLI_LIST"
  elif [ "$ALL" = 1 ]; then
    select_all_detected
  else
    interactive_select
  fi

  [ "${#SELECTED_IDS[@]}" -gt 0 ] || die "No target selected"

  local failures=0 omp_selected=0 id label dest
  local -a to_install=()

  for id in "${SELECTED_IDS[@]}"; do
    label=$(target_label "$id")
    dest=$(target_dest "$id")
    if [ "$id" = omp ]; then
      omp_selected=1
    fi

    if [ "$MODE" = uninstall ]; then
      uninstall_one "$label" "$dest" || failures=$((failures + 1))
    elif [ "$DRY_RUN" = 1 ]; then
      if [ -e "$dest" ]; then
        if is_ours "$dest"; then
          printf '%s[dry-run]%s would update %s -> %s\n' "$CYAN" "$RESET" "$label" "$(display_path "$dest")"
        else
          warn "[dry-run] would refuse to overwrite $(display_path "$dest") (not an ${SKILL_NAME} skill)"
          failures=$((failures + 1))
        fi
      else
        printf '%s[dry-run]%s would install %s -> %s\n' "$CYAN" "$RESET" "$label" "$(display_path "$dest")"
      fi
    else
      to_install[${#to_install[@]}]="$id"
    fi
  done

  if [ "${#to_install[@]}" -gt 0 ]; then
    resolve_source
    for id in "${to_install[@]}"; do
      label=$(target_label "$id")
      dest=$(target_dest "$id")
      install_one "$label" "$dest" || failures=$((failures + 1))
    done
  fi

  if [ "$MODE" = install ] && [ "$DRY_RUN" = 0 ] && [ "$omp_selected" = 1 ] && [ "$failures" -eq 0 ]; then
    ensure_omp_allowlist
  fi

  printf '\n'
  if [ "$MODE" = uninstall ]; then
    printf '%sUninstall finished.%s\n' "$BOLD" "$RESET"
  elif [ "$DRY_RUN" = 1 ]; then
    printf '%sDry run finished.%s No files were changed.\n' "$BOLD" "$RESET"
  elif [ "$failures" -eq 0 ]; then
    printf '%sEasy-setup is ready.%s Start a new session in your CLI, then ask the agent to set up or repair a project.\n' "$BOLD" "$RESET"
  fi

  [ "$failures" -eq 0 ] || exit 1
}

main "$@"
