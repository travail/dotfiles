_fzf_cache="${XDG_CACHE_HOME:-$HOME/.cache}/fzf-init.zsh"
if [[ ! -f "$_fzf_cache" ]] || [[ "$(command -v fzf)" -nt "$_fzf_cache" ]]; then
    fzf --zsh > "$_fzf_cache"
fi
source "$_fzf_cache"
unset _fzf_cache

bindkey -r '^T'     # use CTRL-T for other purposes
bindkey -r '\ec'    # use ALT-C for other purposes

# Restore fzf-tab-complete for Tab if fzf-tab is loaded, as fzf --zsh overwrites ^I with fzf-completion
if (( ${+widgets[fzf-tab-complete]} )); then
    bindkey '^I' fzf-tab-complete
fi

# Wrap fzf-tab-complete to set LC_COLLATE=ja_JP.UTF-8 only during completion.
# Under LANG=en_US.UTF-8, macOS /usr/bin/sort -u treats many Japanese filenames
# as equal and drops candidates (see #225). Check the wrapper marker so that
# re-sourcing ~/.zshrc (which redefines fzf-tab-complete) re-applies the wrapper
# while re-sourcing this file alone does not double-wrap it.
if (( ${+functions[fzf-tab-complete]} )) && [[ $functions[fzf-tab-complete] != *_fzf_tab_complete_orig* ]]; then
    functions[_fzf_tab_complete_orig]=$functions[fzf-tab-complete]
    fzf-tab-complete() {
        local -x LC_COLLATE=ja_JP.UTF-8
        _fzf_tab_complete_orig "$@"
    }
fi
