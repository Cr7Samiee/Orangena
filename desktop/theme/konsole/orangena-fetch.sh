#!/usr/bin/env bash
# Orangena Terminal Compact System-Info Banner (matches branding/reference/ui/terminal.png)

ORANGE='\033[38;5;208m'
AMBER='\033[38;5;214m'
MUTED='\033[38;5;246m'
WHITE='\033[1;37m'
GREEN='\033[38;5;114m'
RESET='\033[0m'

KERNEL="$(uname -r)"
MEM="$(free -h 2>/dev/null | awk '/^Mem:/ {print $3 " / " $2}')"
DISK="$(df -h / 2>/dev/null | awk 'NR==2 {print $3 " / " $2 " (" $5 ")"}')"
SHELL_NAME="$(basename "${SHELL:-bash}")"
USER_HOST="${USER:-orangena}@$(hostname 2>/dev/null || echo orangena)"

echo ""
printf "  ${ORANGE}╭─ 🍊 ─╮${RESET}   ${AMBER}%-24s${RESET}  ${WHITE}Orangena OS (Arch)${RESET}\n" "$USER_HOST"
printf "  ${ORANGE}│  ()  │${RESET}   ${MUTED}%-8s${RESET} %-15s  ${MUTED}DE:${RESET} Plasma 6 / KWin\n" "Kernel" "$KERNEL"
printf "  ${ORANGE}╰──────╯${RESET}   ${MUTED}%-8s${RESET} %-15s  ${MUTED}Mem:${RESET} %s  ${MUTED}Disk:${RESET} %s\n" "Shell" "$SHELL_NAME" "${MEM:-N/A}" "${DISK:-N/A}"
echo ""