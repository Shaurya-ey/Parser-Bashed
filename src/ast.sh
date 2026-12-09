#!/usr/bin/env bash


declare -A ast_type     #-A for associative array, stores the data type of a key
declare -A ast_value    # stores the value that relates to their keys
declare -A ast_tables   # stores the toml tables

ast_tables["__root__"]=1
ast_count=0

# will store new data into ast storage
ast_add(){
    local key="$1"
    local type="$2"
    local value="$3"

    #duplicate??
    if [[ -v ast_type["$key"] ]]; then
        return 1
    fi
    #storing type and value
    ast_type["$key"]="$type"
    ast_value["$key"]="$value"
    ((++ast_count))

    return 0
}
