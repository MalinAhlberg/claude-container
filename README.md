# Claude Code in a container, for the 1000 Genomes lab

This repository runs Claude Code (an AI coding assistant) inside a Docker
container. Claude can only see the folder you start it in, so you can let
it write and run analysis code on the 1000 Genomes course data without
giving it access to the rest of your computer.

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

## 1. Get the code

Clone this repository with its submodules:

```
git clone --recurse-submodules <this-repo-url>
cd <repo-folder>
```

If you already cloned it without `--recurse-submodules`, run
`git submodule update --init`. The `claude-skills` submodule holds plugins
that the start script needs.

## 2. Get the 1000 Genomes data

1. Ask Malin Larsson for access to the private Bitbucket repository
   `malinlarsson/1000genomesproject`, which holds the course material.

2. Once you have access, clone it into this repository's root:

   ```
   git clone https://bitbucket.org/malinlarsson/1000genomesproject.git 1000genomesproject
   ```

   It is several GB, mostly one VCF file per gene in `annotated_vcf/`.
   The folder is listed in `.gitignore`, so it is never committed here.

What is in it:

| File | What it is |
|---|---|
| `1000genomes_instructions.pdf` | The lab assignment |
| `1000genomes_paper.pdf` | The 1000 Genomes paper the lab refers to |
| `annotated_vcf/<GENE>.hg19_multianno.vcf` | Genotypes of 2,504 people for a 1 Mb region around each gene |
| `1000genomes_sampleinfo.txt` | Population of each sample |
| `genes.txt` | Gene regions and coding-sequence lengths |

## 3. Build the container (once)

In the repository root:

```
docker build -t claude-code .
```

This takes a few minutes the first time. The name `claude-code` matters:
the start script looks for an image with that name.

Rebuild with the same command whenever the `Dockerfile` changes, for
example when you add a Python package. The image has Python 3 with
matplotlib and numpy. Claude can't install packages itself; if an
experiment needs one, it will tell you what to add to the `Dockerfile`.

## 4. Start Claude

In the repository root:

```
./startclaude.sh
```

The folder you start it in is mounted as `/work` inside the container, and
that is all Claude can see. Start it in the repository root, so Claude
sees both the data and the project rules in `AGENTS.md`.

You can give another folder (`./startclaude.sh path/to/folder`), but then
Claude doesn't see `AGENTS.md` and works without the project rules. Use the
repository root for the lab.

**The first time**, Claude Code asks you to log in:

1. Pick the theme you like, then choose to log in with your Claude account.
2. It shows a link. Open it in your browser, log in, and approve.
3. Copy the code the browser shows and paste it into the terminal.

Your login is stored in a Docker volume called `claude-config`, so you only
do this once. To log out, type `/logout`.

**Claude's memory is shared for all sessions you start on this computer.**
Claude's login, memory, settings and history live in the Docker volume
`claude-config`, not in your project folder. Every
session you start with `./startclaude.sh` uses that same volume, so:
- you keep the same memory if you move or re-clone the repository
- all projects you start this way share one memory

To give a project its own memory, use another volume name in `startclaude.sh`
instead of `claude-config` (you then log in once more for it).

Claude runs inside a shell in the container. When you quit Claude, you land
at that shell's `$` prompt: type `exit` to leave the container. If you press
**Ctrl+Z** by mistake, Claude is paused, not closed: type `fg` and press
Enter to get it back.

## 5. Talk to Claude

You get a prompt where you type requests in plain language and press Enter.
Claude reads files, writes code and runs it, and shows you what it did.

- Before running a command or changing a file, Claude may ask for
  permission. Read what it wants to do, then choose yes or no.
- Press **Esc** to stop Claude in the middle of something.
- Type `/clear` to start a fresh conversation, and `/exit` to quit.
- Files Claude creates appear in the same folder on your computer, so you
  can open plots and results with your usual programs.

### Example requests

Start with something small, then build on the answer:

```
Read 1000genomesproject/1000genomes_instructions.pdf and summarise what the lab asks for.
```

```
Write a Python script that answers lab questions 1-5 for the gene LCT,
using 1000genomesproject/annotated_vcf/LCT.hg19_multianno.vcf.
Check the counts with grep.
```

```
Plot the allele frequency distribution for the LCT region as a histogram
with a log y-axis, and save it as a PNG in an output/ folder.
```

```
Compare the average number of variants per sample between populations
for LCT and HBB. Which populations stand out, and why might that be?
```

```
Make a figure like Figure 1b in the paper (I saved a screenshot as
papergraph1b.png) for the LCT region.
```

Claude can't read the figures inside the paper PDF. To show it a figure,
take a screenshot, save it in the repository folder, and mention the file
name.

Tips:

- **Be specific:** name the gene, the file and the output you want.
- **Ask Claude to check its own numbers,** for example with a second
  method. Then look at the plots yourself.
- **Ask "why"** when something looks odd. Claude explains as well as codes.

### Make a request deeper with `/nbis:deeper`

`/nbis:deeper` rewrites your request into a stronger one: what an expert
would do, which raw data to start from, which methods to use, and how to
check that the result is right. It only shows the rewritten prompt; paste
it back, or say "run it", to have Claude do the work.

```
/nbis:deeper Which variants in the LCT region differ most in frequency
between Europeans and East Asians?
```

## Rules

The rules Claude follows in this project are in `AGENTS.md`. In short:

- Never paste passwords, tokens or keys into the conversation.
- **Keep passwords, keys and tokens out of this folder.** Claude can read
  every file in it. Keep them in your home folder, outside the repository.
- **Only start Claude in this repository's folder.** `./startclaude.sh ~`
  would let Claude read your whole home folder, including your SSH keys.
- **Don't use `!` to look at data or secrets.** Typing `! command` at the
  Claude prompt runs it, but the output goes into the conversation and to
  Anthropic. Use a separate terminal instead.
- Claude's commands can reach the internet: the container limits which
  files it sees, not where it connects.
- Claude doesn't push to git, and doesn't connect to servers with `ssh`.
  When that is needed it gives you the command to run yourself.
- The 1000 Genomes data in `1000genomesproject/` is public, and Claude
  reads and analyses it freely. Don't put other people's data, such as
  unpublished results or patient data, in this folder: Claude can read
  everything in it and sends what it reads to Anthropic.
- **If a password, key or non-public data may have reached Claude,** stop
  and tell the project owner. They report it to security@uu.se, and any
  exposed key or password must be replaced.
- Claude can make mistakes. Check its numbers and plots before you use
  them in a report.

### Check your setup with `/nbis-safety:container-setup`

Run this once, at the Claude prompt in the repository root:

```
/nbis-safety:container-setup
```

It checks that the container is locked down (capabilities, mounts, network,
environment), looks for secret-like files, and offers deny rules for them in
`.claude/settings.json`. It writes nothing until you say yes. When it asks:

- **What kind of work:** `1` (support).
- **Confidentiality class:** `1` (K0–K1: public). The course data is public,
  so it adds no rules that block it.
- **Where is the data:** `1000genomesproject/`.

Keep the existing `AGENTS.md`: it holds the course rules. The skill should
only suggest additions; if it offers to replace the file, answer no.

It will report that the network is open. That is expected here; see the
rule above.

## Troubleshooting

| Message | Fix |
|---|---|
| `Missing: .../claude-skills/plugins/nbis` | Run `git submodule update --init` |
| `Unable to find image 'claude-code'` | Build the image (step 3) |
| `permission denied ... docker.sock` (Linux) | Add yourself to the `docker` group: `sudo usermod -aG docker $USER`, then log out and in |
| `Cannot connect to the Docker daemon` | Start Docker Desktop |
| `ModuleNotFoundError` in Python | Add the package to the `Dockerfile` and rebuild (step 3) |
