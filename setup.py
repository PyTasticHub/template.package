#####################################################################
#
# Copyright (c) 2025-present, PyTastic (https://github.com/pytastichub)
# All rights reserved.
#
# This source code is licensed under the MIT license.
#
#####################################################################

import os
from setuptools import setup, find_namespace_packages

if __name__ == "__main__":
    with open('README.md') as f:
        readme = f.read()

    with open('LICENSE') as f:
        license = f.read()

    version = 'latest'
    if os.path.exists('VERSION'):
        with open('VERSION') as f:
            version = f.read().strip() or 'latest'
    if version == 'latest':
        version = '0.0.0.dev0'

    # requirements.txt is the single list of dependencies
    requirements = [ ]
    if os.path.exists('requirements.txt'):
        with open('requirements.txt') as f:
            requirements = [ line.strip() for line in f if line.strip() and not line.strip().startswith('#') ]

    setup(
        name='pytastic-package',
        version=version,
        description='Package template',
        long_description=readme,
        long_description_content_type='text/markdown',
        author='Birchi',
        author_email='',
        url='https://github.com/pytastichub/template.package',
        license=license,
        packages=find_namespace_packages(where='src'),
        package_dir={"": "src"},
        install_requires=requirements
    )
