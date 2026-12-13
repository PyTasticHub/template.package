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
This script uploads the built python library in dist/ to a package
repository. The API token is read from the TWINE_PASSWORD variable.

Parameters:
  -D, --dev-dependencies    Installs the upload tools (true/false). Default value is '${deploy_install_dev_dependencies}'.
  -r, --repository-url      Sets the URL of the package repository. Default value is '${deploy_repository_url}'.
  -h, --help                Shows this help.

Examples:
  $(dirname $0)/deploy.sh -D ${deploy_install_dev_dependencies} -r ${deploy_repository_url}
  $(dirname $0)/deploy.sh --dev-dependencies ${deploy_install_dev_dependencies} --repository-url https://test.pypi.org/legacy/
EOF
}

function parse_cmd_args() {
    local args
    if ! args=$(getopt --options hD:r: \
                       --longoptions help,dev-dependencies:,repository-url: -- "$@") ; then
        echo "Failed to parse arguments!" && usage
        exit 1
    fi
    eval set -- "${args}"

    while test $# -ge 1 ; do
        case "$1" in
            -h | --help) usage && exit 0 ;;
            -D | --dev-dependencies) deploy_install_dev_dependencies="$2" ; shift 1 ;;
            -r | --repository-url) deploy_repository_url="$2" ; shift 1 ;;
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

if [[ "${python_engine}" != "python3" ]] ; then
    error "Unsupported python engine '${python_engine}', deploying needs python3."
fi
if [[ "${TWINE_PASSWORD}" == "" ]] ; then
    error "TWINE_PASSWORD is not set (API token of the package repository)."
fi
if ! ls dist/* > /dev/null 2>&1 ; then
    error "dist/ is empty, run the build first."
fi

export TWINE_USERNAME="${TWINE_USERNAME:-__token__}"

if ${deploy_install_dev_dependencies} ; then
    log INFO "Installing development tools"
    try "${python_engine}" -m pip install --user --upgrade twine || error "Installing development tools failed."
    log DEBUG "Installed development tools"
fi

log INFO "Checking package metadata"
try "${python_engine}" -m twine check dist/* || error "Checking package metadata failed."
log DEBUG "Checked package metadata"

log INFO "Uploading $(ls dist/ | tr '\n' ' ')to ${deploy_repository_url}"
try "${python_engine}" -m twine upload --non-interactive --repository-url "${deploy_repository_url}" dist/* || error "Uploading failed."
log DEBUG "Uploaded"
