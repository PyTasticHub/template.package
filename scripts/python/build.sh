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
This script builds a python library.
  Python 3: source distribution and wheel
  Python 2: wheel

Parameters:
  -v, --version             Sets the version of the library, e.g. 1.0.1 or latest. Default value is '${build_version}'.
  -d, --dependencies        Installs the dependencies from requirements.txt (true/false). Default value is '${build_install_dependencies}'.
  -D, --dev-dependencies    Installs the build tools (true/false). Default value is '${build_install_dev_dependencies}'.
  -h, --help                Shows this help.

Examples:
  $(dirname $0)/build.sh -v ${build_version} -d ${build_install_dependencies} -D ${build_install_dev_dependencies}
  $(dirname $0)/build.sh --version 1.0.1 --dependencies ${build_install_dependencies} --dev-dependencies ${build_install_dev_dependencies}
EOF
}

function parse_cmd_args() {
    local args
    if ! args=$(getopt --options hv:d:D: \
                       --longoptions help,version:,dependencies:,dev-dependencies: -- "$@") ; then
        echo "Failed to parse arguments!" && usage
        exit 1
    fi
    eval set -- "${args}"

    while test $# -ge 1 ; do
        case "$1" in
            -h | --help) usage && exit 0 ;;
            -v | --version) build_version="$2" ; shift 1 ;;
            -d | --dependencies) build_install_dependencies="$2" ; shift 1 ;;
            -D | --dev-dependencies) build_install_dev_dependencies="$2" ; shift 1 ;;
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

if ${build_cleanup_old_build} ; then
    log INFO "Cleaning previous build output"
    rm -rf dist build src/*.egg-info VERSION MANIFEST.in
    log DEBUG "Cleaned previous build output"
fi

log INFO "Writing version ${build_version} into VERSION"
echo "${build_version}" > VERSION
echo "include VERSION" > MANIFEST.in
log DEBUG "Wrote version"

if [[ "${python_engine}" == "python3" ]] ; then
    if ${build_install_dev_dependencies} ; then
        log INFO "Installing development tools"
        try "${python_engine}" -m pip install --user --upgrade build twine || error "Installing development tools failed."
        log DEBUG "Installed development tools"
    fi
    if ${build_install_dependencies} ; then
        log INFO "Installing dependencies"
        try "${python_engine}" -m pip install --user --upgrade -r requirements.txt || error "Installing dependencies failed."
        log DEBUG "Installed dependencies"
    fi
    log INFO "Building"
    try "${python_engine}" -m build || error "Building failed."
    log DEBUG "Built"
    log INFO "Checking package metadata"
    try "${python_engine}" -m twine check dist/* || error "Checking package metadata failed."
    log DEBUG "Checked package metadata"
elif [[ "${python_engine}" == "python2" ]] ; then
    if ${build_install_dev_dependencies} ; then
        log INFO "Installing development tools"
        try "${python_engine}" -m pip install --user --upgrade setuptools wheel || error "Installing development tools failed."
        log DEBUG "Installed development tools"
    fi
    if ${build_install_dependencies} ; then
        log INFO "Installing dependencies"
        try "${python_engine}" -m pip install --user --upgrade -r requirements.txt || error "Installing dependencies failed."
        log DEBUG "Installed dependencies"
    fi
    log INFO "Building"
    try "${python_engine}" setup.py --quiet bdist_wheel || error "Building failed."
    log DEBUG "Built"
else
    error "Unsupported python engine '${python_engine}', expected python2 or python3."
fi

log INFO "Built files: $(ls dist/ | tr '\n' ' ')"
