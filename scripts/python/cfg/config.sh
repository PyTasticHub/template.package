#!/bin/bash
#####################################################################
#
# Copyright (c) 2022-present, Birchi (https://github.com/Birchi)
# All rights reserved.
#
# This source code is licensed under the MIT license.
#
#####################################################################
# General
LOG_LEVEL=INFO
FORCED_PYTHON_ENGINE=

# Build
build_version=latest
build_cleanup_old_build=true
build_install_dev_dependencies=false
build_install_dependencies=true

# Test
test_install_dependencies=true

# Deploy
deploy_install_dev_dependencies=true
deploy_repository_url=https://upload.pypi.org/legacy/
