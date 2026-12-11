# Use VI keybinds, but keep ^r for backwards search
set -o vi
bindkey -M viins '^r' history-incremental-search-backward
bindkey -M vicmd '^r' history-incremental-search-backward

# Set the default editor to Neovim
export EDITOR="nvim"

# Mess with PATH
export GOPATH=$HOME/gocode
export PATH=$PATH:$GOPATH/bin
export PATH="/usr/local/sbin:$PATH"
export PATH="/usr/local/go/bin:$PATH"
# ASDF tool version management
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
# Add .local to PATH
export PATH="$HOME/.local/bin:$PATH"
export WEZTERM_CONFIG_FILE=$XDG_CONFIG_HOME/wezterm/wezterm.lua
# Set the GPG TTY
export GPG_TTY=$(tty)

# Homebrew bundle file
export HOMEBREW_BUNDLE_FILE="$XDG_CONFIG_HOME/Brewfile"
# Colima config
export COLIMA_HOME="$XDG_CONFIG_HOME/colima/.colima"

# aliases
[[ -f ~/.config/.aliases ]] && source ~/.config/.aliases

# wezterm zsh integration
[[ -f ~/dotfiles/scripts/wezterm.sh ]] && source ~/dotfiles/scripts/wezterm.sh

# Add fuzzy finding via FZF
source <(fzf --zsh)
[ -f ~/dotfiles/scripts/fzf-git.sh ] && source ~/dotfiles/scripts/fzf-git.sh
# Catppuccin Macchiato
export FZF_DEFAULT_OPTS=" \
--color=bg+:#363a4f,bg:#24273a,spinner:#f4dbd6,hl:#ed8796 \
--color=fg:#cad3f5,header:#ed8796,info:#c6a0f6,pointer:#f4dbd6 \
--color=marker:#b7bdf8,fg+:#cad3f5,prompt:#c6a0f6,hl+:#ed8796 \
--color=selected-bg:#494d64 \
--multi"
# Use fd (https://github.com/sharkdp/fd) for listing path candidates.
# - The first argument to the function ($1) is the base path to start traversal
# - See the source code (completion.{bash,zsh}) for the details.
_fzf_compgen_path() {
  fd --hidden --exclude .git . "$1"
}

# Use fd to generate the list for directory completion
_fzf_compgen_dir() {
  fd --type=d --hidden --exclude .git . "$1"
}

show_file_or_dir_preview="if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi"

# Advanced customization of fzf options via _fzf_comprun function
# - The first argument to the function is the name of the command.
# - You should make sure to pass the rest of the arguments to fzf.
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
    export|unset) fzf --preview "eval 'echo \${}'"         "$@" ;;
    ssh)          fzf --preview 'dig {}'                   "$@" ;;
    *)            fzf --preview "$show_file_or_dir_preview" "$@" ;;
  esac
}

# Search for a branch using fzf-git, then check it out
branch() {
  _fzf_git_branches | xargs git checkout
}

# Delete local branches already merged into the default branch, including
# squash-merged ones. Use -n for a dry run.
#   1. tip is an ancestor of origin/<default>      -> merged
#   2. equivalent patch already on origin/<default> -> squash-merged
#   3. only a "Merge branch 'X' into" commit exists -> reported, never deleted
gtidy() {
  local dry=0 opt
  while getopts "n" opt; do
    case $opt in
      n) dry=1 ;;
      *) echo "usage: gtidy [-n]" >&2; return 2 ;;
    esac
  done

  git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo" >&2; return 1; }
  git fetch --prune --quiet || return

  local upstream current branch base tree tmp
  upstream=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null) || upstream=origin/main
  current=$(git symbolic-ref --short HEAD 2>/dev/null)

  for branch in ${(f)"$(git for-each-ref --format='%(refname:short)' refs/heads/)"}; do
    [[ $branch == ${upstream#origin/} || $branch == $current ]] && continue

    if git merge-base --is-ancestor "$branch" "$upstream"; then
      if (( dry )); then echo "Would delete $branch (merged)"
      else git branch -d "$branch" >/dev/null && echo "Deleted $branch (merged)"
      fi
      continue
    fi

    base=$(git merge-base "$upstream" "$branch") || { echo "Keeping $branch (no merge base)"; continue; }
    tree=$(git rev-parse "$branch^{tree}")
    tmp=$(git commit-tree "$tree" -p "$base" -m squashed)
    if [[ $(git cherry "$upstream" "$tmp" | cut -c1) == "-" ]]; then
      if (( dry )); then echo "Would delete $branch (squash-merged)"
      else git branch -D "$branch" >/dev/null && echo "Deleted $branch (squash-merged)"
      fi
    elif [[ -n $(git log "$upstream" --merges -F --grep="Merge branch '$branch' into" -1 --format=%h) ]]; then
      echo "Check manually: $branch (merge commit exists, but tip not verified)"
    else
      echo "Keeping $branch"
    fi
  done
}

# Brew installed autocompletions
autoload -Uz compinit
compinit

# Syntax Highlighting and Autosuggestions
source $XDG_CONFIG_HOME/zsh/catppuccin_macchiato-zsh-syntax-highlighting.zsh
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
bindkey '^w' autosuggest-execute
bindkey '^e' autosuggest-accept
bindkey '^u' autosuggest-toggle
bindkey '^L' vi-forward-word
bindkey '^k' up-line-or-search
bindkey '^j' down-line-or-search
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# direnv
eval "$(direnv hook zsh)"

# zoxide (frecency directory jumping; also feeds the sesh picker)
# Keep repo roots, skip anything deeper so the sesh picker stays tidy. This replaces zoxide's default
# exclusion of $HOME, so $HOME is listed too.
export _ZO_EXCLUDE_DIRS="$HOME:$HOME/code/*/*:$HOME/Obsidian/*/*:$HOME/dotfiles/*"
eval "$(zoxide init zsh)"

# Starship (https://starship.rs/) shell prompt
export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"
eval "$(starship init zsh)"

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

