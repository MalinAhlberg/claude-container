# The 1000 Genomes lab

Follow the [README](README.md) to build and start the container, with
these differences for the lab:

- **Your project folder is `lab/`** in this repository. Start Claude with
  `./startclaude.sh lab` from the repository root, so Claude sees both the
  data and the course rules in `lab/AGENTS.md`, and nothing else. The
  start script refuses the repository root itself: from there Claude could
  change the script, which runs on your computer.
- **Moving from an older version,** where the data sat in the repository
  root? Move it once: `mv 1000genomesproject lab/`.
- The image also has matplotlib and numpy, for plots.

## Get the 1000 Genomes data

1. Ask Malin Larsson for access to the private Bitbucket repository
   `malinlarsson/1000genomesproject`, which holds the course material.

2. Once you have access, clone it into the `lab/` folder:

   ```
   git clone https://bitbucket.org/malinlarsson/1000genomesproject.git lab/1000genomesproject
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

## Example requests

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
take a screenshot, save it in the `lab/` folder, and mention the file
name.

```
/nbis:deeper Which variants in the LCT region differ most in frequency
between Europeans and East Asians?
```

## Lab rules

The rules Claude follows in the lab are in `lab/AGENTS.md`. Besides the
README's:

- The 1000 Genomes data in `1000genomesproject/` is public, and Claude
  reads and analyses it freely. Don't put other people's data, such as
  unpublished results or patient data, in this folder.
- Claude doesn't push to git, and doesn't connect to servers with `ssh`.
  When that is needed it gives you the command to run yourself.
- **If a password, key or non-public data may have reached Claude,** stop
  and tell the project owner. They report it to security@uu.se, and any
  exposed key or password must be replaced.
- Claude can make mistakes. Check its numbers and plots before you use
  them in a report.

## `/nbis-safety:container-setup` in the lab

Run it once at the Claude prompt, started in `lab/`. When it asks:

- **What kind of work:** `1` (support).
- **Confidentiality class:** `1` (K0–K1: public). The course data is public,
  so it adds no rules that block it.
- **Where is the data:** `1000genomesproject/`.

Keep the existing `AGENTS.md`: it holds the course rules. The skill should
only suggest additions; if it offers to replace the file, answer no.

It will report that the network is open. That is expected here.
