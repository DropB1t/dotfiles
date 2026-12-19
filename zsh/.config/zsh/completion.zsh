autoload -Uz compinit
zmodload zsh/complist

bindkey -M menuselect '^[[Z' reverse-menu-complete  # Shift-Tab: move backwards through the completion menu.

typeset _completion_cache_dir="$XDG_CACHE_HOME/zsh"
typeset _completion_func_dir="$_completion_cache_dir/completions"
typeset _completion_dump="$_completion_cache_dir/zcompdump-$ZSH_VERSION"
typeset -i _completion_refresh=0
[[ -d "$_completion_cache_dir" ]] || mkdir -p -- "$_completion_cache_dir"

if (( $+commands[fnm] )); then
  if [[ ! -s "$_completion_func_dir/_fnm" || "$commands[fnm]" -nt "$_completion_func_dir/_fnm" ]]; then
    [[ -d "$_completion_func_dir" ]] || mkdir -p -- "$_completion_func_dir"
    fnm completions --shell zsh >| "$_completion_func_dir/_fnm" 2>/dev/null &&
      _completion_refresh=1
  fi
fi

if [[ -d "$_completion_func_dir" ]]; then
  typeset -U fpath
  fpath=("$_completion_func_dir" $fpath)
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose yes
zstyle ':completion:*' list-grouped yes
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$_completion_cache_dir"

if [[ -n ${LS_COLORS:-} ]]; then
  zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
fi

typeset -a _fresh_completion_dump=("$_completion_dump"(Nmh-24))
if (( ! _completion_refresh && ${#_fresh_completion_dump} )) &&
   [[ -s "$_completion_dump" && "$_completion_dump" -nt "$ZDOTDIR/completion.zsh" ]]; then
  compinit -C -d "$_completion_dump"
else
  compinit -d "$_completion_dump"
  (( $+commands[touch] )) && command touch -- "$_completion_dump"
fi

unset _completion_cache_dir _completion_func_dir _completion_dump \
  _completion_refresh _fresh_completion_dump
