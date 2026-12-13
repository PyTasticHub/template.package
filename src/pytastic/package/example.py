#####################################################################
#
# Copyright (c) 2025-present, PyTastic (https://github.com/pytastichub)
# All rights reserved.
#
# This source code is licensed under the MIT license.
#
#####################################################################

def greet(name = "PyTastic"):
    """
    # Description
    Returns a greeting. Replace this module with the code of your package;
    every public function documents itself with doctests, which tests/main.py
    runs.

    :param str name: Defines whom to greet. Default is 'PyTastic'.
    :return: Returns the greeting.
    :rtype: str

    # Examples
    >>> greet()
    'Hello PyTastic'
    >>> greet("world")
    'Hello world'
    """
    return "Hello {}".format(name)
