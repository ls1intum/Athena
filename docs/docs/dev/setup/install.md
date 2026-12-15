---
title: Python and Poetry Setup
---

- Athena requires Python 3.11. You can install it from the [Python
  website](https://www.python.org/downloads/).
- Athena uses [Poetry](https://python-poetry.org/) instead of pip to
  manage dependencies. You can find installation instructions on the
  [Poetry website](https://python-poetry.org/docs/).

Clone Athena and install dependencies with Python 3.11.

```bash
git clone https://github.com/ls1intum/Athena.git
cd Athena
poetry env use python3.11
poetry install --with dev
poetry run install_all
```

To install one module, run `poetry env use python3.11` and `poetry install` in
its directory. The modules use the `athena/` and `llm_core/` packages from the
same checkout. Use Linux or
[Docker](../run/docker.md) for ThemisML, which depends on a CPU build of PyTorch.

:::note
The `psycopg2` module needs PostgreSQL to be installed on your
system. You can find installation instructions on the [PostgreSQL
website](https://www.postgresql.org/download/). 
Example to install it on macOS: `brew install postgresql`
:::

You can find more information about Poetry in the [Poetry
documentation](https://python-poetry.org/docs/).
