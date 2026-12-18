#!/bin/bash
#
# Password Generator
# Generates a random password with a strength indicator, optional
# clipboard copy, and the option to save it to a file. Loops so you
# can generate more than one password per run.
#
# Usage: chmod +x password_generator.sh && ./password_generator.sh

# ! inside a string can trigger "event not found" in Git Bash if history
# expansion is on, so turn it off just in case.
set +H
export LC_ALL=C

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

UPPERCASE="ABCDEFGHIJKLMNOPQRSTUVWXYZ"
LOWERCASE="abcdefghijklmnopqrstuvwxyz"
DIGITS="0123456789"
# The hyphen must be last: inside tr's bracket expression, "()-_"
# would be treated as a range from ')' to '_' and include extra ASCII
# characters.
SPECIAL='!@#$%^&*()_=+[]{}|;:,.<>?-'
ALL_CHARS="${UPPERCASE}${LOWERCASE}${DIGITS}${SPECIAL}"

show_banner() {
    echo ""
    echo -e "${CYAN}${BOLD}╔══════════════════════════════════════════╗${RESET}"
    echo -e "${CYAN}${BOLD}║        Welcome to Password Generator     ║${RESET}"
    echo -e "${CYAN}${BOLD}╚══════════════════════════════════════════╝${RESET}"
    echo ""
}

# makes sure the length the user typed is actually a usable number
validate_input() {
    local input="$1"

    if [ -z "$input" ]; then
        echo -e "${RED}  Error: No input provided. Please enter a number.${RESET}"
        return 1
    fi

    if [[ ! "$input" =~ ^[0-9]+$ ]]; then
        printf '%b  Error: not a valid number. Please enter a positive integer.%b\n' "$RED" "$RESET"
        return 1
    fi

    # Strip leading zeroes before arithmetic; reject oversized numbers.
    while [[ "$input" == 0?* ]]; do input="${input#0}"; done
    if [[ ${#input} -gt 3 ]]; then
        echo "Error: Maximum password length is 128 characters."
        return 1
    fi
    if [ "$input" -lt 4 ]; then
        echo -e "${RED}  Error: Minimum password length is 4 characters.${RESET}"
        return 1
    fi

    if [ "$input" -gt 128 ]; then
        echo -e "${RED}  Error: Maximum password length is 128 characters.${RESET}"
        return 1
    fi

    return 0
}

show_strength() {
    local length="$1"
    local label color bar

    if [ "$length" -lt 8 ]; then
        label="Weak";        color="${RED}";           bar="██░░░░░░░░"
    elif [ "$length" -lt 12 ]; then
        label="Fair";        color="${YELLOW}";        bar="████░░░░░░"
    elif [ "$length" -lt 16 ]; then
        label="Strong";      color="${GREEN}";         bar="███████░░░"
    else
        label="Very Strong"; color="${GREEN}${BOLD}";  bar="██████████"
    fi

    echo -e "  Strength : ${color}${bar}  ${label}${RESET}"
}

# builds the password. grabs one char from each category first so we're
# guaranteed at least one upper/lower/digit/special, fills the rest from
# the combined pool, then shuffles everything so the guaranteed chars
# aren't always sitting at the start.
# Filter finite random chunks rather than truncating an infinite pipe.
random_chars() {
    local alphabet=$1 count=$2 chunk result='' attempt=0
    while (( ${#result} < count && attempt < 32 )); do
        if ! chunk=$(set -o pipefail; head -c 256 /dev/urandom | tr -dc "$alphabet"); then
            return 1
        fi
        result+=$chunk
        attempt=$((attempt + 1))
    done
    (( ${#result} >= count )) || return 1
    printf '%s' "${result:0:count}"
}

generate_password() {
    local length="$1"
    local char_upper char_lower char_digit char_special char_rest combined password

    char_upper=$(random_chars "$UPPERCASE" 1) || return 1
    char_lower=$(random_chars "$LOWERCASE" 1) || return 1
    char_digit=$(random_chars "$DIGITS" 1) || return 1
    char_special=$(random_chars "$SPECIAL" 1) || return 1
    char_rest=$(random_chars "$ALL_CHARS" "$((length - 4))") || return 1
    combined="${char_upper}${char_lower}${char_digit}${char_special}${char_rest}"
    if ! password=$(set -o pipefail; printf '%s\n' "$combined" | fold -w1 | shuf | tr -d '\n'); then
        return 1
    fi
    if [[ "${#password}" != "$length" ||
          ! "$password" =~ [A-Z] || ! "$password" =~ [a-z] ||
          ! "$password" =~ [0-9] || ! "$password" =~ [^A-Za-z0-9] ]]; then
        return 1
    fi
    printf '%s\n' "$password"
}

# tries xclip/xsel on Linux, clip.exe on Git Bash/Windows, and just
# skips it with a message if none of those are installed
copy_to_clipboard() {
    local password="$1" backend
    local -a command_args
    if command -v xclip &>/dev/null; then
        backend=xclip
        command_args=(xclip -selection clipboard)
    elif command -v xsel &>/dev/null; then
        backend=xsel
        command_args=(xsel --clipboard --input)
    elif command -v clip &>/dev/null; then
        backend=clip
        command_args=(clip)
    else
        echo "Warning: no supported clipboard tool found." >&2
        return 1
    fi
    if ! printf '%s' "$password" | "${command_args[@]}"; then
        printf 'Error: clipboard copy failed (%s).\n' "$backend" >&2
        return 1
    fi
    printf 'Password copied to clipboard (%s).\n' "$backend"
    printf 'Warning: clipboard managers may retain this value; clear it when finished.\n' >&2
}

# saves to generated_password.txt, asking to append/overwrite if it
# already exists so you don't lose old passwords by accident
save_password() {
    local password="$1"
    local filename="generated_password.txt"
    # Refuse links and non-regular files; keep newly created output private.
    if [[ -L "$filename" || ( -e "$filename" && ! -f "$filename" ) ]]; then
        echo "Error: unsafe password output path." >&2
        return 1
    fi
    if [[ -f "$filename" ]]; then
        if [[ "$(stat -c %h -- "$filename")" != 1 ]] || ! chmod 600 -- "$filename"; then
            echo "Error: cannot safely restrict password output." >&2
            return 1
        fi
    fi
    local old_umask
    old_umask=$(umask)
    umask 077
    echo "Warning: this file stores plaintext passwords. Use a password manager for real credentials." >&2
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    local entry="[${timestamp}]  ${password}"

    if [ -f "$filename" ]; then
        echo ""
        echo -e "  ${YELLOW}⚠ '$filename' already exists. What would you like to do?${RESET}"
        echo "     [1] Append  — add this password to the existing file"
        echo "     [2] Overwrite — replace the file with only this password"
        echo "     [3] Cancel  — do not save"
        echo ""
        echo -n "  Your choice (1/2/3): "
        read -r SAVE_MODE || { umask "$old_umask"; return 1; }

        # Recheck after the interactive prompt; this is not an atomic
        # guarantee against concurrent changes in an untrusted directory.
        if [[ "$SAVE_MODE" == 1 || "$SAVE_MODE" == 2 ]]; then
            if [[ -L "$filename" || ! -f "$filename" || "$(stat -c %h -- "$filename")" != 1 ]]; then
                echo "Error: password output changed or is unsafe." >&2
                umask "$old_umask"
                return 1
            fi
        fi
        case "$SAVE_MODE" in
            1)
                if ! printf '%s\n' "$entry" >> "$filename"; then umask "$old_umask"; return 1; fi
                echo -e "  ${GREEN}✔ Password appended to '$filename'.${RESET}"
                ;;
            2)
                if ! printf '%s\n' "$entry" > "$filename"; then umask "$old_umask"; return 1; fi
                echo -e "  ${GREEN}✔ '$filename' overwritten with the new password.${RESET}"
                ;;
            *)
                echo -e "  ${YELLOW}Save cancelled.${RESET}"
                ;;
        esac
    else
        if ! (set -o noclobber; printf '%s\n' "$entry" > "$filename"); then umask "$old_umask"; return 1; fi
        echo -e "  ${GREEN}✔ Password saved to '$filename'.${RESET}"
    fi
    umask "$old_umask"
}

for tool in tr head fold shuf; do
    if ! command -v "$tool" >/dev/null; then
        printf 'Error: required tool unavailable: %s\n' "$tool" >&2
        exit 1
    fi
done
if [[ ! -r /dev/urandom ]]; then
    echo "Error: random source unavailable." >&2
    exit 1
fi

show_banner
had_error=0
while true; do

    while true; do
        echo -ne "  Enter desired password length ${BOLD}(4 - 128)${RESET}: "
        read -r LENGTH || exit "$had_error"
        if validate_input "$LENGTH"; then
            while [[ "$LENGTH" == 0?* ]]; do LENGTH="${LENGTH#0}"; done
            break
        fi
        echo ""
    done

    echo ""
    echo -e "  ${BLUE}Generating your password...${RESET}"
    echo ""

    if ! PASSWORD=$(generate_password "$LENGTH"); then
        echo "Error: random password generation failed." >&2
        exit 1
    fi

    echo -e "${BOLD}  ╔══════════════════════════════════════════╗${RESET}"
    printf '%b%s%b\n' "${BOLD}  ║${RESET}  Password : ${GREEN}${BOLD}" "$PASSWORD" "$RESET"
    show_strength "$LENGTH"
    echo -e "${BOLD}  ╚══════════════════════════════════════════╝${RESET}"
    echo ""

    echo -ne "  Copy password to clipboard? ${BOLD}(yes/no)${RESET}: "
    read -r CLIP_CHOICE || exit "$had_error"
    CLIP_CHOICE=$(printf '%s' "$CLIP_CHOICE" | tr '[:upper:]' '[:lower:]')
    if [ "$CLIP_CHOICE" = "yes" ] || [ "$CLIP_CHOICE" = "y" ]; then
        if ! copy_to_clipboard "$PASSWORD"; then
            had_error=1
        fi
    fi

    echo ""

    echo -ne "  Save password to 'generated_password.txt'? ${BOLD}(yes/no)${RESET}: "
    read -r SAVE_CHOICE || exit "$had_error"
    SAVE_CHOICE=$(printf '%s' "$SAVE_CHOICE" | tr '[:upper:]' '[:lower:]')
    if [ "$SAVE_CHOICE" = "yes" ] || [ "$SAVE_CHOICE" = "y" ]; then
        if ! save_password "$PASSWORD"; then
            had_error=1
        fi
    else
        echo -e "  ${YELLOW}Password was not saved to file.${RESET}"
    fi

    echo ""

    echo -ne "  Generate another password? ${BOLD}(yes/no)${RESET}: "
    read -r AGAIN || exit "$had_error"
    AGAIN=$(printf '%s' "$AGAIN" | tr '[:upper:]' '[:lower:]')
    echo ""

    if [ "$AGAIN" != "yes" ] && [ "$AGAIN" != "y" ]; then
        echo -e "${CYAN}${BOLD}  Thank you for using Password Generator. Stay safe!${RESET}"
        echo ""
        break
    fi

    echo -e "${CYAN}${BOLD}  ──────────────────────────────────────────${RESET}"
    echo ""

done
exit "$had_error"
