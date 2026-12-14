-- Rex configuration, migrated from zellij (~/.config/zellij/config.kdl).
-- tmux, Ghostty and WezTerm had no bindings that migrate.

-- Runs an action, then leaves every mode (zellij's SwitchToMode "Normal").
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

------------------------------------------------------------------------
-- zellij normal mode (no Rex mode active)
------------------------------------------------------------------------
rex.bind("alt+g", "pane.send_key", { key = "ctrl+g" })           -- config.kdl:5  Write 7 (^G)

-- Keys zellij binds in normal mode and in every mode except locked
-- (shared_except blocks, config.kdl:171-210). `prefix` is "" for normal
-- mode or "mode/" for a Rex mode; `except` is the mode the block skips.
local function shared(prefix, except)
  rex.bind(prefix .. "ctrl+g", "client.mode.enter", { name = "locked" })        -- :172
  rex.bind(prefix .. "alt+n", "pane.split", { direction = "auto" })             -- :175
  rex.bind(prefix .. "alt+i", "client.tab.move", { direction = "backward" })    -- :176
  rex.bind(prefix .. "alt+o", "client.tab.move", { direction = "forward" })     -- :177
  rex.bind(prefix .. "alt+h", "pane.focus", { direction = "left" })             -- :178
  rex.bind(prefix .. "alt+left", "pane.focus", { direction = "left" })          -- :178
  rex.bind(prefix .. "alt+l", "pane.focus", { direction = "right" })            -- :179
  rex.bind(prefix .. "alt+right", "pane.focus", { direction = "right" })        -- :179
  rex.bind(prefix .. "alt+j", "pane.focus", { direction = "down" })             -- :180
  rex.bind(prefix .. "alt+down", "pane.focus", { direction = "down" })          -- :180
  rex.bind(prefix .. "alt+k", "pane.focus", { direction = "up" })               -- :181
  rex.bind(prefix .. "alt+up", "pane.focus", { direction = "up" })              -- :181
  if prefix ~= "" then
    rex.bind(prefix .. "enter", "client.mode.exit_all")                         -- :188
    rex.bind(prefix .. "esc", "client.mode.exit_all")                           -- :188
  end
  local enters = {
    { "ctrl+p", "pane" },    -- :191
    { "ctrl+n", "resize" },  -- :194
    { "ctrl+s", "scroll" },  -- :197
    { "ctrl+o", "session" }, -- :200
    { "ctrl+t", "tab" },     -- :203
    { "ctrl+h", "move" },    -- :206
    { "ctrl+b", "tmux" },    -- :209
  }
  for _, e in ipairs(enters) do
    if e[2] ~= except then
      rex.bind(prefix .. e[1], "client.mode.enter", { name = e[2] })
    end
  end
end

shared("", nil)

------------------------------------------------------------------------
-- locked: everything passes to the terminal except ctrl+g
------------------------------------------------------------------------
rex.bind("locked/ctrl+g", "client.mode.exit_all")                               -- :10

------------------------------------------------------------------------
-- resize
------------------------------------------------------------------------
rex.mode("resize", { exclusive = true })
rex.bind("resize/ctrl+n", "client.mode.exit_all")                               -- :13
for _, d in ipairs({ { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }) do
  rex.bind("resize/" .. d[1], "pane.resize", { direction = d[2] })              -- :14-17
  rex.bind("resize/" .. d[2], "pane.resize", { direction = d[2] })
end
shared("resize/", "resize")

------------------------------------------------------------------------
-- pane
------------------------------------------------------------------------
rex.mode("pane", { exclusive = true })
rex.bind("pane/ctrl+p", "client.mode.exit_all")                                 -- :26
for _, d in ipairs({ { "h", "left" }, { "l", "right" }, { "j", "down" }, { "k", "up" } }) do
  rex.bind("pane/" .. d[1], "pane.focus", { direction = d[2] })                 -- :27-30
  rex.bind("pane/" .. d[2], "pane.focus", { direction = d[2] })
end
rex.bind("pane/p", "pane.focus_next")                                           -- :31
rex.bind("pane/n", "then_normal", { action = "pane.split", args = { direction = "auto" } })  -- :32
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })  -- :33
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } }) -- :34
rex.bind("pane/x", "then_normal", { action = "pane.close" })                    -- :35
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })                     -- :36
rex.bind("pane/c", "then_normal", { action = "pane.rename" })                   -- :40
shared("pane/", "pane")

------------------------------------------------------------------------
-- move
------------------------------------------------------------------------
rex.mode("move", { exclusive = true })
rex.bind("move/ctrl+h", "client.mode.exit_all")                                 -- :44
for _, d in ipairs({ { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }) do
  rex.bind("move/" .. d[1], "pane.move", { direction = d[2] })                  -- :47-50
  rex.bind("move/" .. d[2], "pane.move", { direction = d[2] })
end
shared("move/", "move")

------------------------------------------------------------------------
-- tab
------------------------------------------------------------------------
rex.mode("tab", { exclusive = true })
rex.bind("tab/ctrl+t", "client.mode.exit_all")                                  -- :53
rex.bind("tab/r", "then_normal", { action = "client.tab.rename" })              -- :54
for _, k in ipairs({ "h", "left", "up", "k" }) do
  rex.bind("tab/" .. k, "client.tab.previous")                                  -- :55
end
for _, k in ipairs({ "l", "right", "down", "j" }) do
  rex.bind("tab/" .. k, "client.tab.next")                                      -- :56
end
rex.bind("tab/n", "then_normal", { action = "client.tab.new" })                 -- :57
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })               -- :58
rex.bind("tab/b", "then_normal", { action = "pane.move_to_new_tab" })           -- :60
for i = 1, 9 do
  rex.bind("tab/" .. i, "then_normal", { action = "client.tab.goto", args = { index = i } }) -- :63-71
end
shared("tab/", "tab")

------------------------------------------------------------------------
-- scroll
------------------------------------------------------------------------
rex.mode("scroll", { exclusive = true })
rex.bind("scroll/ctrl+s", "client.mode.exit_all")                               -- :75
rex.bind("scroll/ctrl+c", "then_normal", { action = "client.scroll.bottom" })   -- :78
rex.bind("scroll/j", "client.scroll.lines", { count = 1 })                      -- :79
rex.bind("scroll/down", "client.scroll.lines", { count = 1 })
rex.bind("scroll/k", "client.scroll.lines", { count = -1 })                     -- :80
rex.bind("scroll/up", "client.scroll.lines", { count = -1 })
for _, k in ipairs({ "ctrl+f", "pagedown", "right", "l" }) do
  rex.bind("scroll/" .. k, "client.scroll.page_down")                           -- :81
end
-- :82 also names ctrl+b, but zellij loads :209 (ctrl+b enters tmux) later.
for _, k in ipairs({ "pageup", "left", "h" }) do
  rex.bind("scroll/" .. k, "client.scroll.page_up")                             -- :82
end
rex.bind("scroll/d", "client.scroll.pages", { count = 0.5 })                    -- :83
rex.bind("scroll/u", "client.scroll.pages", { count = -0.5 })                   -- :84
shared("scroll/", "scroll")

------------------------------------------------------------------------
-- session
------------------------------------------------------------------------
rex.mode("session", { exclusive = true })
rex.bind("session/ctrl+o", "client.mode.exit_all")                              -- :116
shared("session/", "session")                                                   -- ctrl+s: :117 and :197

------------------------------------------------------------------------
-- tmux (zellij's tmux-style mode)
------------------------------------------------------------------------
rex.mode("tmux", { exclusive = true })
rex.bind("tmux/[", "client.mode.enter", { name = "scroll" })                    -- :149
rex.bind("tmux/ctrl+b", "then_normal", { action = "pane.send_key", args = { key = "ctrl+b" } }) -- :150
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })  -- :151
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } }) -- :152
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })                     -- :153
rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })                -- :154
rex.bind("tmux/,", "then_normal", { action = "client.tab.rename" })             -- :155
rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })           -- :156
rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })               -- :157
for _, d in ipairs({ { "h", "left" }, { "l", "right" }, { "j", "down" }, { "k", "up" } }) do
  rex.bind("tmux/" .. d[2], "then_normal", { action = "pane.focus", args = { direction = d[2] } }) -- :158-161
  rex.bind("tmux/" .. d[1], "then_normal", { action = "pane.focus", args = { direction = d[2] } }) -- :162-165
end
rex.bind("tmux/o", "pane.focus_next")                                           -- :166
rex.bind("tmux/x", "then_normal", { action = "pane.close" })                    -- :169
shared("tmux/", "tmux")
