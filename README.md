# Claude Code in a container

This repository runs Claude Code (an AI coding assistant) inside a Docker
container. Claude can only see the one folder you start it in, so you can
let it read, write and run code in a project without giving it access to
the rest of your computer.

You need:

- **Docker.** On macOS or Windows install
  [Docker Desktop](https://www.docker.com/products/docker-desktop/) and
  start it. On Linux install Docker Engine. Check that it works with
  `docker --version`.
- **git** and a terminal. On Windows, run everything below inside
  [WSL](https://learn.microsoft.com/windows/wsl/install), because the start
  script is a bash script.
- **A Claude account** with access to Claude Code (for example a Claude Pro,
  Team or Enterprise plan).

## Short version (TLDR)

If you want more verbose instructions, jump to [next section](#1-get-the-code-once). For the minimal set of instructions to get started, continue reading this section.

Get the submodules:
```
git clone --recurse-submodules <this-repo-url> ~/claude-container
```
Build:
```
docker build -t claude-code .
```
Move to your project folder (not the root of this repo, but possibly a subfolder):
```
cd ~/my-project
~/claude-container/startclaude.sh
```
If you want an extra safety check, give this command to Claude:
```
/nbis-safety:container-setup
```


## 1. Get the code (once)

Clone this repository with its submodules, somewhere outside your projects
(never start Claude in this folder: it holds the script that runs on your computer),
for example in your home folder:

```
git clone --recurse-submodules <this-repo-url> ~/claude-container
```

If you already cloned it without `--recurse-submodules`, run
`git submodule update --init` in it. The `claude-skills` submodule holds
plugins that the start script needs.

## 2. Build the container (once)

```
cd ~/claude-container
docker build -t claude-code .
```

This takes a few minutes the first time. The name `claude-code` matters:
the start script looks for an image with that name.

The image has git, Python 3 and a few command-line tools. Claude can't
install system programs or Python packages into the container. If your
work needs one, add it to the `Dockerfile` (Claude can tell you how and what to add,
but always use your own judgement) and build again with the same command.

## 3. Start Claude in a project folder

Go to the folder you want to work in, and start the script from there:

```
cd ~/my-project
~/claude-container/startclaude.sh
```

or give the folder directly: `~/claude-container/startclaude.sh ~/my-project`.

That folder is mounted as `/work` inside the container, and it is all
Claude can see. It is also the only place your files are kept: Claude is
told to save scripts and results there, and anything else is lost when
the container stops. Choose it with care:

- **Use one project folder,** not your home folder. The script refuses to
  start in your home folder, a folder that holds it, or this repository.
- **Keep passwords, keys and tokens out of it.** Claude can read every file
  in the folder.
- **Keep other people's data out of it** unless you are allowed to share it
  with an AI service: what Claude reads is sent to Anthropic.

**The first time**, Claude Code asks you to log in:

1. Pick the theme you like, then choose to log in with your Claude account.
2. It shows a link. Open it in your browser, log in, and approve.
3. Copy the code the browser shows and paste it into the terminal.

Your login is stored in a Docker volume called `claude-config`, so you only
do this once. To log out, type `/logout`.

**Claude's memory is shared for all sessions you start on this computer.**
Claude's login, memory, settings and history live in the Docker volume
`claude-config`, not in your project folder. Every session you start with
`startclaude.sh` uses that same volume, so:
- you keep the same memory if you move or re-clone a project
- all projects you start this way share one memory

To give a project its own memory, use another volume name in `startclaude.sh`
instead of `claude-config` (you then log in once more for it).

Claude runs inside a shell in the container. When you quit Claude, you land
at that shell's `$` prompt: type `exit` to leave the container. If you press
**Ctrl+Z** by mistake, Claude is paused, not closed: type `fg` and press
Enter to get it back.

## 4. Set up your project with `/nbis-safety:container-setup`

Run this once in each new project, at the Claude prompt:

```
/nbis-safety:container-setup
```

It checks the container (capabilities, mounts, network, environment), looks
for secret-like and data files, and asks a few questions about the project:
whose material it is, how confidential the data is, and where the data is.
Then it proposes:

- an `AGENTS.md` with rules Claude follows in this project, and a
  `CLAUDE.md` that points to it
- deny rules in `.claude/settings.json` that stop Claude's file tools from
  reading secrets and data folders

It writes nothing until you say yes. If the project already has an
`AGENTS.md`, it only suggests additions. This repository has no AGENTS.md
of its own: the rules depend on the project, so each project gets its own
from this step.

## 5. Talk to Claude

You get a prompt where you type requests in plain language and press Enter.
Claude reads files, writes code and runs it, and shows you what it did.

- Before running a command or changing a file, Claude may ask for
  permission. Read what it wants to do, then choose yes or no.
- Press **Esc** to stop Claude in the middle of something.
- Type `/clear` to start a fresh conversation, and `/exit` to quit.
- Files Claude creates appear in your project folder, so you can open them
  with your usual programs.

Tips:

- **Be specific:** name the file and the result you want.
- **Ask Claude to check its own work,** for example with a second method.
  Then look at the result yourself.
- **Ask "why"** when something looks odd. Claude explains as well as codes.
- To show Claude a picture, save it in the project folder and mention the
  file name.

`/nbis:deeper` rewrites a request into a stronger one: what an expert
would do, which raw data to start from, which methods to use, and how to
check that the result is right. It only shows the rewritten prompt; say
"run it" to have Claude do the work.

## What the container protects, and what it doesn't

| | |
|---|---|
| **Protected** | The rest of your computer: Claude sees only the project folder. Claude has no administrator rights in the container, so it can't install system programs. |
| **Partly protected: git** | Git hooks and git settings (`.git/hooks`, `.git/config`) are read-only for Claude, because they run on your computer when you use git there. Claude can still commit. |
| **Not protected: the project folder** | Claude can read, change and delete everything in it. Use git, or keep a copy of anything you can't lose. **Look at what Claude changed before you run it on your computer:** scripts, Makefiles, `.envrc` files and editor tasks all run outside the container. |
| **Not protected: the network** | Claude's commands can reach the internet. The container limits which files Claude sees, not where it connects. |
| **Not protected: what Claude reads** | Everything Claude reads is sent to Anthropic to be processed. |
| **`!` commands** | Typing `! command` at the Claude prompt runs it in the container, but the output goes into the conversation and to Anthropic. Don't use `!` to look at data or secrets; use a separate terminal. |
| **Not protected: login, settings and memory** | Stored in the `claude-config` volume and shared by all projects (see step 3). Claude can read your Claude login there, and a setting it changes applies to every project. For material you don't trust, such as files from unknown sources, use a separate volume. |

The rules in a project's `AGENTS.md` guide Claude, but they are
instructions, not locks. If a password, key or someone else's data may
have reached Claude, stop and tell whoever is responsible for it, and
replace any exposed password or key.

## Optional: let Claude read GitHub

Claude can read pull requests, comments and CI results on GitHub if you
give it a token. Without one, it can only read public repositories, and
only 60 requests an hour.

1. On GitHub, create a fine-grained personal access token with **read-only**
   access to only the repositories you need: Contents, Pull requests,
   Issues, Actions and Commit statuses. Give it a short expiry.
2. Save it on your computer, outside any project folder:

   ```
   mkdir -p ~/.config/claude-container
   install -m 600 /dev/null ~/.config/claude-container/gh-token
   ```

   Then open that file in an editor and paste the token into it.
3. Start Claude as usual. The start script passes the token to the
   container as `GH_TOKEN`, without writing it anywhere.

Never paste a token into the conversation. If one ends up somewhere it
shouldn't, revoke it on GitHub and make a new one.

## Updating

The `Dockerfile` pins the Claude Code version, so every build gives the
same container. To update:

1. Get the latest repository: `cd ~/claude-container && git pull && git submodule update --init`
2. To move to a newer Claude Code, change `CLAUDE_CODE_VERSION` in the
   `Dockerfile` (`npm view @anthropic-ai/claude-code version` shows the
   latest).
3. Build again, fetching the newest base image: `docker build --pull -t claude-code .`

## Removing everything

```
docker image rm claude-code          # the container image
docker volume rm claude-config       # your login, memory and history
rm -rf ~/claude-container            # this repository
rm -rf ~/.config/claude-container    # the GitHub token, if you made one
```

If you made a GitHub token, also revoke it on GitHub.

## Troubleshooting

| Message | Fix |
|---|---|
| `Missing: .../claude-skills/plugins/nbis` | Run `git submodule update --init` in `~/claude-container` |
| `Unable to find image 'claude-code'` | Build the image (step 2) |
| `Refusing to start in ...` | Start in a project folder: not your home folder, a folder that holds it, or this repository (step 3) |
| `permission denied ... docker.sock` (Linux) | Add yourself to the `docker` group: `sudo usermod -aG docker $USER`, then log out and in. Note that this group gives administrator (root) rights on the computer; rootless Docker or Podman avoids that |
| `Cannot connect to the Docker daemon` | Start Docker Desktop |
| `realpath: command not found` (older macOS) | Update macOS, or install coreutils with Homebrew |
| `ModuleNotFoundError` in Python | Add the package to the `Dockerfile` and build again (step 2) |
