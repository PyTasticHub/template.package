# pytastic-package

Package template

> **This is the PyTastic package template.** Start a new package from it with
>
> ```
> bash scripts/template/init.sh --name <name> --description "<one line>" --target ../../package/<name>
> ```
>
> The script copies the template to the target, renames `src/pytastic/package` to
> `src/pytastic/<name>` and replaces every placeholder (`pytastic-package`,
> `pytastic.package`, `template.package`, `Package template`). After that,
> delete this note.

# Structure

| Path | What it is |
| ---- | ---------- |
| `src/pytastic/package/` | The code. `pytastic` is a namespace package, shared by every PyTastic package. |
| `tests/main.py` | Runs the doctests of every module in `src/`. Fixture paths go into its `global_variables`. |
| `tests/fs/` | Files the doctests read, such as configs or sample documents. |
| `requirements.txt` | The dependencies, read by `setup.py` as `install_requires`. |
| `scripts/python/` | `build.sh`, `test.sh` and `deploy.sh`, configured in `cfg/config.sh`. |
| `.github/` | The pipeline: build and test on Python 2 and 3, deploy to PyPI for a `release/<version>` tag. |

# Documentation

Every public function documents itself with examples, and those examples are
the test suite:

```
python3 tests/main.py
```

# Build and release

```
bash scripts/python/test.sh
bash scripts/python/build.sh --version 1.0.0
```

A tag `release/1.0.0` builds, tests and deploys version `1.0.0` to PyPI. The
pipeline needs the secret `PYPI_API_TOKEN`.

# Installation

```
python3 -m pip install --force-reinstall pytastic-package
```

# General
## Team
- [Birchi](https://github.com/Birchi)
