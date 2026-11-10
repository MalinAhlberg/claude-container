# Setup

1. Clone this repository with its submodules:

   ```
   git clone --recurse-submodules <this-repo-url>
   ```

   For an existing clone, run `git submodule update --init`.

2. Ask Malin Larsson for access to the private Bitbucket repository
   `malinlarsson/1000genomesproject`, which holds the 1000 Genomes course
   material.

3. Once you have access, clone it into this repository's root:

   ```
   git clone https://bitbucket.org/malinlarsson/1000genomesproject.git 1000genomesproject
   ```

   The folder is listed in `.gitignore`, so it is never committed here.
