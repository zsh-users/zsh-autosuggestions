
#--------------------------------------------------------------------#
# History Suggestion Strategy                                        #
#--------------------------------------------------------------------#
# Suggests the most recent history item that matches the given
# prefix.
#

_zsh_autosuggest_strategy_history() {
	# Reset options to defaults and enable LOCAL_OPTIONS
	emulate -L zsh

	# Enable globbing flags so that we can use (#m) and (x~y) glob operator
	setopt EXTENDED_GLOB

	# Escape backslashes and all of the glob operators so we can use
	# this string as a pattern to search the $history associative array.
	# - (#m) globbing flag enables setting references for match data
	# TODO: Use (b) flag when we can drop support for zsh older than v5.0.8
	local prefix="${1//(#m)[\\*?[\]<>()|^~#]/\\$MATCH}"

	# Get the history items that match the prefix, excluding those that match
	# the ignore pattern
	local pattern="$prefix*"
	if [[ -n $ZSH_AUTOSUGGEST_HISTORY_IGNORE ]]; then
		pattern="($pattern)~($ZSH_AUTOSUGGEST_HISTORY_IGNORE)"
	fi

	typeset -g suggestion=

	# A longer prefix can only match a subset of what a shorter one matched,
	# so if a shorter prefix found nothing in this same history, neither will
	# this one. This makes typing a new command cost one search, not one per
	# keystroke. HISTCMD changes whenever an entry is added to the history.
	local miss_key="$HISTCMD"$'\0'"$ZSH_AUTOSUGGEST_HISTORY_IGNORE"
	if [[ -n "$_ZSH_AUTOSUGGEST_HISTORY_MISS_PREFIX" && "$_ZSH_AUTOSUGGEST_HISTORY_MISS_KEY" == "$miss_key" && "$1" == "$_ZSH_AUTOSUGGEST_HISTORY_MISS_PREFIX"* ]]; then
		return
	fi

	# Look through the 128 most recent entries one by one first. Any access to
	# the whole $history array costs time proportional to the size of the
	# history, even when the match is the latest entry, while looking up
	# single entries by event number is cheap.
	local -i histnum=$((HISTCMD - 1)) stop=$((HISTCMD - 1 - 128))
	local entry
	for (( ; histnum > stop && histnum > 0; histnum-- )); do
		entry="${history[$histnum]}"
		if [[ -n "$entry" && "$entry" == $~pattern ]]; then
			suggestion="$entry"
			return
		fi
	done

	# Give the first history item matching the pattern as the suggestion
	# - (r) subscript flag makes the pattern match on values
	suggestion="${history[(r)$pattern]}"

	if [[ -z "$suggestion" ]]; then
		typeset -g _ZSH_AUTOSUGGEST_HISTORY_MISS_PREFIX="$1"
		typeset -g _ZSH_AUTOSUGGEST_HISTORY_MISS_KEY="$miss_key"
	fi
}
