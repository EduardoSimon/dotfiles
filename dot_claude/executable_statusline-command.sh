#!/bin/bash

input=$(cat)
tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
context_limit=$(echo "$input" | jq -r '.context_window.context_window_size // 200000')
cwd=$(echo "$input" | jq -r '.cwd // ""')
model_name=$(echo "$input" | jq -r '.model.display_name // ""')
effort_level=$(echo "$input" | jq -r '.effort.level // ""')
cost_usd=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')

format_num() {
  local n=$1
  if [ "$n" -ge 1000000 ]; then
    awk "BEGIN { printf \"%.1fkk\", $n/1000000 }" | sed 's/\.0kk$/kk/'
  elif [ "$n" -ge 1000 ]; then
    awk "BEGIN { printf \"%.0fk\", $n/1000 }"
  else
    echo "$n"
  fi
}

format_cost() {
  awk -v c="$cost_usd" 'BEGIN {
    if (c >= 100) printf "%.0f", c;
    else if (c >= 10) printf "%.1f", c;
    else printf "%.2f", c
  }'
}

formatted_cost=$(format_cost)

formatted_tokens=$(format_num "$tokens")
formatted_size=$(format_num "$context_limit")
# Compute from the same numbers shown (tokens/size). used_percentage can be measured
# against the auto-compact window, which would disagree with the N/size display.
percentage=$((context_limit > 0 && tokens > 0 ? tokens * 100 / context_limit : 0))
[ "$percentage" -gt 100 ] && percentage=100

bar_length=10
filled=$((percentage * bar_length / 100))
empty=$((bar_length - filled))

bar=""
for ((i=0; i<filled; i++)); do bar="${bar}█"; done
for ((i=0; i<empty; i++)); do bar="${bar} "; done

# Status color based on context usage percentage
status_color="\033[92m"
[ "$percentage" -ge 60 ] && status_color="\033[93m"
[ "$percentage" -ge 80 ] && status_color="\033[91m"

# Prompt cache: warm/cold + hit ratio
cache_warm=$(echo "$input" | jq -r 'if .prompt_cache.warm == null then "" else .prompt_cache.warm end')
cache_hit=$(echo "$input" | jq -r '.prompt_cache.hit_ratio // empty')

# PR for current branch
pr_number=$(echo "$input" | jq -r '.pr.number // empty')
pr_state=$(echo "$input" | jq -r '.pr.review_state // empty')

# Folder: replace $HOME with ~
dir_display="${cwd/#$HOME/~}"
[ -z "$dir_display" ] && dir_display="~"

# Git info
branch=""
staged=0; modified=0; untracked=0
if [ -n "$cwd" ]; then
  branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
  if [ -n "$branch" ]; then
    staged=$(git -C "$cwd" diff --cached --name-only 2>/dev/null | wc -l | tr -d ' ')
    modified=$(git -C "$cwd" diff --name-only 2>/dev/null | wc -l | tr -d ' ')
    untracked=$(git -C "$cwd" ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')
  fi
fi

# Colors (original)
folder_color="\033[38;5;117m"    # albastru deschis
branch_color="\033[38;5;118m"   # verde crud
staged_color="\033[33m"          # galben  *N
modified_color="\033[31m"        # rosu    !N
untracked_color="\033[38;5;245m" # gri     ?N
cost_color="\033[38;5;220m"    # galben-auriu  cost sesiune
model_color="\033[38;5;141m"     # mov     model/effort
reset="\033[0m"

# Nerd Font icons via explicit UTF-8 bytes
# U+F07B  nf-fa-folder   = EF 81 BB
# U+E0A0  nf-dev-git_branch  = EE 82 A0
# U+F2DB  nf-fa-microchip    = EF 8B 9B
icon_folder=$(printf '\xef\x81\xbb')
icon_branch=$(printf '\xee\x82\xa0')
icon_model=$(printf '\xef\x8b\x9b')

# Bar + tokens
printf "${status_color}[${bar}] ${percentage}%% ${formatted_tokens}/${formatted_size}${reset}"

# Cache
if [ -n "$cache_warm" ]; then
  if [ "$cache_warm" = "true" ]; then cache_txt="\033[96mcache warm"; else cache_txt="\033[38;5;245mcache cold"; fi
  [ -n "$cache_hit" ] && cache_txt="${cache_txt} $(awk -v h="$cache_hit" 'BEGIN { printf "%.0f", h*100 }')%% hit"
  printf "  ${cache_txt}${reset}"
fi

# Session cost (from Claude Code's own per-model billing figure)
printf "  ${cost_color}\$${formatted_cost}${reset}"

# Model + effort
if [ -n "$model_name" ]; then
  if [ -n "$effort_level" ]; then
    printf "  ${model_color}${icon_model} ${model_name} (${effort_level})${reset}"
  else
    printf "  ${model_color}${icon_model} ${model_name}${reset}"
  fi
fi

# Folder
printf "  ${folder_color}${icon_folder} ${dir_display}${reset}"

# Git section
if [ -n "$branch" ]; then
  printf "  ${branch_color}${icon_branch} ${branch}${reset}"
  [ "$staged" -gt 0 ]    && printf " ${staged_color}*${staged}${reset}"
  [ "$modified" -gt 0 ]  && printf " ${modified_color}!${modified}${reset}"
fi

# Always succeed: a non-zero exit makes Claude Code hide the status line
exit 0
