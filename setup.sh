#!/usr/bin/env bash
# One-time setup for this robot project. Safe to run again at any time.
#
#   ./setup.sh                 interactive
#   ./setup.sh --yes           accept every default (useful for scripts)
#   ./setup.sh --team 1234     set the team number without asking
#   ./setup.sh --skip-build    don't run the first Gradle build
#
# Works on macOS, Linux and Windows (Git Bash, which comes with Git for Windows).

set -u

FRC_YEAR=2027
JAVA_MAJOR=25
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFS_FILE="$PROJECT_DIR/.wpilib/wpilib_preferences.json"
LOG_FILE="$PROJECT_DIR/build/setup.log"

ASSUME_YES=0
SKIP_BUILD=0
TEAM_ARG=""

# --------------------------------------------------------------------------
# Terminal UI helpers
# --------------------------------------------------------------------------
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    BOLD=$'\033[1m'; DIM=$'\033[2m'; RESET=$'\033[0m'
    RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; BLUE=$'\033[34m'; CYAN=$'\033[36m'
    IS_TTY=1
else
    BOLD=""; DIM=""; RESET=""; RED=""; GREEN=""; YELLOW=""; BLUE=""; CYAN=""
    IS_TTY=0
fi

STEP=0
TOTAL_STEPS=6
WARNINGS=()

banner() {
    printf '\n%s' "$BLUE$BOLD"
    printf '  ┌──────────────────────────────────────────────┐\n'
    printf '  │          FRC Robot Project · Setup           │\n'
    printf '  │                 WPILib %s                  │\n' "$FRC_YEAR"
    printf '  └──────────────────────────────────────────────┘\n'
    printf '%s\n' "$RESET"
}

step() {
    STEP=$((STEP + 1))
    printf '\n%s[%d/%d]%s %s%s%s\n' "$CYAN$BOLD" "$STEP" "$TOTAL_STEPS" "$RESET" "$BOLD" "$1" "$RESET"
}

ok()   { printf '  %s✓%s %s\n' "$GREEN" "$RESET" "$1"; }
info() { printf '  %s·%s %s\n' "$DIM" "$RESET" "$1"; }
warn() { printf '  %s!%s %s\n' "$YELLOW" "$RESET" "$1"; WARNINGS+=("$1"); }
fail() { printf '  %s✗%s %s\n' "$RED" "$RESET" "$1"; }

# ask "Question" "default" -> echoes the answer
ask() {
    local question="$1" default="${2:-}" answer=""
    if [ "$ASSUME_YES" = 1 ] || [ ! -r /dev/tty ]; then
        printf '%s\n' "$default"
        return
    fi
    if [ -n "$default" ]; then
        printf '  %s?%s %s %s[%s]%s ' "$BLUE" "$RESET" "$question" "$DIM" "$default" "$RESET" >/dev/tty
    else
        printf '  %s?%s %s ' "$BLUE" "$RESET" "$question" >/dev/tty
    fi
    IFS= read -r answer </dev/tty || answer=""
    printf '%s\n' "${answer:-$default}"
}

# confirm "Question" [Y|N] -> exit status 0 for yes
confirm() {
    local question="$1" default="${2:-Y}" hint answer
    if [ "$default" = Y ]; then hint="Y/n"; else hint="y/N"; fi
    answer="$(ask "$question ($hint)" "")"
    [ -z "$answer" ] && answer="$default"
    case "$answer" in [Yy]*) return 0 ;; *) return 1 ;; esac
}

# run_with_spinner "Message" command args... -> output goes to $LOG_FILE
run_with_spinner() {
    local message="$1"; shift
    mkdir -p "$(dirname "$LOG_FILE")"
    : >"$LOG_FILE"
    "$@" >>"$LOG_FILE" 2>&1 &
    local pid=$! start=$SECONDS i=0 width last
    local frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
    if [ "$IS_TTY" = 1 ]; then
        width=$(( $(tput cols 2>/dev/null || echo 80) - 20 ))
        [ "$width" -lt 20 ] && width=20
        printf '\033[?25l' # hide cursor
        while kill -0 "$pid" 2>/dev/null; do
            last="$(tail -n 1 "$LOG_FILE" 2>/dev/null | tr -d '\r' | cut -c1-"$width")"
            printf '\r\033[K  %s%s%s %s %s(%ds)%s %s%s%s' \
                "$CYAN" "${frames[i++ % 10]}" "$RESET" "$message" "$DIM" $((SECONDS - start)) "$RESET" \
                "$DIM" "$last" "$RESET"
            sleep 0.1
        done
        printf '\r\033[K\033[?25h'
    else
        info "$message..."
    fi
    wait "$pid"
}

[ "$IS_TTY" = 1 ] && trap 'printf "\033[?25h"' EXIT

# --------------------------------------------------------------------------
# Arguments
# --------------------------------------------------------------------------
while [ $# -gt 0 ]; do
    case "$1" in
        -y|--yes) ASSUME_YES=1 ;;
        --skip-build) SKIP_BUILD=1 ;;
        --team) TEAM_ARG="${2:-}"; shift ;;
        --team=*) TEAM_ARG="${1#--team=}" ;;
        -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) fail "Unknown option: $1 (try --help)"; exit 2 ;;
    esac
    shift
done

cd "$PROJECT_DIR" || exit 1

# --------------------------------------------------------------------------
# Platform
# --------------------------------------------------------------------------
case "$(uname -s)" in
    Darwin) OS=mac ;;
    Linux) OS=linux ;;
    MINGW*|MSYS*|CYGWIN*) OS=windows ;;
    *) OS=other ;;
esac

# WPILib installs into a folder named for its version: "2027" for the release, or
# something like "2027_beta1" before it. Collect every 2027 install, release first, then
# newest pre-release.
if [ "$OS" = windows ]; then
    WPILIB_ROOTS="$(cygpath -u "${PUBLIC:-C:\\Users\\Public}" 2>/dev/null || echo /c/Users/Public)/wpilib"
elif [ "$OS" = linux ]; then
    WPILIB_ROOTS="${XDG_DATA_HOME:-$HOME/.local/share}/wpilib $HOME/wpilib"
else
    WPILIB_ROOTS="$HOME/wpilib"
fi
WPILIB_HOMES=""
for root in $WPILIB_ROOTS; do
    [ -d "$root/$FRC_YEAR" ] && WPILIB_HOMES="$WPILIB_HOMES $root/$FRC_YEAR"
    for dir in $(ls -d "$root/${FRC_YEAR}"_* 2>/dev/null | sort -r); do
        WPILIB_HOMES="$WPILIB_HOMES $dir"
    done
done

banner
printf '  Sets up this project on your computer: Java, git, team number,\n'
printf '  git hooks, and the first build. Safe to run again any time.\n'

# --------------------------------------------------------------------------
# 1. Java
# --------------------------------------------------------------------------
step "Java $JAVA_MAJOR"

java_major() { # prints the major version of the java binary given
    "$1" -version 2>&1 | sed -n 's/.*version "\([0-9]*\).*/\1/p' | head -n 1
}

FOUND_JAVA_HOME=""
FOUND_FROM=""
try_java_home() {
    local home="$1" from="$2" bin
    [ -n "$FOUND_JAVA_HOME" ] && return
    [ -z "$home" ] && return
    for bin in "$home/bin/java" "$home/bin/java.exe" "$home/Contents/Home/bin/java"; do
        if [ -x "$bin" ] && [ "$(java_major "$bin")" = "$JAVA_MAJOR" ]; then
            FOUND_JAVA_HOME="${bin%/bin/java*}"
            FOUND_FROM="$from"
            return
        fi
    done
}

for home in $WPILIB_HOMES; do
    try_java_home "$home/jdk" "WPILib $(basename "$home")"
done
try_java_home "${JAVA_HOME:-}" "JAVA_HOME"
if [ -z "$FOUND_JAVA_HOME" ] && command -v java >/dev/null 2>&1; then
    JAVA_ON_PATH="$(command -v java)"
    if [ "$(java_major "$JAVA_ON_PATH")" = "$JAVA_MAJOR" ]; then
        # Resolve symlinks like /usr/bin/java to the real JDK folder.
        if [ "$OS" = mac ] && [ -x /usr/libexec/java_home ]; then
            try_java_home "$(/usr/libexec/java_home -v "$JAVA_MAJOR" 2>/dev/null)" "PATH"
        else
            REAL="$(readlink -f "$JAVA_ON_PATH" 2>/dev/null || echo "$JAVA_ON_PATH")"
            try_java_home "${REAL%/bin/java*}" "PATH"
        fi
    fi
fi
if [ -z "$FOUND_JAVA_HOME" ] && [ "$OS" = mac ] && [ -x /usr/libexec/java_home ]; then
    try_java_home "$(/usr/libexec/java_home -v "$JAVA_MAJOR" 2>/dev/null)" "installed JDKs"
fi

if [ -z "$FOUND_JAVA_HOME" ]; then
    fail "No Java $JAVA_MAJOR found."
    printf '\n    Install WPILib %s, which includes the right JDK and VS Code:\n' "$FRC_YEAR"
    printf '    %shttps://docs.wpilib.org/en/stable/docs/zero-to-robot/step-2/wpilib-setup.html%s\n' "$BOLD" "$RESET"
    printf '\n    Then run %s./setup.sh%s again.\n\n' "$BOLD" "$RESET"
    exit 1
fi

export JAVA_HOME="$FOUND_JAVA_HOME"
export PATH="$JAVA_HOME/bin:$PATH"
ok "Found Java $JAVA_MAJOR ($FOUND_FROM)"
info "$JAVA_HOME"

# Make JAVA_HOME permanent, so builds from the terminal and the git hook use it too.
if [ "$FOUND_FROM" != "JAVA_HOME" ] && [ "$FOUND_FROM" != "PATH" ] && [ "$OS" != windows ]; then
    case "${SHELL:-}" in
        */zsh) PROFILE="$HOME/.zshrc" ;;
        */bash) if [ "$OS" = mac ]; then PROFILE="$HOME/.bash_profile"; else PROFILE="$HOME/.bashrc"; fi ;;
        *) PROFILE="" ;;
    esac
    MARKER="# Added by FRC robot project setup.sh"
    if [ -n "$PROFILE" ] && grep -qF "$MARKER" "$PROFILE" 2>/dev/null; then
        ok "JAVA_HOME is already in $(basename "$PROFILE") (open a new terminal to pick it up)"
    elif [ -n "$PROFILE" ]; then
        if confirm "Add JAVA_HOME to ~/$(basename "$PROFILE") so every terminal uses this JDK?" Y; then
            printf '\n%s\nexport JAVA_HOME="%s"\nexport PATH="$JAVA_HOME/bin:$PATH"\n' \
                "$MARKER" "$JAVA_HOME" >>"$PROFILE"
            ok "Added to ~/$(basename "$PROFILE") (takes effect in new terminals)"
        else
            warn "JAVA_HOME not set permanently: the commit hook will skip formatting in terminals without it"
        fi
    else
        warn "Set JAVA_HOME=$JAVA_HOME in your shell profile so the commit hook can format code"
    fi
elif [ "$OS" = windows ] && [ "$FOUND_FROM" != "JAVA_HOME" ] && [ "$FOUND_FROM" != "PATH" ]; then
    warn "Set the JAVA_HOME environment variable to $(cygpath -w "$JAVA_HOME" 2>/dev/null || echo "$JAVA_HOME") (Start > \"environment variables\")"
fi

# --------------------------------------------------------------------------
# 2. Git
# --------------------------------------------------------------------------
step "Git"

if ! command -v git >/dev/null 2>&1; then
    fail "git is not installed. Install it from https://git-scm.com and run ./setup.sh again."
    exit 1
fi
ok "$(git --version)"

GIT_NAME="$(git config --get user.name || true)"
GIT_EMAIL="$(git config --get user.email || true)"
if [ -n "$GIT_NAME" ] && [ -n "$GIT_EMAIL" ]; then
    ok "Committing as $GIT_NAME <$GIT_EMAIL>"
elif [ "$ASSUME_YES" = 1 ]; then
    warn "Git name/email not set. Run: git config --global user.name \"Your Name\" (and user.email)"
else
    info "Git needs your name and email to label your commits."
    GIT_NAME="$(ask "Your name:" "$GIT_NAME")"
    GIT_EMAIL="$(ask "Your email (use the one on your GitHub account):" "$GIT_EMAIL")"
    if [ -n "$GIT_NAME" ] && [ -n "$GIT_EMAIL" ]; then
        git config --global user.name "$GIT_NAME"
        git config --global user.email "$GIT_EMAIL"
        ok "Committing as $GIT_NAME <$GIT_EMAIL>"
    else
        warn "Git name/email not set; commits may be labeled with your computer's name"
    fi
fi

# --------------------------------------------------------------------------
# 3. Team number
# --------------------------------------------------------------------------
step "Team number"

CURRENT_TEAM="$(sed -n 's/.*"teamNumber"[[:space:]]*:[[:space:]]*\(-\{0,1\}[0-9]*\).*/\1/p' "$PREFS_FILE" 2>/dev/null)"
case "${CURRENT_TEAM:-0}" in -*|0|"") CURRENT_TEAM=0 ;; esac

if [ -n "$TEAM_ARG" ]; then
    TEAM="$TEAM_ARG"
elif [ "$CURRENT_TEAM" != 0 ]; then
    TEAM="$(ask "Team number:" "$CURRENT_TEAM")"
else
    TEAM="$(ask "Team number (used to find the robot when deploying):" "")"
fi

if [ -z "$TEAM" ] || [ "$TEAM" = 0 ]; then
    warn "No team number set. Deploying needs one: run ./setup.sh again or edit .wpilib/wpilib_preferences.json"
elif ! printf '%s' "$TEAM" | grep -qE '^[0-9]{1,5}$'; then
    warn "\"$TEAM\" isn't a team number; left it at $CURRENT_TEAM"
elif [ "$TEAM" = "$CURRENT_TEAM" ]; then
    ok "Team $TEAM"
else
    sed -i.bak "s/\"teamNumber\"[[:space:]]*:[[:space:]]*-\{0,1\}[0-9]*/\"teamNumber\": $TEAM/" "$PREFS_FILE" &&
        rm -f "$PREFS_FILE.bak"
    ok "Team $TEAM (saved to .wpilib/wpilib_preferences.json, commit it for the whole team)"
fi

# --------------------------------------------------------------------------
# 4. Git hooks
# --------------------------------------------------------------------------
step "Git hooks"

if [ -d .git ] || git rev-parse --git-dir >/dev/null 2>&1; then
    chmod +x .githooks/* gradlew 2>/dev/null
    git config core.hooksPath .githooks
    ok "Pre-commit hook installed (formats your code with Spotless on commit)"
else
    warn "Not a git repository (downloaded as a zip?). Clone the repo with git to get the commit hook."
fi

# --------------------------------------------------------------------------
# 5. Editors
# --------------------------------------------------------------------------
step "Editors"

FOUND_EDITOR=0
if command -v code >/dev/null 2>&1; then
    FOUND_EDITOR=1
    EXTENSIONS="$(sed -n 's/^[[:space:]]*"\([A-Za-z0-9-]*\.[A-Za-z0-9-]*\)",\{0,1\}[[:space:]]*$/\1/p' .vscode/extensions.json 2>/dev/null)"
    INSTALLED="$(code --list-extensions 2>/dev/null | tr '[:upper:]' '[:lower:]')"
    MISSING=""
    for ext in $EXTENSIONS; do
        lower="$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"
        printf '%s\n' "$INSTALLED" | grep -qx "$lower" || MISSING="$MISSING $ext"
    done
    if [ -z "$MISSING" ]; then
        ok "VS Code: all recommended extensions installed"
    elif confirm "Install recommended VS Code extensions?$MISSING" Y; then
        for ext in $MISSING; do
            if code --install-extension "$ext" >/dev/null 2>&1; then ok "VS Code: installed $ext"; else warn "VS Code: couldn't install $ext"; fi
        done
    else
        info "VS Code will suggest the extensions when you open the folder"
    fi
fi
if { [ "$OS" = mac ] && ls -d /Applications/IntelliJ*.app >/dev/null 2>&1; } || command -v idea >/dev/null 2>&1; then
    FOUND_EDITOR=1
    ok "IntelliJ: open this folder and install the suggested plugins when prompted"
    info "Set Settings > Build Tools > Gradle > Gradle JVM to: $JAVA_HOME"
fi
if [ "$FOUND_EDITOR" = 0 ]; then
    info "No editor found from the command line. Open the folder in WPILib VS Code or IntelliJ."
fi

# --------------------------------------------------------------------------
# 6. First build
# --------------------------------------------------------------------------
step "First build"

if [ "$SKIP_BUILD" = 1 ]; then
    info "Skipped (--skip-build)"
else
    info "Downloads WPILib and tools the first time, which can take a few minutes."
    if run_with_spinner "Building" ./gradlew build --console=plain; then
        ok "Build succeeded"
    else
        fail "Build failed. Last lines of the log:"
        tail -n 20 "$LOG_FILE" | sed 's/^/      /'
        printf '\n    Full log: %s\n\n' "build/setup.log"
        exit 1
    fi
fi

# --------------------------------------------------------------------------
# Summary
# --------------------------------------------------------------------------
printf '\n%s' "$GREEN$BOLD"
printf '  ┌──────────────────────────────────────────────┐\n'
printf '  │                You are all set               │\n'
printf '  └──────────────────────────────────────────────┘\n'
printf '%s\n' "$RESET"

if [ ${#WARNINGS[@]} -gt 0 ]; then
    printf '  %sNeeds attention:%s\n' "$YELLOW$BOLD" "$RESET"
    for w in "${WARNINGS[@]}"; do printf '  %s!%s %s\n' "$YELLOW" "$RESET" "$w"; done
    printf '\n'
fi

printf '  %sEveryday commands%s\n' "$BOLD" "$RESET"
printf '    %-28s %s\n' "./gradlew build" "compile, format, test"
printf '    %-28s %s\n' "./gradlew deploy" "deploy to the robot"
printf '    %-28s %s\n' "./gradlew simulateJava" "run the simulator"
printf '    %-28s %s\n' "./gradlew analyze" "code-quality reports"
printf '\n'
printf '  %sMade with ❤️  by Kedar Abhyankar%s\n\n' "$DIM" "$RESET"
