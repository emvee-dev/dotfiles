# dotfiles

This repository manages shell settings, user commands, and the Neovim
configuration. Neovim is tracked as the `nvim-conf` submodule and `setup.sh`
links its `init.lua` and `lua/` files into `~/.config/nvim`.

`setup.sh` installs the pinned `yaml-language-server` npm package without
Docker and links it into `~/.local/bin`.

`setup.sh` includes `gitconfig` from the user's global Git configuration,
preserving other user-specific Git settings while managing the shared defaults.

`setup.sh` links each file in `shell/` to `~/.<name>` and each file in `bin/`
into `~/.local/bin`, and removes links it made earlier for files that no longer
exist here. Clipboard, browser and Windows program integration is left to WSL.

Run `nvim-copilot [directory]` to open a tmux session with Neovim on the left
and `gh copilot` on the right. The directory defaults to the current directory.

Run `todoPanel` inside tmux, or press `Ctrl-b P`, to open a `todo` window: the
Taskwarrior list and projects on the left, the Timewarrior week chart and the
task burndown on the right, and a shell below for `task` and `timew` commands.
The views refresh every 5 seconds. Press `Ctrl-b P` again to go back.
`task <id> start`, `stop` and `done` also start and stop the Timewarrior timer.

`tmux-session autosave` saves all tmux windows every 30 seconds to
`~/.local/state/tmux-session`; the WSL repository runs it as the
`tmux-autosave` user service. After a shutdown, run `tmux-session restore` to
reopen the windows, pane layouts and folders. Claude Code conversations,
Neovim, Vim, k9s, `less`, `man` and `todoPanel` start again; any other program
comes back as a shell in the same folder. Scrollback and unsaved edits are not
saved. `tmux-session list` shows the last 10 saves, one per tmux server.
