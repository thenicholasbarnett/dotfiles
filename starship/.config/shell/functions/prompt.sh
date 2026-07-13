# Switch the active starship config for this shell session.
#   prompt          list themes, show the active one
#   prompt vanilla  (or v) reset to the suffixless default
#   prompt bear     full name -> starship.bear.toml
#   prompt b        first letter -> whichever starship.b*.toml exists
prompt() {
    # zsh errors on an unmatched glob by default; bash just leaves it literal.
    [ -n "$ZSH_VERSION" ] && setopt local_options nonomatch

    dir="$HOME/.config/starship"
    name="$1"

    if [ -z "$name" ]; then
        echo "active: ${STARSHIP_CONFIG:-$dir/starship.toml}"
        echo "themes:"
        for f in "$dir"/starship.toml "$dir"/starship.*.toml; do
            [ -f "$f" ] || continue
            basename "$f"
        done
        return
    fi

    if [ "$name" = "vanilla" ] || [ "$name" = "v" ]; then
        export STARSHIP_CONFIG="$dir/starship.toml"
        echo "prompt: vanilla"
        return
    fi

    if [ -f "$dir/starship.$name.toml" ]; then
        export STARSHIP_CONFIG="$dir/starship.$name.toml"
        echo "prompt: $name"
        return
    fi

    match=""
    count=0
    for f in "$dir"/starship."$name"*.toml; do
        [ -f "$f" ] || continue
        match="$f"
        count=$((count + 1))
    done

    if [ "$count" -eq 1 ]; then
        export STARSHIP_CONFIG="$match"
        echo "prompt: $(basename "$match" .toml | sed 's/^starship\.//')"
    elif [ "$count" -gt 1 ]; then
        echo "prompt: ambiguous '$name', matches:"
        for f in "$dir"/starship."$name"*.toml; do
            [ -f "$f" ] || continue
            basename "$f"
        done
    else
        echo "prompt: no theme matching '$name'"
    fi
}
