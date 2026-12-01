# shellcheck shell=sh
# Environment for agent shells, separate from my own zsh config.
#
# Claude Code's bash reads this before every command (CLAUDE_ENV_FILE).
# Codex's zsh reads it from codex/.zshenv or codex/.zprofile (ZDOTDIR).
# Keep it plain sh, fast, and silent: anything it prints lands in every result.
#
# No secrets. Every command would get them, and Codex's env filter runs before
# this file. Pass a secret to the one command that needs it.

# Nix and Home Manager variables. zsh already got the Nix ones from /etc/zshenv.
_agent_path=$PATH
if [ -n "${BASH_VERSION:-}" ] && [ -r /etc/bashrc ]; then
  # An empty TERM_PROGRAM skips Apple Terminal's session saving.
  # shellcheck disable=SC1091
  TERM_PROGRAM='' . /etc/bashrc
fi
_agent_hm="/etc/profiles/per-user/${USER:-$(id -un)}/etc/profile.d/hm-session-vars.sh"
if [ -r "$_agent_hm" ]; then
  # shellcheck disable=SC1090
  . "$_agent_hm"
fi
# Claude Code sets PATH itself, so undo changes to it. Codex needs Home
# Manager's entries put back in front after macOS path_helper reorders PATH.
if [ -n "${BASH_VERSION:-}" ]; then
  export PATH="$_agent_path"
fi

# Every kubeconfig, in the same order as envExtra in nix-abzy's zsh.nix. Update
# both together, unless agents should see fewer clusters.
_agent_kube=
if [ -f "$HOME/.kube/config" ]; then
  _agent_kube="$HOME/.kube/config"
fi
if [ -d "$HOME/.kube/configs" ]; then
  for _agent_f in "$HOME"/.kube/configs/*; do
    case "$_agent_f" in
      *.yaml | *.yml)
        [ -f "$_agent_f" ] && _agent_kube="${_agent_kube:+$_agent_kube:}$_agent_f"
        ;;
    esac
  done
fi
if [ -n "$_agent_kube" ]; then
  export KUBECONFIG="$_agent_kube"
fi

unset _agent_path _agent_hm _agent_kube _agent_f

# Agents can't page.
export PAGER=cat GIT_PAGER=cat
