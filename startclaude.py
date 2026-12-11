#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.14"
# dependencies = []
# ///
import os
import shlex
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PLUGINS = HERE / "claude-skills" / "plugins"
SETTINGS = HERE / "claude-container-settings.json"
GH_TOKEN_FILE = Path.home() / ".config" / "claude-container" / "gh-token"


def read_gh_token() -> str:
    # Optional: a read-only GitHub token for Claude, only from this file. A GH_TOKEN
    # already set in your shell (for example gh's own) is never passed on.
    try:
        return GH_TOKEN_FILE.read_text().rstrip("\n")
    except OSError:
        return ""


def main(argv: list[str]) -> None:
    if argv:
        workdir = Path(argv[0]).resolve()
        claude_args = argv[1:]
    else:
        workdir = Path.cwd().resolve()
        claude_args = []

    gh_token = read_gh_token()
    token_env: list[str] = []
    if gh_token:
        os.environ["GH_TOKEN"] = gh_token
        token_env += ["-e", "GH_TOKEN"]

    if not workdir.is_dir():
        sys.exit(f"Missing workdir: {workdir}")
    # Refuse a folder that is or holds your home folder, or this repository: Claude
    # could read your keys, or change this script, which runs on your computer.
    for d in [Path.home().resolve(), HERE]:
        if d.is_relative_to(workdir):
            sys.exit(f"Refusing to start in {workdir}: it is or holds {d}. Start in a project folder.")

    # Git hooks and git settings run on your computer when you use git there, so
    # Claude may not change them: mount them read-only. Claude can still commit.
    git_ro: list[str] = []
    if (workdir / ".git").is_dir():
        (workdir / ".git" / "hooks").mkdir(parents=True, exist_ok=True)
        for p in [".git/hooks", ".git/config"]:
            if (workdir / p).exists():
                git_ro += ["-v", f"{workdir / p}:/work/{p}:ro"]

    for plugin in ["nbis", "nbis-safety"]:
        if not (PLUGINS / plugin).is_dir():
            sys.exit(f"Missing: {PLUGINS / plugin}")
    if not SETTINGS.is_file():
        sys.exit(f"Missing: {SETTINGS}")

    # Run claude from an interactive bash, so that Ctrl+Z (suspend) can be
    # undone with `fg`. With claude as the only process there is no shell to
    # resume it from. PROMPT_COMMAND starts claude once, at bash's first prompt.
    claude_cmd = shlex.join(
        [
            "claude",
            "--plugin-dir", "/opt/plugins/nbis",
            "--plugin-dir", "/opt/plugins/nbis-safety",
            "--settings", "/opt/settings.json",
            *claude_args,
        ]
    )

    docker_cmd = [
        "docker", "run", "-it", "--rm",
        "--cap-drop=ALL",
        "--security-opt", "no-new-privileges",
        "-v", f"{workdir}:/work",
        *git_ro,
        "-v", "claude-config:/home/node/.claude",
        "-v", f"{PLUGINS}:/opt/plugins:ro",
        "-v", f"{SETTINGS}:/opt/settings.json:ro",
        *token_env,
        "-e", f"PROMPT_COMMAND=unset PROMPT_COMMAND; {claude_cmd}",
        "--entrypoint", "bash",
        "claude-code",
        "--norc", "-i",
    ]  # fmt: skip
    os.execvp(docker_cmd[0], docker_cmd)


if __name__ == "__main__":
    main(sys.argv[1:])
