-- BHM configuration module: bhm_alarms
return {
	alarm_radius = 1.6,            -- how close to the alarm box you must be to cut the alarm
	alarm_link_radius = 60.0,      -- an alarm box belongs to a vault door within this distance
	remember_security = false,     -- true keeps cut alarms and wiped cameras after a restart
	pc_wipes_cameras = true,       -- the security PC hack also wipes the cloud CCTV (no need to shoot the rack)
	pc_radius = 1.2,               -- how close to the security PC you must be to cut the alarm there
	pc_seconds = 4,                -- hold E this long at the security PC to cut the vault alarm
	heist_seconds = 10,           -- countdown after the alarm is cut (0 = off); at zero the bank alarm goes off
	red_zone_seconds = 300,        -- timer ran out while you were outside: how long the red zone stays on the bank
	zone_blinks = 2,               -- how many times the red zone blinks when the timer runs out (0 = no blink)
	zone_blink_speed = 0.1,       -- BLINK SPEED: seconds for each off and each on; smaller = faster
	native_call_audit = false, -- true logs wrapper-routed native call counts every 5 seconds
	cctv_notice = true,            -- false = no notice
	cctv_notice_title = "Security",
	cctv_notice_text = "The police are on their way.",
	cctv_notice_seconds = 5,
	wanted_on_alarm = 4,           -- wanted level when the vault opens with the alarm still armed
}
