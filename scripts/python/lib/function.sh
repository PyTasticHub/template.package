#!/bin/bash
#####################################################################
#
# Copyright (c) 2022-present, Birchi (https://github.com/Birchi)
# All rights reserved.
#
# This source code is licensed under the MIT license.
#
#####################################################################

function detect_os() {
    local os="LINUX"
    case "$(uname -s)" in
        "Darwin") os="MacOS" ;;
    esac
    echo ${os}
}

function get_log_level() {
    case $1 in
        ERROR) echo 1 ;;
        WARN) echo 2 ;;
        INFO) echo 3 ;;
        DEBUG) echo 4 ;;
    esac
}

function log() {
    local log_level=${1}
    local log_message=$2
    if [[ $(get_log_level ${LOG_LEVEL:-INFO}) -ge $(get_log_level $log_level) ]] ; then
        if [[ "$(detect_os)" == "MacOS" ]] ; then
            echo -e "$(date +"%Y-%m-%d %H:%M:%S") ${log_level}\t $log_message"
        else
            echo -e "$(date +"%Y-%m-%d %H:%M:%S.%3N") ${log_level}\t $log_message"
        fi
    fi
}

function try() {
    local status=0
    try_output=$("$@" 2>&1) || status=$?
    if [[ ${status} -ne 0 ]] ; then
        echo "${try_output}" >&2
    fi
    return ${status}
}

function validation_error() {
    echo $1
    exit 1
}

function error() {
    log ERROR "$1"
    exit 1
}

function detect_python() {
    local engine
    local engine_candidate
    if [[ "${FORCED_PYTHON_ENGINE}" == "" ]] ; then
        for engine_candidate in python3 python2; do
            if command -v "${engine_candidate}" >/dev/null 2>&1; then
                engine="${engine_candidate}"
                break
            fi
        done
        if [[ "${engine}" == "" ]] ; then
            echo "Cannot detect python engine"
            exit 1
        fi
        echo "${engine}"
    else
        echo "${FORCED_PYTHON_ENGINE}"
    fi
}

