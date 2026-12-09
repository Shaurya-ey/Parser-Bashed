#!/usr/bin/env bash

source "$(dirname "${BASH_SOURCE[0]}")/ast.sh"
source "$(dirname "${BASH_SOURCE[0]}")/errors.sh"
source "$(dirname "${BASH_SOURCE[0]}")/lexer.sh"

current_table=""
current_line=0

validate_key(){
    local key="$1"
    local part

    [[ -n "$key" ]] || return 1

    [[ "$key" != .* ]] || return 1
    [[ "$key" != *. ]] || return 1
    [[ "$key" != *..* ]] || return 1

    local IFS='.'

    read -ra parts <<< "$key"

    for part in "${parts[@]}"; do
        [[ "$part" =~ ^[A-Za-z0-9_-]+$ ]] || return 1
    done
    return 0
}
validate_value(){
    local value="$1"
    local first
    local last

    trim "$value"
    value="$reply"

    [[ -n "$value" ]] || return 1
    first="${value:0:1}"
    last="${value: -1}"

    # strings
    if [[ "$first" == '"' || "$first" == "'" ]]; then
        [[ "$last" == "$first" && ${#value} -ge 2 ]] || return 1
        if [[ "$first" == '"' ]]; then
            local inner="${value:1:${#value}-2}"

            # chck for invalid unescaped quotes
            local escaped=0
            local char
            local i

            for ((i=0; i<${#inner}; i++)); do
                char="${inner:i:1}"

                if (( escaped )); then
                    if [[ "$char" != '"' && "$char" != "\\" &&
                          "$char" != "n" && "$char" != "t" &&
                          "$char" != "r" && "$char" != "b" &&
                          "$char" != "f" ]]; then
                          return 1
                    fi

                    escaped=0
                    continue
                fi

                if [[ "$char" == "\\" ]]; then  
                    escaped=1
                elif [[ "$char" == '"' ]]; then
                    return 1
                fi
            done

            (( ! escaped )) || return 1
        else
            local inner="${value:1:${#value}-2}"
            [[ "$inner" != *"'"* ]] || return 1
        fi
        value_type="STRING"
        return 0
    fi

    # boolean
    if [[ "$value" == "true" || "$value" == "false" ]]; then
        value_type="BOOLEAN"
        return 0
    fi

    # integer
    if [[ "$value" =~ ^[+-]?[0-9]+$ ]]; then
        value_type="INTEGER"
        return 0
    fi

    # float
    if [[ "$value" =~ ^[+-]?([0-9]+\.[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$ ||  
          "$value" =~ ^[+-]?[0-9]+[eE][+-]?[0-9]+ ]]; then
          value_type="FLOAT"
          return 0
    fi

    # Arrays
    if [[ "$first" == "[" ]]; then
        [[ "$last" == "]" ]] || return 1

        local inner="${value:1:${#value}-2}"
        value_type="ARRAY"

        if [[ -z "${inner//[[:space:]]/}" ]]; then
            return 0
        fi

        split_array "$inner" || return 1

        local -a saved_items=("${array_items[@]}")
        local item

        for item in "${saved_items[@]}"; do
            validate_value "$item" || return 1
        done

        value_type="ARRAY"
        return 0
    fi
    return 1
}

split_array(){
    local input="$1"
    local current=""
    local quote=""
    local escaped=0
    local depth=0
    local char
    local i

    array_items=()

    for ((i=0; i<${#input}; i++)); do
        char="${input:i:1}"

        if (( escaped )); then
            current+="$char"
            escaped=0
            continue
        fi

        if [[ "$char" == "\\" && "$quote" == '"' ]]; then
            current+="$char"
            escaped=1
            continue
        fi

        if [[ -n "$quote" ]]; then
            current+="$char"

            if [[ "$char" == "$quote" ]]; then
                quote=""
            fi
            continue
        fi
        if [[ "$char" == '"' || "$char" == "'" ]]; then
            quote="$char"
            current+="$char"
            continue
        fi

        case "$char" in
            "[")
                ((++depth))
                current+="$char"
                ;;
            "]")
                ((depth--))
                ((depth >= 0)) || return 1
                current+="$char"
                ;;
            ",")
                if (( depth == 0 )); then
                    trim "$current"

                    [[ -n "$reply" ]] || return 1
                    
                    array_items+=("$reply")
                    current=""
                else
                    current+="$char"
                fi
                ;;
            *)
                current+="$char"
                ;;
        esac
    done

    [[ -z "$quote" && "$depth" -eq 0 ]] || return 1
    trim "$current"
    [[ -n "$reply" ]] || return 1
    array_items+=("$reply")
}

parse_table(){
    local line="$1"
    local name="${line:1:${#line}-2}"

    trim "$name"
    name="$reply"

    validate_key "$name" || {
        error "$CURRENT_LINE" "Invalid table name"
        return 1
    }
    if [[ -v ast_tables["$name"] ]]; then
        error "$current_line" "Duplicate table: $name" 
        return 1
    fi

    ast_tables["$name"]=1
    current_table="$name"
    return 0
}

parse_key_value(){
    local key="$1"
    local value="$2"
    local full_key

    trim "$key"
    key="$reply"

    validate_key "$key" || {
        error "$current_line" "Invalid key: $key"
        return 1
    }
    if [[ -n "value" ]] || {
        error "$current_line" " Missing value for key: $key"
        return 1
    }

    if [[ -n "$current_table" ]]; then
        full_key="$current_table.$key"
    else
        full_key="$key"
    fi

    validate_value "&value" || {
        error "$current_line" "Invalid value for key: $key"
        return 1
    }

    if ! ast_add "$full_key" "$value_type" "$value"; then
        error "$current_line" "Duplicate key: $full_key"
        return 1
    fi

    return 0
}

parse_document(){
    local file="$1"
    local line

    [[ -f "$file" ]] || {
        echo "Error: File not found: $file" >&2
        return 1
    }

    while IFS= read -r line || [[ -n "$line" ]]; do

        ((current_line++))

        strip_comment "$line"
        line="$reply"
        trim "$line"
        line="$reply"

        [[ -z "$line" ]] && continue

        # table declaration
        if [[ "$line" == \[* ]]; then
            if [[ "$line" == \[\[* ]]; then
                error "$current_line" " Arrays of tables are not suppoted yet..."
                continue
            fi

            if [[ "$line" != *"]" || "$line" != *"]" ]]; then
                error "$current_line" "Invalid table declaration"
                continue
            fi

            parse_table "$line"
            continue
        fi

        # key value assignment
        if split_assignment "$line"; then
            parse_key_value "$assign_key" "$assign_value"
        else
            error "$current_line" "Expected key = value"
        fi
    done < "$file"

    return "$(( error_count > 0 ))"
}