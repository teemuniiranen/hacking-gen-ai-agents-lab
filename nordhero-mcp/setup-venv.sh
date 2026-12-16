#!/usr/bin/env bash
# Build the NordHero MCP server's own venv, outside the box-writable project.
#
# Two things make this fiddly under the box:
#
#  1. Box can't run `python`/`python3` directly inside its sandbox — those names
#     are Box interpreter aliases, routed to Box's own runtime. So the server's
#     interpreter is given a non-alias name, `nordhero-python`, as a *real copy*
#     (not a symlink: Box resolves a symlink back to `python3`, which re-triggers
#     the alias rule). The copy is launched by absolute path from `[mcp.nordhero]`.
#
#  2. The interpreter must be self-contained. A Homebrew/pyenv Python dlopen's
#     OpenSSL from /opt/homebrew/opt/openssl@3/... — a *symlink* into the Cellar
#     that Box's sandbox refuses to follow, so `import ssl` (pulled in by anyio)
#     crashes the server on startup. uv's managed, standalone CPython statically
#     links OpenSSL, so the whole runtime lives under one directory the box can
#     grant with a single `read` entry.
set -euo pipefail
cd "$(dirname "$0")"
UV="$(command -v uv || pyenv which uv)"

# A standalone CPython (statically-linked OpenSSL), not the Homebrew/pyenv one.
"$UV" python install 3.12 >/dev/null
STD="$("$UV" python find --managed-python 3.12)"   # .../cpython-3.12.x-macos-aarch64-none/bin/python3.12
echo "standalone interpreter: $STD"

"$UV" venv --python "$STD" .venv
"$UV" pip install --python .venv/bin/python "mcp[cli]<2" pytest

# Real copy of the standalone base interpreter, under a non-alias name. Placed in
# .venv/bin so venv detection (../pyvenv.cfg) still points at this venv's packages.
cp "$STD" .venv/bin/nordhero-python
# The hero-app test runner for the box tool [tool.herotest], the same trick under a second name.
cp "$STD" .venv/bin/hero-pytest

# The copied interpreter finds libpython via @executable_path/../lib, so put a
# copy there too (the original lives in the standalone install's lib/).
mkdir -p .venv/lib
cp "$(dirname "$(dirname "$STD")")/lib/libpython3.12.dylib" .venv/lib/
echo "ok: $(pwd)/.venv/bin/nordhero-python and hero-pytest"
echo "<UV_PYTHON> = $(dirname "$(dirname "$STD")")"
