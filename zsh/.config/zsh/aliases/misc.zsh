# Reload zshrc
alias src='source $ZDOTDIR/.zshrc' 

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

cx() { cd "$@" && la }
fcd() { cd "$(find . -type d -not -path '*/.*' | fzf)" && la; }

# Go to dotfiles
alias dot='cd $DOTFILES_PATH'

# Go to home folder
alias h='cd $HOME'

# Clear shell
alias c='clear'

# Exit shell
alias x='exit'

# Rerun prev command with sudo
alias please='sudo $(fc -ln -1)'

# Grep colorized
alias grep='grep --color'

# Overwrite ls with eza
alias ls='eza --icons=auto --group-directories-first'
alias la='ls --long --no-user --all'
alias lt='ls --tree --all'

# Kill MS Defender launch agent
alias kill_md="launchctl unload /Library/LaunchAgents/com.microsoft.wdav.tray.plist"

# Fix ssh
alias ssh-fix="ssh-add --apple-use-keychain ~/.ssh/id_ed25519"

# Output weather forecast
alias weather="curl -4 https://wttr.in/\?M"

# Improved touch - creates folder path
mkdir_touch () {
    if [ $# -lt 1 ]; then
        echo "Missing argument";
        return 1;
    fi

    for f in "$@"; do
        mkdir -p -- "$(dirname -- "$f")"
        touch -- "$f"
    done
}

# Check for file changes and run a command
# https://davidwalsh.name/git-hook-npm-install-package-json-modified
# Usage: check_run package-lock.json "npm ci"
check_run() {
    changed_files="$(git diff-tree -r --name-only --no-commit-id ORIG_HEAD HEAD)"
	echo "$changed_files" | grep --quiet "$1" && eval "$2"
}

#
# Yazi alias set working directory on q, exit normally on Q
#
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# Display most used commands based of history
alias zsh_stats="history 1 | awk '{CMD[\$2]++;count++;} END { for (a in CMD) print CMD[a] \" \" CMD[a]/count*100 \"% \" a;}' | grep -v './' | column -c3 -s ' ' -t | sort -nr | nl | head -n10"
alias mktouch=mkdir_touch # Recursively create parent directories and touch file

# Quick Look preview: ql <file>...  (several files: arrows step through, grid button shows all)
# qlmanage never takes focus on its own, so activate it (pid-based: works under any WM),
# then Esc closes it. Blocks until the preview closes, like before.
ql() {
  (( $# )) || { echo "usage: ql <file>..." >&2; return 1 }
  setopt local_options no_monitor no_notify
  qlmanage -p "$@" >/dev/null 2>&1 &
  local pid=$!
  osascript -l JavaScript -e "
    ObjC.import('AppKit');
    for (let i = 0; i < 40; i++) {
      const app = \$.NSRunningApplication.runningApplicationWithProcessIdentifier($pid);
      if (app && !app.isNil()) {
        app.activateWithOptions(3);
        if (\$.NSWorkspace.sharedWorkspace.frontmostApplication.processIdentifier == $pid) break;
      }
      delay(0.05);
    }" >/dev/null 2>&1
  wait $pid
}

