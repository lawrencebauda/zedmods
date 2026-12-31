-- a stand-in for VISE, only for loading: every function is there and does nothing. Used by dev/load_check.py
local function noop() return nil end
local function auto(t) return setmetatable(t, { __index = function(self, k) local f = noop rawset(self, k, f) return f end }) end
-- VISE's own limits (plugins/luau/src/plugin.cpp: handler_limit 8, 64 events, 64 timers): one too many and it refuses the whole script
_COUNT = {} :: { [string]: number }
local function limited(name: string, most: number): any
	return function()
		_COUNT[name] = (_COUNT[name] or 0) + 1
		if _COUNT[name] > most then error("VISE allows " .. most .. " x " .. name .. " in a script, this is one too many", 2) end
	end
end
vise = auto({ native = auto({ available = function() return true end, handle_valid = function() return false end, call = noop }), storage = auto({}), audio = auto({}), input = auto({ is_down = function() return false end }),
  gameui = auto({}), events = auto({ on = limited("events.on", 64) }), menu = auto({ sync = function() return true end }), timer = auto({ after = limited("timer.after", 64), every = limited("timer.every", 64) }), ui = auto({ on_hud = limited("ui.on_hud", 8), on_menu = limited("ui.on_menu", 8) }), exports = auto({}), log = _lg, on_tick = limited("on_tick", 8), on_unload = limited("on_unload", 8),
  joaat = function(s) return #s * 7919 % 4294967296 end, mm3_64 = function(s) return "0x" .. string.format("%016X", #s) end, time = auto({}) })
WAIT = noop
