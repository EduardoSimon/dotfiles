# Aliases - managed by chezmoi. Ported from ~/.config/fish/config.fish.

# Navigation
alias ..="cd .."
alias ...="cd ../.."
alias ll="ls -l"
alias la="ls -la"

# Git
alias gaa="git add -A"
alias gc="git-commit"
alias gca="git add --all && git commit --amend --no-edit"
alias gco="git checkout"
alias gd="pretty-diff"
alias gs="git status -sb"
alias gf="git fetch --all -p"
alias gps="git push"
alias gpsf="git push --force"
alias gpl="git fetch --all -p && git pull --rebase --autostash"
alias gb="git branch"
alias gr="git branch -r"
alias gl="pretty-log"
alias grh="git reset --hard"

# Utils
alias k='kill -9'
alias v='nvim'
alias uuid="generate-uuid"
alias fprev="fzf --preview 'bat --style=numbers --color=always --line-range :500 {}'"

# Quick tmux session management
alias tl='tmux ls'
alias ta='tmux attach -t'
alias tk='tmux kill-session -t'

# Docker (single quotes: the $(...) runs when you use the alias)
alias dockillc='docker container stop $(docker container ls -aq) && docker container rm $(docker container ls -aq)'
alias dockilli='docker image rm $(docker image ls -q)'
alias dockillv='docker volume rm $(docker volume ls -q)'
alias dockillall='dockillc && dockilli && dockillv'

alias audit_trivy='docker run --rm -v /var/run/docker.sock:/var/run/docker.sock -v "$HOME/.trivycache/" aquasec/trivy --vuln-type os --severity HIGH,CRITICAL'
alias dive='docker run --rm -it -e CI=true -v /var/run/docker.sock:/var/run/docker.sock wagoodman/dive:latest'
alias dive_panel='docker run --rm -it -v /var/run/docker.sock:/var/run/docker.sock wagoodman/dive:latest'

# Claude Code with a fixed model. Bypass mode is allowed, not default (Shift+Tab to switch).
alias ccopus='claude --allow-dangerously-skip-permissions --model opus'
alias ccsonnet='claude --allow-dangerously-skip-permissions --model sonnet'
alias cchaiku='claude --allow-dangerously-skip-permissions --model haiku'

