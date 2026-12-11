-- Manage sessions
rex.bind("ctrl+a>s", "sesh_pick") -- sesh picker (see sesh.lua); built-in session.switch stays on cmd+k
rex.bind("ctrl+a>shift+s", "session.new")
rex.bind("ctrl+a>shift+l", "sesh_last")
rex.bind("ctrl+a>u", "sesh_url")
rex.bind("ctrl+a>]", "session.next")
rex.bind("ctrl+a>[", "session.previous")
rex.bind("ctrl+a>shift+r", "session.rename")
rex.bind("ctrl+a>shift+q", "session.close")

-- Manage windows
rex.bind("ctrl+a>shift+n", "client.window.new")
rex.bind("ctrl+a>shift+x", "client.window.close")
rex.bind("ctrl+a>f", "client.window.fullscreen.toggle")

-- Manage tabs
rex.bind("ctrl+a>t", "client.tab.new")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>c", "client.tab.close")
rex.bind("ctrl+a>shift+m", "client.tab.move_to_new_window")
for index = 1, 9 do
	rex.bind("ctrl+a>" .. index, "client.tab.goto", { index = index })
end

-- Floating pane
rex.bind("ctrl+a>w", "pane.new_floating")

-- Send a literal ctrl+a to the pane
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Split panes (\ is shift+\, i.e. |; = matches the old WezTerm binding)
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>=", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })

-- Zoom the focused pane
rex.bind("ctrl+a>z", "pane.zoom")

-- Focus panes with ctrl+a then h/j/k/l
rex.bind("ctrl+a>h", "pane.focus.left")
rex.bind("ctrl+a>j", "pane.focus.down")
rex.bind("ctrl+a>k", "pane.focus.up")
rex.bind("ctrl+a>l", "pane.focus.right")

-- Copy mode: scroll back, select and yank (v/V/ctrl+v select, y or enter yanks, q or esc exits)
rex.bind("ctrl+a>v", "pane.copy_mode.enter")

-- Search the scrollback (n / shift+n for next / previous)
rex.bind("ctrl+a>/", "client.find.open")

-- Enter resize mode
rex.bind("ctrl+a>r", "client.mode.enter", { name = "resize" })

-- Close the focused pane (also dismisses agent popup)
rex.bind("ctrl+a>x", "pane.close")

-- Resize panes with h/j/k/l in resize mode; enter or esc leaves it
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/enter", "client.mode.exit")
