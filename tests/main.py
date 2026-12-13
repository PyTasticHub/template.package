#####################################################################
#
# Copyright (c) 2023-present, PyTastic (https://github.com/pytastichub)
# All rights reserved.
#
# This source code is licensed under the MIT license.
#
#####################################################################

import sys
import os
import doctest
import importlib

def get_module_names(directory):
    modules = [ ]
    for dir_path, __dirs, files in os.walk(directory):
        package_path = os.path.relpath(dir_path, directory).split(os.sep)
        for file in sorted(file for file in files if file.endswith(".py") and file != "__init__.py"):
            modules.append(".".join(package_path + [ file[:-3] ]))
    return sorted(modules)


if __name__ == "__main__":
    ##
    # Directories
    ##
    project_directory = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
    source_directory = os.path.join(project_directory, "src")
    test_directory = os.path.join(project_directory, "tests")
    fs_directory = os.path.join(test_directory, "fs")

    ##
    # Main
    ##
    sys.path.insert(0, source_directory)

    # Extra globals per module, e.g. paths of fixtures in tests/fs:
    #   "pytastic.package.example": {
    #       "existing_path": os.path.join(fs_directory, "example.txt")
    #   }
    global_variables = {
    }

    total_testcase_count = 0
    failed_testcase_count = 0
    # Executing doctests
    for module_name in get_module_names(source_directory):
        module = importlib.import_module(module_name)
        test_result = doctest.testmod(module, report=True, extraglobs=global_variables.get(module_name, { }))
        total_testcase_count += test_result.attempted
        failed_testcase_count += test_result.failed
        print("Tested {} (failed: {}, total: {}) ".format(module_name, test_result.failed, test_result.attempted))
    print("{}/{} tests completed successfully.".format(total_testcase_count - failed_testcase_count, total_testcase_count))
    # Signal failures to callers such as CI
    sys.exit(1 if failed_testcase_count > 0 else 0)
