-- a stand-in for VISE, only for loading: every function is there and does nothing. Used by dev/load_check.py
local function noop() return nil end
local function auto(t) return setmetatable(t, { __index = function(self, k) local f = noop rawset(self, k, f) return f end }) end
vise = auto({ native = auto({ available = function() return true end, handle_valid = function() return false end, call = noop }), storage = auto({}), audio = auto({}), input = auto({ is_down = function() return false end }),
  gameui = auto({}), events = auto({}), menu = auto({ sync = function() return true end }), timer = auto({}), ui = auto({}), exports = auto({}), log = _lg, on_tick = noop,
  joaat = function(s) return #s * 7919 % 4294967296 end, mm3_64 = function(s) return "0x" .. string.format("%016X", #s) end, time = auto({}) })
WAIT = noop
