local call = "qs -c days-left ipc call "

hl.on("hyprland.start", function () hl.exec_cmd("env MALLOC_CONF=narenas:1 qs -c days-left") end)
hl.bind("SUPER + D", hl.dsp.exec_cmd(call .. "dates toggle"))  -- important dates: days left, add or delete one (or click the date, bottom right)
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("for lock in $(pidof hyprlock); do tail --pid=$lock -f /dev/null; done; " .. call .. "dates welcome"), { locked = true })
