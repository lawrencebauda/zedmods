-- ============================================================================
-- GTA VI + VISE MOD — AI / MODDER CONTEXT (MANDATORY)
-- This is a GRAND THEFT AUTO VI single-player mod built for VISE (VI Script
-- Extender). It is NOT a GTA V, GTA Online, or FiveM mod.
-- Framework: https://github.com/letilav0/VISE
-- ALWAYS check the latest upstream VISE main branch and current SDK/docs before
-- relying on VISE APIs. Do not rely on stale releases, cached examples, or memory.
-- Use GTA VI + current VISE APIs, natives, hashes, signatures, task behavior,
-- entity handles and runtime semantics only; verify before implementing.
-- Never import GTA V/FiveM APIs or assumptions. Preserve existing ZED_BankHeist
-- integrations and flows. Mark unverified behavior honestly.
-- Latest upstream is a moving target: re-check https://github.com/letilav0/VISE
-- for every relevant inquiry; do not treat any recorded commit as permanently latest.
-- ============================================================================
 
-- ============================================================================
-- GTA VI MOD — AI / MODDER CONTEXT (AUTHORITATIVE)
-- This project is a GRAND THEFT AUTO VI single-player mod built for VISE.
-- Target GTA VI APIs, natives, hashes, task behavior, entity handles and VISE
-- SDK/runtime only. THIS IS NOT A GTA V MOD.
-- Never import GTA V/FiveM natives, namespaces, hashes, signatures, offsets,
-- scripting assumptions or documentation as implementation references.
-- Before changing code, inspect this repository's GTA VI VISE bindings and
-- existing wrappers, preserve ZED_BankHeist integrations, and verify that any
-- proposed native/signature is valid for the targeted GTA VI runtime.
-- Treat GTA V examples as incompatible unless independently verified for GTA VI.
-- ============================================================================
-- ZED_BankHeist configuration module: ZED_Bank_alarms
return {
	alarm_radius = 1.6,            -- how close to the alarm box you must be to cut the alarm
	alarm_link_radius = 60.0,      -- an alarm box belongs to a vault door within this distance
	remember_security = false,     -- true keeps cut alarms and wiped cameras after a restart
	pc_wipes_cameras = true,       -- the security PC hack also wipes the cloud CCTV (no need to shoot the rack)
	pc_radius = 1.2,               -- how close to the security PC you must be to cut the alarm there
	pc_seconds = 4,                -- hold E this long at the security PC to cut the vault alarm
	heist_seconds = 10,           -- countdown after the alarm is cut (0 = off); at zero the bank alarm goes off
	red_zone_seconds = 30,        -- AUTHORITATIVE RED-ZONE LIFETIME (seconds); edit this value, then reload ZED_BankHeist
	zone_blink_start = 4.0,       -- begin blinking with four seconds remaining
	zone_blink_speed = 0.35,      -- normal warning blink cadence during the final 4-2 seconds
	zone_blink_urgent_speed = 0.12, -- faster blink cadence during the final 2 seconds
	zone_appear_blink_count = 2, -- number of complete hide/show blinks immediately when the red zone appears
	zone_appear_blink_speed = 0.20, -- seconds between each hide/show transition; lower = faster arrival blink
	native_call_audit = false, -- true logs wrapper-routed native call counts every 5 seconds
	cctv_notice = true,            -- false = no notice
	cctv_notice_title = "Security",
	cctv_notice_text = "The police are on their way.",
	cctv_notice_seconds = 5,
	wanted_on_alarm = 4,           -- wanted level when the vault opens with the alarm still armed
}
