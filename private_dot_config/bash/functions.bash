# Functions - managed by chezmoi.
# Ported from ~/.config/fish/functions (custom_functions.fish, git-fixup.fish, plugin-git).

platform::is_linux() { [[ $(uname -s) == Linux ]]; }
platform::is_wsl() { grep -qEi "(Microsoft|WSL|microsoft)" /proc/version &>/dev/null; }
platform::is_macos() { [[ $(uname -s) == Darwin ]]; }

command_exists() { type "$1" >/dev/null 2>&1; }

cdd() {
  local dir
  dir=$(ls -d -- */ 2>/dev/null | fzf) && cd "$dir" || echo "Invalid directory"
}

abs_path() { realpath "$1"; }

compare-branches() { "$DOTFILES_PATH/scripts/git/compare-branches.sh" "$@"; }
git-commit() { "$DOTFILES_PATH/scripts/git/commit-no-sign.sh" "$@"; }
pretty-diff() { "$DOTFILES_PATH/scripts/git/pretty-diff.sh"; }
pretty-log() { "$DOTFILES_PATH/scripts/git/pretty-log.sh"; }
timestamp-to-date() { "$DOTFILES_PATH/scripts/utils/timestamp_to_date.sh"; }

generate-uuid() {
  local uuid
  uuid=$(uuidgen | tr '[:upper:]' '[:lower:]')
  if platform::is_macos; then
    printf %s "$uuid" | pbcopy
    osascript -e "display notification \"$uuid\" with title \"UUID copied to the clipboard\""
  elif platform::is_wsl; then
    printf %s "$uuid" | clip.exe
  else
    printf %s "$uuid" | xclip -sel clipboard
    notify-send "UUID copied to the clipboard"
  fi
}

cc() { claude --permission-mode=auto --allow-dangerously-skip-permissions "$@"; }
cc-resume() { claude --permission-mode=auto --allow-dangerously-skip-permissions --resume "$@"; }

dev-session() {
  local ticket=${1-}
  if [[ -z $ticket ]]; then
    echo "Usage: dev-session <ticket-name>"
    return 1
  fi

  echo "🌳 Creating and switching to worktree: $ticket"
  if ! wt switch --create "$ticket"; then
    echo "❌ Failed to create worktree"
    return 1
  fi

  local session_name
  session_name=$(basename "$PWD")

  # Optional hook for extra setup (for example a sign-in), defined in a private file.
  if declare -F __dev_session_hook >/dev/null; then
    __dev_session_hook
  fi

  if tmux has-session -t "$session_name" 2>/dev/null; then
    echo "📌 Attaching to existing session: $session_name"
    tmux attach-session -t "$session_name"
  else
    echo "📂 Creating tmux session: $session_name"
    echo "🪟 Setting up 2-pane window layout..."
    echo "🤖 Starting Claude Code in first pane..."
    # The first pane runs Claude Code (same flags as cc), the second pane is empty.
    tmux new-session -s "$session_name" \
      "claude --permission-mode=auto --allow-dangerously-skip-permissions" \; split-window -h
  fi
}

dev-list() {
  local worktree_data
  echo "📋 Development Sessions:"
  echo ""
  if ! worktree_data=$(git worktree list --porcelain 2>/dev/null); then
    echo "❌ Not in a git repository"
    return 1
  fi

  local tmux_sessions
  tmux_sessions=$(tmux list-sessions -F "#{session_name}" 2>/dev/null)

  printf "%-30s %-35s %-15s\n" "Worktree" "Branch" "Tmux Session"
  printf "%-30s %-35s %-15s\n" "--------" "------" "------------"

  local line worktree_path="" branch_name session_name session_status found=0
  while IFS= read -r line; do
    case $line in
      "worktree "*) worktree_path=${line#worktree } ;;
      "branch "*)
        branch_name=${line#branch refs/heads/}
        session_name=$(basename "$worktree_path")
        session_status="✗"
        if grep -qxF -- "$session_name" <<<"$tmux_sessions"; then
          session_status="✓"
        fi
        printf "%-30s %-35s %-15s\n" "$session_name" "$branch_name" "$session_status"
        found=1
        worktree_path=""
        ;;
    esac
  done <<<"$worktree_data"

  if [[ $found -eq 0 ]]; then
    echo "No worktrees found"
  fi
}

dev-remove() {
  local ticket=${1-}
  if [[ -z $ticket ]]; then
    echo "Usage: dev-remove <ticket-name>"
    return 1
  fi

  echo "🔍 Searching for worktree: $ticket"
  local worktree_data
  if ! worktree_data=$(git worktree list --porcelain 2>/dev/null); then
    echo "❌ Not in a git repository"
    return 1
  fi

  local line path worktree_path=""
  while IFS= read -r line; do
    if [[ $line == "worktree "* ]]; then
      path=${line#worktree }
      if [[ $(basename "$path") == "$ticket" ]]; then
        worktree_path=$path
        break
      fi
    fi
  done <<<"$worktree_data"

  if [[ -z $worktree_path ]]; then
    echo "❌ Worktree not found: $ticket"
    return 1
  fi
  echo "✓ Found worktree at: $worktree_path"

  local session_name
  session_name=$(basename "$worktree_path")

  if [[ $PWD == "$worktree_path"* ]]; then
    echo "⚠️  You are currently inside the worktree being removed"
    echo "Please switch to another directory first"
    return 1
  fi

  if [[ -n $(git -C "$worktree_path" status --porcelain) ]]; then
    echo "⚠️  Worktree has uncommitted changes:"
    git -C "$worktree_path" status --short
    echo ""
    echo "Please commit or stash changes before removing"
    return 1
  fi

  if tmux has-session -t "$session_name" 2>/dev/null; then
    echo "🔪 Killing tmux session: $session_name"
    if tmux kill-session -t "$session_name"; then
      echo "✓ Tmux session killed"
    else
      echo "⚠️  Failed to kill tmux session"
    fi
  else
    echo "ℹ️  No active tmux session found"
  fi

  echo "🗑️  Removing worktree: $ticket"
  # git worktree remove directly (wt remove expects branch names)
  if ! git worktree remove "$worktree_path"; then
    echo "❌ Failed to remove worktree"
    return 1
  fi
  git worktree prune
  echo "✓ Successfully removed dev session: $ticket"
}

git-fixup() {
  git log -n 50 --pretty=format:'%h %s' --no-merges | fzf | cut -c -7 | xargs -o git commit --fixup
}

# ---- plugin-git helpers (used by ~/.config/bash/git-abbr.bash)

__git_current_branch() {
  { git symbolic-ref HEAD || git rev-parse --short HEAD; } 2>/dev/null | sed -e 's|^refs/heads/||'
}

__git_default_branch() {
  command git rev-parse --git-dir &>/dev/null || return
  local default_branch
  if default_branch=$(command git config --get init.defaultBranch) &&
    command git show-ref -q --verify "refs/heads/$default_branch"; then
    echo "$default_branch"
  elif command git show-ref -q --verify refs/heads/main; then
    echo main
  else
    echo master
  fi
}

gbage() {
  git for-each-ref --sort=committerdate refs/heads/ \
    --format="%(HEAD) %(color:yellow)%(refname:short)%(color:reset) - %(color:red)%(objectname:short)%(color:reset) - %(contents:subject) - %(authorname) (%(color:green)%(committerdate:relative)%(color:reset))"
}

# Deletes all branches merged in HEAD, including squash-merged ones.
gbda() {
  git branch --merged | command grep -vE '^\*|^\+|^\s*(master|main|develop)\s*$' |
    command xargs -r -n 1 git branch -d
  local default_branch branch merge_base
  default_branch=$(__git_default_branch)
  git for-each-ref refs/heads/ "--format=%(refname:short)" | while read -r branch; do
    merge_base=$(git merge-base "$default_branch" "$branch")
    if [[ $(git cherry "$default_branch" "$(git commit-tree "$(git rev-parse "$branch^{tree}")" -p "$merge_base" -m _)") == -* ]]; then
      git branch -D "$branch"
    fi
  done
}

gdv() { git diff -w "$@" | view -; }
gignored() { git ls-files -v | grep "^[[:lower:]]" "$@"; }
glp() { [[ -n ${1-} ]] && git log --pretty="$1"; }

grename() {
  if [[ $# -ne 2 ]]; then
    echo "Usage: grename old_branch new_branch"
    return 1
  fi
  git branch -m "$1" "$2"
  git push origin ":$1" && git push --set-upstream origin "$2"
}

grt() { cd "$(git rev-parse --show-toplevel || echo .)" || return; }

# Runs a command on staged changes only.
gtest() {
  git stash push -q --keep-index --include-untracked || return
  command "$@"
  local cmdstatus=$?
  git reset -q
  git restore .
  git stash pop -q --index || return
  return $cmdstatus
}

gtl() { git tag --sort=-v:refname -n -l "${1-}*"; }

gunwip() { git log -n 1 | grep -q -c -- "--wip--" && git reset HEAD~1; }

gwip() {
  git add -A
  git ls-files --deleted -z | xargs -0 -r git rm 2>/dev/null
  git commit -m "--wip--" --no-verify
}
