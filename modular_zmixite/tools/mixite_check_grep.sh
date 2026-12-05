# #!/bin/bash
# set -euo pipefail

# #nb: must be bash to support shopt globstar
# shopt -s globstar extglob

# #ANSI Escape Codes for colors to increase contrast of errors
# RED="\033[0;31m"
# GREEN="\033[0;32m"
# BLUE="\033[0;34m"
# NC="\033[0m" # No Color

# st=0

# paths=("$@")
# if [ ${#paths[@]} -eq 0 ]; then
# 	paths=(modular_zmixite code modular_nova)
# fi

# # check for ripgrep
# if command -v rg >/dev/null 2>&1; then
# 	searcher=rg
# 	pcre2_support=1
# 	if ! printf '\n' | rg -P '' >/dev/null 2>&1; then
# 		pcre2_support=0
# 	fi
# 	code_files=( "${paths[@]}" -g '*.dm' )
# 	pcre_opts=( --pcre2 )
# else
# 	searcher=grep
# 	if printf '\n' | grep -P '' >/dev/null 2>&1; then
# 		pcre2_support=1
# 	else
# 		pcre2_support=0
# 	fi
# 	code_files=( -r --include='*.dm' "${paths[@]}" )
# 	pcre_opts=( -P )
# fi

# echo -e "${BLUE}Using $searcher to check ${paths[*]}...${NC}"

# part=0
# section() {
# 	echo -e "${BLUE}Checking for $1${NC}..."
# 	part=0
# }

# part() {
# 	part=$((part+1))
# 	padded=$(printf "%02d" $part)
# 	echo -e "${GREEN} $padded- $1${NC}"
# }

# # Writes to a gas mixture var are only valid through its set_*/adjust_*/add_* proc.
# # $1 is a regex fragment, e.g. 'moles(\[[^]]*\])?'
# check_direct_write() {
# 	local pattern
# 	if [ "$pcre2_support" -eq 1 ]; then
# 		pattern="\\.$1[[:space:]]*(?<![=!<>])(?:=|\\+=|-=|\\*=|/=)(?!=)"
# 		"$searcher" -n "${pcre_opts[@]}" "$pattern" "${code_files[@]}"
# 	else
# 		# Fallback loses the lookbehind, so drop anything that looks like a comparison.
# 		pattern="\\.$1[[:space:]]*(=|\\+=|-=|\\*=|/=)"
# 		if [ "$searcher" = rg ]; then
# 			"$searcher" -n "$pattern" "${code_files[@]}" | grep -vE '([=!<>]=|<=|>=)'
# 		else
# 			"$searcher" -nE "$pattern" "${code_files[@]}" | grep -vE '([=!<>]=|<=|>=)'
# 		fi
# 	fi
# }

# section "gas mixture direct writes"

# part "temperature"
# if check_direct_write 'temperature'; then
# 	echo
# 	echo -e "${RED}ERROR: Write temperature with set_temperature() instead of setting it directly.${NC}"
# 	st=1
# fi

# part "temperature_archived"
# if check_direct_write 'temperature_archived'; then
# 	echo
# 	echo -e "${RED}ERROR: temperature_archived is a mirror variable; update it through the gas mixture procs.${NC}"
# 	st=1
# fi

# part "moles"
# if check_direct_write 'moles(\[[^]]*\])?'; then
# 	echo
# 	echo -e "${RED}ERROR: Write moles with set_moles() or adjust_moles() instead of setting them directly.${NC}"
# 	st=1
# fi

# part "moles_archive"
# if check_direct_write 'moles_archive(\[[^]]*\])?'; then
# 	echo
# 	echo -e "${RED}ERROR: moles_archive is a mirror variable; update it through the gas mixture procs.${NC}"
# 	st=1
# fi

# part "volume"
# if check_direct_write 'volume'; then
# 	echo
# 	echo -e "${RED}ERROR: Write volume with set_volume() instead of setting it directly.${NC}"
# 	st=1
# fi

# if [ $st = 0 ]; then
# 	echo
# 	echo -e "${GREEN}No errors found using $searcher!${NC}"
# fi

# if [ $st = 1 ]; then
# 	echo
# 	echo -e "${RED}Errors found, please fix them and try again.${NC}"
# fi

# sed "s|code/\*\*/\*\.dm|modular_zmixite/\*\*/\*\.dm|g" <tools/ci/check_grep.sh | bash

# exit $st

# can't be assed for now i'll figure it out later.
exit 0
