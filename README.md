# dotfiles

This repository manages shell settings, user commands, and the Neovim
configuration. Neovim is tracked as the `nvim-conf` submodule and `setup.sh`
links its `init.lua` and `lua/` files into `~/.config/nvim`.

`setup.sh` installs `yaml-language-server` from the locked dependency tree in
`config/yaml-language-server` and links it into `~/.local/bin`. The Trivy and
Grype wrappers use images pinned by digest.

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

The health pane, next to the shell, reminds you to walk around every 30 minutes
with a bell and a message in whichever tmux window you are on. Select the pane
and press `p` to start or stop a Pomodoro timer (25 minutes of work, 5 of break,
15 after every fourth), or `w` to restart the walk timer after a walk. A
Pomodoro break counts as a walk. The timers run from the first time the panel is
opened until the `todo` window is closed.
