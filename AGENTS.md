# AGENTS.md

Personal macOS shell config, and the installer for the private agent instructions. This
repo is public: never add tokens, hostnames for private machines, or work details.

## Working in this repo
- Personal repo: commit as `hector@hectorsector.com`, push as `hectorsector` (over
  `git@github-personal:` if the machine has that alias, otherwise HTTPS), and add no agent
  attribution. Committing directly to `main` is fine.
- `install.sh` must stay safe to rerun: check before installing, replace links with
  `ln -sfn`, and move real files to a dated `.backup.*` copy instead of overwriting them.
  Run `bash -n install.sh` after editing it.
- Keep `install.sh`, this repo's `README.md`, and the `README.md` in
  `~/hectorsector/agent-instructions` in step.
- `install.sh` also runs `chsh`, `brew`, `curl` and `defaults write`. To test only the agent
  part, run the section from `# Private agent instructions` onward with `HOME` set to a
  scratch folder.

## Setting up a machine
Git needs to reach GitHub as `hectorsector`: either through a `github-personal` SSH alias in
`~/.ssh/config`, or over HTTPS with `gh` signed in as `hectorsector` (check with
`gh auth status`). `install.sh` uses the alias if it exists and HTTPS otherwise. If neither
works, stop and ask.

### New machine
1. `git clone git@github-personal:hectorsector/dotfiles.git ~/hectorsector/dotfiles`, or
   `https://github.com/hectorsector/dotfiles.git` if there's no alias
2. Run `~/hectorsector/dotfiles/install.sh`. It also clones `agent-instructions` and
   `cflya/.github` and links them; see `AGENTS.md` in `agent-instructions` for the checks to
   run afterward.
3. Restart iTerm2 and open a new shell.

### Existing machine with older copies
1. Run `git status -sb` here and in `~/hectorsector/agent-instructions`. If either has
   uncommitted changes or unpushed commits, show the user and ask what to keep. Don't
   discard anything.
2. `git pull --ff-only` here, then run `install.sh`.
3. Follow the "Existing machine" checks in `agent-instructions/AGENTS.md`, including
   reviewing any `.backup.*` copies the script made.
