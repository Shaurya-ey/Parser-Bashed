#!/usr/bin/env bash

error_count = 0

error() {
    local line="$1"
    local message="$2"
    printf 'Error at line %s: %s\n' "$line" "$message" >&2
    ((error_count++))
}
# will terminate the program
fatal_error(){
    local line="$1"
    local message="$2"
    error "$line" "$message"
    exit 1
}