--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS
local Sound = require("ZED_Core/ZED_Sound")
local NPC = require("ZED_Core/ZED_NPC")

return function(E)
 local VAULTS, S, SLOW, save_state = Core.VAULTS, Core.S, Core.SLOW, E.save_state
 local log_, snd_alarm = Core.log, Sound.alarm
function SLOW.trip_vault_alarm(vi: number, ped: any, x: number, y: number, z: number, quiet: boolean?, from_zone: boolean?): ()
	local T = SLOW.heist

	if type(vi) ~= "number" or vi % 1 ~= 0 or not VAULTS[vi] then return end

	if T.rung[vi] and not from_zone then return end

	NPC.evacuate(vi)
	if LOGS then log_("bank alarm: vault " .. vi) end
	if not quiet then
		local rv = VAULTS[vi]
		if rv and rv.door then
			snd_alarm(rv.door.x, rv.door.y, rv.door.z)
		else
			snd_alarm(x, y, z)
		end
	end
	local other = from_zone and SLOW.fixed("no_interference") and next(T.timers) ~= nil and not T.timers[vi]
	if not T.rung[vi] or from_zone then SLOW.first_alarm(vi, x, y, from_zone == true) end
	T.timers[vi], T.rung[vi] = nil, true
	if not other then
		T.focus = vi
		T.fires[vi] = 1.2
	end
	S.alarm_off[vi] = nil
	if not T.zones[vi] and not T.responses[vi] then
		SLOW.response_make(vi)
	end
	save_state()
end
end
