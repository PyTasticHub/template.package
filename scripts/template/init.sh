#!/bin/bash
#####################################################################
#
# Copyright (c) 2025-present, PyTastic (https://github.com/pytastichub)
# All rights reserved.
#
# This source code is licensed under the MIT license.
#
#####################################################################
set -eo pipefail

. "$(dirname "$0")/../python/lib/function.sh"

##
# Functions
##
function usage() {
    cat << EOF
This script turns a copy of the package template into a new package.
It renames src/pytastic/package to src/pytastic/<name> and replaces the
placeholders 'pytastic-package', 'pytastic.package', 'template.package'
and 'Package template' in every text file of the project.

Parameters:
  -n, --name                Sets the name of the package, e.g. database (required).
                            Lowercase letters, digits and underscores.
  -d, --description         Sets the one line description of the package.
  -t, --target              Copies the template into this directory first,
                            instead of changing the template in place.
  -h, --help                Shows this help.

Examples:
  $(dirname $0)/init.sh -n database -d "Handles multiple database drivers." -t ../../package/database
  $(dirname $0)/init.sh --name database
EOF
}

function parse_cmd_args() {
    while test $# -ge 1 ; do
        case "$1" in
            -h | --help) usage && exit 0 ;;
            -n | --name) package_name="$2" ; shift 1 ;;
            -d | --description) package_description="$2" ; shift 1 ;;
            -t | --target) target_directory="$2" ; shift 1 ;;
             *) echo "Unknown parameter '$1'!" && usage && exit 1 ;;
        esac
        shift 1
    done
}

# Replaces a literal string in a file, independent of sed flavour and special characters
function replace_in_file() {
    local file="$1" search="$2" replacement="$3"
    SEARCH="${search}" REPLACEMENT="${replacement}" perl -pi -e 's/\Q$ENV{SEARCH}\E/$ENV{REPLACEMENT}/g' "${file}"
}

##
# Main
##
parse_cmd_args "$@"

[[ "${package_name}" =~ ^[a-z][a-z0-9_]*$ ]] || error "Invalid or missing name '${package_name}', expected e.g. 'database'."
[[ "${package_name}" != "package" ]] || error "The name 'package' is the placeholder of the template."

template_directory="$(cd "$(dirname "$0")/../.." && pwd)"
project_directory="${template_directory}"

if [[ "${target_directory}" != "" ]] ; then
    [[ ! -e "${target_directory}" ]] || error "Target '${target_directory}' exists already."
    log INFO "Copying template to ${target_directory}"
    mkdir -p "${target_directory}"
    tar -C "${template_directory}" --exclude ./.git --exclude ./dist --exclude ./build --exclude '*.egg-info' -cf - . | tar -C "${target_directory}" -xf -
    project_directory="$(cd "${target_directory}" && pwd)"
fi

[[ -d "${project_directory}/src/pytastic/package" ]] || error "${project_directory} is not an uninitialised package template."

distribution_name="pytastic-${package_name//_/-}"
log INFO "Initialising ${distribution_name} in ${project_directory}"

mv "${project_directory}/src/pytastic/package" "${project_directory}/src/pytastic/${package_name}"

while IFS= read -r -d '' file ; do
    if grep -Iq . "${file}" ; then
        if [[ "${package_description}" != "" ]] ; then
            replace_in_file "${file}" "Package template" "${package_description}"
        fi
        replace_in_file "${file}" "pytastic-package" "${distribution_name}"
        replace_in_file "${file}" "pytastic.package" "pytastic.${package_name}"
        replace_in_file "${file}" "template.package" "package.${package_name}"
    fi
done < <(find "${project_directory}" -type f -not -path '*/.git/*' -not -path '*/scripts/template/*' -print0)

# The init script is not needed by the new package
rm -rf "${project_directory}/scripts/template"

log INFO "Initialised ${distribution_name}. Next: edit README.md, replace src/pytastic/${package_name}/example.py and run scripts/python/test.sh"
