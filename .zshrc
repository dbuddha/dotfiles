# dots git bare repo
alias config='/usr/bin/git --git-dir=$HOME/dots/ --work-tree=$HOME'
alias gitlog='git log --oneline -n 10 --graph --decorate --abbrev-commit'
alias gitlist='git diff-tree --no-commit-id --name-only -r'
alias hideFiles='defaults write com.apple.finder AppleShowAllFiles'

precmd() {
        update_git_info
}

# git functions
function git_staged_count() {
	echo $(git diff --cached --numstat | wc -l | tr -d '[:space:]')
}

function git_unstaged_count() {
        echo $(git diff --name-only | wc -l | tr -d '[:space:]')
}

# Here git status porcelain works as untracked have '??'
# but not for existing files staged/unstaged where 
# both have 'M'
function git_untracked_count() {
	echo $(git status --porcelain | grep -c '^??')
}

function update_git_info() {
	git_prompt=""
	if $(git rev-parse --is-inside-work-tree >/dev/null 2>&1); then
		local staged_changes=$(git_staged_count)
		local unstaged_changes=$(git_unstaged_count)
		local untracked_changes=$(git_untracked_count)
		local branch=$(git symbolic-ref --short HEAD)
		git_prompt=" %F{green}%f$branch"

		if [ $unstaged_changes -gt 0 ]; then
		git_prompt+=" %F{magenta}-$unstaged_changes%f"
		fi

		if [ $staged_changes -gt 0 ]; then
			git_prompt+=" %F{green}+$staged_changes%f"
		fi

		if [ $untracked_changes -gt 0 ]; then
			git_prompt+=" %F{red}!$untracked_changes%f"
		fi
	fi
}

# enable environment variable sub in prompt option
setopt PROMPT_SUBST

# %n: name %m: machine %2d: 2 levels of dir
# PROMPT='%n@%m %F{yellow}(%2d)%f %# '
PROMPT='%F{blue}(%2d)%f${git_prompt} %# '


# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/deepak/.local/share/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/deepak/.local/share/google-cloud-sdk/path.zsh.inc'; fi

# Use the UV-managed Python runtime for Google Cloud CLI instead of macOS Python.
export CLOUDSDK_PYTHON='/Users/deepak/.local/share/uv/python/cpython-3.12-macos-aarch64-none/bin/python3.12'

# The next line enables shell command completion for gcloud.
if [ -f '/Users/deepak/.local/share/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/deepak/.local/share/google-cloud-sdk/completion.zsh.inc'; fi

#maps


# Runpod MCP: key from the macOS Keychain (item runpod-api-key)
if _rp_key=$(security find-generic-password -a "$USER" -s runpod-api-key -w 2>/dev/null); then export RUNPOD_API_KEY="$_rp_key"; fi; unset _rp_key
