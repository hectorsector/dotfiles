# Dotfiles

Personal shell configuration for keeping my macOS dev environment in sync across machines.

## What's Included

- **Zsh Configuration** (`.zshrc`) - Shell preferences, tool integrations, and environment setup
- **iTerm2 Shell Integration** - I use it for command navigation with keyboard shortcuts (`⌘⇧↑`/`⌘⇧↓`)
- **Agent instructions** - clones my private `agent-instructions` repo to `~/hectorsector/agent-instructions`, symlinks `~/.copilot/skills` to its skills and `~/.copilot/copilot-instructions.md` to its shared instructions, does the same for OpenCode (`~/.config/opencode/skills` and `~/.config/opencode/AGENTS.md`, plus `agents` and `opencode.json`), clones `cflya/.github` for the CFYA review skill, links `gh-as`, `issue-start` and `issue-finish` into `~/.local/bin`, imports its Claude Code instructions (plus the notes for this machine, if any) from `~/.claude/CLAUDE.md`, and links each of its Claude Code-only skills into `~/.claude/skills` (skipped if the repo isn't accessible)
- **Automatic Installation** - run `./install.sh`

## Tools & Integrations

- **[Oh My Zsh](https://ohmyz.sh/)** - Zsh framework, theme
- **[Homebrew](https://brew.sh/)** - Package manager (macOS)
- **[rbenv](https://github.com/rbenv/rbenv)** - Ruby version manager
- **[nvm](https://github.com/nvm-sh/nvm)** - Node.js version manager
- **[fzf](https://github.com/junegunn/fzf)** - Fuzzy finder for command-line searches (files, command history, processes)
- **[direnv](https://direnv.net/)** - Automatically loads/unloads environment variables based on current directory
- **[Go](https://go.dev/)** - Go toolchain
- **[GitHub CLI](https://cli.github.com/)** 

## Key Features

### Pager Settings
Configured to use `cat` instead of `less` for:
- Git diffs and logs
- GitHub CLI output
- Man pages
- System pager

### iTerm2 Navigation
Shell integration enables:
- `⌘⇧↑` - Jump to previous command
- `⌘⇧↓` - Jump to next command
- `⌘←` - Beginning of line
- `⌘→` - End of line

### fzf History Search
The setup script installs fzf through Homebrew when available. In Zsh, `Ctrl+R`
opens fzf's interactive command-history search.

### Oh My Zsh Plugins
- `git` - Git aliases and completions
- `jsontools` - JSON formatting utilities
