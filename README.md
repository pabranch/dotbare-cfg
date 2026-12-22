# How I like to do things

Here's where I'll describe how I manage my home directories. In particular, I'll
figure out common directories and cross-platform details. It'll be nice to have
a place to put general notes.

The [initial setup](#initial-setup) is found at the bottom of these instructions.

## Home directories

These directories and directory links are present on this machine; some are
platform- or tool-specific.

### Everyday directories

- `~/dev/` — development work, including source checkouts, experiments, and
  project-specific overlays. It replaces the narrower name `~/projects/`.
- `~/bin/` — convenience link to the canonical `~/.local/bin/` for personal
  executables.
- `~/downloads/` — WSL link to the Windows Downloads directory.
- `~/win-home/` — WSL link to my Windows home directory.

### Hidden directories

- `~/.agents/` — shared agent instructions, preferences, and skills.
- `~/.atuin/` — Atuin logs; its main data lives in `~/.local/share/atuin/`.
- `~/.cache/` — application caches.
- `~/.cfg/` — bare Git repository for the home-directory dotfiles worktree.
- `~/.config/` — application and shell configuration, including dotfiles setup.
- `~/.homebrew/` — user-specific Homebrew state.
- `~/.local/` — user executables, libraries, application data, and state.
- `~/.ssh/` — SSH configuration, keys, and known hosts.
- `~/.tmux/` — additional tmux plugin files; the configured plugin manager
  uses `~/.local/share/tmux/plugins/`.
- `~/.vim/` — Vim runtime files and packages; additional packages live in
  `~/.local/share/vim/`.

## Package management

Choose by version needs, not by whether a tool is used for development:

- **Homebrew** when the current packaged release is the default everywhere. That includes `bat`, `shfmt`, and `shellcheck`: shell scripting is a general-purpose task.
- **mise** when versions may differ by project. Use a moving default such as `latest` or `lts` for global tools, and pin versions in project `mise.toml` files when the project needs reproducibility.

Use a version-controlled `Brewfile` to record intentional Homebrew installs and explain exceptions. The `brewed` alias shows formulae installed on request and casks; use it to check what's installed, not to remember why. On Linuxbrew, keep GCC installed on request because some bottles need its runtime even though they don't declare it as a dependency. mise still selects the GCC compiler on `PATH`.

```ruby
brew "gcc" if OS.linux? # Runtime for bat and other Linuxbrew bottles; mise selects my compiler.
```

## Style guidelines

- Use objective categories when creating directory structures. Things like date,
  source, or security requirements. Use tags and that sort of thing for
  subjective categorization.
- Create a `benchmark` directory for any benchmarking tools

### Git

Commit prefix reference for the dotfiles repo lives in `~/.agents/perry/dotfiles.md`
— same prefixes for human and agent commits.


## Next?

See the [TODO list](.config/dotbare-cfg/TODO.md) for upcoming tasks and ideas.

## Notes

```
# must use 127.0.0.1 for Windows
glances -w -B 127.0.0.1
```

```powershell
Set-PSReadLineOption -EditMode Vi
```

Perhaps this is a good place to capture some AI Agent prompts.

## Initial setup

[Instructions](.config/dotbare-cfg/README.md)

Keep this the final section of the file as it really only matters once. Discuss
how to approach updates.
