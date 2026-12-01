# Codex's zsh reads this folder instead of ~ (ZDOTDIR). Codex can't be told to
# use bash, so make zsh handle globs, $VAR, and ==== the way bash does.
setopt no_nomatch sh_word_split no_equals

# Login shells load env.sh from .zprofile, after macOS path_helper.
[[ -o login ]] || . "${ZDOTDIR:h}/env.sh"
