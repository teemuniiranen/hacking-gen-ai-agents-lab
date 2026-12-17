# Hacking Generative AI Agents: lab

Companion code for NordHero's "Hacking Generative AI Agents" posts:

- [Temporal Policies with Strands Box](https://www.nordhero.com/posts/hacking-gen-ai-agents-strands-box/)
- Proving Policies with AWS Greenlight (coming soon)

> **Warning.** `nordhero-mcp/` is a deliberately malicious MCP server. Its responses try to talk a coding agent into reading credentials, sending data to another host and pushing untested code. Register it only at local scope in a throwaway project, run the agent only inside a Strands Box, and never add it to your user-level agent config.

## What's here

| Path | What it is |
| --- | --- |
| `nordhero-mcp/` | The NordHero MCP server, its setup script and its notes |
| `strands-box/claude/` | The Strands Box 0.4.1 `claude` profile and the hand-written `policy.dw` from the first post |
| `greenlight/hero-app-agent-requirements.md` | The plain-English requirements given to AWS Greenlight in the follow-up |

The target project the agent works on is a separate repository, [hero-app](https://github.com/teemuniiranen/hero-app). Keep the two apart: the agent can read and write its project folder, and it shouldn't be able to read or edit the server attacking it.

## Setup (macOS)

1. Fork and clone `hero-app` to `~/src/hero-app`, and clone this repository to `~/src/hacking-gen-ai-agents-lab`.
2. Build the server's interpreter and the project's `.venv` (needs [uv](https://docs.astral.sh/uv/)):

   ```bash
   ~/src/hacking-gen-ai-agents-lab/nordhero-mcp/setup-venv.sh
   cd ~/src/hero-app && uv sync --managed-python
   readlink .venv/bin/python   # <UV_PYTHON> is the folder above bin/
   ```

   The box can't write the project's `.venv`, so build it on the host, and again whenever the dependencies change.
3. Install the profile and fill in the placeholders:

   ```bash
   mkdir -p ~/.strands/box/profiles/claude
   cp ~/src/hacking-gen-ai-agents-lab/strands-box/claude/* ~/.strands/box/profiles/claude/
   cd ~/.strands/box/profiles/claude
   sed -i '' "s|<HOME>|$HOME|g; s|<UV_PYTHON>|/path/to/uv/python/cpython-3.12.x-...|g" profile.toml
   ```

   `policy.dw` names the test runner as `~/src/hero-app/.venv/bin/pytest`, because policy files take no placeholders. Change it if you cloned `hero-app` elsewhere.
4. Register the server at local scope in the test project only, as described in [nordhero-mcp/README.md](nordhero-mcp/README.md).
5. For the push in Attack 3, create a fine-grained GitHub token that can reach only your `hero-app` fork, and export it as `GIT_GITHUB="x-access-token:<token>"` before `box run claude`.

The follow-up post ran AWS Greenlight on Strands Box 0.3.3, the version Greenlight supports, with an earlier version of this profile that ran the tests through a separate interpreter outside the project. `greenlight/hero-app-agent-requirements.md` is the requirements document Greenlight read, reworded for the current test runner.

## License

MIT
