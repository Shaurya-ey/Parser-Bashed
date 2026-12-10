#!/usr/bin/env bash

reply=""

# trim whitespaces
trim(){
    local value="$1"

    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    reply="$value"

}

strip_comment(){
    local input="$1"
    local output=""
    local quote=""
    local escaped=0
    local char
    local i

    #iterating input
    for ((i=0; i<${#input}; i++)); do
        char="${input:i:1}"

        # ignores escaped char
        if ((escaped)); then
            output+="$char"
            escaped=0
            continue
        fi
        if [[ "$char" == "\\" && "$quote" == '"' ]]; then
            escaped=1
            continue
        fi

        #string handling
        if [[ -n "$quote" ]]; then
            output+="$char"

            if [[ "$char" == "$quote" ]]; then
                quote=""
            fi
            continue
        fi

        #entering a string?
        if [[ "$char" == '"' || "$char" == "'" ]]; then
            quote="$char"
            output+="$char"
            continue
        fi

        output+="$char"
    done
    reply="$output"
}

split_assignment(){
    local input="$1"
    local quote=""
    local escaped=0
    local char
    local i

    for ((i=0; i<${#input}; i++)); do
        char="${input:i:1}"

        if ((escaped)); then
            escaped=0
            continue
        fi

        if [[ "$char" == "\\" && "$quote" == '"' ]]; then
            escaped=1
            continue
        fi

        if [[ -n "$quote" ]]; then
            if [[ "$char" == "$quote" ]]; then
                quote=""
            fi
            continue
        fi

        if [[ "$char" == '"' || "$char" == "'" ]]; then
            quote="$char"
            continue
        fi

        if [[ "$char" == "=" ]]; then
            assign_key="${input:0:i}"
            assign_value="${input:i+1}"
            return 0
        fi
    done
    return 1
}
