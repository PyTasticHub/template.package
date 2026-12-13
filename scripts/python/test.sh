#!/bin/bash
#####################################################################
#
# Copyright (c) 2022-present, Birchi (https://github.com/Birchi)
# All rights reserved.
#
# This source code is licensed under the MIT license.
#
#####################################################################
set -eo pipefail

# Load config and functions
. "$(dirname "$0")/cfg/config.sh"
. "$(dirname "$0")/lib/function.sh"

##
# Functions
##
function usage() {
    cat << EOF
This script runs the unit tests of a python library.

Parameters:
  -d, --dependencies        Installs the dependencies from requirements.txt (true/false). Default value is '${test_install_dependencies}'.
  -h, --help                Shows this help.

Examples:
  $(dirname $0)/test.sh -d ${test_install_dependencies}
  $(dirname $0)/test.sh --dependencies ${test_install_dependencies}
EOF
}

function parse_cmd_args() {
    local args
    if ! args=$(getopt --options hd: \
                       --longoptions help,dependencies: -- "$@") ; then
        echo "Failed to parse arguments!" && usage
        exit 1
    fi
    eval set -- "${args}"

    while test $# -ge 1 ; do
        case "$1" in
            -h | --help) usage && exit 0 ;;
            -d | --dependencies) test_install_dependencies="$2" ; shift 1 ;;
            --) ;;
             *) ;;
        esac
        shift 1
    done
}

##
# Main
##
parse_cmd_args "$@"

python_engine=$(detect_python)

log INFO "Using ${python_engine}"

if ${test_install_dependencies} ; then
    log INFO "Installing dependencies"
    try "${python_engine}" -m pip install --user --upgrade -r requirements.txt || error "Installing dependencies failed."
    log DEBUG "Installed dependencies"
fi

log INFO "Running unit tests"
try "${python_engine}" tests/main.py || error "Running unit tests failed."
log INFO "$(echo "${try_output}" | tail -n 1)"
log DEBUG "Ran unit tests"
