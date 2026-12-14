-- Rex configuration.
-- Migrated from tmux, Ghostty, and kitty on 2026-12-09.
--
-- The tmux prefix stays ctrl+b, so tmux bindings become key sequences that
-- start with it. Rex's own defaults are unchanged, including cmd+k for the
-- session picker.

-- tmux: pressing the prefix twice sends it to the program.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- tmux: bind ^C new-window -c "$HOME"
-- (a new Rex tab is not given a working directory here)
rex.bind("ctrl+b>ctrl+c", "client.tab.new")

-- tmux: bind R source-file /Users/bjarne/.config/tmux/tmux.conf
rex.bind("ctrl+b>shift+r", "client.config.reload")

-- tmux: bind 1..9 select-window -t :1..9
-- Rex counts tabs from 1, like tmux with base-index 1.
rex.bind("ctrl+b>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+b>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+b>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+b>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+b>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+b>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+b>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+b>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+b>9", "client.tab.goto", { index = 9 })

-- tmux: bind H previous-window, bind L next-window
rex.bind("ctrl+b>shift+h", "client.tab.previous")
rex.bind("ctrl+b>shift+l", "client.tab.next")

-- tmux: bind ^A last-window
-- Rex has no last-tab action; history.back revisits the previously shown
-- tab/session/host (also Mouse Back by default).
rex.bind("ctrl+b>ctrl+a", "client.history.back")

-- tmux: bind z resize-pane -Z
rex.bind("ctrl+b>z", "pane.zoom")

-- tmux: bind-key -r S-Up/S-Down/S-Left/S-Right resize-pane by 5.
-- tmux repeated these while repeat-time lasted. Rex has no repeat timer, so
-- the same bindings are repeated in a mode: ctrl+b then r enters it, and
-- escape or enter leaves it.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+b>r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("ctrl+b>shift+up", "pane.resize", { direction = "up", amount = 5 })
rex.bind("ctrl+b>shift+down", "pane.resize", { direction = "down", amount = 5 })
rex.bind("ctrl+b>shift+left", "pane.resize", { direction = "left", amount = 5 })
rex.bind("ctrl+b>shift+right", "pane.resize", { direction = "right", amount = 5 })
rex.bind("repeat/shift+up", "pane.resize", { direction = "up", amount = 5 })
rex.bind("repeat/shift+down", "pane.resize", { direction = "down", amount = 5 })
rex.bind("repeat/shift+left", "pane.resize", { direction = "left", amount = 5 })
rex.bind("repeat/shift+right", "pane.resize", { direction = "right", amount = 5 })

-- tmux: bind f switch-client -T find-table, with find-table w/s/q running
-- tmux-fzf window/session switchers. Rex has no fzf picker; the palette
-- searches tabs and session.switch searches sessions across hosts.
rex.mode("find", { exclusive = true })
rex.bind("ctrl+b>f", "client.mode.enter", { name = "find" })
rex.bind("find/w", "client.palette.toggle")
rex.bind("find/s", "session.switch")
rex.bind("find/q", "client.mode.exit")
rex.bind("find/escape", "client.mode.exit")

-- tmux: bind s split-window -h and bind v split-window -v
-- The file's later definitions win, so they keep the pane's directory.
rex.bind("ctrl+b>s", "pane.split", { direction = "right" })
rex.bind("ctrl+b>v", "pane.split", { direction = "down" })

-- tmux: bind-key -n C-M-h/j/k/l select-pane
rex.bind("ctrl+alt+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+alt+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+alt+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+alt+l", "pane.focus", { direction = "right" })

-- tmux: bind : command-prompt
rex.bind("ctrl+b>shift+;", "client.palette.toggle")

-- tmux: bind c kill-pane
rex.bind("ctrl+b>c", "pane.close")

-- tmux: bind l refresh-client
-- Nearest equivalent only: session.refresh re-reads the session lists;
-- Rex Rune otherwise follows server events on its own.
rex.bind("ctrl+b>l", "session.refresh")

-- tmux: bind * setw synchronize-panes
-- Not migratable: Rex Rune has no broadcast/synchronize action.

-- tmux: bind P set pane-border-status
-- Approximate: pane_headers.toggle floats pane headers on panes that have
-- none, rather than toggling a border title line.
rex.bind("ctrl+b>shift+p", "client.pane_headers.toggle")

-- tmux: bind x swap-pane -D
-- pane.move swaps with the neighbour in a direction; right approximates
-- "next pane" for side-by-side splits (stacked splits would need down).
rex.bind("ctrl+b>x", "pane.move", { direction = "right" })

-- tmux: bind Enter copy-mode
rex.bind("ctrl+b>enter", "pane.copy_mode")

-- tmux: bind-key -n ^space copy-mode
rex.bind("ctrl+space", "pane.copy_mode")

-- tmux: bind-key -n User0..User3 (ESC[96~..99~) select-pane L/D/U/R
-- Not needed: those are kitty-protocol encodings of ctrl+alt+h/j/k/l,
-- which Rex Rune receives as native key events (bound above).

-- tmux: bind-key -T copy-mode-vi v send-keys -X begin-selection
-- Not needed: Rex Rune's Vim copy mode has built-in visual selection.

-- fzf-tmux-url: bind x to open URLs from the pane
-- Not migratable: Rex Rune has no URL-picker action (links open with
-- ctrl+click), and x is swap-pane above anyway.

-- Ghostty: nothing to write. Its only binding, keybind = ctrl+enter=unbind,
-- removes a Ghostty binding; Rex has no default on that key to remove.
-- kitty: nothing to write. The config has no keybindings.
