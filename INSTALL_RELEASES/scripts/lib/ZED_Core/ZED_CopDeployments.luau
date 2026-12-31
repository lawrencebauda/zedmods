--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*73+84)%256) end for s in string.gmatch((string.gsub("\252\004\189\210\224i\231\217b\203\203p\238i\210b\203\203L",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end





















































return {
	zone_patrol_enabled = true,
	responding_unit_esp = true,
	civilian_evacuation = true,
	civilian_evacuation_scan_radius = 55.0,
	civilian_evacuation_scan_seconds = 8.0,
	civilian_evacuation_scan_interval = 0.75,
	civilian_evacuation_max_peds = 64,
	civilian_redzone_reentry_block = true,
	zone_patrol_refresh = 5.0,
	zone_cruisers_max = 4,
	zone_partner_chance = 0.5,
	zone_cop_weapon = true,
	zone_cop_weapon_hash = 0x29EB8AE0,
	zone_recognize_range = 60.0,
	zone_big_extra = 4,
	zone_big_ff50_chance = 0.45,
	zone_big_ff50_max = 3,
	zone_big_ff50_weapon = 0xF6F083A9,
	zone_big_ff50_accuracy = 80,
	zone_big_ff50_range_feet = 350.0,
	zone_big_ff50_shot_seconds = 2.0,
	zone_big_again = 60.0,
	zone_flash = true,
	zone_flash_again = 20.0,
	zone_big_harder = true,
	zone_big_harder_seconds = 45,
	zone_big_vault_patrol = 2,
	zone_big_hunt = true,
	zone_big_hold = true,
	zone_cruiser_upgrade = true,
	zone_cruiser_power_pct = 60.0,
	zone_despawn_distance = 450.0,
	zone_leave_timeout = 120.0,
	zone_cruiser_despawn_distance = 175.0,
	zone_helicopter_enabled = true,
	zone_helicopter_model = _ZS[1],
	zone_helicopter_range_multiplier = 1.0,
	zone_helicopter_spawn_radius = 90.0,
	zone_helicopter_spawn_altitude = 30.0,
	zone_helicopter_speed = 20.0,
	zone_helicopter_orbit_radius = 48.0,
	zone_helicopter_altitude = 18.0,
	zone_helicopter_low_patrol = true,
	zone_helicopter_match_native = false,
	zone_helicopter_max_height = 30,
	zone_helicopter_path_esp = false,
	zone_helicopter_path_segments = 36,
	zone_helicopter_sight_range = 450.0,
	zone_helicopter_suspicion_seconds = 1.5,
	zone_helicopter_marker_fade_start = 250.0,
	zone_helicopter_marker_fade_end = 450.0,
	zone_cruiser_spawn_dist = 45.0,
	zone_cruiser_speed = 60.0,
	zone_cruiser_driving_style = 786740,
	zone_cruiser_stop_range = 2.0,
	zone_parking_radius = 7.0,
	zone_parking_offset = 4.0,
	zone_parking_separation = 15.0,
	zone_arrival_radius = 10.0,
	zone_foot_patrol_refresh = 24.0,
	zone_foot_patrol_move_rate = 1.15,
	zone_player_engage = true,
}
