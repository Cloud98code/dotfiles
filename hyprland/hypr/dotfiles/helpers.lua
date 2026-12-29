-- Small helpers shared by the other modules, in the global table `o` (as in
-- Omarchy, so rules and bindings read the same in both setups).

o = {}

function o.quote(value)
  return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

-- Run an app in its own systemd scope, as uwsm expects.
function o.launch(command)
  return "uwsm-app -- " .. command
end

-- A terminal program in a floating foot window (see windows.lua).
function o.tui(command)
  return o.launch("foot --app-id TUI.float -e " .. command)
end

-- bind(keys, description, action[, options]): action is a dispatcher, a Lua
-- function, or a shell command string.
function o.bind(keys, description, action, options)
  local opts = options or {}
  opts.description = description
  if type(action) == "string" then
    action = hl.dsp.exec_cmd(action)
  end
  hl.bind(keys, action, opts)
end

-- window(match, rules): match is a class pattern or a table of match fields.
function o.window(match, rules)
  rules.match = type(match) == "string" and { class = match } or match
  hl.window_rule(rules)
end
