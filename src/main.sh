#!/usr/bin/env bash

set -u

base_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$base_dir/parser.sh"

show_help(){
    cat << 'EOF'
TOML Parser v1.0

Options:
    --validate  validate a TOML file
    --tree      display parsed structure
    --help      show help

EOF
}

mode="tree"
file=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --validate)
            mode="validate"
            ;;
        --tree)
            mode="tree"
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        -*)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
        *)
            if [[ -n "$file" ]]; then
                echo "Error: multiple input files" >&2
            fi
            file="$1"
            ;;
    esac
    shift
done

if [[ -z "$file" ]]; then
    show_help
    exit 1
fi

echo "TOML Parser v1.0"
echo "file: $file"
echo

if parse_document "$file"; then

    echo "Status: successfully parsed!!"
    echo "key-value pairs: $ast_count"

    if [[ "$mode" == "tree" ]]; then
        echo
        echo "parsed structure"
        echo "----------------"

        for key in "${!ast_type[@]}"; do
            printf "%-30s | %-10s | %s\n" \
            "$key" \
            "${ast_type[$key]}" \
            "${ast_value[$key]}"
        done | sort
    fi
    exit 0
else
    echo "Status: parsing failed"
    echo "Errors: $error_count"

    exit 1
fi    