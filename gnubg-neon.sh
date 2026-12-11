#!/usr/bin/env bash
# ==============================================================================
# RAW INTERFACE // postsonde
# Project:  gnubg-neon (Debian / MX Linux / Ubuntu)
# Author:   postsonde.github.io
# License:  GNU GPLv3
# ==============================================================================
set -euo pipefail

# ==============================================================================
# SEGMENT 1: PROJECT CONFIGURATION
# ==============================================================================
PROJECT_ID="gnubg-neon"
RAW_SCRIPT_URL="https://githubusercontent.com"
PROJECT_TITLE="GNUBG-NEON  ::  RAW INTERFACE SUITE"
SCRIPT_CMD="./gnubg-neon.sh"
INSTALL_DIR="$HOME/.local/bin"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/$PROJECT_ID"
CONFIG_FILE="$CONFIG_DIR/config"
THEME_FILE="$CONFIG_DIR/theme"
PIECES_FILE="$CONFIG_DIR/pieces"

BASHRC_START="# >>> ${PROJECT_ID} start >>>"
BASHRC_END="# <<< ${PROJECT_ID} end <<<"

REQUIRED_PKGS=("gnubg" "python3")
OPTIONAL_PKGS=()

# ==============================================================================
# SEGMENT 2: DRACULA PALETTE & CORE UI HELPERS
# ==============================================================================
PURPLE='\033[38;2;189;147;249m'
PINK='\033[38;2;255;121;198m'
CYAN='\033[38;2;139;233;253m'
GREEN='\033[38;2;80;250;123m'
YELLOW='\033[38;2;241;250;140m'
RED='\033[38;2;255;85;85m'
COMMENT='\033[38;2;98;114;164m'
BOLD='\033[1m'
NC='\033[0m'

info()  { echo -e "${CYAN}[>]${NC} $1"; }
ok()    { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1" >&2; }

TTY_OK=0
if (: </dev/tty) 2>/dev/null; then
    TTY_OK=1
fi

show_banner() {
    local mode="${1:-SETUP}"
    local header="${PROJECT_TITLE} :: ${mode}"
    echo -e "${PURPLE}${BOLD}"
    printf "  ⚡ RAW INTERFACE // postsonde·\n"
    printf "  ╭──────────────────────────────────────────────────────────╮\n"
    printf "  │  %-56s│\n" "$header"
    printf "  ╰──────────────────────────────────────────────────────────╯\n"
    echo -e "${NC}"
}

abort_installer() {
    tput cnorm 2>/dev/null || true
    echo
    warn "Aborted by user. No further changes made."
    exit 0
}

trap 'abort_installer' INT TERM

ask_yes() {
    local prompt="$1"
    local default="${2:-n}"
    local hint="[y/N, 0=abort]"
    local reply=""

    [[ "$default" == "y" ]] && hint="[Y/n, 0=abort]"
    [[ $TTY_OK -ne 1 ]] && { [[ "$default" == "y" ]]; return; }

    read -r -p "$(echo -e "${CYAN}[?]${NC} ${prompt} ${COMMENT}${hint}${NC}: ")" reply </dev/tty || reply=""
    [[ "$reply" == "0" || "${reply,,}" == "q" ]] && abort_installer
    reply="${reply:-$default}"
    case "${reply,,}" in
        y|yes|j|ja) return 0 ;;
        *)          return 1 ;;
    esac
}

run_root() {
    if [[ $EUID -eq 0 ]]; then
        "$@"
    else
        command -v sudo >/dev/null 2>&1 || { error "sudo is missing."; return 1; }
        sudo "$@"
    fi
}

# ==============================================================================
# SEGMENT 3: DISTRO & DEPENDENCY ENGINE (nala -> apt Fallback)
# ==============================================================================
pkg_installed() {
    dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"
}

check_distro() {
    if [[ ! -r /etc/os-release ]]; then
        error "/etc/os-release not found. Supported OS: Debian, MX Linux, Ubuntu."
        exit 1
    fi
    # shellcheck disable=SC1091
    . /etc/os-release

    if command -v nala >/dev/null 2>&1; then
        PKG_MGR="nala"
    elif command -v apt >/dev/null 2>&1; then
        PKG_MGR="apt"
    else
        error "Neither 'nala' nor 'apt' found."
        exit 1
    fi
    info "System: ${BOLD}${PRETTY_NAME:-$ID}${NC} (package manager: ${CYAN}${PKG_MGR}${NC})"
}

install_pkgs() {
    local missing=() pkg
    for pkg in "$@"; do
        pkg_installed "$pkg" || missing+=("$pkg")
    done
    [[ ${#missing[@]} -eq 0 ]] && return 0

    warn "Missing packages: ${BOLD}${missing[*]}${NC}"
    if ! ask_yes "Install missing packages via $PKG_MGR?" y; then
        warn "Skipped package installation."
        return 1
    fi

    run_root "$PKG_MGR" update
    run_root "$PKG_MGR" install -y "${missing[@]}"
    ok "Packages installed."
}

check_dependencies() {
    info "Scanning dependencies..."
    local missing_req=() pkg

    for pkg in "${REQUIRED_PKGS[@]}"; do
        if pkg_installed "$pkg"; then
            echo -e "  ${GREEN}[OK]${NC} $pkg"
        else
            echo -e "  ${RED}[MISSING]${NC} $pkg"
            missing_req+=("$pkg")
        fi
    done

    if [[ ${#missing_req[@]} -gt 0 ]]; then
        install_pkgs "${missing_req[@]}" || { error "Required dependencies missing."; exit 1; }
    fi
}

# ==============================================================================
# SEGMENT 4: FILE & BASHRC HOOK HELPERS
# ==============================================================================
inject_bashrc_block() {
    local content="$1"
    local bashrc="$HOME/.bashrc"
    touch "$bashrc"
    cp "$bashrc" "${bashrc}.bak.$(date +%Y%m%d%H%M%S)"
    sed -i "/^${BASHRC_START//\//\\/}$/,/^${BASHRC_END//\//\\/}$/d" "$bashrc"
    {
        echo ""
        echo "$BASHRC_START"
        echo "$content"
        echo "$BASHRC_END"
    } >> "$bashrc"
    ok "Hook injected into ~/.bashrc"
}

remove_bashrc_block() {
    local bashrc="$HOME/.bashrc"
    if [[ -f "$bashrc" ]] && grep -Fq "$BASHRC_START" "$bashrc"; then
        cp "$bashrc" "${bashrc}.bak.$(date +%Y%m%d%H%M%S)"
        sed -i "/^${BASHRC_START//\//\\/}$/,/^${BASHRC_END//\//\\/}$/d" "$bashrc"
        ok "Removed ~/.bashrc hook."
    fi
}
# ==============================================================================
# SEGMENT 5: NEON THEME & PIECE DEFINITIONS + INTERACTIVE LIVE-PREVIEW TUI
# ==============================================================================
USE_TUI_MENU=1
TUI_SELECTED="cyberpunk"

THEME_LIST=(
    "cyberpunk|Cyberpunk Neon|Neon Pink & Electric Cyan"
    "turkuaz|Turkuaz|Electric Turquoise & Neon Orange"
    "turkuaz-inv|Turkuaz Inverted|Neon Orange & Electric Turquoise"
    "dracula|Dracula|Dracula Pink & Vivid Cyan"
    "gruvbox|Gruvbox Neon|Copper Orange & Electric Lime"
    "synthwave-84|Synthwave '84|80s Magenta & Sunset Gold"
    "emerald-gold|Emerald & Gold|Toxic Emerald & Radiant Gold"
    "crimson-ice|Crimson & Ice|Neon Crimson & Glacier Cyan"
    "ultraviolet|Ultraviolet|Electric Violet & Acid Lime"
    "solarized-teal|Solarized Ocean|Ocean Teal & Warm Amber"
)

PIECES_LIST=(
    "dual-discs|Dual Discs|Filled Checkers (● vs ●)"
    "discs|Discs & Rings|Filled vs Hollow (● vs ○)"
    "classic|Classic ASCII|Standard Letters (X vs O)"
    "diamonds|Dual Diamonds|Filled Diamonds (◆ vs ◆)"
    "squares|Neon Squares|Filled vs Hollow (■ vs □)"
    "stars|Cyber Stars|Filled vs Hollow (★ vs ☆)"
)

get_theme_preview_codes() {
    case "$1" in
        cyberpunk)      echo "201 51 61 146 46 214 196" ;;
        turkuaz)        echo "45 208 24 109 87 220 196" ;;
        turkuaz-inv)    echo "208 45 24 109 87 220 196" ;;
        dracula)        echo "212 117 61 146 84 228 203" ;;
        gruvbox)        echo "208 154 95 180 142 214 167" ;;
        synthwave-84)   echo "199 220 54 141 51 226 196" ;;
        emerald-gold)   echo "46 220 23 108 82 214 196" ;;
        crimson-ice)    echo "197 87 53 110 84 221 196" ;;
        ultraviolet)    echo "135 154 55 141 51 214 196" ;;
        solarized-teal) echo "37 214 23 109 84 220 196" ;;
        *)              echo "201 51 61 146 46 214 196" ;;
    esac
}

get_piece_symbols() {
    case "$1" in
        dual-discs) echo "● ●" ;;
        discs)      echo "● ○" ;;
        classic)    echo "X O" ;;
        diamonds)   echo "◆ ◆" ;;
        squares)    echo "■ □" ;;
        stars)      echo "★ ☆" ;;
        *)          echo "● ●" ;;
    esac
}

print_preview_row() {
    local content="$1"
    local plain
    plain="$(printf '%b' "$content" | sed 's/\x1b\[[0-9;]*m//g')"
    local pad=$(( 56 - ${#plain} ))
    [ $pad -lt 0 ] && pad=0
    printf "  ${PINK}│${NC}  %b%*s${PINK}│${NC}\n" "$content" "$pad" ""
}

render_board_preview() {
    local tid="$1"
    local label_title="$2"
    local pid="${3:-dual-discs}"
    local codes syms px po
    codes="$(get_theme_preview_codes "$tid")"
    read -r cx co cb cn cp cw ca <<< "$codes"
    syms="$(get_piece_symbols "$pid")"
    read -r px po <<< "$syms"

    local X="\033[1;38;5;${cx}m"
    local O="\033[1;38;5;${co}m"
    local B="\033[38;5;${cb}m"
    local N="\033[38;5;${cn}m"
    local P="\033[1;38;5;${cp}m"
    local W="\033[38;5;${cw}m"
    local A="\033[1;38;5;${ca}m"
    local D="\033[38;5;245m"
    local R="\033[0m"

    local header="LIVE PREVIEW: ${label_title^^}"
    local fill_len=$(( 55 - ${#header} ))
    [ $fill_len -lt 1 ] && fill_len=1
    local fill_str=""
    for ((i = 0; i < fill_len; i++)); do fill_str+="─"; done

    echo -e "  ${PINK}${BOLD}╭─ ${header} ${fill_str}╮${R}"
    print_preview_row ""
    print_preview_row "${P}GNU Backgammon${R}  ${D}Position ID: 4NvgATDgc/ABMA${R}"
    print_preview_row "${B}+${N}13${B}-${N}14${B}-${N}15${B}-${N}16${B}-${N}17${B}-${N}18${B}-----${N}19${B}-${N}20${B}-${N}21${B}-${N}22${B}-${N}23${B}-${N}24${B}-+${R}   ${O}${po}: gnubg${R}"
    print_preview_row "${B}|${R} ${X}${px}${R}           ${O}${po}${R} ${O}${po}${R} ${B}|${R}   ${B}|${R} ${O}${po}${R}             ${X}${px}${R} ${B}|${R}   ${O}0 Punkt${R}"
    print_preview_row "${B}|${R} ${X}${px}${R}           ${O}${po}${R}   ${B}|${R}${B}BAR${R}${B}|${R} ${O}${po}${R}             ${X}${px}${R} ${B}|${R}   ${A}(Doppler:1)${R}"
    print_preview_row "${B}|${R} ${O}${po}${R}           ${X}${px}${R}   ${B}|${R}   ${B}|${R} ${X}${px}${R}             ${O}${po}${R} ${B}|${R}   ${X}Wurf 51${R}"
    print_preview_row "${B}+${N}12${B}-${N}11${B}-${N}10${B}--${N}9${B}--${N}8${B}--${N}7${B}------${N}6${B}--${N}5${B}--${N}4${B}--${N}3${B}--${N}2${B}--${N}1${B}-+${R}   ${X}${px}: user${R}"
    print_preview_row "${P}1.${R} ${D}2-ply${R} ${P}13/10 13/9${R} ${D}Eq:${R}${P}+0,012${R}  ${N}2.${R} ${X}24/21 8/3${R} ${W}(-0,092)${R}"
    print_preview_row "${P}(user)${R}"
    print_preview_row ""
    echo -e "  ${PINK}${BOLD}╰──────────────────────────────────────────────────────────╯${R}"
}

tui_select_menu() {
    local mode="$1"
    local title="$2"
    local active_theme="${3:-cyberpunk}"
    local active_pieces="${4:-dual-discs}"
    local items=()
    if [[ "$mode" == "pieces" ]]; then
        items=("${PIECES_LIST[@]}")
    else
        items=("${THEME_LIST[@]}")
    fi

    local count=${#items[@]}
    local selected=0
    local key rest iid iname idesc i

    local current_val="$active_theme"
    [[ "$mode" == "pieces" ]] && current_val="$active_pieces"
    for ((i = 0; i < count; i++)); do
        IFS='|' read -r iid _ _ <<< "${items[$i]}"
        [[ "$iid" == "$current_val" ]] && selected=$i && break
    done

    if [[ $TTY_OK -ne 1 || $count -eq 0 ]]; then
        error "Interactive TUI requires a valid terminal (/dev/tty)."
        exit 1
    fi

    tput civis 2>/dev/null || true

    while true; do
        clear
        show_banner "${mode^^} SELECTOR"
        local bar_fill=$(( 55 - ${#title} ))
        [ $bar_fill -lt 1 ] && bar_fill=1
        local bar_str=""
        for ((i = 0; i < bar_fill; i++)); do bar_str+="─"; done
        echo -e "${PINK}${BOLD}  ╭─ ${title^^} ${bar_str}╮${NC}"
        printf "  ${PINK}│${NC}  ${COMMENT}%-56s${NC}${PINK}│${NC}\n" "Controls: [↑/↓] [j/k] Move | [Enter] OK | [q/0/Esc] Quit"
        echo -e "  ${PINK}├──────────────────────────────────────────────────────────┤${NC}"

        local sel_id="" sel_name=""
        for ((i = 0; i < count; i++)); do
            IFS='|' read -r iid iname idesc <<< "${items[$i]}"
            local label=""
            printf -v label "%-18s %s" "$iname" "($idesc)"
            local pad=$(( 54 - ${#label} ))
            [ $pad -lt 0 ] && pad=0
            if [[ $i -eq $selected ]]; then
                sel_id="$iid"
                sel_name="$iname"
                printf "  ${PINK}│${NC}  ${GREEN}${BOLD}❯ %s%*s${NC}${PINK}│${NC}\n" "$label" "$pad" ""
            else
                printf "  ${PINK}│${NC}    ${CYAN}%s%*s${NC}${PINK}│${NC}\n" "$label" "$pad" ""
            fi
        done

        echo -e "${PINK}${BOLD}  ╰──────────────────────────────────────────────────────────╯${NC}"
        if [[ "$mode" == "pieces" ]]; then
            render_board_preview "$active_theme" "${active_theme} + ${sel_name}" "$sel_id"
        else
            render_board_preview "$sel_id" "$sel_name" "$active_pieces"
        fi

        IFS= read -rsn1 key </dev/tty || key=""

        if [[ "$key" == $'\x1b' ]]; then
            read -rsn2 -t 0.05 rest </dev/tty || rest=""
            case "$rest" in
                "[A") ((selected = (selected - 1 + count) % count)) || true ;;
                "[B") ((selected = (selected + 1) % count)) || true ;;
                "")   abort_installer ;;
            esac
        else
            case "$key" in
                k|K)   ((selected = (selected - 1 + count) % count)) || true ;;
                j|J)   ((selected = (selected + 1) % count)) || true ;;
                "")    TUI_SELECTED="$sel_id"; tput cnorm 2>/dev/null || true; return 0 ;;
                q|Q|0) abort_installer ;;
            esac
        fi
    done
}
# ==============================================================================
# SEGMENT 6: EMBEDDED PYTHON ENGINE & RUNTIME INSTALLER
# ==============================================================================
write_runtime_binary() {
    mkdir -p "$INSTALL_DIR"
    if [[ -f "$INSTALL_DIR/$PROJECT_ID" ]]; then
        cp "$INSTALL_DIR/$PROJECT_ID" "$INSTALL_DIR/${PROJECT_ID}.bak.$(date +%Y%m%d_%H%M%S)"
        ok "Existing binary backed up."
    fi

    cat << 'PYEOF' > "$INSTALL_DIR/$PROJECT_ID"
#!/usr/bin/env python3
import ctypes, os, pty, re, signal, sys

CONFIG_DIR  = os.path.join(os.environ.get('XDG_CONFIG_HOME', os.path.expanduser('~/.config')), 'gnubg-neon')
THEME_FILE  = os.path.join(CONFIG_DIR, 'theme')
PIECES_FILE = os.path.join(CONFIG_DIR, 'pieces')

THEMES = {
    'cyberpunk':      (201, 51,  175, 109, 61, 146, 67,  46,  214, 196),
    'turkuaz':        (45,  208, 116, 215, 24, 109, 37,  87,  220, 196),
    'turkuaz-inv':    (208, 45,  215, 116, 24, 109, 37,  87,  220, 196),
    'dracula':        (212, 117, 176, 153, 61, 146, 103, 84,  228, 203),
    'gruvbox':        (208, 154, 215, 186, 95, 180, 108, 142, 214, 167),
    'synthwave-84':   (199, 220, 176, 222, 54, 141, 98,  51,  226, 196),
    'emerald-gold':   (46,  220, 114, 222, 23, 108, 36,  82,  214, 196),
    'crimson-ice':    (197, 87,  211, 152, 53, 110, 67,  84,  221, 196),
    'ultraviolet':    (135, 154, 177, 186, 55, 141, 98,  51,  214, 196),
    'solarized-teal': (37,  214, 116, 222, 23, 109, 37,  84,  220, 196),
}

PIECES = {
    'dual-discs': ('●', '●'),
    'discs':      ('●', '○'),
    'classic':    ('X', 'O'),
    'diamonds':   ('◆', '◆'),
    'squares':    ('■', '□'),
    'stars':      ('★', '☆'),
}

def load_setting(path, mapping, default_key):
    key = default_key
    if os.path.isfile(path):
        try:
            with open(path, 'r', encoding='utf-8') as f:
                val = f.read().strip()
                if val in mapping:
                    key = val
        except OSError:
            pass
    return key, mapping[key]

THEME_NAME, PALETTE  = load_setting(THEME_FILE, THEMES, 'cyberpunk')
PIECES_NAME, SYMBOLS = load_setting(PIECES_FILE, PIECES, 'dual-discs')
SYM_X, SYM_O         = SYMBOLS

C_RESET  = '\033[0m'
C_X      = f'\033[1;38;5;{PALETTE[0]}m'
C_O      = f'\033[1;38;5;{PALETTE[1]}m'
C_X_SOFT = f'\033[38;5;{PALETTE[2]}m'
C_O_SOFT = f'\033[38;5;{PALETTE[3]}m'
C_BOARD  = f'\033[38;5;{PALETTE[4]}m'
C_NUM    = f'\033[38;5;{PALETTE[5]}m'
C_DIM    = '\033[38;5;245m'
C_ENGINE = f'\033[38;5;{PALETTE[6]}m'
C_PROMPT = f'\033[1;38;5;{PALETTE[7]}m'
C_WARN   = f'\033[38;5;{PALETTE[8]}m'
C_ALERT  = f'\033[1;38;5;{PALETTE[9]}m'

def mirror_point(tok):
    low = tok.lower()
    if low in ('bar', 'off'):
        return low
    n = int(tok)
    return str(25 - n) if 1 <= n <= 24 else tok

def mirror_move_str(move_str):
    out = []
    for part in move_str.split():
        m_cnt = re.search(r'\((\d+)\)$', part)
        core = part[:m_cnt.start()] if m_cnt else part
        hit = '*' if core.endswith('*') else ''
        if hit:
            core = core[:-1]
        pts = [mirror_point(p) if (p.isdigit() or p.lower() in ('bar', 'off')) else p for p in core.split('/')]
        out.append('/'.join(pts) + hit + (f'({m_cnt.group(1)})' if m_cnt else ''))
    return ' '.join(out)

def transform_gnubg_move(match):
    try:
        prefix, verb, moves_raw, dot = match.groups()
        dice = []
        mirrored_parts = []
        for part in moves_raw.strip().split():
            m_cnt = re.search(r'\((\d+)\)$', part)
            count = int(m_cnt.group(1)) if m_cnt else 1
            core = part[:m_cnt.start()] if m_cnt else part
            hit = '*' if core.endswith('*') else ''
            if hit:
                core = core[:-1]
            pts = core.split('/')
            for a, b in zip(pts, pts[1:]):
                va = 25 if a.lower() == 'bar' else int(a)
                vb = 0 if b.lower() == 'off' else int(b)
                if va > vb:
                    step = va - vb
                    if step > 6:
                        for d in (6, 5, 4, 3, 2):
                            if step % d == 0 and (step // d) <= 4:
                                dice.extend([d] * ((step // d) * count))
                                break
                    else:
                        dice.extend([step] * count)
            m_pts = [mirror_point(p) for p in pts]
            mirrored_parts.append('/'.join(m_pts) + hit + (f'({count})' if m_cnt else ''))

        dice.sort(reverse=True)
        label = 'Wurf' if 'zieht' in verb else 'Rolled'
        dice_str = f' [{label} {"".join(map(str, dice[:2]))}]' if dice else ''

        if len(mirrored_parts) >= 2:
            colored_moves = f'{C_O}{mirrored_parts[0]}{C_RESET} {C_WARN}{" ".join(mirrored_parts[1:])}{C_RESET}'
        elif len(mirrored_parts) == 1:
            colored_moves = f'{C_O}{mirrored_parts[0]}{C_RESET}'
        else:
            colored_moves = ''

        return f'{C_O}{prefix}{C_X_SOFT}{dice_str}{C_RESET} {C_DIM}{verb}{C_RESET} {colored_moves}{C_O}{dot}{C_RESET}'
    except Exception:
        return f'{C_O}{match.group(0)}{C_RESET}'

def color_hint_line(match):
    indent, rank, engine, move, eq_lbl, eq_val, diff = match.groups()
    is_top = (rank.strip() == '1.')
    rank_col = C_PROMPT if is_top else C_NUM
    move_col = C_PROMPT if is_top else C_X
    diff_colored = ''
    if diff:
        try:
            val = abs(float(diff.strip('()').replace(',', '.')))
            d_col = C_ALERT if val >= 0.16 else (C_WARN if val >= 0.08 else C_NUM)
        except ValueError:
            d_col = C_NUM
        diff_colored = f' {d_col}{diff}{C_RESET}'
    return (f'{indent}{rank_col}{rank}{C_RESET} {C_DIM}{engine}{C_RESET} '
            f'{move_col}{move}{C_RESET}   {C_DIM}{eq_lbl}{C_RESET} '
            f'{C_PROMPT if is_top else C_NUM}{eq_val}{C_RESET}{diff_colored}')

TURN_COUNT = 0

def color_list_line(match):
    global TURN_COUNT
    pre, body = match.groups()
    TURN_COUNT += 1
    num_lbl = f'{C_DIM}{TURN_COUNT:>2}.{C_RESET} '

    m2 = re.match(r'^\s*([1-6]{2})\s*:\s*(\S.*?)\s{3,}([1-6]{2})\s*:\s*(.*)$', body)
    if m2:
        d1, m1, d2, m2_str = m2.groups()
        left_txt  = f'{d1}: {mirror_move_str(m1.strip())}'
        right_txt = f'{d2}: {m2_str.strip()}'
        return f'{pre}{num_lbl}{C_O}{left_txt:<26}{C_RESET} {C_X}{right_txt}{C_RESET}'

    m1 = re.match(r'^(\s*)([1-6]{2})\s*:\s*(.*)$', body)
    if m1:
        lead, d, mv = m1.groups()
        if len(lead) >= 10:
            right_txt = f'{d}: {mv.strip()}'
            return f'{pre}{num_lbl}{" " * 27}{C_X}{right_txt}{C_RESET}'
        else:
            left_txt = f'{d}: {mirror_move_str(mv.strip())}'
            return f'{pre}{num_lbl}{C_O}{left_txt}{C_RESET}'

    return f'{pre}{num_lbl}{body}'

def colorize(text):
    global TURN_COUNT
    try:
        if 'Neues Spiel' in text or 'New game' in text or '(user)' in text or '(Keine Partie)' in text:
            TURN_COUNT = 0

        text = re.sub(r'\+[0-9-]+\+', lambda m: f'{C_BOARD}' + re.sub(r'(\d+)', rf'{C_NUM}\1{C_BOARD}', m.group(0)) + f'{C_RESET}', text)
        text = re.sub(r'\b(BAR|OFF)\b', rf'{C_BOARD}\1{C_RESET}', text)
        text = re.sub(r'(?<=[ |])X(?=[ |])', rf'{C_X}{SYM_X}{C_RESET}', text)
        text = re.sub(r'(?<=[ |])O(?=[ |])', rf'{C_O}{SYM_O}{C_RESET}', text)
        text = text.replace('|', f'{C_BOARD}|{C_RESET}')
        text = re.sub(r'^([v^])(?=\s*\|)', rf'{C_NUM}\1{C_RESET}', text, flags=re.MULTILINE)

        text = re.sub(r'(GNU Backgammon)', rf'{C_PROMPT}\1{C_RESET}', text)
        text = re.sub(r'((?:Position|Match) ID\s*:.*)', rf'{C_DIM}\1{C_RESET}', text)
        text = re.sub(r'\bO(:\s*gnubg.*)', rf'{C_O}{SYM_O}\1{C_RESET}', text)
        text = re.sub(r'\bX(:\s*.*)', rf'{C_X}{SYM_X}\1{C_RESET}', text)

        text = re.sub(r'\b(gnubg\s+(?:rolls|würfelt)\s+\d+)(,\s*)([a-zA-Z0-9_-]+\s+(?:rolls|würfelt)\s+\d+\.?)', rf'{C_O}\1{C_DIM}\2{C_X}\3{C_RESET}', text)
        text = re.sub(r'\b(gnubg)\s+(zieht|moves)\s+([0-9/baroff*() ]+)(\.?)', transform_gnubg_move, text)
        text = re.sub(r'(gnubg\s+(?:verdoppelt|doubles|nimmt|takes|lehnt|drops).*)', rf'{C_O}\1{C_RESET}', text)
        text = re.sub(r'(?:^|(?<=\s))(?!gnubg\b)([a-zA-Z0-9_-]+\s+(?:zieht|moves)\s+[0-9/baroff*() ]+\.?)', rf'{C_X}\1{C_RESET}', text, flags=re.MULTILINE)
        text = re.sub(r'(Am Wurf|On roll|Wurf\s+\d+|Rolled\s+\d+)', rf'{C_X}\1{C_RESET}', text)

        text = re.sub(
            r'^(\s*)(\d+\.)\s+((?:Mit Doppler|Cubeful|Cubeless|Ohne Doppler)\s+\d+-ply)\s+'
            r'([0-9/baroff*() ]+?)\s+(Eq\.:)\s*([+-]?\d+[.,]\d+)(?:\s+(\([+-]?\d+[.,]\d+\)))?',
            color_hint_line, text, flags=re.MULTILINE
        )
        text = re.sub(
            r'^(\s*)(\d+[.,]\d+\s+\d+[.,]\d+\s+\d+[.,]\d+)(\s+-\s+)(\d+[.,]\d+\s+\d+[.,]\d+\s+\d+[.,]\d+.*)$',
            rf'\1{C_X_SOFT}\2{C_DIM}\3{C_O_SOFT}\4{C_RESET}', text, flags=re.MULTILINE
        )
        text = re.sub(r'^(\s*\d+-ply\s+incl\..*)$', rf'{C_ENGINE}\1{C_RESET}', text, flags=re.MULTILINE)

        text = re.sub(
            r'^((?:\x1b\[\?[0-9;]*[hl]|\r)*)([ \t]*[1-6]{2}\s*:\s*[^\r\n]+)(?=\r?$)',
            color_list_line, text, flags=re.MULTILINE
        )

        text = re.sub(r'\b(Zweifelhaft|Doubtful)\b', rf'{C_WARN}\1{C_RESET}', text, flags=re.IGNORECASE)
        text = re.sub(r'\b(Schlecht|Sehr schlecht|Patzer|Fehler|Bad|Very bad|Blunder)\b', rf'{C_ALERT}\1{C_RESET}', text, flags=re.IGNORECASE)
        text = re.sub(r'(\(Doppler:\s*\d+\)|\(Cube:\s*\d+\))', rf'{C_ALERT}\1{C_RESET}', text)
        text = re.sub(r'(Ungültiger Zug.*|Illegal move.*|.*verdoppeln.*|.*double.*|.*gewinnt.*|.*wins.*|.*wirklich.*|.*Are you sure.*)', rf'{C_ALERT}\1{C_RESET}', text)
        text = re.sub(r'(\([a-zA-Z0-9_ äöüÄÖÜ-]+\))(?=\s*$)', rf'{C_PROMPT}\1{C_RESET}', text)
    except Exception:
        pass
    return text

def master_read(fd):
    data = os.read(fd, 1024)
    return colorize(data.decode('utf-8', errors='replace')).encode('utf-8')

if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] in ('--list', '-l'):
        print("Themes:")
        for t in THEMES:
            mark = '*' if t == THEME_NAME else ' '
            print(f" {mark} {t}")
        print("\nPieces:")
        for p, (sx, so) in PIECES.items():
            mark = '*' if p == PIECES_NAME else ' '
            print(f" {mark} {p:<12} ({sx} vs {so})")
        sys.exit(0)

    pid, master_fd = pty.fork()
    if pid == 0:
        try:
            ctypes.CDLL("libc.so.6").prctl(1, signal.SIGTERM)
        except Exception:
            pass
        os.execvp("gnubg", ["gnubg", "-t"] + sys.argv[1:])

    def _cleanup(*_):
        try:
            os.kill(pid, signal.SIGTERM)
        except OSError:
            pass

    signal.signal(signal.SIGHUP, _cleanup)
    signal.signal(signal.SIGTERM, _cleanup)

    try:
        pty._copy(master_fd, master_read)
    except (OSError, KeyboardInterrupt):
        pass
    finally:
        _cleanup()
        try:
            os.close(master_fd)
        except OSError:
            pass
        try:
            os.waitpid(pid, 0)
        except OSError:
            pass
PYEOF

    chmod 0755 "$INSTALL_DIR/$PROJECT_ID"
    ok "${PROJECT_ID} installed to ${INSTALL_DIR}/${PROJECT_ID}"
}
# ==============================================================================
# SEGMENT 7: CLI MODES (Help, Theme & Piece Switcher, Status, Backup, Uninstall)
# ==============================================================================
show_help() {
    show_banner "HELP"
    echo -e "${BOLD}USAGE:${NC} ${SCRIPT_CMD} ${CYAN}[OPTION]${NC}"
    echo
    echo -e "${BOLD}OPTIONS:${NC}"
    echo -e "  ${GREEN}${BOLD}(no option)${NC}       ${GREEN}Interactive setup (theme & checker style selector).${NC}"
    echo -e "  ${CYAN}${BOLD}-t, --theme${NC}       ${CYAN}Open interactive live-preview theme selector.${NC}"
    echo -e "  ${CYAN}${BOLD}-p, --pieces${NC}      ${CYAN}Open interactive live-preview checker selector.${NC}"
    echo -e "  ${CYAN}${BOLD}-l, --list${NC}        ${CYAN}List all 10 neon themes & 6 checker styles.${NC}"
    echo -e "  ${CYAN}${BOLD}-s, --status${NC}      ${CYAN}Check dependencies, binaries & active settings.${NC}"
    echo -e "  ${CYAN}${BOLD}-b, --backup${NC}      ${CYAN}Create a timestamped backup of user configs.${NC}"
    echo -e "  ${YELLOW}${BOLD}-u, --uninstall${NC}   ${YELLOW}Cleanly remove installed files & hooks.${NC}"
    echo -e "  ${PURPLE}${BOLD}-h, --help${NC}        ${PURPLE}Show this help message and exit.${NC}"
    echo
    echo -e "${BOLD}CONTROLS:${NC} ${CYAN}Enter${NC} = Confirm   |   ${RED}0 / q / Esc / Ctrl+C${NC} = Abort"
    echo
}

get_active_theme() {
    if [[ -f "$THEME_FILE" ]]; then
        tr -d '[:space:]' < "$THEME_FILE" 2>/dev/null || echo "cyberpunk"
    else
        echo "cyberpunk"
    fi
}

get_active_pieces() {
    if [[ -f "$PIECES_FILE" ]]; then
        tr -d '[:space:]' < "$PIECES_FILE" 2>/dev/null || echo "dual-discs"
    else
        echo "dual-discs"
    fi
}

run_theme_only() {
    mkdir -p "$CONFIG_DIR"
    local cur_t cur_p
    cur_t="$(get_active_theme)"
    cur_p="$(get_active_pieces)"
    tui_select_menu "theme" "Select Neon Board Theme" "$cur_t" "$cur_p"
    echo "$TUI_SELECTED" > "$THEME_FILE"
    clear
    show_banner "THEME UPDATED"
    ok "Active theme set to: ${BOLD}${TUI_SELECTED}${NC}"
    echo -e "  Launch ${CYAN}gnubg-neon${NC} to play with your new colors."
    echo
}

run_pieces_only() {
    mkdir -p "$CONFIG_DIR"
    local cur_t cur_p
    cur_t="$(get_active_theme)"
    cur_p="$(get_active_pieces)"
    tui_select_menu "pieces" "Select Checker Style" "$cur_t" "$cur_p"
    echo "$TUI_SELECTED" > "$PIECES_FILE"
    clear
    show_banner "PIECES UPDATED"
    ok "Active checker style set to: ${BOLD}${TUI_SELECTED}${NC}"
    echo -e "  Launch ${CYAN}gnubg-neon${NC} to play with your new checkers."
    echo
}

run_list() {
    show_banner "THEMES & PIECES"
    local cur_t cur_p item tid tname tdesc pid pname pdesc
    cur_t="$(get_active_theme)"
    cur_p="$(get_active_pieces)"

    echo -e "${PINK}${BOLD}  NEON THEMES (10):${NC}"
    for item in "${THEME_LIST[@]}"; do
        IFS='|' read -r tid tname tdesc <<< "$item"
        if [[ "$tid" == "$cur_t" ]]; then
            printf "  ${GREEN}${BOLD}❯ %-18s${NC} ${BOLD}%-18s${NC} ${COMMENT}(%s)${NC}\n" "$tid" "$tname" "$tdesc"
        else
            printf "    ${CYAN}%-18s${NC} %-18s ${COMMENT}(%s)${NC}\n" "$tid" "$tname" "$tdesc"
        fi
    done

    echo
    echo -e "${PINK}${BOLD}  CHECKER STYLES (6):${NC}"
    for item in "${PIECES_LIST[@]}"; do
        IFS='|' read -r pid pname pdesc <<< "$item"
        if [[ "$pid" == "$cur_p" ]]; then
            printf "  ${GREEN}${BOLD}❯ %-18s${NC} ${BOLD}%-18s${NC} ${COMMENT}(%s)${NC}\n" "$pid" "$pname" "$pdesc"
        else
            printf "    ${CYAN}%-18s${NC} %-18s ${COMMENT}(%s)${NC}\n" "$pid" "$pname" "$pdesc"
        fi
    done
    echo
}

run_status() {
    show_banner "STATUS"
    echo -e "${PINK}${BOLD}  ╭─ SYSTEM & COMPONENT STATUS ────────────────────────────╮${NC}"
    for pkg in "${REQUIRED_PKGS[@]}"; do
        if pkg_installed "$pkg"; then
            printf "  ${PINK}│${NC} Package ${BOLD}%-16s${NC} ${GREEN}installed${NC}\n" "${pkg}:"
        else
            printf "  ${PINK}│${NC} Package ${BOLD}%-16s${NC} ${YELLOW}missing${NC}\n" "${pkg}:"
        fi
    done

    if [[ -x "$INSTALL_DIR/$PROJECT_ID" ]]; then
        echo -e "  ${PINK}│${NC} Runtime Binary:          ${GREEN}installed${NC} (${INSTALL_DIR}/${PROJECT_ID})"
    else
        echo -e "  ${PINK}│${NC} Runtime Binary:          ${YELLOW}not installed${NC}"
    fi

    echo -e "  ${PINK}│${NC} Active Theme:            ${GREEN}$(get_active_theme)${NC}"
    echo -e "  ${PINK}│${NC} Active Checkers:         ${GREEN}$(get_active_pieces)${NC}"

    if [[ -f "$HOME/.bashrc" ]] && grep -Fq "$BASHRC_START" "$HOME/.bashrc"; then
        echo -e "  ${PINK}│${NC} Bashrc Hook:             ${GREEN}active${NC}"
    else
        echo -e "  ${PINK}│${NC} Bashrc Hook:             ${YELLOW}not installed${NC}"
    fi
    echo -e "${PINK}${BOLD}  ╰────────────────────────────────────────────────────────╯${NC}"
    echo
}

run_backup() {
    show_banner "BACKUP"
    local bak_dir="$HOME/${PROJECT_ID}_backup_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$bak_dir"
    [[ -d "$CONFIG_DIR" ]] && cp -r "$CONFIG_DIR" "$bak_dir/"
    [[ -f "$INSTALL_DIR/$PROJECT_ID" ]] && cp "$INSTALL_DIR/$PROJECT_ID" "$bak_dir/"
    [[ -f "$HOME/.bashrc" ]] && cp "$HOME/.bashrc" "$bak_dir/bashrc.bak"
    ok "Backup saved to: ${BOLD}${bak_dir}${NC}"
    echo
}

run_uninstall() {
    show_banner "UNINSTALL"
    echo -e "${YELLOW}${BOLD}  ╭─ UNINSTALL ${PROJECT_ID^^} ────────────────────────────────╮${NC}"
    echo -e "${YELLOW}  │${NC} Removes installed binary, config dir & ~/.bashrc hook  ${YELLOW}│${NC}"
    echo -e "${YELLOW}${BOLD}  ╰────────────────────────────────────────────────────────╯${NC}"
    echo

    if ! ask_yes "Proceed with removal?" n; then
        info "Uninstall aborted."
        exit 0
    fi

    rm -f "$INSTALL_DIR/$PROJECT_ID"
    rm -rf "$CONFIG_DIR"
    remove_bashrc_block
    ok "Uninstall complete. Run: ${CYAN}source ~/.bashrc${NC}"
    echo
}

run_install() {
    clear
    show_banner "SETUP"
    check_distro
    check_dependencies

    local selected_theme selected_pieces
    selected_theme="$(get_active_theme)"
    selected_pieces="$(get_active_pieces)"

    if [[ "${USE_TUI_MENU:-1}" -eq 1 ]]; then
        tui_select_menu "theme" "Select Neon Board Theme" "$selected_theme" "$selected_pieces"
        selected_theme="$TUI_SELECTED"

        tui_select_menu "pieces" "Select Checker Style" "$selected_theme" "$selected_pieces"
        selected_pieces="$TUI_SELECTED"

        clear
        show_banner "SETUP"
        ok "Selected theme:    ${BOLD}${selected_theme}${NC}"
        ok "Selected checkers: ${BOLD}${selected_pieces}${NC}"
    fi

    mkdir -p "$INSTALL_DIR" "$CONFIG_DIR"
    write_runtime_binary

    echo "$selected_theme" > "$THEME_FILE"
    echo "$selected_pieces" > "$PIECES_FILE"
    cat << EOF > "$CONFIG_FILE"
# ${PROJECT_ID} configuration
THEME="${selected_theme}"
PIECES="${selected_pieces}"
ENABLED=1
EOF
    ok "Configuration saved to ${CONFIG_DIR}"

    local hook_content='export PATH="$HOME/.local/bin:$PATH"'
    if ask_yes "Add alias 'gnubg-t' for 'gnubg-neon' to ~/.bashrc?" y; then
        hook_content+=$'\nalias gnubg-t="gnubg-neon"'
    fi
    inject_bashrc_block "$hook_content"

    echo
    echo -e "${GREEN}${BOLD}  ╭────────────────────────────────────────────────────────╮${NC}"
    echo -e "${GREEN}${BOLD}  │  ✓ SETUP COMPLETE :: ${PROJECT_ID} // postsonde.github.io   │${NC}"
    echo -e "${GREEN}${BOLD}  ╰────────────────────────────────────────────────────────╯${NC}"
    echo -e "  Run ${CYAN}source ~/.bashrc${NC} and launch ${GREEN}${BOLD}gnubg-neon${NC} to play!"
    echo -e "  Switch theme: ${CYAN}${SCRIPT_CMD} --theme${NC}  |  Switch checkers: ${CYAN}${SCRIPT_CMD} --pieces${NC}"
    echo
}

# ==============================================================================
# SEGMENT 8: CLI ROUTER
# ==============================================================================
case "${1:-}" in
    -h|--help)      show_help ;;
    -t|--theme)     run_theme_only ;;
    -p|--pieces)    run_pieces_only ;;
    -l|--list)      run_list ;;
    -s|--status)    run_status ;;
    -b|--backup)    run_backup ;;
    -u|--uninstall) run_uninstall ;;
    "")             run_install ;;
    *)
        error "Unknown option: $1"
        echo "Run '${SCRIPT_CMD} --help' for usage."
        exit 1
        ;;
esac
