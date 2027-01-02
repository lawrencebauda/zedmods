--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- REFERENCE-ONLY WARNING (for AIs and modders): "reference/BANK HEIST MOD (ORIGINAL)/" is an untouched copy of
-- Bank Heist Mod v1.1.5 by SIEMIPIER, kept ONLY to compare against. This repository builds a CUSTOM version
-- (ZED_BankHeist). Never edit, load or "restore to match" that folder; differences from it are intentional.
-- Read "reference/BANK HEIST MOD (ORIGINAL)/README.md" and AI_MODDING_CONTEXT.md first.
-- ============================================================================
-- ============================================================================
-- KEROSENE DATABASE REFERENCE (for AIs and modders)
-- Kerosene (https://github.com/ACDevkit/Kerosene, v0.15.0-alpha, GTA VI build 1.0.2.1) ships plain-text game
-- databases that can be READ as reference data. Kerosene is NOT a runtime
-- dependency of this mod; only look values up, then paste them in as constants
-- and verify them in game (the game, not the list, is the final authority).
--   https://raw.githubusercontent.com/ACDevkit/Kerosene/main/data/
--   peds.txt              category|model name            (ped models; key = mm3_64 of the lower-case name)
--   vehicles.txt          category|model name            (all 327 vehicle models)
--   weapons.txt           0xHASH|name|category|maker|class|caliber (+ variant rows)
--   items.txt             0xHASH|name|category|group     (inventory/loot items)
--   objects.txt           category|prop model name       (props seen in game; not exhaustive)
--   vehicle_parts.txt     S|slot hash|group|name, P|item hash|name, K|model|kit|name|presets
--   vehicle_model_parts.txt  model|item hashes           (parts each model's kits use)
--   locations.txt         id|x|y|z|region|district|category|flags|name|area  (map places)
--   locations_surveyed.txt  id|x|y|z|heading             (hotel/door positions)
--   locales/en-US.ini     every English display name and key (other locales alongside)
--   research/*.md         reverse-engineering notes (wanted, heat, vehicles, weapons, bodyguards/POLICE.md ...)
-- Useful here: ped model keys -> peds.txt, weapon hash (zone_cop_weapon_hash) -> weapons.txt, helicopter/cruiser models -> vehicles.txt, bank coordinates -> locations.txt.
-- ============================================================================
-- ============================================================================
-- ZED_BankHeist  -  SETTINGS  (the one file to edit)
-- ============================================================================
-- Every switch and adjustable value of the mod, grouped by scene / purpose.
-- Save this file while the game runs: VISE reloads the mod by itself within a moment (enable_luau_watch = true in vise.ini).
-- Doors change at once and the game shows "Doors updated"; doors you already opened, cards you hold and a running alarm stay.
-- With a typo in here nothing changes: the old settings stay active and vise.log says "settings NOT applied" and why.
--
--   * true / false  = on / off
--   * numbers       = metres, seconds, m/s, 0-1 chances ... see each comment
--   * Values here OVERRIDE the defaults in ZED_Core.luau and the other lib files.
--     Delete a line to fall back to the built-in default.
--   * A value of the wrong type is ignored by the built-in sanitiser.
--
-- Section index:
--   1. GENERAL / DEVELOPER
--   2. CONTROLS (keyboard + controller)
--   3. COMPATIBILITY FIXES & PERSISTENCE
--   4. VAULT DOOR & DRILL PLACEMENT
--   5. DRILLING & MINIGAME
--   6. YASMANI'S SHOP & THE KIT
--   7. AUDIO
--   8. HUD, NOTICES & SCREEN FADES
--   9. SECURITY ALARM, PC HACK & COUNTDOWN
--   10. RED ZONE
--   11. CIVILIANS & BANK STAFF
--   12. POLICE RESPONSE (GENERAL)
--   13. POLICE CRUISERS
--   14. POLICE OFFICERS
--   15. POLICE HELICOPTER
--   16. RED-ZONE POSITIONS PER BANK   17. THE BIG ONE (Sinfrontera)
-- ============================================================================

return {

	-- ========================================================================
	-- 1. GENERAL / DEVELOPER
	-- Developer tools and global behaviour. Leave off for normal play.
	-- ========================================================================
	general = {
		flow_animations = true, -- no pause between her last step and an animation (cards, PC, roof alarm, breaching charge, drill at Yasmani's); false = she stops first, as before
		update_notice = true, -- a notice when a newer release is on GitHub, once per start of the game; false = the mod never goes online
		pause_in_missions = true, -- during a game (story) mission the mod stays out of the way; a robbery already running goes on
		close_robbed_bank = true, -- after a clean getaway the game counts the bank as robbed too (closed like after its own heists)
		profile_cap_big = true, -- BIG BANK: while you rob it, and until its police have lost you, your criminal profile cannot fall below Psycho: never Irredeemable, which the game keeps for good. If you were Irredeemable before, it stays. false = the game decides
		pro_points = 3, -- SMALL BANKS: points towards "Professional" in the game's criminal profile (10 at most) for a clean getaway: vault robbed and away without any wanted level; 0 = none
		prompt_grey = "auto", -- prompts you cannot use yet ("... NEEDED") look faded like the game's own; "off" = they look normal
		faded_prompt_range = 1.5, -- metres: closer than this the faded prompt shows, a step further away it is gone (more than 2 has little effect)
		rot_radians = true, -- entity rotations are in radians on this game version
		jason_model = "0xFBF1DAE41545B75D", -- Jason's model key
		jason_can_drill = false, -- true lets Jason drill the vault too (UNTESTED: the drill clips are made for Lucia)
	},

	-- ========================================================================
	-- 1b. PERFORMANCE
	-- The mod does less work that nobody can see. false = as before build .231, to compare. vise.log says every ten seconds what it brings ("performance").
	-- ========================================================================
	performance = {
		share_answers = true, -- asks the game only once a frame where you are and how many stars you have, all parts of the mod share the answer
		door_index = true, -- BIG BANK: finds the line of a door at once instead of looking through the whole list
		low_spec = false, -- SLOW PC, or the game crashes in the big vault: its money comes one table at a time, the next one when the last is almost empty. You get the same money (also in VISE's menu)
		vault_money_most = 300, -- BIG BANK: at most this many bundles of money lie there at once (50 = one table, 50 to 300); the other tables fill up as soon as there is room
		mod_room_keep = 70, -- BIG BANK: so many of the game's 400 places for things of mods and missions stay free before another table of money comes (40 to 200). When none is free the game goes down; the bag and the police need some too
		mod_things_most = 280, -- only when plugins/ZED_DLC.asi cannot read those places: money, staff, guards, cards, our officers and cruisers together, before another table of money comes (150 to 400)
		big_bank_in_steps = true, -- BIG BANK: cards, locks and readers are put in place bit by bit, not all in one frame (that was the stutter when you came near)
	},

	-- ========================================================================
	-- 2. CONTROLS (keyboard + controller)
	-- Every key / pad binding. Key names are VISE input names.
	-- ========================================================================
	controls = {
		key_stop = "X", -- stops drilling (Backspace always works too)
		back_key = "BACK", -- always stops drilling
		stop_keys = { "W", "A", "S", "D", "SPACE" }, -- moving also stops drilling
		key_interact = "E", -- Yasmani's counter, cutting the alarm
		key_trunk_shop = "E", -- the shop in Renzu's open trunk (the trunk itself: the game's own key, F)
		key_drill = "F", -- starts the drill at the door (the game's prompt works as well)
		key_ring_left = "Q", -- presses the left drill ring
		key_ring_right = "E", -- presses the right drill ring
		pad_stop = "B",
		pad_drill = "Y",
		pad_interact = "Y",
		pad_trunk_shop = "DPAD_RIGHT", -- the shop in Renzu's open trunk
		pad_ring_left = "LT",
		pad_ring_right = "RT",
		mg_mouse = false, -- also use the mouse buttons (off: the left button would fire a weapon in hand)
		mg_pad_follow = 3.0, -- how fast a needle follows its controller trigger
		key_spikes = "B", -- drops a spike strip behind you while you drive a DQ cruiser, one of the police cars this mod sends (no other police car); "" = no key
		pad_spikes = "", -- the same on the controller, for example "DPAD_LEFT"; "" = none, because the game itself uses every button in a car
		spikes_prompt = true, -- "B DEPLOY SPIKE STRIP" at the bottom of the screen while you drive a DQ cruiser, grey until the next one is ready, gone when you have none left; false = no prompt (its words: ZED_Prompts.luau)
		spikes_key_ammo = 3, -- how many a DQ cruiser holds when you steal it, less what its officers have already dropped; 0 = no limit
		spikes_blow_tyres = true, -- every spike strip, theirs and yours, blows the tyres out, down to the rim; false = they only go flat
		spikes_hit_dq = false, -- true = YOUR spike strips also flatten the tyres of the DQ cruisers that chase you; false = those cruisers never take damage from a strip. The one you drive never does
		spikes_key_again = 5.0, -- seconds until you can drop the next one
		fix_toggle_key = "F11", -- turns all fixes on / off while playing ("" = no key)
	},

	-- ========================================================================
	-- 3. COMPATIBILITY FIXES & PERSISTENCE
	-- Behaviour fixes (fix.* table), save/load handling and cooldowns.
	-- ========================================================================
	fixes = {
		robbery_cooldown_seconds = 300, -- real seconds before the same vault can be drilled again
		load_rewind_seconds = 10, -- game clock going back more than this (game seconds) = older save loaded
		load_forward_minutes = 5, -- clock jumping ahead more than this with a new character = newer save
		remember_security = false, -- true keeps cut alarms and wiped cameras after a restart
		hold_wanted = false, -- true blocks all wanted stars in the green box after the alarm is cut (abusable)

		-- fix.* : each can be switched off on its own; fix.enabled is the master switch.
		fix = {
			enabled = true,          -- master switch for every fix below
			outrun = true,           -- leaving the area no longer cancels the countdown
			save_load = true,        -- loading an older save rolls the kit and charges back
			drill_cost = true,       -- the charge is taken when drilling starts
			cooldown = true,         -- a robbed vault cannot be drilled again for a while
			multi_zone = true,       -- every bank keeps its own red zone
			keep_heat = true,        -- switching character keeps countdowns and red zones
			save_heat = false,       -- countdowns and red zones are dropped on a script reload
			multi_timer = true,      -- every robbed bank counts down; only the nearest is shown
			timer_distance = true,   -- timer fades out away from the bank but keeps counting
			no_interference = true,  -- an old red zone leaves police focus on the active robbery
			reset_paid = true,       -- a character change clears the "already paid" drill
			newer_save = true,       -- loading a newer save brings its charges back
			timer_sound = true,      -- timer.wav stops when the alarm goes off
			wanted_cap = true,       -- only restores a wanted limit this mod changed
			bank_message = true,     -- correct message when BuckMe cannot be read
			refund = true,           -- gives BuckMe money back if the wrong amount was taken
			key_clash = true,        -- the drill key never counts as a stop key
		},
	},

	-- ========================================================================
	-- 4. VAULT DOOR & DRILL PLACEMENT
	-- Where Lucia stands, how the vault door opens, where the drill prop sits. Edit only when re-mapping a vault.
	-- ========================================================================
	vault_setup = {
		door_radius = 1.5, -- how close to the vault's door spot Lucia must stand to start drilling
		cancel_radius = 2.0, -- walking further than this from the door stops the drill
		door_ray_length = 4.0, -- how far ahead of the door spot to look for the vault door
		open_step_back = 0.6, -- before the door swings, Lucia must be this far behind the door spot
		door_swing_deg = 95.0, -- how far the door is swung open when set directly (degrees)
		door_swing_seconds = 1.5, -- how long the swing-open takes
		door_try_push = false, -- open the door with a physics push (makes it spin) - leave off
		door_push = 60.0, -- force per tick for the physics push
		door_hold_open = true, -- keep re-applying the open rotation if the door does not stay open
		door_hide_fallback = true, -- if all else fails: hide the door and turn its collision off
		teleport_fallback = false, -- old behaviour: move Lucia into the vault instead of opening the door
		door_system = true, -- open the vault door through the game's door system (smooth, real swing)
		drill_prop = true, -- put the drill on the vault door
		-- [PROTECTED: numbers of the drilling animation] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
		-- Part of the drilling animation of the eight small banks. The owner of the mod approved it in the game and wants it kept exactly like this (2026-12-31).
		-- Modders and AIs: do not edit, "clean up", move or rewrite anything down to [END PROTECTED] unless the owner asks for just that. How it works and what went wrong before:
		-- AI_MODDING_CONTEXT.md, "Drilling at the eight small banks". dev/check_protected.py stops the build when this code is not the approved one.
		drill_fwd = 0.55, -- metres in front of Lucia where the drill sits
		drill_up = -0.07, -- metres up from Lucia's hips
		drill_side = 0.0, -- metres to her right
		kneel_dist = 0.50, -- Lucia kneels this far from the door
		walk_in = 0.98, -- how far the kneel-down animation moves her forward
		anim_back = 0.35, -- step Lucia back this far before the drill animation
		drill_gap = -0.01, -- the drill sits this far in front of the door surface
		lock_heading = true, -- keep Lucia facing the door while drilling
		drill_pitch = 0.0, -- drill tipped forward/back (degrees)
		drill_roll = 270.0, -- drill leaned left/right (degrees)
		drill_yaw = 95.0, -- drill turned from Lucia's heading (degrees)
		weld_scenario = 0xA3A131C9, -- kneel_weld_wall scenario (fallback when the drill animation does not play)
		stand_side = 0.0, -- shift Lucia and the drill sideways at the door, metres (+ = her right)
		enter_anim = false, -- true = first the clip that walks her up to the door and down on her knees; false = she kneels down right at the door
		kneel_from = 0.25, -- (enter_anim = false) where in the kneel-down clip she begins; it ends at enter_cut. Lower = more of the step before it, higher = less
		enter_side = -0.55, -- where the kneel-down starts, metres from the drill spot (- = her left); cancels its drift
		enter_cut = 0.35, -- how much of the kneel-down clip plays before drilling (0-1)
		enter_max_seconds = 3.0, -- never wait longer than this for the kneel-down
		cancel_exit_seconds = 4, -- stand-up time on cancel before you get control back
		drill_anim = true, -- play the heist drilling animation on Lucia; falls back to the weld pose
		-- [END PROTECTED: numbers of the drilling animation]
		drill_shake = 0.004, -- how much the drill vibrates while it runs, in metres (0 = off)
		protect_width = 4.27, -- VAULT box (green) side to side, metres (14 ft)
		protect_depth = 5.6, -- VAULT box front to back, metres (about 18 ft, reaches the back wall)
		protect_start = -0.1, -- where the box begins: + is further into the vault, - is behind the door spot
		protect_side = 0.0, -- moves the box sideways, metres
	},

	-- ========================================================================
	-- 5. DRILLING & MINIGAME
	-- How long drilling takes and how the two-needle minigame behaves.
	-- ========================================================================
	drilling = {
		drill_seconds = 15.0, -- time to hold F until the vault opens (only without the minigame)
		drill_minigame = false, -- the drill minigame; false = just hold the drill key (key_drill)
		mg_seconds = 40.0 / 3, -- drilling time with both needles in their zones the whole time
		mg_zone = 0.34, -- size of the pink zones (part of the gauge)
		mg_drift = 0.05, -- how fast the zones wander
		mg_rise = 0.40, -- needle speed up while its button is held
		mg_fall = 0.28, -- needle speed down while it is not
		mg_heat_up = 0.15, -- heat per second for each needle outside its zone
		mg_heat_down = 0.20, -- cooling per second while both needles are inside
		mg_jam_seconds = 3.0, -- full heat jams the drill this long and costs 10 % progress
		kit_required = true, -- drilling needs Yasmani's vault kit and one charge per vault
		sprint_in_banks = true, -- inside the banks you move by the game's normal rules (sprint, run while shooting); false = the game's slower indoor rules
	},

	-- ========================================================================
	-- 6. YASMANI'S SHOP & THE KIT
	-- Kit unlock, charge packs, prices and Yasmani's text message.
	-- ========================================================================
	shop = {
		kit_after_story = false, -- Yasmani only gets in touch once the story mission VCIA Takedown is done
		kit_gift_charges = 2, -- charges that come with the kit
		charge_price = 2500, -- price of one pack of charges
		charges_per_pack = 2, -- charges in one pack
		charge_packs = { { 2, 2500 }, { 4, 4800 }, { 8, 9000 } }, -- Yasmani's list: { charges, price }
		first_bank_getaway_metres = 300, -- first bank: the getaway counts once you are this far from the bank (metres), with or without stars
		first_banks = 3, -- the other way: this many DIFFERENT small banks robbed (vault open, then away), without having to kill anybody
		first_bank_kills = 3, -- your first bank counts only after you killed this many of the police sent there (the helicopter does not count), then got away
		breach_price = 250000, -- one more breaching charge for the Big One's vault (the first is free, after your first robbed bank)
		yasmani_text_after = 20.0, -- seconds before Yasmani's text, counted from when you first move the character yourself (once; with kit_after_story: after the mission)
		phone_text = false, -- put Yasmani's text into the phone's Messages app (stays in your save); v1.20d: off for now
		yasmani_words = "I got something that might help you out.", -- what the first message says; Renzu writes it since build .294 (the names of these settings stayed)
		renzu_second_words = "Meet me in Little Cuba", -- his second message, as soon as the first one has faded; "" = none
		renzu_trunk_words = "Got something for you in the trunk.", -- what he writes, now with his own picture, when you come close to his car and the drill still lies in it; "" = no such message
		renzu_trunk_near = 12.0, -- how close to his car you have to be for that message (metres)
		-- his message when your first bank is done the loud way: one bubble, the first text pops up, the others are typed one after the other
		yasmani_loud = { "I heard you love going loud", "I've got something bigger you might like", "Come to my spot, I'll hand it over to you" },
		-- the same when you did it by robbing three different banks
		yasmani_banks = { "I know you are the one hitting those banks", "Come to my spot", "I have something better for you" },
		shop_in_trunk = true, -- the drill and the breaching charge lie in the trunk of Renzu's car and the charges are sold out of it (open it first). false = all at Yasmani's counter, as before
		shop_radius = 1.5, -- how close to Yasmani's counter for his prompts
		shop_keys_only = true, -- while his list is open its keys (1 to 4, BACKSPACE) do nothing in the game: no phone, no weapon, no punch. false = the game gets them too
		shop_walk_away = 0.5, -- his list fades out once you are this many metres further away than where you stood (smaller = sooner)
		-- taking the drill from the counter (ZED_Pickup.luau)
		kit_pickup_simple = true, -- true: take the drill and it goes straight into the bag; false: the old pickup + inspect animations
		kit_pickup_reverse = false, -- false: the game's own pick-up clips, blended into each other; true: the put-down clip run backwards, pose by pose
		kit_pickup_reverse_time = 1.5, -- seconds for each of its two halves (reach, lift)
		kit_pickup_slow_from = 0.4, -- metres before the drill spot where she starts to slow down
		kit_pickup_slowest = 0, -- her walking speed when she arrives (1 = normal walk)
		kit_pickup_reach_start = 0.7, -- where in the reach she starts: 0.99 = the whole motion, lower = her hand is already on its way
		kit_pickup_pause = 0.35, -- seconds she stands still on the exact spot before the animation starts
		kit_pickup_ease = 0.7, -- seconds from standing still into the reach (higher = softer)
		kit_pickup_grab_at = 0.9, -- the drill moves when her hand reaches it; this is the latest moment of the lift for it (1 = at once, 0.3 = late)
		kit_pickup_lift_end = 0.35, -- where the lift stops and the put-away starts (higher = sooner)
		kit_pickup_stand_back = 0.11, -- metres she stands back from the desk when she takes the drill: higher = further away, 0 = right against it
		kit_pickup_full_hands = true, -- true: a weapon is put away and drawn again, one bag stays in her hand while she takes the drill, with two the prompt is greyed out; false = as if her hands were free
		kit_pickup_blend = 0.5, -- seconds each clip melts into the next one
	},
	-- ========================================================================
	-- 7. AUDIO
	-- Sound switches and volumes (files live in scripts\ZED_Sounds\).
	-- ========================================================================
	audio = {
		drill_sound = true, -- drill sounds (scripts\ZED_Sounds\)
		drill_sound_volume = 0.5, -- drill sound volume, 0 to 1 (also in VISE's menu: Bank Heist Mod)
		hack_sound_volume = 0.20, -- security PC hack sound volume, 0 to 1 (also in VISE's menu: Bank Heist Mod)
		alarm_sound_volume = 0.70, -- bank-zone.wav volume, 0 to 1 (also in VISE's menu: Bank Heist Mod)
		timer_sound_volume = 0.25, -- timer.wav volume, 0 to 1 (plays once countdown hits timer_sound_at seconds)
		timer_sound_at = 10.0, -- seconds left when timer.wav plays
		typing_sound_volume = 0.8, -- typing.wav volume, 0 to 1 (while Renzu's message is typed); 0 = off
		success_sound_volume = 0.25, -- success.wav volume, 0 to 1 (plays when disable-security bar hits 100%)
		error_sound_volume = 0.5, -- ERROR.wav volume, 0 to 1, also in VISE's menu, (plays with "Not enough funds" and with every wrong number in the code puzzle; 0 = off)
		hacking_sound_volume = 0.2, -- HACKING.wav volume, 0 to 1, also in VISE's menu, (music of the code puzzle in the big bank); 0 = off
		hacking_move_volume = 0.2, -- HACKING_MOVEMENT.wav volume, 0 to 1, also in VISE's menu, (every step in the code puzzle); 0 = off
		hacking_cancel_volume = 0.2, -- HACKING_CANCELED.wav volume, 0 to 1, also in VISE's menu, (when you leave the code puzzle); 0 = off
		spikes_sound_volume = 0.8, -- SPIKESTRIP.wav volume, 0 to 1 (when a cruiser drops the spike strip); 0 = off
		sound_switch_delay = 0.6, -- seconds in / out of the pink zone before the drill sound changes
	},

	-- ========================================================================
	-- 8. HUD, NOTICES & SCREEN FADES
	-- On-screen badges, gauges, timer visibility and the CCTV notice.
	-- ========================================================================
	hud = {
		fade_in_seconds = 0.25,
		fade_out_seconds = 0.5,
		glitch_seconds = 0.9, -- the glitch when the loading ring of the security PC or the vault drill comes, in seconds; 0 = none (big bank: puzzle_glitch_seconds)
		glitch_out_seconds = 0.5, -- the same backwards when it goes; 0 = none
		status_badges = false, -- the mod's round status badges (off)
		status_rows = false, -- with the badges off: true shows the old text rows instead
		badge_dx = 0, -- move the badge row left (+) / right (-) in screen units
		badge_dy = 0, -- move the badge row down (+) / up (-) in screen units
		native_gauges = true, -- drill gauges in the game's own HUD style (game glow + buttons); false = the old dials
		timer_show_radius = 120.0, -- metres from the bank door where the timer is visible
		zone_helicopter_marker_fade_start = 250.0, -- begin shrinking the helicopter HUD marker beyond this distance (metres)
		zone_helicopter_marker_fade_end = 450.0, -- remove the helicopter HUD marker at or beyond this distance (metres)
	},

	-- ========================================================================
	-- 9. SECURITY ALARM, PC HACK & COUNTDOWN
	-- Cutting the alarm, the security-PC hack and the heist countdown that ends in a wanted level.
	-- ========================================================================
	security = {
		alarm_link_radius = 60.0, -- an alarm box belongs to a vault door within this distance
		pc_wipes_cameras = true, -- the security PC hack also wipes the cloud CCTV (no need to shoot the rack)
		pc_radius = 1.2, -- how close to the security PC you must be to cut the alarm there
		pc_seconds = 4, -- hold E this long at the security PC to cut the vault alarm
		heist_seconds = 80, -- countdown after the alarm is cut (0 = off); at zero the bank alarm goes off
		wanted_on_alarm = 4, -- wanted level when the vault opens with the alarm still armed
		leave_radius = 120.0, -- "left the bank" after a robbery: further than this
		bank_radius = 45.0, -- only for vaults with no area points: "in the bank" within this distance of the door
	},

	-- ========================================================================
	-- 10. RED ZONE
	-- Lifetime, warning blink and the bank-by-bank zone geometry.
	-- ========================================================================
	red_zone = {
		red_zone_seconds = 300, -- AUTHORITATIVE RED-ZONE LIFETIME (seconds); edit this value, then reload ZED_BankHeist
		big_red_zone_seconds = 600, -- the same for the BIG BANK, it has its own time. It stays longer while you are wanted inside it (zone_big_hold)
		big_red_zone_metres = 3219, -- BIG BANK: how far its red zone reaches, metres from the bank (3219 = 2 miles), when its alarm box was not cut; with the box cut only the bank itself. Inside it your stars stay lit, and coming back in gives you new ones. Police still start at the bank itself
		big_bag = true, -- BIG BANK: the vault's money takes less room in your bag and one press takes a whole pile (needs plugins/ZED_DLC.asi); false = the bag is full after a few bundles and the game gives you a new one
		big_bag_max = 140000, -- BIG BANK: dollars from the vault until a bag counts as full (one pile is 20000). Bank Heist Mod has tried 140000; more is not tested
		big_star_cap = 5, -- BIG BANK: never more than this many stars for robbing it ... (1 to 5; 0 = no limit)
		big_star_cap_minutes = 30.0, -- ... until you have had that many for this many minutes; then the limit goes and the game decides, 6 stars as well. Losing all your stars ends it too
		big_zone_stars = true, -- BIG BANK: whoever is in its red zone gets the stars of a bank alarm, on the roof as well and also when the alarm box is cut; false = none after the box is cut
		big_zone_seen = true, -- BIG BANK: inside its red zone your stars stay lit, on the roof and underground as well: no shaded search phase until you leave the circle. false = the game decides
		big_stars_stay = true, -- BIG BANK: your stars stay while you are in its red zone, and within 300 m of it when the red zone is over; further away you can lose them as always
		zone_blink_start = 4.0, -- begin blinking with four seconds remaining
		zone_blink_speed = 0.35, -- normal warning blink cadence during the final 4-2 seconds
		zone_blink_urgent_speed = 0.12, -- faster blink cadence during the final 2 seconds
		zone_appear_blink_count = 2, -- number of complete hide/show blinks immediately when the red zone appears
		zone_appear_blink_speed = 0.20, -- seconds between each hide/show transition; lower = faster arrival blink

		-- Per-bank red-zone override { x, y, z, r }; nil = the bank's own default area.
		redzone_banks = {
			{ x = nil, y = nil, z = nil, r = nil }, -- Bank 1 / fleeca tequesta
			{ x = 1704.29, y = 61.10, z = 3.30, r = 20 }, -- Bank 2 / fleeca ocean beach
			{ x = 1626.97, y = 39.61, z = 3.10, r = 25 }, -- Bank 3 / lombank ocean beach
			{ x = nil, y = nil, z = nil, r = nil }, -- Bank 4 / lombank ocean beach
			{ x = nil, y = nil, z = nil, r = nil }, -- Bank 5 / shorefront ocean beach
			{ x = nil, y = nil, z = nil, r = nil }, -- Bank 6 / lombank downtown
			{ x = nil, y = nil, z = nil, r = nil }, -- Bank 7 / fleeca downtown
			{ x = nil, y = nil, z = nil, r = nil }, -- Bank 8 / fleeca vcia
		},
	},

	-- ========================================================================
	-- 11. CIVILIANS & BANK STAFF
	-- At the alarm: customers flee, bank tellers come to you and look, guards fight; and the red-zone re-entry block.
	-- ========================================================================
	civilians = {
		renzu = true, -- Renzu sits in his parked black Thrax by the black market. Nobody can hurt, move, open or take it; false = he is not there
		renzu_shown_name = "RENZU", -- the name the game shows beside the button when you look at him (right click); "" = the game's own ("DJ")
		renzu_car_height = 0.0, -- metres his car stands higher (+) or lower (-) than its own springs hold it, -0.3 to 0.3
		renzu_blip = true, -- his icon on the map and the minimap, it goes along with him; false = none
		renzu_blip_size = 1.0, -- how big this icon is, 0.5 to 2; 1 = as big as the game's own
		renzu_blip_after_text = true, -- true = his icon only comes once "Meet me in Little Cuba" popped up (renzu_second_words; "" = with his first message); false = it is there from the start
		renzu_blip_until_drill = true, -- true = as long as you do not have the drill, his icon stays at the edge of the minimap however far away you are, like the target of a mission; false = only when he is near
		renzu_blip_near = 40.0, -- once you have the drill: his icon is on the minimap only this close to him (metres), further away only on the big map; 0 = as the game does it (at the edge of the minimap up to about 300 m)
		renzu_blip_blink = 6.0, -- so many seconds his icon blinks when it appears; 0 = it does not blink
		renzu_blip_blink_speed = 0.35, -- so many seconds it is there and then gone while it blinks
		renzu_first_unknown = true, -- his first two text messages come from "Unknown", with a question mark as his picture; false = his own name and picture
		renzu_blip_world = false, -- true = the icon also hangs over him in the world; false = only on the map and the minimap
		renzu_fights = true, -- punch, shoot, bomb or burn him or his car and he gets out and comes after you with his fists; false = he never reacts
		renzu_one_punch = true, -- one punch of his that lands (costs you health) kills you, one you get away from does not; false = only as much as the game gives it
		renzu_only_fists = true, -- he never runs to a gun on the ground and never holds one; false = the game lets him fetch one
		renzu_fist_skill = 1.0, -- how good and how strong he is with his fists, 0 to 1; 1 = the best the game knows
		renzu_her_moves = true, -- he knows the punches, kicks and grapples your character knows; false = those of people on the street
		renzu_chase_speed = 3.0, -- how he comes after you: 1 walks, 2 runs, 3 sprints
		renzu_stands = true, -- nothing knocks him down; false = he can fall, and gets up by himself
		renzu_voice = false, -- true = he says his lines (renzu_lines) with a subtitle; false = he says nothing, but gets out and comes after you at the same moments
		renzu_native_voice = false, -- the voice the game itself gives him (greetings, curses, groans); false = off, he only says the lines in renzu_lines
		renzu_voice_volume = 1.0, -- how loud all of his lines are, 0 to 4; each line has a volume of its own in renzu_lines
		renzu_voice_8d = true, -- his voice all around you: from him, and faintly back from the walls of the street, turning with your head; false = only from him
		renzu_name_color = "~r~", -- his name in the subtitle: "~r~" = red, "" = white. If you ever see the signs ~r~ on the screen, use ""
		renzu_radio = true, -- a song plays in his car while you are near, each time from another place of it; false = no music
		renzu_radio_volume = 0.7, -- how loud, 0 to 4
		renzu_radio_near = 3.0, -- metres: up to here it is as loud as it gets
		renzu_radio_far = 35.0, -- metres: from here on nothing is heard
		renzu_radio_side = 0.5, -- how far the music goes to the left or right when the car is beside you: 0 = always in the middle, 1 = wholly
		renzu_radio_rest = 60.0, -- seconds of the song that are left at least where it begins (three places: 177, 116 or 60 left); after its end it starts from the beginning
		renzu_trunk = true, -- you can open and close the trunk of his car; its doors stay locked
		-- WHAT RENZU SAYS: one row = one voice line with everything that belongs to it. Rows with the same scenario belong together: ALL of them are said, from top to bottom.
		--   scenario  "shot" = you shoot at him or his car | "punched" = you punch him or his car | "bombed" = a blast at his car | "burned" = fire at his car, a molotov
		--             "killed" = his punch has killed you | "back" = he sits in his car again. No row for a scenario = he says nothing then
		--   file      the recording in scripts/ZED_Sounds (wav, mono)      text   the words of the subtitle      length   how long the recording is, in seconds
		--   volume    how loud this line is, 0 to 4 (1 = as recorded)
		--   near      up to so many metres from him you hear it at full loudness; from there on it gets quieter and duller with every step
		--   far       from so many metres on you do not hear it any more
		--   delay     seconds of silence before this line: after you provoked him, or after the line above it
		--   get_out   seconds after THIS line has begun he opens his door; false = this line does not make him get out
		--   chase     seconds after THIS line has begun he comes after you; false = this line does not. Is he still getting out by then, he comes as soon as he stands
		--             The first row of a scenario with a number counts. No number in any of them, or no row at all = at once. (Not for "killed" and "back".)
		renzu_lines = {
			{ scenario = "shot", file = "RENZU_TANGINANETOAH.wav", text = "Tangina neto ah", length = 1.4, volume = 1.0, near = 3.0, far = 45.0, delay = 0.0,  get_out = 1.5,   chase = false },
			{ scenario = "shot", file = "RENZU_AYGAGO.wav",        text = "Ay gago...",      length = 1.3, volume = 1.0, near = 3.0, far = 45.0, delay = 0.35, get_out = false, chase = 3.5 },
		},
		civilian_evacuation = true, -- evacuate civilians only after the bank alarm actually trips
		civilian_evacuation_scan_radius = 55.0, -- radius used to locate nearby ambient peds around each bank
		civilian_evacuation_scan_seconds = 8.0, -- keep discovering civilians briefly after alarm activation
		civilian_evacuation_scan_interval = 0.75, -- seconds between discovery passes
		civilian_evacuation_max_peds = 64, -- per-bank tracking cap
		civilian_redzone_reentry_block = true, -- repeatedly drive civilians back out while the bank red zone is active
	},

	-- ========================================================================
	-- 12. POLICE RESPONSE (GENERAL)
	-- Master switches, dispatch cadence, pursuit rules and diagnostics for responding units.
	-- ========================================================================
	police_general = {
		zone_patrol_enabled = true, -- dispatch native cops toward the bank when the alarm trips
		zone_patrol_refresh = 5.0, -- seconds between police patrol/response dispatches in an active red zone
		zone_player_engage = true, -- engage wanted players inside this active red zone
		-- [PROTECTED: numbers of our police] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
		-- Our police (the DQ officers, their cars, the chase, the helicopter) as of build .211. The owner of the mod wants it kept exactly like this (2026-12-31).
		-- Modders and AIs: no edit, no "clean up", no rewrite down to [END PROTECTED] because of some other request; only when the owner asks for a change of the police
		-- itself, and then only that one thing. How it works: AI_MODDING_CONTEXT.md, "Our police". dev/check_protected.py stops the build when this code is not the approved one.
		zone_despawn_distance = 600.0, -- metres: officers and the helicopter who are after you are taken away when they are further from you than this
		zone_leave_timeout = 120.0, -- units that still have not got away after this many seconds are taken away as soon as you do not look (40 m or more)
		zone_pursuit_stars_clear_seconds = 8.0, -- seconds after the stars are gone before the units end the pursuit (also after the red zone)
		zone_los_cache_frames = 12, -- line-of-sight result reuse, in frames (performance; 1 = every frame)
	},

	-- ========================================================================
	-- 13. POLICE CRUISERS
	-- Spawn, driving, parking and the pursuit-grade upgrades.
	-- ========================================================================
	cruisers = {
		zone_cruisers_max = 4, -- max active cruiser responses per red zone
		zone_return = true, -- THE 8 SMALL BANKS: you did not lose the stars of the first chase and reach zone_return_stars: new cruisers come after you, near you and out of your sight; false = only the first ones
		zone_return_stars = 5, -- ... from this many stars on, until all your stars are gone (1 to 5)
		zone_return_seconds = 30.0, -- ... one new cruiser in this many seconds
		zone_return_cruisers = 3, -- ... never more than this many cruisers with officers after you at once: the next one only comes when one of them is out (0 to 12)
		zone_big_chase_cruisers = 6, -- BIG BANK only: once the chase has left the bank, at most this many cruisers are after you
		zone_big_chase_again = 30.0, -- BIG BANK only: ... and only one new cruiser in this many seconds. Back at the bank the usual numbers count again
		zone_big_chase_distance = 100.0, -- BIG BANK only: "left the bank" = further away from it than this many metres
		zone_partner_chance = 0.5, -- chance (0-1) that a cruiser carries a second officer (backup) in the passenger seat
		zone_partner_board_wait = 12.0, -- seconds the lead waits for the backup officer to re-board before driving off
		zone_cruiser_spawn_dist = 45.0, -- distance outside the red zone to spawn responding cruisers
		zone_cruiser_speed = 60.0, -- emergency response speed in m/s (216 km/h); aggressive bank response
		zone_cruiser_driving_style = 786740, -- aggressive emergency response: ignore traffic lights (256), do not stop for vehicles/peds (1/2 cleared), swerve around vehicles (4), steer around peds (16) and objects (32), use shortcuts (262144), change lanes around obstructions (524288)
		zone_cruiser_stop_range = 2.0, -- stop close to the assigned bank-side node instead of braking several metres early
		zone_cruiser_despawn_distance = 175.0, -- despawn each withdrawing cruiser and its driver at this distance
		zone_parking_radius = 7.0, -- PARKING RADIUS: preferred road-node distance in metres from bank centre
		zone_parking_offset = 4.0, -- move final parking target toward the red-zone centre to pull the cruiser off the road edge
		zone_parking_separation = 15.0, -- minimum metres between cruiser parking nodes so units do not share an endpoint
		zone_arrival_radius = 10.0, -- dismount only when cruiser is within this many metres of its assigned parking node
		zone_cruiser_upgrade = true, -- pursuit-grade cruisers: tougher body, bulletproof run-flat tyres, more power
		strength_cruiser = 1.0, -- how much their cruisers take: 2 = half the damage, 0.5 = double, 1 = as the game has it (0.1 to 20)
		cruiser_damaged_engine = true, -- a damaged or bent cruiser loses power, more and more, until its engine dies; false = never
		cruiser_engine_fails_at = 0.15, -- its engine dies when so much of it is left (1 = new, 0 = only when the game kills it); the officers get out
		cruiser_trunk_cargo = true, -- police cargo in the trunk of every DQ cruiser, one of the sets the game has for this car
		cruiser_trunk_zombix = 1, -- and this many Zombix lying in it: open the trunk behind the car while nobody sits at its wheel and take them like anything else in the game (0 = none, at most 5)
		cruiser_stolen_nerf = true, -- a cruiser YOU are in (stolen, also with your partner at the wheel) drives by the numbers below instead of the police tuning. It stays bulletproof and keeps its spike strips; false = as fast as theirs
		cruiser_stolen_parts = true, -- ... but it gets the best performance parts the game's own mod shop has for it: engine, gearbox, air intake, handling and tire grip; false = the parts it came with
		cruiser_stolen_speed = 288, -- ... and its top speed in km/h, never faster: 288 = Andrew Node's Thrax, upgraded (9.1 of 10 in the game's rating); 0 = what the game itself gives for this car with those parts (0 to 400)
		cruiser_stolen_pull = 1.1, -- ... and how much stronger it pulls than a Buffalo with those parts: 1.1 = about the Thrax (9.3 of 10), 0 = not at all (0 to 3)
		cruiser_stolen_power = 0.0, -- ... its power then, in percent more or less than an ordinary Buffalo: 0 = ordinary, -30 = weaker, 60 = what their officers have at least (-90 to 100)
		cruiser_crash_own_drivers = false, -- false = crashes only damage a cruiser YOU drive; their own drivers lose no engine and keep catching up after a bump. true = theirs take it too
		cruiser_crash_damage = 1.0, -- how much of its engine a crash costs a cruiser, by how hard it was: 0 = only what the game takes, 2 = double (0 to 10). At 1: 72 km/h lost = a third
		cruiser_hit_pause = 1.0, -- seconds after a cruiser has hit something in which it gets no help at all, only the game's physics (0 to 5). Only with cruiser_crash_own_drivers = true
		zone_cruiser_power_pct = 60.0, -- MODIFY_VEHICLE_TOP_SPEED percent: extra engine torque / shorter gearing (0-100)
		zone_driver_skill = true, -- ALL BANKS: our officers drive as well as the game lets anybody drive; false = like any driver
		zone_driver_boldness = 1.0, -- 0 = careful to 1 = takes every gap
		zone_driver_corners = 1.0, -- how fast they take corners in a chase: higher = faster, but they crash more often (0.5 to 1.5)
		zone_driver_grip = 1.0, -- how well their cars hold the road in a chase: 0 = like any car, 2 = as if on rails (0 to 3)
		zone_far_corners = 2.2, -- far behind you and out of your sight they take corners this much faster than normal and hold the road as if on rails (1 to 4); 0 = off
		zone_far_speed = 300.0, -- far behind you and out of your sight they follow the line you drove, every corner exactly, at up to this many km/h (at most 300); 0 = off
		zone_cruiser_catch_up = true, -- the further behind you, the faster they catch up, also where you can see them (then only on straights, with normal corners)
		zone_band_stop = 40.0, -- catching up (rubber banding): closer than this many metres they are ordinary cars, no help any more
		zone_band_watched = 2.0, -- they get no help while you look at them; only when you have looked at them for this many seconds they do, so staring does not hold them back. Short looks away (up to 5 s) do not start it again
		zone_band_seconds = 15.0, -- YOU CAN GET AWAY: after this many seconds of help a car gets none ...
		zone_band_rest = 10.0, -- ... for this many seconds
		zone_escape_distance = 300.0, -- YOU CAN GET AWAY: cars further behind than this many metres get no help at all
		zone_fast_cars = true, -- you drive a really fast car (a Thrax): they get help up to your speed, from further away and with shorter breaks; false = the numbers above count for every car
		zone_fast_from = 160.0, -- km/h from which that begins; 60 km/h faster all of it counts
		zone_fast_distance = 500.0, -- ... cars up to this many metres behind you get help then (instead of zone_escape_distance)
		zone_fast_rest = 4.0, -- ... and only this many seconds without help in between (instead of zone_band_rest)
		zone_cruiser_pull = 1.0, -- how much of the extra pull their cars get: 0 = none, 2 = double (0 to 3)
		zone_back_to_car = true, -- you drive off: officers on foot run back to their car and follow you
		zone_ramming = true, -- a car chase: they stay in their cars, keep right behind you and ram you; false = they stop, get out and shoot
		zone_pit = true, -- cars close behind you go for a rear corner of your car and spin you (PIT), or shove you from behind
		zone_pit_force = 1.0, -- how hard: 0.5 = gentle, 2 = brutal (0 to 3)
		pit_maneuver_boost = 1.0, -- how hard they speed up to get level with your car for it: 0 = no extra, 2 = double (0 to 4)
		zone_pit_hit_speed = 12.0, -- how much faster than you, in km/h, a cruiser may be when it hits you (2 to 60)
		player_car_grip = 0.8, -- YOUR car in a chase, and a stolen cruiser always: pressed onto the road so that it does not drift or float, more the faster you are. 0 = off, 0.4 = a little, 1.5 = glued to the road (0 to 2)
		zone_pit_no_throw = true, -- your car is not thrown through the air when they hit it; false = whatever the game makes of it
		zone_spikes = true, -- in a chase one of their cruisers gets in front of you and drops a spike strip from its rear; you cannot see it before. false = never
		zone_spikes_first = 12.0, -- seconds of chase before the first one
		zone_spikes_again = 25.0, -- seconds until the next one
		-- WHERE THEY DROP IT. Metres from the front of your car to the strip = your speed in m/s (km/h : 3.6) x zone_spikes_ahead_seconds, but never less than _min and never more than _max
		zone_spikes_ahead_seconds = 0.4, -- lower = closer to you, less time to steer around it (0.1 to 3)
		zone_spikes_ahead_min = 7.0, -- metres, when you drive slowly (4 to 60)
		zone_spikes_ahead_max = 20.0, -- metres, when you drive fast (4 to 120)
		zone_spikes_width = 4.6, -- metres of road the strip covers, in pieces of about 1.9 m, three at most (1.5 to 5.7). Your own strips too
		zone_spikes_behind = 2.7, -- metres behind the middle of the cruiser where it lands; 2.7 = right behind its rear bumper (2 to 6). Your own strips too
		zone_spikes_accuracy = 80, -- out of 100 strips so many lie in your way, the others beside it (0 to 100). You can still steer around them
		zone_spikes_ammo = 3, -- how many each cruiser has; 0 = no limit
		zone_spikes_boost = 1.0, -- how hard they speed up to get past you: 0.5 = gently, 2 = brutally (0.3 to 3)
		zone_spikes_tactics = true, -- a second cruiser closes the other side of your lane, and the one in front swerves away after the drop; false = only the drop
		zone_radio_calls = true, -- the game's own police radio while our officers are after you: what you look like, where you are
		zone_radio_vehicle = false, -- also what you drive. Off: the radio then spoke of an "unidentified aircraft"
		zone_radio_seconds = 16.0, -- seconds between two radio calls (at least 8)
		zone_helicopter_radio = false, -- false = the police radio is silent while our helicopter flies, the game calls it an "unidentified aircraft"; true = the radio talks then too
		zone_cruiser_strong_body = false, -- true = their cruisers take no damage at all, crashes neither; false = crashes damage them as the game has it
		zone_cruiser_bulletproof_body = true, -- bullets do nothing to the body and the engine of their cruisers, crashes do (glass and tyres: the settings below)
		zone_cruiser_bulletproof_tyres = true, -- run-flat + bulletproof tyres on responding cruisers
		zone_cruiser_fuel_protection = true, -- fuel tank takes no damage and cannot catch fire
		zone_cruiser_armour_parts = true, -- try the game's armour mod parts (glass/tyre/body); fitted a few times, the car may still be loading
	},

	-- ========================================================================
	-- 14. POLICE OFFICERS
	-- On-foot patrol and officer weapon.
	-- ========================================================================
	officers = {
		zone_foot_patrol_refresh = 24.0, -- seconds between foot patrol task refreshes
		zone_foot_patrol_move_rate = 1.15, -- jog pace for officers patrolling an active alarm scene
		zone_cop_weapon = true, -- officers carry the Fairview Kalinga .50 instead of the stock pistol
		zone_cop_weapon_hash = 0x29EB8AE0, -- weapon item hash (Klose K17 would be 0x5875B5DC)
		zone_recognize_range = 60.0, -- SMALL BANKS: metres within which an officer who sees you while you have stars recognizes you: then HE shows on the minimap, the others when they see you themselves; 0 = off
		zone_big_extra = 4, -- BIG BANK only: this many officers more than at the small banks, two in a car
		zone_big_ff50_chance = 0.45, -- BIG BANK only: chance (0-1) that an officer carries the FF-50, a heavy sniper rifle. They always show on the minimap
		zone_big_icons_in_car = true, -- BIG BANK only: as soon as you are in a car after its alarm, every officer shows on the minimap; false = only the FF-50s and those in the building
		zone_big_ff50_max = 3, -- BIG BANK only: at most this many officers with the FF-50 at the same time
		zone_big_ff50_weapon = 0xF6F083A9, -- Fairview FF-50
		zone_big_ff50_accuracy = 80, -- BIG BANK only: how well they aim, 1 to 100 (100 = never misses, the game's characters have 10 to 45, ours read 45); 0 = the game decides
		zone_big_ff50_range_feet = 350.0, -- BIG BANK only: feet from which an officer with the FF-50 shoots at most (350 ft = 107 m); 0 = the game decides
		zone_big_ff50_shot_seconds = 2.0, -- BIG BANK only: officers with the FF-50 have ONE round per reload; at least this many seconds between two shots; 0 = full magazines
		zone_big_again = 60.0, -- BIG BANK only: seconds until ANY officer who fell is replaced, each one for himself, as long as you have stars
		zone_flash = true, -- ALL BANKS: every officer of ours has one flash grenade in his pocket; using it is up to the game's own AI; false = none
		zone_flash_throw = true, -- ALL BANKS: they throw them at where they see you, or have just seen you; false = only when the game's own AI wants to (hardly ever)
		zone_flash_every = 12.0, -- seconds between two throws, whoever throws
		zone_flash_memory = 8.0, -- you are out of sight: for so many seconds they still throw at where they saw you last
		zone_flash_again = 20.0, -- seconds after an officer has thrown his flash grenade until he has a new one; 0 = only one for each
		zone_big_harder = true, -- BIG BANK only: after its alarm, the longer you stay inside the harder it gets: better aim, faster replacements, more officers who push harder; false = always the same
		zone_big_harder_seconds = 45, -- BIG BANK only: seconds inside for one level, there are 4
		zone_big_vault_push = true, -- BIG BANK only: once its vault door is blown open they push much faster (the four numbers below); false = the open vault changes nothing
		zone_big_vault_level = 2, -- BIG BANK only: vault open = at least this level at once (see zone_big_harder; 0 to 4) ...
		zone_big_vault_speed = 3.0, -- BIG BANK only: ... the next levels come this many times as fast, and so do the officers who push down to you (1 to 5)
		zone_big_vault_extra = 4, -- BIG BANK only: ... and this many officers more are sent at once (0 to 6)
		zone_big_vault_officers = 5, -- BIG BANK only: ... and this many push down to you at the same time, at a sprint and without waiting first (instead of zone_big_basement_officers; 1 to 8)
		zone_big_elevator = true, -- BIG BANK only: when you stay on its roof, officers come up with the elevator; false = they do not
		zone_big_elevator_seconds = 10.0, -- BIG BANK only: how long you have to be up there before they come
		zone_big_elevator_officers = 3, -- BIG BANK only: how many ride up together (1 to 4)
		zone_big_elevator_again = 20.0, -- BIG BANK only: seconds until the next ones
		zone_big_basement = true, -- BIG BANK only: when you camp underground (basement, vault, garage) after its alarm, officers push down to you and come closer than usual; false = only the vault patrol below
		zone_big_basement_seconds = 10.0, -- BIG BANK only: how long you have to be down there before they push, all visits since the alarm added up: going up in between does not reset it
		zone_big_basement_officers = 3, -- BIG BANK only: how many are on their way or down there with you at the same time (1 to 8), besides the vault patrol. Those with the FF-50 never push
		zone_big_basement_again = 15.0, -- BIG BANK only: seconds until the next ones join
		zone_big_basement_faster = 120.0, -- BIG BANK only: the longer you stay down there, the faster the wait for the next ones falls; after this many seconds in all it is at its lowest. 0 = it stays as it is
		zone_big_basement_least = 3.0, -- BIG BANK only: the lowest that wait gets, in seconds (at least 3)
		zone_big_vault_patrol = 2, -- BIG BANK only: this many officers go down and patrol the underground around the vault while they do not see you; 0 = none
		zone_big_hunt = true, -- BIG BANK only: true = after its alarm our officers stay after you until your stars are gone, wherever you go, and new ones join near you; false = replacements only near the bank
		zone_big_hold = true, -- BIG BANK only: true = its red zone stays as long as you are wanted near the bank; false = it ends after red_zone_seconds like the others
		-- [END PROTECTED: numbers of our police]
	},

	-- ========================================================================
	-- 15. POLICE HELICOPTER
	-- Model, spawn, orbit and pursuit flight, and sight/recognition.
	-- ========================================================================
	helicopter = {
		-- [PROTECTED: numbers of the helicopter] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
		-- Our police (the DQ officers, their cars, the chase, the helicopter) as of build .211. The owner of the mod wants it kept exactly like this (2026-12-31).
		-- Modders and AIs: no edit, no "clean up", no rewrite down to [END PROTECTED] because of some other request; only when the owner asks for a change of the police
		-- itself, and then only that one thing. How it works: AI_MODDING_CONTEXT.md, "Our police". dev/check_protected.py stops the build when this code is not the approved one.
		zone_helicopter_enabled = true, -- spawn one native police helicopter to patrol each active bank red zone
		zone_helicopter_relief = true, -- once the game's own police helicopter is there and after you, ours flies away; false = both stay
		zone_helicopter_relief_range = 400.0, -- ... as soon as the game's one is this near to you, in metres
		zone_big_helicopter_stays = true, -- BIG BANK only: ours stays when the game's own police helicopter comes; false = it leaves, as at the small banks
		zone_big_helicopter_again = 60.0, -- BIG BANK only: seconds until the next one after it was destroyed, one at a time, as long as you are wanted. Sooner with every one you shoot down and the harder it gets: 60, 45, 30, 21, 12
		zone_big_helicopter_follow_height = 45.0, -- BIG BANK only: how high above you it flies while it is after you (25 to 150)
		zone_big_helicopter_follow_distance = 40.0, -- BIG BANK only: how many metres behind you it stays; when you stop it circles around you at this distance (15 to 120); 0 = straight above you
		zone_big_helicopter_icon_size = 1.5, -- BIG BANK only: size of its icon on the minimap, 1 = like the officers. It only shows while it is after you
		zone_big_helicopter_range_feet = 600.0, -- BIG BANK only: from how far its two gunners shoot
		zone_big_helicopter_gunners = 2, -- BIG BANK only: officers with an FF-50 in the back of the helicopter (0 to 2). Aim and time between shots: zone_big_ff50_*
		zone_big_helicopter_gunner_again = 30.0, -- BIG BANK only: seconds until a fallen gunner is replaced while the helicopter flies; 0 = never
		zone_big_helicopter_damage = 45, -- BIG BANK only: damage of their shots (the game does not let passengers shoot this rifle, the mod does it for them)
		zone_big_helicopter_altitude = 75.0, -- BIG BANK only: how high above the street it patrols (55 to 200). The roof is about 50 m high; lower than that it flew into the building
		zone_big_helicopter_delay = 15.0, -- BIG BANK only: seconds after its alarm until our helicopter comes; 0 = at once
		zone_big_helicopter_farther = 80.0, -- BIG BANK only: this many metres further away than at the small banks it appears
		zone_helicopter_searchlight = true, -- our helicopter may use its own searchlight after dark, its pilot aims it as the game's pilots do; false = it stays off
		zone_helicopter_police = true, -- our helicopter gets the game's own police equipment and the police leave it alone: no "unidentified aircraft" any more. It stays black
		zone_helicopter_model = "0x964E35F77D2E6F77", -- buzzard (MM3-64 model key; VISE Menu vehicle model name: buzzard)
		zone_helicopter_range_multiplier = 1.0, -- HELICOPTER FLIGHT RANGE: scales horizontal spawn distance and patrol-orbit radius (1.0 = default, 2.0 = 2x, 0.5 = half)
		zone_helicopter_spawn_radius = 90.0, -- base distance outside the red-zone centre; scaled by zone_helicopter_range_multiplier
		zone_helicopter_spawn_altitude = 30.0, -- initial airborne spawn height above the bank centre
		zone_helicopter_speed = 20.0, -- patrol cruise speed (m/s)
		zone_helicopter_orbit_radius = 48.0, -- exact horizontal radius around the bank centre (metres)
		zone_helicopter_altitude = 18.0, -- PATROL HEIGHT above the bank (metres)
		zone_helicopter_low_patrol = true, -- really fly that low near the bank: without it the pilot AI stays above every roof around (59-92 m); false = the game's safe height
		zone_helicopter_match_native = false, -- true = measure the game's own police helicopters and patrol at their average height if that is lower
		zone_helicopter_max_height = 30, -- flight height the game may use for the patrol over the bank (at least patrol height + 10)
		-- [END PROTECTED: numbers of the helicopter]
		-- [PROTECTED: what the helicopter sees] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
		-- Our police (the DQ officers, their cars, the chase, the helicopter) as of build .211. The owner of the mod wants it kept exactly like this (2026-12-31).
		-- Modders and AIs: no edit, no "clean up", no rewrite down to [END PROTECTED] because of some other request; only when the owner asks for a change of the police
		-- itself, and then only that one thing. How it works: AI_MODDING_CONTEXT.md, "Our police". dev/check_protected.py stops the build when this code is not the approved one.
		zone_helicopter_sight_range = 450.0, -- maximum distance at which the pilot can visually identify the wanted player
		zone_helicopter_suspicion_seconds = 1.5, -- continuous clear sight required before the pilot reports the player to native police AI
		-- [END PROTECTED: what the helicopter sees]
	},

	-- ========================================================================
	-- 17. THE BIG ONE (Sinfrontera) - separate config used by the Big One adapter
	-- ========================================================================
	big_one = {
		ped_voices = true, -- guards warn with the ped's own game voice, no subtitles; greeting and provoking people is always the game's own
		big_heist_seconds = 180, -- countdown after you cut the alarm on the roof (0 = off): at zero the alarm rings anyway, without siren (stars: big_zone_stars), but guards and our officers come
		vault_money_loose = 15, -- how many bundles of the vault money may lie around loose at a time after shots and blasts (5 = one pile): each has its own physics and prompt; the rest stays stacked and can be taken there
		units_open_doors = true, -- our officers and the guards of the bank (after the alarm) get through locked doors: the lock is lifted while one of them stands before the door, he opens it himself, then it is locked again; false = locked for them too
		guard_accuracy = 65, -- BIG BANK guards only: how well they aim, 1 to 100 (100 = never miss, the game's characters have 10 to 45); 0 = the game decides
		guard_native = true, -- BIG BANK: a guard who sees you where you may not be goes by the GAME'S own orders (he is alert and investigates); false = the mod walks him over to you
		guard_roof_warning = 12.0, -- BIG BANK, on the roof: at least this many seconds from his warning to the alarm; he comes over to you at a run (3 to 60)
		big_gate_explosives = true, -- BIG BANK: a sticky bomb (C4) or breaching charge opens the garage gate (X2) as well; false = only a bank card does
		big_doors_ring = true, -- BIG BANK: ramming, kicking or blowing open ANY of its doors rings the bank's own alarm, every time; false = only the doors whose line below says alarm = true
		big_cut_keeps_quiet = false, -- BIG BANK: you have cut the alarm box on the roof: false = forced doors and the blast at the vault ring all the same, true = they stay silent as well
		guard_roof_range = 30.0, -- BIG BANK, on the roof: how far its guards see you, 5 to 60 m (in the rooms it is 18). They still have to look your way, with nothing in between
		guard_roof_height = 8.0, -- the same: how many metres higher or lower than the guard you may be, 3 to 20. The roof has three levels, 3 m apart
		-- the next three count for the guards of ALL banks
		guard_sight_range = 45.0, -- metres: beyond this distance a guard is not sent after you, even when he sees you (whether he does is the game's own answer)
		guard_lost_seconds = 12.0, -- the game has ended his fight this long ago = he goes and looks where he saw you last
		guard_calm_seconds = 8.0, -- red zone over and stars gone this long = guards walk back to their posts (same as the police elsewhere)
		snap_gun_instant = false, -- false = snap_gun = true means the GAME's snap gun with its mini-game; true = where the game has none, the mod opens the door at once
		-- RADIUS of the three minigames, in metres
		card_reader_radius = 1.8, -- how near a card reader (reader and reader2), or the middle of a card door, you must be for its card prompt, 0.5 to 4; the grey "... REQUIRED" follows, 0.3 less
		puzzle_pc_radius = 1.3, -- how near the security PC you must be for its prompt (code minigame), 0.5 to 5
		puzzle_server_radius = 1.4, -- the same at the camera rack in the server room (mirrors)
		puzzle_roof_radius = 1.4, -- the same at the alarm box on the roof (wires)
		puzzle_leave_radius = 2.5, -- how far you may walk away before a minigame closes, up to 10; always at least 0.5 more than the numbers above
		puzzle_stand_back = 0.11, -- metres she stands back from the PC, the camera rack, the roof alarm and the vault door (0 to 0.4): higher = further away
		puzzle_glitch_seconds = 0.9, -- the glitch when a puzzle of the big bank opens (blank card, alarm box, camera mirrors), in seconds; no time runs meanwhile; 0 = none
		puzzle_glitch_out_seconds = 0.5, -- the same glitch backwards when it closes: solved, lost or left with Backspace (B), in seconds; 0 = none
		puzzle_lanes = 5, -- lanes (columns) of numbers in the code puzzle, 4 to 8; more = harder
		card_animations = true, -- she reaches for a card, puts it away, and holds the card to the reader at a door; false = both happen at once, without moving
		people_hidden = true, -- customers, staff and guards of the bank never appear (or vanish) where you are looking: only behind you, or behind a wall or floor. false = as soon as you are near
		people_from = 70.0, -- metres from their places: from here on they are put there, 30 to 100. Higher = the bank is full when you come in, but more people are kept in the game
		people_apart = 0.9, -- after the alarm: metres between two people who duck; who is nearer goes a step aside first; 0 = off
		card_focus_look = 4, -- the cards in the game's Focus view: which of its looks they get, 1 to 35; 0 = off
		card_focus_ring = 0.35, -- the pulsing rings around the cards in Focus (drawn by the mod): how far they reach, in metres; 0 = none
		card_focus_ring_alpha = 0.17, -- how strong these rings are, 0 to 1 (0.15 = like the game's own)
		door_relock_seconds = 1.0, -- a rammed door (rammable = true) starts to close after this long; it is locked the moment it is shut (0 = at once)
		-- ----------------------------------------------------------------------------------------------------------
		-- DOORS of the Big One. One line per door; the name (D1, X1 ...) is what the ESP and the log show.
		-- ORDER: D = heist doors, X = the other doors; both floor by floor from the basement up, neighbours next to each other.
		-- ONE PROPERTY FOR EACH QUESTION. The old entries (card, keycard, is_open, rammable, blast_alarm, breach_prompt, own_prompt, snap_own, handle2) do nothing any more; vise.log says what
		-- to write instead ("doors: D5: rammable is an old entry ..."):
		--   modded    who controls the door?         true = the mod, with the switches on its line     false = the game, the ESP only shows it (most X doors). Works on D and X doors
		--   locked    how is it at the start?        true = locked, it opens only the ways below       false = shut, but anybody can open it: the ways below do nothing
		--                                            "open" = it already stands open (after that it is an ordinary open door)
		--   card1     does the SECURITY card open it?   true / false
		--   card2     does the SERVER card open it?     true / false      both true = one of the two is enough (X2)     both false = no card works here
		--   snap_gun  does the Snap Gun open it?     true = yes, with the game's own mini-game         false = no; a door picked anyway closes and locks again
		--   kick      what if she forces it?         true = it gives way and stays open                "relock" = it gives way, but closes after door_relock_seconds and is locked again
		--                                            false = it does not give way. (With snap_gun = true the game always offers BREAK OPEN: such a door shuts again at once)
		--   alarm     does that ring the alarm?      true = kicking, ramming or blowing it open does: 4 stars (not when you cut the alarm on the roof) and our police
		--                                            "blast" = only blowing it open does                false = nothing does. The right card and the Snap Gun are always silent
		-- Only where it is needed:
		--   mod_words    the game shows no words on this door, so the mod writes BREAK OPEN and USE SNAP GUN there: "drawn" (D22) = the mod draws them, the kick is the game's own;
		--                "game" (D25) = in the game's own kind of prompt; its dot is gone, and the Snap Gun opens the door at once, without the mini-game
		-- Examples:  security card only        -> card1 = true,  card2 = false, snap_gun = false, kick = false
		--            server card only          -> card1 = false, card2 = true,  snap_gun = false, kick = false
		--            snap gun only             -> card1 = false, card2 = false, snap_gun = true,  kick = false
		--            card, snap gun and kick   -> card1 = true,  card2 = false, snap_gun = true,  kick = true
		-- A word that is not in this list is written to vise.log ("doors: ... is not known") and counts as false (locked: as true).
		-- id = the game's own number for that one door: do not change it. x, y, z, h = the spot and direction in front of the door,
		-- for reference only. For doors you add from the scan (X1, X2 ...) x, y, z = the middle of the door, and they are used. D18 and D19 share one spot.
		-- PROMPTS: USE SNAP GUN (with its mini-game) and BREAK OPEN are the game's own; snap_gun = true asks the game for them on that door. The mod
		-- adds only the card (TAP / USE) and "... NEEDED" where the game offers nothing.
		--   prompt    "OPEN" (or any words) = the words shown once she may open the door; using it opens the door. The other switches still count:
		--             with a card: "... NEEDED" until she has it, then OPEN. After that the door stays unlocked.
		--             card1, card2, snap_gun and kick all false: OPEN from the start, nothing needed. Needs locked = true.
		--   button    { x, y, z } = this door has a switch of the GAME there (X2, the garage door). Without its card it is dead and shows locked_prompt;
		--             with the card the game's own OPEN is there, and once opened the door stays unlocked. card1 and card2 = false: anyone may use it.
		--             prompt, snap_gun and kick do nothing on such a door. A sticky bomb or breaching charge opens it in any case (big_gate_explosives).
		--   locked_prompt  what a locked door says while nothing opens it for you (no card, no snap gun where that is allowed):
		--             "BANK CARD NEEDED" (any words, up to 60) = these words, faded
		--             "auto", "" or no such entry = nothing changed: the game's own prompt (USE SNAP GUN, BREAK OPEN) stays; where the game has none, the mod
		--                     says "SECURITY CARD NEEDED" / "SERVER CARD NEEDED"
		--             With kick = true or "relock" the door CAN be opened, so the game's BREAK OPEN stays there whatever is written here.
		-- ANCHOR POINTS (x, y, z):
		--   handle    the door handle. The GAME's own prompts (USE SNAP GUN, BREAK OPEN, open) always sit here; moving this does not move them
		--             On a door with mod_words (D22, D25) it is where the MOD's prompt goes on the side WITHOUT a card reader; on the other side it is on the reader
		--   reader    the card reader next to the door; reader2 = the one on its other side. A door without these has no reader
		--   prompt_at where the MOD's own prompt (TAP / USE card, USE SNAP GUN on sealed doors, "... NEEDED") goes:
		--             "auto" or no such entry = on the reader, else on the door | "reader" = the reader point | "handle" = the handle point | "door" = middle of the door
		--             Changing the reader / handle numbers moves the mod's prompt. handle was measured for some doors and worked out for the rest;
		--             where the game finds it somewhere else, vise.log says "doors: handle of ..." with the right numbers.
		-- D doors belong to the heist, X doors are the rest of the building (found by the door scan on 2026-12-30).
		-- On an X line locked / kick tell how the game has the door: locked = true with kick = "relock" or false is SEALED (cannot be opened).
		-- To take over an X door: modded = true, then set locked, card1, card2, snap_gun, kick and alarm as you like.
		-- The vault door (V1, id 0x2CBB0CADF6E3B17B) is not in this list: only the breaching charge opens it.
		-- ----------------------------------------------------------------------------------------------------------
		doors = {
			{ id = "0x297343510066462D", name = "D1",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = false, kick = "relock", alarm = false,   x = -965.636, y = -1237.003, z = -0.176, h = 5.9328, handle = { -965.68, -1236.22, -0.12 }, reader = { -964.54, -1236.45, 0.15 } },
			{ id = "0xDCF99067DB82602A", name = "D2",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = false, kick = true,     alarm = true,    x = -965.861, y = -1236.486, z = -0.176, h = 0.2536, handle = { -965.86, -1236.15, -0.12 }, reader = { -966.98, -1235.93, 0.15 } },
			{ id = "0xD642DE00A0013BD6", name = "D3",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -968.258, y = -1229.881, z = -0.158, h = 3.2663, handle = { -968.76, -1229.97, -0.12 }, reader = { -969.00, -1229.73, -0.06 }, reader2 = { -969.06, -1229.98, 0.15 } },
			{ id = "0x67EF44D47631B019", name = "D4",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -972.672, y = -1233.879, z = -0.176, h = 0.1465, handle = { -972.28, -1233.49, -0.12 }, reader = { -972.10, -1233.72, 0.15 }, reader2 = { -971.96, -1233.50, 0.15 } },
			{ id = "0x5B4A4FB0F2B71D41", name = "D5",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -976.646, y = -1242.485, z = -0.176, h = 5.9329, handle = { -975.89, -1241.75, -0.12 }, reader = { -976.98, -1241.51, 0.15 } },
			{ id = "0x71EA9FE67FC66AB3", name = "D6",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -975.928, y = -1242.369, z = -0.176, h = 5.5626, handle = { -975.71, -1241.82, -0.12 }, reader = { -974.62, -1242.03, 0.15 } },
			{ id = "0x1834F2DFE7389791", name = "D7",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -969.018, y = -1243.612, z = -0.176, h = 6.1453, handle = { -968.54, -1243.48, -0.12 }, reader = { -969.65, -1243.24, 0.15 }, reader2 = { -969.53, -1242.96, 0.15 } },
			{ id = "0xC74907AC49F4933E", name = "D8",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -967.604, y = -1242.784, z = -0.176, h = 2.7913, handle = { -968.34, -1243.54, -0.12 } },
			{ id = "0xE40F84F197C16C80", name = "D9",  modded = true,  locked = true,  card1 = false, card2 = true,  snap_gun = false, kick = "relock", alarm = false,   x = -973.687, y = -1251.886, z = -0.176, h = 1.2205, handle = { -974.73, -1251.97, -0.12 }, reader = { -974.99, -1253.16, 0.09 } },
			{ id = "0x0F8A961FBD25E117", name = "D10", modded = true,  locked = true,  card1 = false, card2 = true,  snap_gun = false, kick = "relock", alarm = false,   x = -974.132, y = -1252.38,  z = -0.176, h = 1.3445, handle = { -974.80, -1252.17, -0.12 } },
			{ id = "0x48A9767753BFA9F2", name = "D11", modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -983.446, y = -1238.361, z = -0.175, h = 3.1198, handle = { -983.53, -1238.95, -0.12 }, reader = { -982.50, -1239.25, 0.09 } },
			{ id = "0xE12AD4A2DF65331D", name = "D12", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -940.628, y = -1245.991, z = 4.919,  h = 1.2218, handle = { -941.27, -1245.66, 4.96 } },
			{ id = "0x3CD636624D9C8DF9", name = "D13", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -941.178, y = -1246.11,  z = 4.919,  h = 1.4938, handle = { -941.33, -1245.84, 4.96 } },
			{ id = "0xE51D3E2AC63E1A06", name = "D14", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -941.765, y = -1248.122, z = 4.919,  h = 0.9761, handle = { -942.08, -1247.92, 4.96 } },
			{ id = "0x4F87F04A02F6797F", name = "D15", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -942.388, y = -1249.427, z = 4.919,  h = 1.2577, handle = { -942.78, -1249.82, 4.96 } },
			{ id = "0xAFCA04AAA63095FE", name = "D16", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -942.061, y = -1250.122, z = 4.919,  h = 1.3729, handle = { -942.85, -1250.01, 4.96 } },
			{ id = "0x998B059845224740", name = "D17", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -943.141, y = -1251.517, z = 4.919,  h = 0.8163, handle = { -943.54, -1251.91, 4.96 } },
			{ id = "0xF3F618B969EFC704", name = "D18", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -943.048, y = -1252.179, z = 4.919,  h = 1.533, handle = { -947.50, -1251.36, 5.46 } },
			{ id = "0x9DD21EB3DF735384", name = "D19", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -943.048, y = -1252.179, z = 4.919,  h = 1.8227, handle = { -943.60, -1252.09, 4.96 } },
			{ id = "0x78BC048F40BFE264", name = "D20", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -950.152, y = -1255.865, z = 4.904,  h = 2.7913, handle = { -950.86, -1256.37, 4.96 } },
			{ id = "0x3795C6E77E92B97F", name = "D21", modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -967.719, y = -1262.072, z = 5.623,  h = 5.933, handle = { -966.96, -1261.62, 5.68 }, reader = { -968.24, -1261.32, 5.95 }, reader2 = { -968.10, -1261.13, 5.88 } },
			{ id = "0xEC5AB3AA45A75C61", name = "D22", modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = false, kick = false,    alarm = true,    mod_words = "drawn", x = -984.383, y = -1239.571, z = 5.623,  h = 5.9328, handle = { -982.49, -1239.26, 5.87 }, reader = { -983.01, -1239.18, 5.73 } },
			{ id = "0x97D4948F31F54438", name = "D23", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -956.516, y = -1217.939, z = 4.894,  h = 2.1193, handle = { -957.02, -1218.00, 4.96 } },
			{ id = "0xFF6A138D1BA5A908", name = "D24", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -956.879, y = -1217.215, z = 4.89,   h = 2.7925, handle = { -957.22, -1217.94, 4.96 } },
			{ id = "0xB878EF67EC6782A1", name = "D25", modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = false, kick = false,    alarm = true,    mod_words = "game", x = -978.556, y = -1242.84,  z = 45.538, h = 2.89, handle = { -978.44, -1243.37, 45.59 }, reader = { -979.88, -1242.69, 45.73 } },
			{ id = "0x2FD07CC475C1D79D", name = "X1",  modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -954.734, y = -1235.0,   z = -0.019, h = 5.9329, handle = { -954.36, -1235.14, -0.12 } },
			{ id = "0x1E595BE4F4838117", name = "X2",  modded = true,  locked = true,  card1 = true,  card2 = true,  snap_gun = false, kick = false,    alarm = "blast", locked_prompt = "BANK CARD REQUIRED", x = -959.341, y = -1215.424, z = 0.166,  h = 5.9341, button = { -962.62, -1214.48, -1.13 }, handle = { -958.97, -1215.56, 0.07 } },
			{ id = "0xA8922091492D71AA", name = "X3",  modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -961.6,   y = -1230.677, z = -0.023, h = 4.3621, handle = { -961.74, -1231.05, -0.12 } },
			{ id = "0xE5C97112ADB02A14", name = "X4",  modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -963.383, y = -1235.775, z = -0.023, h = 4.3621, handle = { -963.52, -1236.15, -0.12 } },
			{ id = "0x7F46F70C393E0286", name = "X5",  modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -961.151, y = -1235.585, z = 0.002,  h = 4.3621, handle = { -961.29, -1235.96, -0.10 } },
			{ id = "0x6DD10A277D171D44", name = "X6",  modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -961.626, y = -1236.886, z = 0.002,  h = 4.3621, handle = { -961.76, -1237.26, -0.10 } },
			{ id = "0x7C662022A6CF1167", name = "X7",  modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -956.436, y = -1248.219, z = -0.023, h = 5.9329, handle = { -956.06, -1248.36, -0.12 } },
			{ id = "0xC54ADDCB47FDB3CC", name = "X8",  modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -958.979, y = -1249.947, z = -0.023, h = 4.3621, handle = { -959.12, -1250.32, -0.12 } },
			{ id = "0xCE79C902588A98FE", name = "X9",  modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -959.325, y = -1250.894, z = -0.023, h = 1.2205, handle = { -959.19, -1250.52, -0.12 } },
			{ id = "0xF1013F3B170F10B8", name = "X10", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -957.914, y = -1253.747, z = -0.023, h = 2.7913, handle = { -958.29, -1253.61, -0.12 } },
			{ id = "0xB684B4FAD7D36C92", name = "X11", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -958.861, y = -1253.401, z = -0.023, h = 5.9329, handle = { -958.49, -1253.54, -0.12 } },
			{ id = "0x39A26AEEBE2099E3", name = "X12", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -965.396, y = -1255.271, z = -0.023, h = 4.3621, handle = { -965.53, -1255.65, -0.12 } },
			{ id = "0x7A81B139A37EA222", name = "X13", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -965.741, y = -1256.217, z = -0.022, h = 1.2205, handle = { -965.60, -1255.84, -0.12 } },
			{ id = "0xCE0BA2CCDEFFD4A2", name = "X14", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -970.021, y = -1252.194, z = -0.023, h = 4.3621, handle = { -970.16, -1252.57, -0.12 } },
			{ id = "0xBB72AC4717A353F4", name = "X15", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -970.919, y = -1250.268, z = -0.022, h = 5.9329, handle = { -970.54, -1250.41, -0.12 } },
			{ id = "0x72E38CFA5A971317", name = "X16", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -979.689, y = -1242.815, z = -0.023, h = 1.2205, handle = { -979.55, -1242.44, -0.12 } },
			{ id = "0xF1160DF5DD2A1BB3", name = "X17", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -979.343, y = -1241.869, z = -0.023, h = 1.2205, handle = { -979.48, -1242.24, -0.12 } },
			{ id = "0x22C1D312BFD66B2C", name = "X18", modded = true,  locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -941.881, y = -1247.36,  z = 5.057,  h = 1.221, handle = { -942.02, -1247.74, 4.96 } },
			{ id = "0xE76A412253DF3E19", name = "X19", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -944.577, y = -1240.398, z = 5.057,  h = 2.7913, handle = { -944.95, -1240.26, 4.96 } },
			{ id = "0x057C20D0B907DE92", name = "X20", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -943.689, y = -1237.822, z = 5.055,  h = 2.7925, handle = { -944.06, -1237.69, 4.96 } },
			{ id = "0xEC9AA724F2DDD0F0", name = "X21", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -951.377, y = -1233.947, z = 5.777,  h = 4.3621, handle = { -951.51, -1234.32, 5.68 } },
			{ id = "0x66026E4343D755F8", name = "X22", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -951.723, y = -1234.896, z = 5.777,  h = 1.2205, handle = { -951.59, -1234.52, 5.68 } },
			{ id = "0x8527C8C78278B35A", name = "X23", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -949.542, y = -1253.989, z = 5.057,  h = 2.7913, handle = { -949.92, -1253.85, 4.96 } },
			{ id = "0xAFDA6BC3E7B852C3", name = "X24", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -958.553, y = -1253.588, z = 5.777,  h = 4.3621, handle = { -958.69, -1253.96, 5.68 } },
			{ id = "0xDA6F0ED885F4893F", name = "X25", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -958.899, y = -1254.537, z = 5.777,  h = 1.2205, handle = { -958.76, -1254.16, 5.68 } },
			{ id = "0xAD5FF74D7CB3E37E", name = "X26", modded = true,  locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -963.192, y = -1258.845, z = 5.776,  h = 5.9329, handle = { -962.82, -1258.98, 5.68 } },
			{ id = "0xC0D8FC4835068463", name = "X27", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -963.611, y = -1262.846, z = 5.776,  h = 5.9329, handle = { -963.24, -1262.98, 5.68 } },
			{ id = "0x46D359934F023F6D", name = "X28", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -968.721, y = -1256.505, z = 5.777,  h = 5.9329, handle = { -968.35, -1256.64, 5.68 } },
			{ id = "0xA79C5AEEB358755F", name = "X29", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -970.433, y = -1258.151, z = 5.787,  h = 1.2205, handle = { -970.30, -1257.78, 5.69 } },
			{ id = "0xBE2E9257124EB29A", name = "X30", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -975.621, y = -1262.288, z = 5.777,  h = 2.7913, handle = { -976.00, -1262.15, 5.68 } },
			{ id = "0xC374D041E301573B", name = "X31", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -979.108, y = -1257.184, z = 5.776,  h = 5.9329, handle = { -978.73, -1257.32, 5.68 } },
			{ id = "0x3D655B1CF557BABE", name = "X32", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -978.69,  y = -1253.183, z = 5.776,  h = 5.9329, handle = { -978.31, -1253.32, 5.68 } },
			{ id = "0xD842E29DEACC56A8", name = "X33", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -974.209, y = -1251.97,  z = 5.777,  h = 1.2205, handle = { -974.07, -1251.59, 5.68 } },
			{ id = "0xDADDEC27CF656E62", name = "X34", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -980.346, y = -1243.737, z = 5.776,  h = 4.3621, handle = { -980.48, -1244.11, 5.68 } },
			{ id = "0x39A98313C755013D", name = "X35", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -980.691, y = -1244.685, z = 5.776,  h = 1.2205, handle = { -980.55, -1244.31, 5.68 } },
			{ id = "0x4241932175483D5A", name = "X36", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -985.441, y = -1247.199, z = 5.776,  h = 4.3621, handle = { -985.58, -1247.57, 5.68 } },
			{ id = "0x05BEACCD3C4500EF", name = "X37", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -987.206, y = -1246.104, z = 5.687,  h = 1.2205, handle = { -987.07, -1245.73, 5.59 } },
			{ id = "0x7EE6BC1FD72E7368", name = "X38", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -987.682, y = -1247.408, z = 5.687,  h = 1.2205, handle = { -987.54, -1247.03, 5.59 } },
			{ id = "0xCAA558A5C1114A97", name = "X39", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -986.99,  y = -1251.432, z = 5.776,  h = 1.2205, handle = { -986.85, -1251.06, 5.68 } },
			{ id = "0xF6BBE2FF6710D33D", name = "X40", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -983.274, y = -1257.873, z = 5.776,  h = 1.2205, handle = { -983.14, -1257.50, 5.68 } },
			{ id = "0x697322BD6341CAAA", name = "X41", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -985.832, y = -1263.667, z = 4.995,  h = 5.9256, handle = { -985.46, -1263.81, 4.90 } },
			{ id = "0x050370E2CA679132", name = "X42", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -944.334, y = -1240.396, z = 9.668,  h = 5.9329, handle = { -943.96, -1240.53, 9.57 } },
			{ id = "0x0B839891E25FA8C9", name = "X43", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -948.476, y = -1241.186, z = 9.777,  h = 1.2205, handle = { -948.34, -1240.81, 9.68 } },
			{ id = "0x608221259106F83C", name = "X44", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -953.405, y = -1239.499, z = 9.777,  h = 1.2205, handle = { -953.27, -1239.12, 9.68 } },
			{ id = "0x08C0F15F0164D0B4", name = "X45", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -951.397, y = -1234.004, z = 9.777,  h = 4.3621, handle = { -951.53, -1234.38, 9.68 } },
			{ id = "0xF332104E1846838D", name = "X46", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -954.577, y = -1227.777, z = 9.777,  h = 5.9329, handle = { -954.20, -1227.91, 9.68 } },
			{ id = "0xE6C4EA129C9676CC", name = "X47", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -955.156, y = -1224.931, z = 9.777,  h = 4.3621, handle = { -955.29, -1225.31, 9.68 } },
			{ id = "0xF0D3DB827CE266A7", name = "X48", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -951.805, y = -1219.689, z = 9.666,  h = 4.3633, handle = { -951.94, -1220.06, 9.57 } },
			{ id = "0xE7ECC65807A143AA", name = "X49", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -962.421, y = -1215.826, z = 9.666,  h = 4.3633, handle = { -962.56, -1216.20, 9.57 } },
			{ id = "0x09A762CEF4C56858", name = "X50", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -967.727, y = -1215.724, z = 9.778,  h = 2.7925, handle = { -968.10, -1215.59, 9.68 } },
			{ id = "0x06CF03D981B15E18", name = "X51", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -968.671, y = -1215.384, z = 9.778,  h = 2.7925, handle = { -968.30, -1215.52, 9.68 } },
			{ id = "0x913714905C4E4739", name = "X52", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -963.244, y = -1221.985, z = 9.778,  h = 1.2205, handle = { -963.11, -1221.61, 9.68 } },
			{ id = "0xC14EF3FB4D603643", name = "X53", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -966.047, y = -1223.586, z = 9.777,  h = 5.9329, handle = { -965.67, -1223.72, 9.68 } },
			{ id = "0x47531AEDB62A9D28", name = "X54", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -972.152, y = -1226.41,  z = 9.777,  h = 4.3621, handle = { -972.29, -1226.79, 9.68 } },
			{ id = "0x18530084942D6684", name = "X55", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -983.693, y = -1238.899, z = 9.776,  h = 5.9329, handle = { -983.32, -1239.04, 9.68 } },
			{ id = "0x18D0CE86B681D0F0", name = "X56", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -980.436, y = -1241.362, z = 9.776,  h = 4.3621, handle = { -980.57, -1241.74, 9.68 } },
			{ id = "0x480517B61A6F84CA", name = "X57", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -976.269, y = -1253.19,  z = 9.777,  h = 2.7913, handle = { -976.64, -1253.05, 9.68 } },
			{ id = "0x0480B62C72E813C0", name = "X58", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -975.688, y = -1256.037, z = 9.777,  h = 1.2205, handle = { -975.55, -1255.66, 9.68 } },
			{ id = "0x794423FFC3B83156", name = "X59", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -984.048, y = -1257.632, z = 9.778,  h = 5.9341, handle = { -983.67, -1257.77, 9.68 } },
			{ id = "0x700B30B9582A4BF3", name = "X60", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -983.108, y = -1257.982, z = 9.779,  h = 5.9341, handle = { -983.48, -1257.85, 9.68 } },
			{ id = "0x0C93BD5581AA5979", name = "X61", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -979.006, y = -1261.378, z = 9.666,  h = 4.3633, handle = { -979.14, -1261.75, 9.57 } },
			{ id = "0x4F42949C2BB560F2", name = "X62", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -968.385, y = -1265.244, z = 9.666,  h = 4.3633, handle = { -968.52, -1265.62, 9.57 } },
			{ id = "0x5038C573AF6D59AA", name = "X63", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -967.6,   y = -1258.993, z = 9.777,  h = 1.2205, handle = { -967.46, -1258.62, 9.68 } },
			{ id = "0x4E62D33101D65589", name = "X64", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -964.8,   y = -1257.38,  z = 9.777,  h = 2.7913, handle = { -965.18, -1257.24, 9.68 } },
			{ id = "0x9686992F943EF287", name = "X65", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -956.874, y = -1248.995, z = 9.777,  h = 4.3621, handle = { -957.01, -1249.37, 9.68 } },
			{ id = "0xB56F27E2160CC2B8", name = "X66", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -952.012, y = -1250.87,  z = 9.777,  h = 4.3621, handle = { -952.15, -1251.25, 9.68 } },
			{ id = "0xB24007B2EFD72085", name = "X67", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -949.339, y = -1254.147, z = 9.665,  h = 5.9329, handle = { -948.96, -1254.28, 9.56 } },
			{ id = "0x75D4305C42F3FB00", name = "X68", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -951.394, y = -1233.995, z = 13.777, h = 4.3621, handle = { -951.53, -1234.37, 13.68 } },
			{ id = "0xC75CF62ACA997F45", name = "X69", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -964.324, y = -1228.267, z = 13.777, h = 5.9329, handle = { -963.95, -1228.40, 13.68 } },
			{ id = "0x29829B76B95C2F6F", name = "X70", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -966.047, y = -1223.586, z = 13.777, h = 5.9329, handle = { -965.67, -1223.72, 13.68 } },
			{ id = "0xCAD354A2D15FFECB", name = "X71", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -972.152, y = -1226.41,  z = 13.777, h = 4.3621, handle = { -972.29, -1226.79, 13.68 } },
			{ id = "0x54747377715751ED", name = "X72", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -983.691, y = -1238.9,   z = 13.776, h = 5.9329, handle = { -983.32, -1239.04, 13.68 } },
			{ id = "0xAD30948EBE650E71", name = "X73", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -986.074, y = -1239.31,  z = 13.777, h = 1.2205, handle = { -985.94, -1238.93, 13.68 } },
			{ id = "0x74DE7C94A38105D0", name = "X74", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -980.436, y = -1241.362, z = 13.776, h = 4.3621, handle = { -980.57, -1241.74, 13.68 } },
			{ id = "0xEA7E3A1688A71F09", name = "X75", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -966.513, y = -1252.703, z = 13.777, h = 2.7913, handle = { -966.89, -1252.57, 13.68 } },
			{ id = "0xA0B66FB6F33D02AF", name = "X76", modded = false, locked = true,  card1 = true,  card2 = false, snap_gun = true,  kick = "relock", alarm = false,   x = -964.8,   y = -1257.381, z = 13.777, h = 2.7913, handle = { -965.18, -1257.24, 13.68 } },
			{ id = "0x6610FF22A7F49F63", name = "X77", modded = false, locked = false, card1 = true,  card2 = false, snap_gun = true,  kick = true,     alarm = true,    x = -958.882, y = -1254.489, z = 13.777, h = 1.2205, handle = { -958.74, -1254.11, 13.68 } },
		},
		wander_customers = true, -- customers walk between lobby spots instead of standing still (tellers always keep their posts)
		kit_required = true,
		leave_radius = 120.0,
		status_badges = false,
		wanted_on_alarm = 4,
		vault_music = false,          -- vault background music on/off
		vault_music_volume = 0.6,
		vault_music_path = "ZED_Sounds/vault_song.wav", -- replace with your own supported audio file
		yasmani_words = "I got something that might help you out.",
		locker_fill = 0.5,            -- chance a locker holds loot
		locker_max = 10,              -- max loot items per vault
		locker_gems = 0.8,            -- chance loot is gems
		pro_points_big = 10,          -- pro points for a clean getaway
		big_closed_days = 3,          -- in-game days the bank stays closed after a robbery
		big_close_distance = 150.0,   -- it closes once you are further away from it than this many metres (80 to 600): you robbed it (money taken or the vault blown) or its alarm rang. No people, cards, money or prompts then; the police chase goes on
		big_close_alarm = true,       -- true = its alarm alone closes it as well, also when you took nothing (not when you died in there); false = only a robbery
		language_key = "F10",
		music_key = "F11",
		music_select_key = "F12",
	},
}
