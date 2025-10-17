local interval = core.settings:get("autorestart_interval") or 24*60*60
local restartdelay = core.settings:get("autorestart_delay") or 10*60

local polldelay = 5
local waittime = 0
local polljob

local function red(s) return core.colorize("#FF0000", s) end
local function yellow(s) return core.colorize("#FFFF00", s) end

local function dotherestart()
	core.request_shutdown("Server is restarting. Please reconnect in a couple seconds.", true, 5)
end

local function pollplayers()
	waittime = waittime + polldelay
	if #core.get_connected_players() > 0 and waittime < restartdelay then
		polljob = core.after(polldelay, pollplayers)
	else
		dotherestart()
	end
end

local function trigger_restart(pn, message)
	if polljob then
		polljob:cancel()
		core.log("action", "[autorestart] Current restart job canaclled because a new one was started.")
	end
	if #core.get_connected_players() > 0 and restartdelay ~= 0 then
		core.chat_send_all(red("Server is restarting soon!"))
		if message and message ~= "" then
			local sp = message:split(" ")
			if tonumber(sp[1]) then
				restartdelay = tonumber(table.remove(sp, 1))
				message = table.concat(sp, " ")
			end
			core.chat_send_all(message)
		end
		local tm = math.floor(restartdelay/60) .. "minutes"
		if (restartdelay%60) > 0 then
			tm = tm.." and "..(restartdelay%60) .. "seconds"
		end
		core.chat_send_all(yellow("The server will automatically restart in "..tm ..", or right away if no players are online."))

		polljob = core.after(polldelay, pollplayers)
	else
		dotherestart()
	end
end

core.after(interval,trigger_restart)

core.register_chatcommand("trigger_restart", {
	privs = { server = true },
	params = "[<wait time>] [<message>]",
	description = "Trigger a timed restart. If the first argument is a number it will be interpreted as seconds to wait before restart. The rest of the arguments will optionally be shown as a message to all players when the restart is announced.",
	func = trigger_restart,
})
