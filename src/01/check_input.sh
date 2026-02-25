check_input() {
    if [ $# -ne 1 ]; then
        echo "Error: Exactly one parameter is required."
        return 1
    fi

    local input="$1"

    if [[ "$input" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
        echo "Error: Numeric input is not allowed."
        return 1
    fi

    return 0
}