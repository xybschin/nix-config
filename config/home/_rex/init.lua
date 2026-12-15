rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

rex.bind("ctrl+b>ctrl+c", "client.tab.new")

rex.bind("ctrl+b>shift+r", "client.config.reload")

rex.bind("ctrl+b>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+b>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+b>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+b>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+b>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+b>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+b>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+b>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+b>9", "client.tab.goto", { index = 9 })

rex.bind("ctrl+b>shift+h", "client.tab.previous")
rex.bind("ctrl+b>shift+l", "client.tab.next")

-- No last-tab action; history.back revisits the previously shown tab.
rex.bind("ctrl+b>ctrl+a", "client.history.back")

rex.bind("ctrl+b>z", "pane.zoom")

-- Rex has no repeat timer: ctrl+b r enters a repeat mode, escape/enter leaves it.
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

-- No fzf picker in Rex: the palette searches tabs, session.switch searches sessions.
rex.mode("find", { exclusive = true })
rex.bind("ctrl+b>f", "client.mode.enter", { name = "find" })
rex.bind("find/w", "client.palette.toggle")
rex.bind("find/s", "session.switch")
rex.bind("find/q", "client.mode.exit")
rex.bind("find/escape", "client.mode.exit")

-- Later definitions win, so they keep the pane's directory.
rex.bind("ctrl+b>s", "pane.split", { direction = "right" })
rex.bind("ctrl+b>v", "pane.split", { direction = "down" })

rex.bind("ctrl+alt+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+alt+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+alt+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+alt+l", "pane.focus", { direction = "right" })

rex.bind("ctrl+b>shift+;", "client.palette.toggle")

rex.bind("ctrl+b>c", "pane.close")

-- Nearest equivalent only: re-reads the session lists.
rex.bind("ctrl+b>l", "session.refresh")

-- Approximate: floats headers on panes that have none.
rex.bind("ctrl+b>shift+p", "client.pane_headers.toggle")

-- Approximates "next pane" for side-by-side splits only.
rex.bind("ctrl+b>x", "pane.move", { direction = "right" })

rex.bind("ctrl+b>enter", "pane.copy_mode")

rex.bind("ctrl+space", "pane.copy_mode")
