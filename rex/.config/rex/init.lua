-- Rex config. The Rex server on the Windows side reads this file.
-- After editing: rex config check, then rex config reload
rex.bind("ctrl+b>shift+\\", "pane.split.right")
rex.bind("ctrl+b>shift+-", "pane.split.down")
rex.bind("ctrl+b>left", "pane.focus.left")
rex.bind("ctrl+b>down", "pane.focus.down")
rex.bind("ctrl+b>right", "pane.focus.right")
rex.bind("ctrl+b>up", "pane.focus.up")
