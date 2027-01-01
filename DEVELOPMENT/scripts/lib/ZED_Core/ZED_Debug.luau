--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank DEBUG - everything that is only for testing, all in this file: labels on our units, the doors of the big bank with their state, room borders, card finder, borders of the
-- small banks, positions, props, the helicopter's flight path, kill counter, test circles on the map, the debug page and the position editor of the menu, the short times.
-- THIS FILE MAY BE MISSING: delete it, and the mod plays the same without any of it. INSTALL_RELEASES does not have it. (The log has a file of its own: ZED_Logs.luau.)
--
-- ZED_Core.luau loads it and takes its settings over, ZED_DLC.luau starts it: Core.ESP is then the table with the functions below, nil without this file. So everywhere else:
--   if Core.ESP then Core.ESP.frame(dt) end          Never require this file, and never put anything in here that the mod needs to play.
--   ESP.start()                  once, from Debug.start() below: draws labels, doors, rooms, cards       ESP.overlay(nearest_vault)   once: borders (F10)
--   ESP.frame(dt)                every frame: the labels of our units                            ESP.units_empty() / units_clear()   none / marks on the map too
--   ESP.mark(ped or car) / unmark(...)   its police icon on the map        ESP.all(true / false)   everything on / off; the menu with a switch for each: esp_key, Numpad +
--   (xyz_esp)                    numbers of her place, her aim, the nearest corners and prompts, always on for development; xyz_save_key writes them to vise.log
--   ESP.vehicle_log()            everything about the vehicle she sits in, to vise.log (vehicle_log_key, Numpad 1)
--   (prop_esp)                   every object around her: name, id, place and offset from her; xyz_save_key writes the whole list to vise.log
--   ESP.circles() / circles_clear()      a circle on the map around every small bank (redzone_esp)
--   ESP.borders                  true = the borders of the small banks are shown
--   ESP.big_one(E)               the big bank's part, loaded once by ZED_BigBank.luau. Then:
--     ESP.DOORS                  every door: .all, .by[door id] = { id, name, kind, m = mark, e = object }, also used by ZED_BigDoors.luau
--     ESP.doors_build() / doors_find(...) / doors_fill(x, y, z)      the list, the objects, the labels        ESP.door_opens(rec)   "SEC CARD / KICK"
--     ESP.scan_start(...) / scan_step(...)   looks for doors in the game's own list (only reads)              ESP.rooms_fill(x, y, z)   dots and cards
--
-- Switches: SETTINGS and BIG below; Debug.on = false turns ALL of it off. One by one: responding_unit_esp, zone_helicopter_path_esp, debug_overlay, redzone_esp and
-- for the big bank door_esp, room_esp, card_esp.
-- The game shows 400 sprites a frame for all scripts (one per letter): that is why the labels count what they use.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Parts adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER
-- (https://github.com/SIEMIPIER/Bank-Heist-Mod).
-- ============================================================================
local Debug = {} :: any
Debug.on = true -- false = as if this file was not there

-- THE SWITCHES
Debug.SETTINGS = {
	debug_esp = true, -- false = everything on the screen is off, whatever its own switch below says:
	--                   police labels and their police icons (responding_unit_esp), kill counter (show_officer_count), helicopter route
	--                   (zone_helicopter_path_esp), bank borders (debug_overlay, F10), and in the big bank: door_esp, card_esp, room_esp.
	--                   The bounty.png map icons of the officers are part of the game and stay.
	debug_overlay = false, -- boundary visualization OFF by default; boundary geometry/logic remains active
	esp_key = "ADD", -- Numpad +: opens / closes the ESP MENU, with a switch for every ESP and for all of them (Numpad 8 / 2 = up / down, 4 / 6 = change, 5 = press). Only with debug_esp = true, so not in INSTALL_RELEASES. Other names: "SUBTRACT", "F9", "K"
	xyz_esp = true, -- DEBUG ESP: x, y, z of you, of what you point at, and of the nearest border corners and prompts. switched in the ESP menu (Numpad +); not in INSTALL_RELEASES
	prop_esp = true, -- DEBUG ESP: every prop around you with its name, id, place and offset from you. switched in the ESP menu (Numpad +); not in INSTALL_RELEASES
	prop_esp_range = 15.0, -- metres around you (1 to 100) until you change it in the ESP menu
	xyz_save_key = "MULTIPLY", -- Numpad *: writes all these numbers, and every prop, to vise.log, ready to paste
	vehicle_log_key = "NUMPAD1", -- VEHICLE LOGGER: in any vehicle, at the wheel or beside the driver, Numpad 1 (Num Lock on) writes everything the game tells about it to vise.log. "" = off
	debug_key = "F10", -- shows / hides the boundary debug overlay
	redzone_esp = false, -- DEBUG ESP: all-bank test circles only; KEEP DISABLED. Active red-zone blip/circle is separate and MUST remain enabled.
	show_officer_count = true, -- DEBUG (true/false): "1/3 officers" on the screen during the first bank. Set false when you are done testing
	responding_unit_esp = true, -- ESP TOGGLE (true/false, this file only): labels + map blips on police officers, cruisers and the helicopter. Set false to turn off.
	zone_esp_max_labels = 12, -- maximum ESP labels drawn on screen at once
	zone_helicopter_path_esp = false, -- DEBUG ESP: projected helicopter route/altitude dots; KEEP DISABLED for performance
	zone_helicopter_path_segments = 36, -- number of dots around the projected orbit (8-72)
}
-- the big bank
Debug.BIG = {
	door_esp = true, -- labels on EVERY Big One door: D1-D25 = heist doors, X1-X77 = the rest of the building (both in the list below), V1 = vault. true/false
	door_esp_same_floor = false, -- true = only the doors on the floor you are standing on
	door_scan_key = "", -- DOOR SCAN, off ("" = no key; "F8" turns it on again): writes every door in a sphere around you to vise.log, new ones as a line ready to paste below
	door_scan_radius = 25.0, -- metres: size of that sphere
	door_scan_auto = false, -- off; true = also look for new doors by itself every few seconds inside the Big One, so the ESP shows all of them
	door_esp_label_range = 12.0, -- metres: the 2 nearest doors within this distance also show what opens them, their location and offset (up to 15 m: name + state, farther: name only)
	door_esp_range = 80.0, -- metres: doors closer than this get a short label (name, state, distance)
	card_esp = true, -- gold marker, distance and floor of the cards you still need (security card, blank card) and of the computer that writes the blank one
	room_esp = true, -- true/false
	room_esp_range = 25.0, -- metres: dots closer than this are shown
	-- the colours of room_esp: green = public | light green = public stairs | yellow = staff only | orange = staff stairs | blue = office | purple = security
	--   cyan = server room | red = vault | white = roof | pink = police red zone (45 m). Guards allow you only in the green ones.
}
-- the names of the props of GTA VI that are known, for the prop ESP: 4760, from Kerosene's data/objects.txt (https://github.com/ACDevkit/Kerosene, MIT License,
-- see THIRD-PARTY-NOTICES.md). * = prop_am_. The game itself only knows ids: id = vise.mm3_64(name). A prop that is not in here is shown with its id.
Debug.PROP_NAMES = [[
prefab_am_generator_02a prefab_am_roof_hatch_01b prefab_am_rubbish_bed_debris prefab_am_rubbish_mattress_single_01 prefab_am_sign_ramp1_b1_00
prefab_am_sign_ramp1_g1_00 prefab_am_sign_ramp1_g1_03a prefab_am_sign_ramp1_g1_03b prefab_am_sign_ramp1_g1_19b prefab_am_sign_ramp1_g2_00
prefab_am_sign_ramp1_n1_00 prefab_am_sign_ramp2_a1_00d prefab_am_sign_ramp2_b1_00d prefab_am_sign_ramp2_c3_01a prefab_am_sign_ramp2_e1_00d
prefab_am_sign_ramp2_e1_08m prefab_am_sign_ramp2_e1_08n prefab_am_sign_ramp2_g1_00 prefab_am_sign_ramp2_g2_06a prefab_am_sign_ramp2_g3_02a
prefab_am_sign_ramp2_g3_03a prefab_am_sign_ramp3_c1_00 prefab_am_sign_ramp3_c1_07a prefab_am_sign_ramp3_c1_07b prefab_am_sign_ramp3_f1_00
prefab_am_sign_ramp3_f1_08a prefab_am_sign_route_cr31_03d prefab_am_sign_route_int24_01e_ prefab_am_sign_route_int24_02c_
prefab_am_sign_route_int24_02d_ prefab_am_sign_route_int24_02g_ prefab_am_sign_route_int24_02i prefab_am_sign_route_int36_02a
prefab_am_sign_route_multi24_40c prefab_am_sign_route_sr24_06b_ prefab_am_sign_route_sr24_09b_ prefab_am_sign_route_us24_04b_
prefab_am_sign_route_us24_05b_ prefab_am_sign_route_us24_06a_ prefab_am_sign_route_us24_06g prefab_am_sign_route_us24_07a
prefab_am_sign_route_us24_09b_ prefab_am_stad_seats_old_08 prefab_am_stad_seats_old_09 prefab_hanging_rope_01c prefab_hanging_rope_02c
prefab_hanging_rope_03b prefab_hanging_rope_05b prefab_hanging_rope_09a prefab_hanging_rope_13b prefab_hanging_rope_14a prefab_hanging_rope_15b
prefab_sign_speedramp_02_01a *advertsign_01a *aerial_01a *aerial_01b *aerial_01d *aerial_02a *aframe_supports_01a *aircon_cage_02a *aircon_int_01a
*aircon_int_02a *aircon_l_01a *aircon_l_01b *aircon_l_01c *aircon_l_02a *aircon_l_03a *aircon_l_04a *aircon_l_05a *aircon_l_06a *aircon_l_06b
*aircon_l_07a *aircon_l_08a *aircon_l_09a *aircon_l_09b *aircon_m_01a *aircon_m_01b *aircon_m_01c *aircon_m_01d *aircon_m_02a *aircon_m_03a
*aircon_m_04a *aircon_m_06a *aircon_m_06b *aircon_m_06c *aircon_m_07a *aircon_m_08a *aircon_m_09a *aircon_m_10a *aircon_m_11a *aircon_m_12a
*aircon_m_13a *aircon_m_13b *aircon_m_14a *aircon_m_15a *aircon_m_16a *aircon_m_18a *aircon_portable_01a *aircon_s_01a *aircon_s_02a *aircon_s_03a
*aircon_s_04a *aircon_s_05a *aircon_s_06a *aircon_s_07a *aircon_s_08a *aircon_s_08b *aircon_s_08c *aircon_s_09a *aircon_s_10a *aircon_s_11a
*aircon_s_11b *aircon_s_13a *aircon_s_14a *aircon_set_01a *aircon_set_01b *aircon_set_01c *aircon_set_01d *aircon_tunnel_blades_01a *airport_light_01a
*airport_warning_light_01a *airport_warning_light_02a *alarm_exterior_01a *alarm_exterior_02a *alarm_exterior_03a *alarm_exterior_04a
*alarm_exterior_05a *alarm_exterior_06a *alarm_sounder_01a *ammo_box_01a *ammo_box_01b *ammo_box_02a *ammo_box_02b *ammo_box_03b *ammo_box_04a
*ammo_box_06a *ammo_box_handgun_01a *ammo_box_shotgun_01a *ammo_box_tall_carry_01a *ammo_crate_02a *ammo_crate_03a *ammo_row_stronghold_09a
*analoguemixer_01a *anchor_02a *animal_dog_cagedoor_01a *animal_feedbag_01a *animalfeed_tub_01a *antenna_02a *antenna_03a *antenna_04a *antenna_05a
*antenna_06a *antenna_06b *antenna_08a *antenna_08b *antenna_09a *antenna_10a *antenna_11a *antenna_mw_01a *antenna_mw_02a *antenna_mw_02b
*antenna_mw_03a *antenna_mw_03b *antenna_mw_03c *antenna_omni_01a *antenna_panel_01a *antenna_panel_01b *antenna_panel_02a *antenna_panel_02b
*antenna_radio_01a *antenna_radio_01b *antenna_radio_01c *antenna_radio_01d *antenna_radio_01e *antenna_set_02a *antenna_set_03a *antenna_set_03b
*art_sculpture_01a *art_sculpture_01b *art_sculpture_01c *artisan_display_15a *ashtray_01a *ashtray_01b *atm_bankofliberty_01a *atm_conv_01a
*atm_generic_01a *auto_brakefluid_getagrip_01a *auto_brakefluid_halt_01a *auto_oil_demonoil_01a *auto_oil_greasenation_01a *auto_oil_greasenation_02a
*auto_oil_kinetline_01a *auto_oil_kinetline_02a *auto_oil_oilio_01a *auto_oil_xero_01a *axle_stand_01a *backpack_01a *backpack_01b *bag_beach_01a
*bag_beach_02a *bag_clutch_01a *bag_imogens_whisper_01a *bag_inspector_knickers_01a *bag_laptop_01a *bagel_box_01a *bags_resealable_01a *baits_01a
*baits_02a *baits_05a *baits_box_01a *baits_lure_fw_m_01a *baits_lure_sw_l_01a *balloon_display_04a *balloon_display_05a *balloon_display_arch_01a
*banana_01a *bar_display_bitters_01a *bar_display_spirits_01a *bar_display_spirits_01b *bar_display_spirits_02a *bar_fridge_01a *bar_fridge_02a
*bar_fridge_03a *bar_fridge_04a *bar_fridge_05a *bar_ice_01a *bar_pump_01a *bar_shisha_01a *barbell_01c *barbell_deadlift_urethane_01a
*barbell_squat_urethane_01a *barber_pole_01a *barnscraper_01a *barrel_biohazard_02a *barrel_brazier_01a *barrel_brooks_01c *barrel_crushed_01a
*barrel_crushed_01b *barrel_crushed_01c *barrel_exp_01a *barrel_exp_01b *barrel_exp_01c *barrel_gang_kolt_01d *barrel_metal_01a *barrel_pile_01a
*barrel_pile_02a *barrel_pile_03a *barrel_pile_04a *barrel_pile_05a *barrel_plastic_01a *barrel_plastic_02a *barrel_plastic_03a *barrel_plastic_04a
*barrel_plastic_crushed_01a *barrel_tethered_01a *barrel_wood_01a *barrier_bridge_01a_r *barrier_bridge_01b_l *barrier_bridge_01b_r
*barrier_bridge_01c_r *barrier_concrete_01a *barrier_concrete_01b *barrier_concrete_01c *barrier_concrete_01d *barrier_concrete_02a
*barrier_concrete_03a *barrier_concrete_03b *barrier_concrete_04a *barrier_concrete_06a *barrier_concrete_07a *barrier_concrete_stack_01a
*barrier_hut_01a *barrier_manual_mar03_01a *barrier_mechanical_01a *barrier_mechanical_01b *barrier_mechanical_02b *barrier_mechanical_03a
*barrier_mechanical_03b *barrier_mechanical_03c *barrier_mechanical_04a *barrier_metal_01a *barrier_metal_01b *barrier_noentry_01a
*barrier_plastic_01a *barrier_plastic_01b *barrier_plastic_03a *barrier_plastic_04b *barrier_plastic_05a *barrier_rope_01a *barrier_rope_02a
*barrier_train_01a *barrier_train_01b *baseball_ball_01a *basket_material_01a *basket_misc_souv_01a *basket_plastic_01a *basket_plastic_01b
*basket_plastic_01d *basketball_01a *basketball_hoop_01d *basketball_hoop_01e *basketball_stand_01a *bathroom_shelving_01a *battery_cable_01a
*battery_car_01a *bbq_01a *bbq_02a *bbq_03a *bbq_04a *bbq_05a *bbq_06a *bbq_07a *bbq_08a *bbq_08b *bbq_09a *bbq_smoker_01a *beach_bag_01a
*beach_bag_01b *beach_bag_02a *beach_bag_03a *beach_bag_04a *beach_bars_dip_01d *beach_bars_dip_01e *beach_bars_high_01a *beach_bars_low_01a
*beach_bars_mid_01a *beach_bars_monkey_01a *beach_bbq_02a *beach_bucket_01a *beach_bucket_02a *beach_bucket_stack_01a *beach_fire_03a
*beach_lg_float_01a *beach_lg_stretch_01a *beach_lg_surf_01a *beach_safety_sign_01a *beach_shower_01a *beach_spade_01a *beach_storage_01a
*beachball_01a *beachball_01b *beachball_box_01a *beacon_navigation_01a *beacon_navigation_02a *bed_ky35_hse1b_01a *bed_queen_01a *bedpillow_01b
*bedtray_01a *beer_barracho_bottle_01a *beer_barracho_bottle_01a_open *beer_barracho_can_01a *beer_barracho_can_01a_open *beer_barracho_can_02a
*beer_barracho_pack_02a *beer_barracho_pack_03a *beer_benedict_bottle_01a_open *beer_benedict_pack_01a *beer_benedict_pack_03a
*beer_benedict_stock_01a *beer_blarneys_bottle_01a *beer_blarneys_bottle_01a_open *beer_blarneys_pack_03a *beer_dignity_bottle_01a_open
*beer_dignity_pack_01a *beer_dreich_bottle_01a *beer_dreich_bottle_01a_open *beer_dreich_can_01a_open *beer_dreich_pack_05a *beer_helles_can_01a_open
*beer_lavazas_bottle_01a *beer_lavazas_bottle_01a_open *beer_lavazas_can_01a_open *beer_lavazas_pack_01a *beer_logger_bottle_01a
*beer_logger_bottle_01a_open *beer_logger_bottle_01b_open *beer_logger_can_01a *beer_logger_can_01a_open *beer_logger_can_01b_open
*beer_logger_pack_01a *beer_logger_pack_03b *beer_patriot_bottle_01a *beer_patriot_can_01a *beer_patriot_can_01a_open *beer_patriot_can_02a
*beer_patriot_can_02a_open *beer_patriot_pack_01a *beer_patriot_pack_02a *beer_pindayho_bottle_02a *beer_pindayho_bottle_02a_open
*beer_pindayho_can_02a_open *beer_pindayho_pack_03a *beer_piswasser_bottle_01a *beer_piswasser_bottle_01a_open *beer_piswasser_bottle_01b_open
*beer_piswasser_can_01a_open *beer_piswasser_can_01b *beer_piswasser_can_01b_open *beer_piswasser_can_02a *beer_piswasser_can_02a_open
*beer_piswasser_can_02b_open *beer_piswasser_pack_01a *beer_pridebrew_can_02a_open *beer_resaca_can_02a *beer_resaca_can_02a_open *beer_row_01d
*beer_row_03c *beer_steamboat_bottle_01a *beer_steamboat_bottle_01a_open *beer_steamboat_can_01a_open *beer_steamboat_can_02a_open
*beer_steamboat_pack_02a *beer_stock_01a *beer_stock_01b *beer_stock_02a *beer_stock_02b *beer_stock_03a *beer_stock_04b *beer_stock_04d
*beer_stock_04e *beer_stock_04f *beer_stronzo_bottle_01a *beer_stronzo_bottle_01a_open *bench_01a *bench_01b *bench_02a *bench_03b *bench_04a
*bench_05a *bench_06a *bench_09a *bench_09b *bench_11a *bench_12a *bench_14a *bench_15b *bench_21a *bench_25b *bench_27a *bench_28a *bench_31a
*bench_garden_01a *bench_garden_02a *bench_int_02b *bench_int_03a *bench_int_04a *bench_int_04b *bench_wait_03a *bench_wait_03b *bench_wood_01b
*bench_wood_03a *bikehire_01a *bikerack_01a *bikerack_02a *bikerack_02b *bikerack_03a *bikerack_03b *billboard_pontoon_919_01a
*billboard_pontoon_bombon_01a *billboard_pontoon_pilok_01a *bin_01b *bin_02a *bin_02b *bin_03a *bin_04a *bin_04b *bin_04c *bin_04d *bin_04e *bin_05a
*bin_06a *bin_06b *bin_06c *bin_06d *bin_07a *bin_07b *bin_07c *bin_08a *bin_09a *bin_10a *bin_11a *bin_12a *bin_13a *bin_14a *bin_15a *bin_17a
*bin_18a *bin_18b *bin_18c *bin_21a *bin_22a *bin_23a *bin_24a *bin_26a *bin_26b *bin_27a *bin_31a *bin_33a *bin_36a *bin_41a *bin_42a
*bin_aligator_01a *bin_cigarette_01a *bin_cleaners_01a *bin_fastfood_01a *bin_fastfood_02a *bin_gasstation_01a *bin_int_01a *bin_int_04a *bin_int_05a
*bin_int_06b *bin_paper_03a *bin_paper_04a *bin_paper_04b *bin_recycle_01a *bin_recycle_01b *bin_recycle_03a *bin_recycle_03b *bin_recycle_06b
*bin_shred_01a *binbag_01a *binbag_02a *binbag_03a *binbag_03b *binbag_04a *binbag_05a *binbag_05b *binbag_06a *binbag_07a *bird_taxidermy_06a
*birdbath_01a *bleach_02a *bleach_sanitox_01a *blender_01a *boat_covered_bombora_01a *boat_decoration_01a *boat_row_03a *boat_row_04a *boat_row_05a
*boatlift_01b *boatlift_03a *bollard_01a *bollard_02a *bollard_02b *bollard_02c *bollard_04a *bollard_04b *bollard_05a *bollard_07a *bollard_08a
*bollard_09a *bollard_10a *bollard_11a *bollard_13a *bollard_15a *bollard_17a *bollard_18a *bollard_19a *bollard_20a *bollard_22a
*bollard_cablemarker_01a *bollard_drivein_01b *bollard_flag_01a *bollard_parking_01a *bollard_parking_02a *bollard_wood_01a *bollard_wood_01b
*bollard_wood_02a *bong_01a *bong_01b *bong_02a *boogie_board_01a *boogie_board_stack_01a *book_conspiracy_01a *book_conspiracy_01b
*book_conspiracy_01c *book_design_01b *book_diving_row_01a *book_fiction_01a *book_old_01a *book_travel_01c *books_01a *books_02a *books_03a
*books_04a *books_05a *books_artisan_01a *books_artisan_01b *books_artisan_02b *books_nautical_01a *bottle_gun_powder_02a
*bottle_kombucha_rewilders_01a *bottle_sauce_01a *bottle_soap_dishes_01a *bottle_spray_01a *bottle_spray_02a *bottleopener_01a *bowl_01a *bowl_02a
*bowl_03a *bowl_fruit_01a *bowl_fruit_02a *bowl_nuts_01a *bowl_olives_01a *bowl_stack_01a *bowl_stack_02a *box_cardboard_01a *box_cardboard_01b
*box_cardboard_02a *box_cardboard_03a *box_cardboard_04a *box_cardboard_05a *box_cardboard_06a *box_cardboard_07a *box_cardboard_08a
*box_cardboard_09a *box_cardboard_10a *box_cardboard_10a_mt *box_cardboard_11a *box_cardboard_12a *box_cardboard_13a *box_cardboard_13b
*box_cardboard_13c *box_cardboard_14a *box_cardboard_14b *box_cardboard_16a *box_cardboard_16b *box_cardboard_17a *box_cardboard_18a
*box_cardboard_19a *box_cardboard_20a *box_cardboard_21a *box_cardboard_22a *box_cardboard_citrus_fruit_01a *box_cardboard_firework_empty_02a
*box_cardboard_flat_01a *box_cardboard_flat_02a *box_cardboard_flat_03a *box_cardboard_flat_04a *box_cardboard_fruit_01a *box_cardboard_fruit_02a
*box_cardboard_fruit_pile_01a *box_cardboard_fruit_pile_02a *box_cardboard_fruit_pile_03a *box_cardboard_fruit_pile_04a *box_cardboard_medical_01a
*box_cardboard_medical_02a *box_cardboard_medical_04a *box_cardboard_medical_05a *box_cardboard_medical_06b *box_cardboard_medwaste_01a
*box_cardboard_phat_01a *box_cardboard_pile_01a *box_cardboard_pile_02a *box_cardboard_pile_04a *box_cardboard_pile_05a *box_cardboard_pile_06a
*box_cardboard_pile_06b *box_cardboard_sahara_01a *box_cardboard_sahara_02a *box_cardboard_sahara_02a_carry *box_cardboard_sahara_03a
*box_cardboard_sahara_04a *box_cleaner_mystaspot_01a *box_dvd_01a *box_filing_01a *box_filing_02a *box_filing_03a *box_paper_01a *box_paper_02a
*box_paper_03a *box_polystyrene_pile_01a *box_shoe_slab_01a *box_things_01a *box_trinket_01b *box_trinket_01c *bread_bagels_pinchers_01a
*bread_basket_01a *bread_crate_01a *bread_rack_01a *bread_shelf_01a *bread_shelf_01b *breezeblock_01a *breezeblock_02a *breezeblock_02c
*bubblewrap_01a *bucket_02a *bucket_03a *bucket_04a *bucket_04b *bucket_05a *bucket_chum_01a *bucket_cleaningsup_01a *bucket_food_01a *bucket_food_02a
*bucket_youtool_01a *buoy_decoration_01a *buoy_decoration_03a *buoy_decoration_04a *buoy_decoration_05a *buoy_decoration_06a *buoy_dock_01a
*buoy_dock_01a_norope *buoy_dock_02a *buoy_dock_03a *buoy_hazard_01a *buoy_hazard_01b *busstop_02a *busstop_03a *busstop_04a *butter_mangumdairy_01a
*cabinet_drawers_01a *cabinet_drawers_04a *cabinet_filing_02a *cabinet_filing_02c *cabinet_filing_03a *cabinet_filing_03b *cabinet_filing_04a
*cabinet_filing_04b *cabinet_office_07a *cabinet_prison_02a *cablespool_02a *cablespool_02b *cablespool_03a *cablespool_old_01a *caddy_bar_01a
*caddy_condiment_01a *caddy_condiment_02a *caddy_condiment_03a *caddy_condiment_04a *cage_animal_02a *cage_animal_l_01a *cage_animal_l_02a
*cage_animal_s_01a *cage_animal_s_02a *calculator_01a *calypso_cushion_01a *camera_analog_01a *camera_digital_01a *camera_digital_02a
*camera_digital_04a *camera_video_01a *camping_packed_tent_01a *camping_stove_01a *camping_tent_l_01b *camping_tent_s_01a *candle_03a *candle_04a
*candle_05a *candle_06a *candle_09a *candle_voodoo_01a *candle_voodoo_01b *candle_voodoo_01d *candles_01a *candles_03a *candlestick_02c
*candy_disp_02a *canned_beans_01b *canned_tuna_01a *car_battery_charger_01a *car_cleaning_bottle_01a *car_engine_block_new_01a *car_jack_01a
*car_jack_02a *card_clbfut_florence_dypink_01a *card_cork_larios_silver_01a *card_eduni_fornicator_ltblue_01a *card_hero_flamer_red_01a
*card_hooker_braelynne_gold_01a *card_hooker_kalvyn_reg_01a *card_joh_malena_pink_01a *card_joh_monalisa_gold_01a *card_mana_marcus_reg_01a
*card_mana_taufua_silver_01a *card_narcos_powers_reg_01a *card_narcos_roncevic_reg_01a *card_panic_robinson_reg_01a *card_pene_rodriguez_reg_01a
*card_pound_apa_deepred_01a *card_pound_apa_yellow_01a *card_pound_maivia_silver_01a *card_rtfce_ratster_maroon_01a *card_swing_delgado_reg_01a
*card_swing_velasco_silver_01a *card_tarot_deck_01a *card_tarot_single_01a *card_tarot_single_01c *card_tarot_single_01d *cardindex_01a *cargo_air_01d
*carpark_entry_01a *cart_dock_02a *cart_shopping_01a *cart_shopping_02a *cart_shopping_03a *cart_utility_01a *cat_toy_01a *cctv_camera_01a
*cctv_camera_01b *cctv_camera_02a *cctv_camera_03a *cctv_camera_04a *cctv_camera_04b *cctv_camera_06a *cctv_camera_07a *cctv_camera_07b
*cctv_camera_07c *cctv_camera_08a *cctv_camera_09a *cctv_camera_10a *cctv_camprison_01a *cctv_control_01b *cctv_control_03a *cctv_control_04a
*cctv_monitor_01a *cctv_monitor_03a *cctv_pole_02a *cctv_pole_03a *cctv_pole_03b *cctv_pole_04a *cctv_pole_06a *cd_case_01a *cd_disc_01a
*cd_storage_01a *ceilinglight_01a *ceilinglight_01b *ceilinglight_02a *ceilinglight_02b *ceilinglight_03a *ceilinglight_04a *ceilinglight_05a
*ceilinglight_06a *ceilinglight_07a *ceilinglight_07b *ceilinglight_09a *ceilinglight_09b *ceilinglight_10a *ceilinglight_12a *ceilinglight_13a
*ceilinglight_15a *ceilinglight_16a *ceilinglight_16b *ceilinglight_19a *ceilinglight_19b *ceilinglight_19c *ceilinglight_20a *ceilinglight_21a
*ceilinglight_22a *ceilinglight_25a *ceilinglight_25b *ceilinglight_26a *ceilinglight_30a *cement_bags_01a *cement_bags_01b *cement_bags_01c
*cement_bags_01d *cement_blocks_01a *cement_blocks_01b *cement_blocks_02a *cement_blocks_03a *cement_blocks_04a *cement_mixer_01a *cereal_box_row_01a
*cereal_box_row_01b *cereal_cinnamonsurprise_box_01b *cereal_stack_01a *chainedpadlock_01a *chainsaw_01a *chair_arm_06a *chair_arm_10a *chair_arm_11a
*chair_arm_14a *chair_arm_14a_worn *chair_arm_14b *chair_arm_15a *chair_arm_19a *chair_arm_20a *chair_barber_01a *chair_camping_01a *chair_camping_02a
*chair_canvas_01a *chair_dated_01a *chair_dated_01b *chair_dated_02b *chair_deck_01a *chair_fold_01a *chair_leather_02a *chair_lifeguard_01a
*chair_metal_01a *chair_metal_01b *chair_metal_01c *chair_metal_02a *chair_metal_02b *chair_metal_03a *chair_metal_04a *chair_metal_06a
*chair_metal_08a *chair_metal_09a *chair_metal_09b *chair_metal_11a *chair_metal_12a *chair_metal_13a *chair_metal_15a *chair_metal_15b
*chair_metal_18a *chair_metalpatio_01a *chair_modern_01a *chair_modern_04a *chair_modern_05a *chair_modern_06a *chair_modern_07a *chair_modern_09a
*chair_modern_14a *chair_modern_14b *chair_modern_21a *chair_modern_30a *chair_modern_33a *chair_modern_41a *chair_modern_41b *chair_office_01a
*chair_office_01b *chair_office_03a *chair_office_04a *chair_office_06a *chair_office_07a *chair_office_08a *chair_office_09a *chair_office_sn42_01a
*chair_ornate_01a *chair_ornate_01b *chair_plastic_01a *chair_plastic_01b *chair_plastic_02a *chair_plastic_03a *chair_plastic_03b *chair_plastic_04a
*chair_plastic_04b *chair_plastic_05a *chair_plastic_06a *chair_plastic_06b *chair_plastic_07a *chair_plastic_08a *chair_rocking_01a *chair_stool_01a
*chair_stool_02a *chair_stool_03a *chair_stool_04a *chair_stool_05a *chair_stool_06a *chair_stool_08a *chair_stool_10a *chair_stool_11a
*chair_stool_12a *chair_stool_14a *chair_stool_16a *chair_stool_16b *chair_stool_17a *chair_stool_17b *chair_stool_19a *chair_stool_20a
*chair_stool_22a *chair_stool_23a *chair_stool_24a *chair_stool_35a *chair_stool_37a *chair_stool_38a *chair_stool_42a *chair_stool_44a
*chair_stool_48a *chair_stool_49a *chair_wicker_01a *chair_wicker_01b *chair_wicker_02a *chair_wicker_02b *chair_wicker_02c *chair_wicker_03a
*chair_wicker_04a *chair_wicker_05b *chair_wicker_05c *chair_wicker_06a *chair_wicker_08a *chair_wicker_08b *chair_wicker_09a *chair_wood_01a
*chair_wood_02a *chair_wood_03a *chair_wood_04a *chair_wood_04b *chair_wood_06a *chair_wood_07a *chair_wood_07b *chair_wood_08a *chair_wood_08b
*chair_wood_09a *chair_wood_15b *chair_wood_17a *chair_wood_18a *chair_wood_20a *chair_wood_21a *champagne_bleuterd_bottle_01a
*champagne_bleuterd_bottle_01b *champagne_bleuterd_bottle_01d *champagne_bleuterd_cooler_01a *champagne_bleuterd_cooler_02a
*champagne_bleuterd_cooler_04a *champagne_cooler_01a *champagne_stpompier_bottle_01a *champagne_vespuccio_bottle_01b *charcoal_bbq_fireking_01a
*chargingpoint_01a *chess_01a *chess_pawn_01a *chiller_retail_01a *chiller_retail_03a *chiller_retail_05a *chiller_snacks_01a *chiminea_01a
*chip_n_pin_01a *chopping_board_01a *chopping_board_01b *chopping_board_02a *cigarbox_coriolanus_01a *cigarbox_espinosa_01a *cigarcutter_01a
*cigarette_01a *cigarette_packet_open_01a *cigarettes_no_13_01b *cigarettes_no_13_01c *cigarettes_redwood_01a *cigarettes_redwood_large_01a
*cigarettes_sphynx_01c *cleaner_lit_01a *cleaner_lit_02a *cleaner_lit_03a *cleaner_multi_01a *cleaner_mystaspot_03a *cleaner_row_01a *cleaner_row_01b
*cleaner_row_02b *cleaner_spray_01a *cleaner_spray_sanitox_01b *cleaning_brush_01a *cleaning_trolley_01a *clearancebar_01a *clearancebar_03a
*clearancebar_04a *clipboard_01a *clock_building_sb07_01a *clock_grandfather_01a *clock_wall_01a *clock_wall_01b *clock_wall_ecola_01a
*clothes_bag_01a *clothes_bag_01b *clothes_horse_01a *clutter_bags_hanging_01a *clutter_boxes_01a *clutter_boxes_02a *clutter_boxes_03a
*clutter_boxes_04a *clutter_boxes_05a *clutter_boxes_06a *clutter_boxes_07a *clutter_boxes_08a *clutter_boxes_09a *clutter_boxes_10a
*clutter_boxes_11a *clutter_boxes_14a *clutter_boxes_15a *clutter_boxes_18a *clutter_boxes_19a *clutter_chemicals_01b *clutter_colanders_01a
*clutter_commercial_01a *clutter_commercial_02a *clutter_commercial_02b *clutter_commercial_02c *clutter_commercial_02d *clutter_desk_01a
*clutter_desk_01b *clutter_desk_02a *clutter_desk_04a *clutter_desk_05a *clutter_desk_06a *clutter_desk_07a *clutter_desk_08a *clutter_diving_02a
*clutter_dvdcases_03a *clutter_dvdcases_04a *clutter_dvdcases_05a *clutter_filing_01a *clutter_filing_01b *clutter_filing_02a *clutter_food_02a
*clutter_food_04a *clutter_gloves_14a *clutter_gun_01a *clutter_gun_04a *clutter_gun_06a *clutter_gun_07a *clutter_gun_08a *clutter_paint_01a
*clutter_paper_02a *clutter_paper_03a *clutter_paper_04a *clutter_ropes_hanging_01a *clutter_ropes_hanging_02a *clutter_ropes_hanging_03a
*clutter_storage_02a *clutter_toiletries_12a *clutter_toiletries_13a *clutter_toiletries_14a *clutter_trays_01a *clutter_wall_01a *clutter_wall_02a
*clutter_workshop_06a *clutter_workshop_06b *clutter_workshop_07a *clutter_workshop_08b *clutter_workshop_08c *clutter_workshop_08d
*clutter_workshop_09a *clutter_workshop_09b *clutter_workshop_10d *clutter_workshop_10f *clutter_workshop_10g *clutter_workshop_10h
*clutter_workshop_10i *clutter_workshop_11a *clutter_workshop_12a *clutter_workshop_13a *coaster_bar_01a *coaster_bar_01b *coaster_bar_02a
*coaster_stack_bar_01a *coatrack_01a *coatrack_02a *coconut_01a_broken *code_chainlink_01a *coffee_beanmachine_pack_01a
*coffee_beanmachine_pack_used_01a *coffee_creamlover_bottle_01a *coffee_filter_01a *coffee_filter_02a *coffee_filter_03a *coffee_grinder_01a
*coffee_jug_01a *coffee_machine_02a *coffee_machine_02b *coke_bag_01a *coke_bale_01a *coke_crackpipe_01a *coke_flamingo_01a *coke_mirror_01a
*collect_meteorite_alien_01a *com_auto_coolant_zenith_01a *com_bag_firstaid_01a *com_cash_clip_pocket_01a *com_cash_clip_pocket_01b
*com_cash_envelope_pocket_01a *com_cash_pile_pocket_01a *com_cash_pile_pocket_01b *com_cash_pile_pocket_01d *com_cash_pile_pocket_01f
*com_cash_pile_pocket_02a *com_cash_pile_used_01a *com_cash_pile_used_02a *com_cash_pile_used_03a *com_cash_pile_used_04a *com_cash_roll_pocket_01a
*com_drugs_coke_bagged_01a *com_drugs_coke_bagged_01b *com_drugs_coke_bagged_mymy_01a *com_drugs_mushrooms_bagged_01a *com_drugs_pharma_bagged_01a
*com_drugs_weed_bagged_01a *com_gun_oil_01a *com_pills_bottle_02a *comic_impotentrage_01a *compost_01b *compressor_01a *compressor_02a *compressor_03a
*con_bag_player_duffle_01a *con_bag_player_fish_cooler_01a *con_bag_player_grocery_01a *con_bag_player_rucksack_01a *con_bag_player_shopping_01a
*con_bag_player_store_01b *con_bowl_fruit_01a *con_container_02a *con_crate_container_01a *con_crate_pallet_01a *con_firstaid_01a *con_firstaid_03a
*con_railings_01a *con_railings_01b *con_railings_01c *con_railings_03d *concrete_slabs_01a *condom_pack_01a *condom_pack_01b *construction_bag_01a
*construction_bag_02a *construction_bag_03a *construction_bag_04a *construction_chute_01a *construction_flag_01a *construction_lift_01a
*construction_lift_tower_01a *construction_lift_tower_02a *construction_sacks_01a *construction_sacks_01b *container_01a *container_01c *container_01d
*container_02a *container_02b *container_02d *container_03a *container_03b *container_03c *container_25l_01a *container_ammonia_01a
*container_bilgeco_01a *container_boxtrax_01a *container_drainunblock_01a *container_jetsam_01a *container_landocorp_01a *container_mutandis_crate_01a
*container_navitrak_01a *container_paintstripper_01a *container_sulfuricacid_01a *container_tank_01a *container_tank_02a *container_tank_03a
*conv_crisp_shelf_01a *conv_crisps_rack_01a *conv_food_tin_row_01b *conv_food_tin_row_01c *conv_fridge_01c *conv_fridge_02a *conv_gel_01a
*conv_gel_02a *conv_jar_32oz_pack_01a *conv_noodle_row_01b *conv_shampoo_01a *conv_shampoo_02a *conv_shampoo_03a *conv_shampoo_04a *conv_shelf_ind_01c
*coolbox_01a *coolbox_01b *coolbox_02a *coolbox_02b *coolbox_03a *coolbox_04a *coolbox_04b *coolbox_04c *coolbox_05a *coolbox_06a
*coolbox_raptorade_01a *copier_01a *counter_cafe_02a *counter_candy_01a *counter_food_hot_02a *counter_gun_display_01a *counter_gun_display_01c
*counter_gun_display_01d *counter_gun_display_02a *counter_gun_display_03a *counter_retail_08a *counter_retail_08b *counter_retail_12b
*counter_retail_18a *counter_retail_18c *counter_retail_18d *covered_sedan_gen_01a *covered_sedan_gen_02a *crack_ingredient_01a *crane_dock_02b
*crane_dock_03a *crane_lift_01a *crane_port_02c_script *crane_port_02e *crane_port_02i *crane_port_02j *crane_tower_base_01a *crane_tower_base_02a
*crane_tower_boom_01a *crane_tower_collar_01a *crane_tower_section_01a *crane_tower_section_02a *crate_beer_barracho_01a *crate_beer_barracho_01b
*crate_beer_logger_01a *crate_beer_logger_01b *crate_beer_patriot_01a *crate_beer_patriot_01b *crate_beer_pisswasser_01a *crate_beer_pisswasser_01b
*crate_hangers_01a *crate_metal_01a *crate_plastic_01a *crate_plastic_01a_lid *crate_plastic_01b *crate_plastic_01c *crate_plastic_02a
*crate_plastic_02b *crate_plastic_02c *crate_plastic_02d *crate_plastic_03a *crate_plastic_03b *crate_plastic_03c *crate_plastic_03d
*crate_plastic_03e *crate_plastic_03f *crate_plastic_04a *crate_plastic_05a *crate_plastic_06a *crate_plastic_06b *crate_plastic_06c
*crate_plastic_07a *crate_plastic_07b *crate_plastic_08a *crate_plastic_09a *crate_plastic_10a *crate_plastic_11a *crate_plastic_golf_01a
*crate_plastic_vinyl_01a *crate_water_01a *crate_wood_01a *crate_wood_01b *crate_wood_02a *crate_wood_03a *crate_wood_04a *crate_wood_04b
*crate_wood_05a *crate_wood_06a *crate_wood_07a *crate_wood_08a *crate_wood_09a *crate_wood_10a *crate_wood_11a *crate_wood_12a *crate_wood_12b
*crate_wood_13a *crate_wood_14b *crate_wood_15a *crate_wood_16a *crate_wood_17a *crate_wood_18a *crate_wood_18b *crate_wood_vintage_01a
*crate_wood_vintage_01b *crisp_row_01a *crisp_row_01b *cs_bottle_champagne_01a *cs_construction_lift_01a_anim *cs_foodbag_01a *cs_rag_cleaning_01a
*cs_tanningoil_bombon_retro_01a *cup_coffee_01a *cup_coffee_01b *cup_coffee_01c *cup_coffee_01d *cup_coffee_01e *cup_coffee_01f *cup_espresso_01e
*cup_espresso_01f *cup_flags_01a *cup_mug_01a *cup_mug_02a *cup_mug_alien_01a *cup_mug_hollowearth_01a *cup_mug_leonida_01a *cup_mug_stack_01a
*cup_mug_sugarfish_01a *cup_mug_sunriserv_01a *cup_mug_usflag_01a *cup_mug_webite_01a *cup_paper_01a *cup_paper_01b *cup_paper_ecola_01a
*cup_paper_sprunk_01a *cup_paper_stack_01a *cup_paper_stack_01b *cup_polystyrene_01a *cup_polystyrene_stack_01a *cup_stand_01a *cup_travel_01a
*curtain_ds08_apt_01a *cushion_02a *cushion_02b *cushion_03a *cushion_03b *cushion_04a *cushion_05a *cutlery_can_01a *cutlery_teaspoon_01a
*cutlery_tray_02a *cutoffsaw_01a *decor_bowl_shells_01a *defibrillator_01a *defibrillator_02a *desk_metal_01a *desk_office_04b *desk_office_10a
*desk_office_10c *desk_office_12a *deskflag_nation_us_01a *desktop_bobble_01a *desktop_holder_01a *desktop_holder_02a *dishrack_01b
*dispenser_juice_01a *dispenser_straws_01a *display_bank_01a *display_car_parts_01c *display_dvd_02a *display_dvd_03a *display_food_01c
*display_gun_acc_05a *display_jeweller_01f *display_jeweller_01k *display_tobacco_01a *display_tobacco_01b *dj_desk_01a *dj_light_01a
*dock_chaintyre_01a *dock_dieseldelivery_01a *dock_electricbox_01a *dock_electricbox_02a *dock_electricbox_03a *dock_fender_01b *dock_ropefloat_01a
*dock_ropetyre_02a *dock_ropetyre_03a *dog_bag_poop_01a *dog_bag_poop_tied_01a *dog_bed_01a *dog_bowl_01a *dog_toy_02a *dog_toy_04a *doghouse_01a
*door_bunker_01a_r *door_com_01a_l *door_com_01a_r *door_com_02a_l *door_com_02a_r *door_com_03a_l *door_com_03a_r *door_com_03b_l *door_com_03b_r
*door_com_03e_l *door_com_03f_l *door_com_03f_r *door_com_04a_l *door_com_04a_r *door_com_05a_r *door_com_06a_l *door_com_06a_nrrw_r *door_com_06a_r
*door_com_06c_l *door_com_06c_r *door_com_06d_l *door_com_06d_r *door_com_07a_nrrw_l *door_com_07a_nrrw_r *door_com_09a_l *door_com_18a_l
*door_com_18a_r *door_com_19a_l *door_com_19a_nrrw_l *door_com_19a_nrrw_r *door_com_23a_l *door_com_23a_r *door_com_26a_r *door_com_sliding_01a_l
*door_com_sliding_01a_r *door_comind_01a_l *door_comind_01a_r *door_comind_02a_l *door_comind_02a_r *door_comind_03a_nrrw_l *door_comind_03a_nrrw_r
*door_comind_04a_l *door_comind_04a_r *door_comind_05a_l *door_comind_05a_r *door_comind_06a_l *door_comind_06a_r *door_comind_07a_l
*door_comind_07a_r *door_comind_09a_l *door_comind_09a_r *door_comind_10a_l *door_comind_10a_r *door_comind_10b_r *door_comind_11a_l
*door_comind_11a_r *door_construction_01a_l *door_container_01a_l *door_container_01a_r *door_defenderlock_01a *door_dn_14_01a_l *door_dn_14_01a_r
*door_dn_14_01b_r *door_dn_20_01a_l *door_dn_20_01a_r *door_ds13_01a_l *door_ds13_01a_r *door_dumpster_fence_02a_l *door_dumpster_fence_02a_post
*door_dumpster_fence_02a_r *door_dumpster_fence_post *door_fastfood_02a_l *door_fastfood_02a_r *door_fastfood_03a_r *door_fleeca_01a_l
*door_gar_03a_3m5x3m5x4m5 *door_gar_03a_3m5x3mx4m5 *door_gar_03a_6mx2m6x4m5 *door_gar_03a_7mx3mx3m6 *door_gasstation_02a_l *door_gasstation_02a_r
*door_hangar_03a_l *door_hangar_04a_l *door_hangar_04a_r *door_houseboat_01a_r *door_ind_01a_16m3x5m9x7m5 *door_ind_01a_5mx3m5x4m
*door_int_hsb_bathroom_01a *door_jason_slidingrear_01a *door_jason_slidingrear_01a_frame *door_ky35_01a_l *door_ky35_01a_r *door_nb_nrb_01_shop_04_r
*door_nm01_01a_l *door_podiumsports_01a_l *door_podiumsports_01a_r *door_res_01a_l *door_res_01a_r *door_res_03b_r *door_res_04a_l *door_res_04a_r
*door_res_07a_l *door_res_07a_r *door_res_08a_l *door_res_08a_r *door_res_11a_l *door_res_11a_r *door_res_16a_l *door_res_16a_r
*door_res_hangar_01a_16m5x5m *door_res_hangar_01a_16m6x10m *door_res_sliding_03a_l *door_roller_01a_2mx2m7xm5 *door_roller_02a_10mx6m5xm5
*door_roller_02a_2mx2m7xm5 *door_roller_02a_3m5x3m5xm5 *door_roller_02a_3m5x3mxm5 *door_roller_02a_3m5x4mxm5 *door_roller_02a_3mx2m7xm5
*door_roller_02a_3mx2m7xm5_pl *door_roller_02a_3mx3m5xm5 *door_roller_02a_3mx3mxm5 *door_roller_02a_4m5x4mxm5 *door_roller_02a_5mx3m5xm5
*door_roller_02a_5mx3m5xm5_pns *door_roller_02a_5mx4mxm5 *door_roller_02a_5mx4mxm5_pns *door_roller_03a_3m5x3m5xm5 *door_roller_07a_5mx3m5xm5
*door_roller_08a_4mx4mxm5 *door_roller_09a_7m5x5m5xm5 *door_rollerswitch_01a *door_secrethatch_01a_l *door_secrethatch_01a_r *door_shop_secure_01a_l
*door_toilet_men_01b_r *door_toilet_women_01b_r *door_tr_abi_18_hangar_01a_l *door_tr_abi_18_hangar_01a_r *door_tr_mari_hangar_01a_l
*door_tr_mari_hangar_01a_r *door_tr_mari_hangar_02a_l *door_tr_mari_hangar_02a_r *door_trailer_truck_01a_l *door_unclejackliquor_01a_l
*door_unclejackliquor_01a_r *door_vicecityhospital_01a_l *door_vicecityhospital_01a_r *drawer_plastic_02a *drawer_plastic_04a *drawers_mini_02a
*drawers_unit_01a *drawers_unit_01c *drawers_unit_01h *dream_catcher_01a *drink_champagne_01a *drink_cocktail_01a *drink_cocktail_01b
*drink_cocktail_02a *drink_cocktail_02b *drink_cocktail_03a *drink_cocktail_03b *drink_cocktail_03c *drink_cocktail_03d *drink_cocktail_rosita_01a
*drink_coffee_01a *drink_coffee_02a *drink_coffee_02c *drink_coffee_03a *drink_coffee_stack_01a *drink_display_bigchug_01a *drink_smoothie_01a
*drink_soda_03a *drink_soda_bigchug_02a *drink_soda_cy_01a *drink_soda_pw_01a *drink_whiskey_01a *drink_wine_01a *drinkable_ecola_can_02a_open
*drinkable_pinday_bottle_01a_open *drinkable_soda_pdiablo_cup_01a *drinks_dispenser_01a *drinks_dispenser_02a *drinks_dispenser_04a
*drinks_dispenser_247_01a *drinks_tray_01a *drinks_trolley_01a *drivethrough_intercom_01a *drug_bag_empty_01a *drum_kit_01a *drum_stick_01a
*drydock_hoses_01a *dryer_01a *drying_rack_01a *drywall_stack_01a *drywall_stack_01b *dsp_basketball_01a *duct_coil_01a *dumbbell_01a *dumbbell_01b
*dumbbell_01c *dumbbell_01d *dumbbell_01e *dumbbell_01g *dumbbell_01h *dumbbell_01i *dumbbell_01j *dumbbell_01k *dumbbell_01m *dumbbell_01n
*dumpster_01a *dumpster_01c *dumpster_02a *dumpster_02a_graffiti *dumpster_02b *dumpster_02b_anim *dumpster_02c *dumpster_02d *dumpster_02e
*dumpster_03a *dumpster_06a *dumpster_07b *dumpster_biohazard_01a *dumpster_fence_02a *dumpster_l_01a *dumpster_l_01b *dumpster_l_02a *dumpster_l_02b
*dumpster_l_03a *dumpster_l_03b *dumpster_l_04a *dumpster_l_04b *dumpster_l_06a *dumpster_plastic_01a *dumpster_plastic_01c *dumpster_plastic_02a
*dumpster_plastic_02b *dumpster_plastic_laundry_01a *dumpster_scrap_01a *dumpster_scrap_01b *dumpster_scrap_02b *dust_mask_01a *eat_sandwich_sub_01a
*electricbox_01a *electricbox_01b *electricbox_02a *electricbox_03a *electricbox_03b *electricbox_03c *electricbox_03d *electricbox_04a
*electricbox_06a *electricbox_07a *electricbox_08a *electricbox_09a *electricbox_10a *electricbox_11a *electricbox_12a *electricbox_13a
*electricbox_14a *electricbox_17a *electricbox_18a *electricbox_19a *electricbox_20a *electricbox_20b *electricbox_21a *electricbox_22a
*electricbox_22b *electricbox_23a *electricbox_24a *electricbox_24b *electricbox_24c *electricbox_24d *electricbox_24f *electricbox_24g
*electricbox_24h *electricbox_24i *electricbox_25a *electricbox_25b *electricbox_25c *electricbox_29b *electricbox_30a *electricbox_33a
*electricbox_34a *electricbox_34b *electricbox_35a *electricbox_36a *electricbox_38a *electricbox_39a *electricbox_40a *electricbox_41a
*electricbox_42a *electricbox_44a *electricbox_45a *electricbox_47a *electricbox_49a *electricbox_50a *electricbox_51a *elevator_car_bk04_01a
*elevator_car_functional_01a *elevator_door_tape_01a *emergency_stop_01a *empty_container_01a *energy_berserker_can_01a *energy_berserker_can_01b
*energy_blackdragon_can_01a *energy_blackdragon_can_01b *energy_junkenergy_can_01a *energy_junkenergy_can_01b *engine_hoist_01a *envelope_01a
*equipment_diving_01a *equipment_para_box_01a *equipment_pool_01a *escalator_5m_a *evac_chair_01a *excon_bonnieclyde_hatch_01a *excon_coffin_01a
*excon_halloween_skull_xl_01a *excon_hotdog_01a *excon_phone_01a *excon_photo_puzzbwpb_01a *excon_small_peachsign_01a *excon_watch_crowex_01a
*excon_wt_mystery_log_book_03a *exercise_bike_01a *exitlight_01a *extinguisher_01a *extinguisher_01b *extinguisher_02a *extinguisher_04a
*extinguisher_box_01a *extinguisher_box_02a *extinguisher_box_03a *extinguisher_box_04a *extinguisher_box_04b *extinguisher_wall_01a
*extinguisher_wall_01b *fairylight_01d *fairylight_cap_01a *fairylight_cap_02a *fan_03a *fan_ceiling_01a *fan_ceiling_04a *fan_ceiling_08a
*fan_ceiling_08c *fan_ceiling_11a *fan_desk_02a *fan_floor_01a *fan_misting_01a *fan_stand_01a *fan_stand_01b *fan_tower_01a *fan_wall_01a
*fan_wall_03a *farm_horsefeeder_01a *farm_pallet_stackedpots_01b *farm_sprinkler_02b *farm_sprinkler_04a *farm_tarp_rolled_01a *farm_trough_01a
*farm_trough_01b *feedbag_01a *feedbag_01c *feedbag_01d *feedbag_01e *feedbag_sacks_01a *feedbag_sacks_01c *fence_bamboo_01a *fence_bamboo_01b
*fence_cage_01a *fence_chainlink_01b_nc *fence_chainlink_01c_nc *fence_chainlink_01d_nc *fence_chainlink_01e *fence_chainlink_01g
*fence_chainlink_01g_nc *fence_chainlink_01h *fence_chainlink_01i *fence_chainlink_01i_nc *fence_chainlink_02a *fence_chainlink_02b
*fence_chainlink_02c *fence_chainlink_02f *fence_chainlink_02g *fence_chainlink_02k_nc *fence_chainlink_03b *fence_chainlink_03pole
*fence_chainlink_07a *fence_chainlink_07b *fence_chainlink_07c *fence_chainlink_07d *fence_chainlink_07e *fence_chainlink_07g *fence_chainlink_08a
*fence_chainlink_08b *fence_chainlink_08c *fence_chainlink_08f *fence_chainlink_08g *fence_chainlink_08h *fence_chainlink_08i *fence_chainlink_08j
*fence_chainlink_08k *fence_chainlink_08l *fence_metal_corg_01a *fence_metal_corg_01d *fence_metal_corg_02a *fence_metal_corg_02b
*fence_metal_mesh_01a *fence_metal_mesh_01b *fence_metal_mesh_01c *fence_rail_01a *fence_rail_02a *fence_rail_02b *fence_rail_02c *fence_rail_04a
*fence_rail_04b *fence_rail_04c *fence_rail_07a *fence_rail_07b *fence_rail_07c *fence_rail_09a *fence_rail_09b *fence_rail_10a *fence_rail_10b
*fence_rail_10c *fence_rail_gate_02a *fence_rail_gate_02a_frame *fence_rail_gate_03a_post *fence_wire_02a *fence_wire_02b *fence_wire_11a
*fence_wire_11b *fence_wire_netting_01a *fence_wire_netting_02b *fence_wire_netting_03a *fence_wire_netting_03b *fence_wire_netting_03d
*fence_wire_security_01a *fence_wire_tarp_01a *fence_wire_tarp_01b *fence_wire_tarp_02a *fence_wire_tarp_02b *fence_wire_tarp_02d *fence_wire_veg_01a
*fence_wire_veg_01b *fence_wire_veg_01c *fence_wire_veg_01d *fence_wire_veg_02b *fence_wood_01a *fence_wood_01b *fence_wood_02a *fence_wood_02b
*fence_wood_02c *fence_wood_06a *fence_wood_06b *fence_wood_06c *fence_wood_13a *fence_wood_13b *fence_wood_board_01a *fence_wood_board_02b
*fence_wood_construction_01a *fence_wood_log_02a *fence_wood_log_03b *fence_wood_res_03a *fence_wood_res_03b *fence_wood_res_03c *fence_wood_res_04a
*fence_wood_res_04b *fence_wood_res_04d *fence_wood_res_04e *fence_wood_res_11a *fence_woodlattice_02a *fence_woodlattice_02b *fence_woodlattice_02c
*fencetech_chainlink_01_1m *fencetech_chainlink_01_3m *fencetech_chainlink_01_3m_d2 *fencetech_chainlink_01_post *fencetech_chainlink_04_0m5_nc
*fencetech_chainlink_04_2m_nc *fencetech_chainlink_04_3m_nc *fencetech_chainlink_04_3m_nc_opt *fencetech_chainlink_04_post_nc
*fencetech_chainlink_05_1m *fencetech_chainlink_05_2m *fencetech_chainlink_05_3m *fencetech_chainlink_05_5m *fencetech_chainlink_05_post
*fencetech_chainlink_07_0m5 *fencetech_chainlink_07_2m_d1 *fencetech_chainlink_07_2m_opt *fencetech_chainlink_07_pole *fencetech_metal_mesh_01_0m5
*fencetech_metal_mesh_01_2m *fencetech_metal_mesh_01_post *fencetech_raceway_01_2m *fencetech_raceway_01_3m *fencetech_raceway_01_4m
*fencetech_raceway_01_4m_opt *fencetech_raceway_01_post *fencetech_rail_01_0m5 *fencetech_rail_02_0m5 *fencetech_rail_02_1m *fencetech_rail_02_post
*fencetech_rail_07_0m5 *fencetech_rail_07_2m *fencetech_rail_07_post *fencetech_rail_09_post *fencetech_rail_10_1m *fencetech_rail_10_3m
*fencetech_rail_10_post *fencetech_wire_02_0m5 *fencetech_wire_02_1m *fencetech_wire_02_2m *fencetech_wire_02_3m *fencetech_wire_02_3m_d1
*fencetech_wire_02_3m_d2 *fencetech_wire_02_3m_opt *fencetech_wire_02_post *fencetech_wire_sec_01_1m_nc *fencetech_wire_sec_01_2m_nc
*fencetech_wire_sec_01_3m_d1 *fencetech_wire_sec_01_3m_nc *fencetech_wire_sec_01_3m_nc_opt *fencetech_wire_sec_01_post_nc
*fencetech_wire_security_01_1m *fencetech_wire_security_01_2m *fencetech_wire_security_01_3m *fencetech_wire_security_01_post
*fencetech_wire_tarp_02_1m *fencetech_wire_tarp_02_3m *fencetech_wire_tarp_02_post *fencetech_wood_11_1m *fencetech_wood_11_2m *fencetech_wood_11_3m
*fencetech_wood_11_3m_d1 *fencetech_wood_11_3m_d2 *fencetech_wood_11_plank *fencetech_wood_11_post *fencetech_wood_12_1m *fencetech_wood_12_2m
*fencetech_wood_12_3m *fencetech_wood_12_post *fencetech_wood_18_1m *fencetech_wood_18_3m *fencetech_wood_18_post *fencetech_wood_beach_01_1m
*fencetech_wood_beach_01_2m *fencetech_wood_beach_01_2m_d1 *fencetech_wood_beach_01_2m_d2 *fencetech_wood_beach_01_post *fencetech_wood_farm_01_0m5
*fencetech_wood_farm_01_2m *fencetech_wood_farm_01_3m *fencetech_wood_farm_01_3m_d1 *fencetech_wood_farm_01_3m_d2 *fencetech_wood_farm_01_post
*fencetech_wood_log_04_3m *fencetech_wood_log_04_post *fencetech_wood_res_01_1m *fencetech_wood_res_01_2m *fencetech_wood_res_01_post *fender_dock_01a
*fender_dock_02a *fender_dock_03a *festoonlight_01b *festoonlight_01c *festoonlight_01d *fin_diving_01a *fin_diving_02a *fire_alarm_ceiling_01a
*fire_alarm_ceiling_02a *fire_alarm_switch_01a *fire_alarm_switch_02a *fire_alarm_wall_01a *fire_alarm_wall_02a *fire_alarm_wall_03a
*fire_exting_sign_01a *fire_hose_01a *fire_hose_02a *fire_suppress_cage_01a *firehydrant_01a *firehydrant_02a *firepit_03a *firepit_06a
*firewood_pile_01a *fish_rod_display_01a *fishing_box_tackle_01a *fishing_bucket_01a *fishing_buoys_01a *fishing_buoys_02a *fishing_buoys_02b
*fishing_net_01a *fishing_tacklebox_01a *fishingnet_crate_01a *fishingnet_crate_02a *fishingnet_pile_01a *flag_diver_down_fix_02a
*flag_feather_bodypaint_01a *flag_feather_boone_speedway_01a *flag_feather_caprijackals_01a *flag_feather_cart_hire_01a *flag_feather_flag_usa_01a
*flag_feather_food_01a *flag_feather_grotti_01a *flag_feather_jackal_01a *flag_feather_kinetline_01a *flag_feather_open_01a *flag_feather_repair_01a
*flag_feather_sale_01a *flag_feather_sentinel_01a *flag_feather_southernrc_01a *flag_feather_topfun_01a *flag_henshaw_fix_01a *flag_henshaw_fix_01b
*flag_kowaachobee_02a *flag_leonida_state_seal_01a *flag_leonida_state_seal_fix_01a *flag_mail_us_02a *flag_nads_fix_02a *flag_nation_bahamas_03a
*flag_nation_brazil_01a *flag_nation_canada_01a *flag_nation_canada_02a *flag_nation_colombia_02a *flag_nation_cuba_fix_01a *flag_nation_dominican_02a
*flag_nation_eu_01a *flag_nation_france_01a *flag_nation_france_02a *flag_nation_german_01a *flag_nation_honduras_01a *flag_nation_ireland_01a
*flag_nation_italy_01a *flag_nation_mexico_01a *flag_nation_panama_01a *flag_nation_uk_01a *flag_nation_uk_02a *flag_nation_us_01a *flag_nation_us_02a
*flag_nation_us_02b *flag_nation_us_03a *flag_nation_us_fix_01a *flag_nation_us_fix_02a *flag_nation_us_fix_03a *flag_np_preservation_02a
*flag_port_gellhorn_seal_01a *flag_shoreline_market_01a *flag_vice_city_seal_01a *flag_vice_dale_county_01a *flagpole_01a *flagpole_02a *flagpole_03a
*flagpole_05b *flagpole_06a *flagpole_hotel_01a *flagpole_race_tri_2m_01b *flagpole_wall_leonida_state_01a *flagpole_wall_mexico_01a
*flagpole_wall_us_01a *flamingo_drink_float_01a *flask_milk_01a *flightcase_01a *flightcase_01b *flightcase_01c *flipflop_rack_01a *floodlight_01b
*floorlight_01a *floorlight_01b *floorlight_02a *floorlight_03a *floorlight_03b *floorlight_04a *floorlight_04b *floorlight_patio_01a *flour_pack_01a
*folder_01a *folder_stack_01a *folder_stack_02a *folder_stack_03a *folder_stack_04a *folder_stack_04b *food_bag_cy_01a *food_bag_l_01a *food_bag_m_01b
*food_bag_mb_01a *food_box_01a *food_box_cy_01a *food_box_pizza_01a *food_bucket_chicken_01b *food_bun_bottom_01a *food_bun_bottom_02b
*food_burger_01a *food_burger_meal_01a *food_condiments_01a *food_condiments_02a *food_crisp_pile_01a *food_croissant_01a
*food_discarded_mb_burger_01a *food_discarded_pizza_01a *food_fries_bs_01a *food_fries_bs_01b *food_hashbrown_01a *food_hotdog_01b *food_lettuce_01a
*food_noodle_01a *food_tray_01a *food_tray_01b *football_helmet_01a *football_mini_01a *freezer_ducting_01a *freezer_ducting_01b *freezer_ducting_01c
*freezer_unit_02a *fridge_01a *fridge_01c *fridge_01d *fridge_02a *fridge_chest_01a *fridge_half_01a *fridge_half_01b *fuel_can_01a *fuse_box_01a
*game_controller_01a *garden_flag_01a *garden_flower_01b *garden_hose_01a *garden_hose_02a *garden_hose_03a *garden_jet_fountain_01a *garden_light_01a
*garden_light_03a *garden_light_04a *garden_ornament_bird_02a *garden_ornament_bird_04a *garden_ornament_flamingo_01a *garden_ornament_flamingo_02a
*garden_ornament_insect_01a *garden_ornament_mushroom_01a *garden_ornament_mushroom_02a *garden_ornament_seahorse_01a *garden_ornament_windmill_01a
*garden_shelves_01a *garden_sprinkler_01a *garden_sprinkler_02a *garden_sprinkler_03a *garden_sprinkler_03b *garden_tap_01b *garden_tap_02a
*garden_zapper_01a *gas_prices_ltd_01d *gasmeter_01a *gate_chainlink_01a_hinge *gate_chainlink_01a_l *gate_chainlink_03a_l *gate_chainlink_03a_r
*gate_chainlink_06a_l *gate_chainlink_06a_r *gate_chainlink_07a_r *gate_comms_01a *gate_compound_02a *gate_compound_02b_l *gate_compound_02b_post
*gate_compound_02b_r *gate_dn_06_01b *gate_farm_01c_post *gate_farm_04a *gate_fence_wire_02a *gate_fence_wire_03a_l *gate_fence_wire_03a_post
*gate_fence_wire_03a_r *gate_fencechainlink_01d *gate_fencechainlink_01d_post *gate_fencechainlink_01e *gate_fencechainlink_02a
*gate_fencechainlink_02a_post *gate_fencechainlink_04a *gate_fencechainlink_04a_frame *gate_fencechainlink_06a *gate_fencechainlink_06a_nc
*gate_fencechainlink_06a_pi_nc *gate_fencechainlink_06b *gate_fencechainlink_06c *gate_fencechainlink_06post *gate_fencechainlink_07a
*gate_fencechainlink_07a_post *gate_fencechainlink_10_post *gate_fencechainlink_10b *gate_fencerail_09a_post *gate_fencewire_01_post
*gate_fencewire_01a *gate_fencewire_01b_frame *gate_fencewire_01c *gate_fencewire_01d_frame *gate_fencewire_01d_l *gate_fencewire_01d_r
*gate_fencewood_04a *gate_fencewood_04a_post *gate_fencewood_05a_post *gate_fencewood_18a *gate_fencewood_18a_post *gate_fencewood_res_01a
*gate_fencewood_res_02a *gate_heavy_tw10_01a_frame *gate_hydraulichanger_01a *gate_military_01a *gate_motel_01a *gate_nuclearpowerstation_01a
*gate_park_02a_post *gate_prison_03a *gate_res_01a_l *gate_res_01a_post *gate_res_01a_r *gate_res_02a_l *gate_res_02a_r *gate_res_04d_r
*gate_res_06a_l *gate_res_06a_r *gate_res_17a *gate_res_18a *gate_res_21b_l *gate_res_21b_r *gate_res_25a_l *gate_res_25a_r *gate_res_26a_l
*gate_res_26a_r *gate_res_27c *gate_res_27c_hinge *gate_res_31b_r *gate_res_35a_l *gate_res_42a *gate_res_42b *gate_res_46a *gate_res_51a
*gate_res_55a_l *gate_res_55a_r *gate_res_59a *gate_retail_04b *gate_security_04a *gate_security_04a_frame *gate_security_05a_hinge *gate_security_06a
*gate_security_06a_hinge *gate_substation_01a_r *gate_tennis_01a_l *gate_tw2_20_01a *gate_tw2_pi_01a_nc *gate_yard_03a_l *gate_yard_03a_post
*gazebo_01a *gazebo_02a *gazebo_frame_01a *generator_01a *generic_container_01a *gin_hudsons_bottle_01f *gin_windsor_bottle_01c *girder_01a
*girder_01b *glass_01a *glass_01b *glass_01c *glass_02a *glass_03a *glass_03b *glass_04a *glass_champagne_01a *glass_champagne_01b_orng
*glass_cocktail_01a *glass_cocktail_01b *glass_shot_01a *glass_stack_01a *glass_stack_02a *glass_stack_03a *glass_stack_04a *glass_wine_01a
*glass_wine_01b *glassstillage_01a *glassstillage_01b *globe_01a *gloves_latex_01a *gloves_latex_01b *gnome_01a *gnome_02a *gnome_03a *golf_bag_01a
*golf_bag_01b *golf_ball_01a *golf_flag_01a *golf_tee_sign_01a *grasper_animal_01a *grill_sandwich_01a *grocery_baked_01a *grocery_cakes_row_01a
*grocery_chips_display_01a *grocery_chips_display_02a *grocery_chips_display_02b *grocery_oliveoil_01a *grocery_row_01a *grocery_row_2m_01a
*grocery_row_sandwich_01a *grocery_row_sodabottle_01a *grocery_soda_display_01a *grocery_soda_pack_01a *grocery_soda_pack_03a *groundpipe_01a
*groundpipe_02a *guitar_amp_02a *guitar_case_01a *guitar_electric_01a *guitar_electric_02a *gumball_01a *gumball_02a *gun_bag_pile_01a *gun_boxed_02a
*gun_boxed_02b *guncase_01a *guncase_02a *guncase_03a *guncase_06a *guncase_07a *gunstore_wall_target_01a *gunstore_wall_target_01b *gurney_01a
*gym_cable_machine_01a *gym_fly_machine_01a *gym_mat_01a *gym_rack_hooks_01a *gym_rack_power_01a *gym_treadmill_01a *gym_vending_machine_01a
*hanging_chain_02a *hanging_chain_03a *hanging_chain_04a *hardcase_pistol_01a *hardhat_01a *hat_sport_01a *haybale_01a *haybale_02a
*haybale_seating_01a *haybale_seating_02a *haybale_seating_03a *haybale_stack_01a *headphones_01a *headphones_pro_01a *hedge_trimmer_01a
*helmet_welding_01a *homeless_cart_02a *homeless_tent_01a *homeless_tent_02a *homeless_tent_03a *homeless_tent_04a *homeless_tent_04b
*homeless_tent_05a *homeless_tent_06b *horse_obstacle_01b *horse_pole_01a *hose_stand_01 *hotel_fridge_01a *hotel_leaflets_01a *hotel_tray_01a
*hotel_tray_01b *house_wallart_03a *house_wallart_03b *house_wallart_06b *house_wallart_07c *house_wallart_10b *house_wallart_11b *house_wallart_13a
*house_wallart_15a *house_wallart_17a *house_wallart_18a *house_wallart_19a *ice_bucket_01a *ice_cooler_01a *icebox_01a *icecream_pot_cherrypopper_02b
*impactbarrier_04a *ind_light_02b *ind_light_03a *ind_light_03b *ind_light_03c *ind_light_04a *ind_light_05a *ind_light_07b *ind_light_08a
*inflatable_01a *inflatable_alligator_01a *inflatable_billboard_01a *inflatable_dinghy_01a *inflatable_flamingo_01a *inflatable_flamingo_01b
*inflatable_floatie_01a *inflatable_lilo_01a *inflatable_turtle_01a *inflatable_weiner_01a *insulation_roll_01a *int_clutter_mat_05a
*int_shelf_filler_01a *int_storage_shelf_01a *int_storage_shelf_01b *int_storage_shelf_01c *intercom_01a *intercom_02a *isopropyl_container_01a
*jar_16oz_row_03a *jar_16oz_row_2m_a *jar_food_01b *jar_food_02a *jar_food_04a *jar_food_04b *jar_herb_02a *jar_kombucha_rewilders_01a *jerrycan_01a
*jewel_bust_01a *jewel_bust_01b *jewel_bust_01c *jewel_bust_02a *jewel_bust_02b *jewel_earring_01b *jewel_mirror_01a *jewel_mug_01a
*jewel_necklace_02a *jewel_watch_01b *jewel_watch_02a *joint_01a *jug_ceramic_01a *jug_water_01a *juice_bottle_popple_01a *juice_carton_juiceloose_01b
*juice_carton_tuckers_01a *juice_jug_tuckers_01a *juice_pack_01a *juice_pack_02a *juice_pack_03a *juice_row_01a *juice_row_02a *jumprope_01a
*kayak_paddle_01a *kayak_paddle_01b *keg_01a *keg_01b *kettle_01a *keypad_01a *keypad_02a *kiosk_cigar_box_01a *kiosk_cigar_box_01b
*kiosk_cigar_box_01c *kitchen_roll_01a *kitchen_roll_01b *kitchen_roll_02a *kitchroll_multi_01a *kitchroll_multi_01b *knife_block_01a *knife_chef_01a
*knife_cleaver_01a *knife_fillet_anim_01a *knife_vegetable_01a *lamp_candle_01a *lamp_candle_02a *lamp_salt_01a *lamp_salt_01b *lantern_01a
*laptop_01a *laptop_01b *laptop_02a *laptop_02b *laundry_bag_01a *laundry_cart_01a *laundry_pole_01a *lawnmower_01a *lawnmower_03a *lawnmower_04a
*ld_artwork_chair_01a *ld_artwork_container_01a *ld_artwork_matress_01a *ld_artwork_metal_chair_01a *ld_artwork_paint_tub_01a *ld_artwork_pallet_01a
*ld_artwork_rub_fridge_01a *ld_artwork_trafficdrum_01a *ld_artwork_tv_01a *ld_artwork_tyre_01a *ld_artwork_wheel_01a *ld_assetplace_01a
*ld_blades_gator_01a *ld_cmp_drgfc_hint_01a *ld_dis_goldcoin_01a *ld_gunlocker_01a *ld_mission_ufo_milk_canister_01a *ld_stinger_01a
*ld_window_fastfood_01a *leaf_blower_01a *leaflet_diving_01a *leaflet_hankswaffles_01a *leaflets_tourism_01b *leg_extension_01a *leg_press_01
*life_ring_01a *lifering_01a *lifering_02a *lifering_03a *lifering_04a *lifevest_01a *lift_cherrypicker_01a *lift_scissor_01a
*light_airport_runway_01a *light_airport_taxiway_01a *light_airport_taxiway_01b *light_beacon_01a *light_billboard_01a *light_bulb_01a
*light_ceiling_recessed_02a *light_ceiling_recessed_03a *light_chandelier_01a *light_chandelier_semiflush_03a *light_chandelier_semiflush_05a
*light_chinese_lantern_01a *light_emergency_01a *light_fan_01a *light_fan_01b *light_fan_02a *light_fan_02b *light_fan_03a *light_fan_03b
*light_fan_04a *light_fan_05a *light_fan_05b *light_fan_06a *light_fan_06b *light_fan_07a *light_fan_08a *light_fan_08b *light_fan_09a *light_fan_10a
*light_fan_10b *light_floor_01a *light_floor_arc_01a *light_floor_club_shade_02a *light_floor_club_shade_04a *light_floor_club_shade_07a
*light_floor_lamp_01a *light_floor_torchiere_05a *light_flush_bowl_02a *light_flush_bowl_03b *light_flush_circle_01a *light_flush_round_05a
*light_garden_01a *light_glass_candle_lantern_01a *light_glass_candle_lantern_01b *light_glass_candle_lantern_01c *light_globe_lamp_01a
*light_hanging_lantern_01a *light_helipad_02a *light_helipad_rig_06a *light_highbay_02a *light_highway_sign_01a *light_highway_sign_01b
*light_kitchen_fan_01a *light_lantern_01b *light_love_lamp_01a *light_panel_fluoro_01a *light_panel_fluoro_01b *light_panel_fluoro_02a
*light_panel_led_01a *light_panel_led_01b *light_pendant_bowl_01a *light_pendant_bowl_03a *light_pendant_drum_07a *light_pendant_orb_02a
*light_pendant_orb_02c *light_pendant_shade_03a *light_pendant_shade_08a *light_pendant_shade_13a *light_pendant_shade_15a *light_pendant_shade_17a
*light_pendant_shade_20b *light_pendant_shade_20c *light_pendant_shade_22a *light_pineapple_lamp_01a *light_sconce_barn_01a *light_sconce_barn_02a
*light_sconce_box_03a *light_sconce_halfcylinder_01a *light_sconce_halfmoon_02a *light_sconce_picture_01a *light_sconce_picture_02a
*light_sconce_shade_05a *light_sconce_shade_07a *light_sconce_shield_01a *light_sconce_spot_01a *light_sconce_tube_03a *light_search_01a
*light_socket_01a *light_stage_01a *light_stage_02a *light_table_01a *light_table_box_01a *light_table_club_shade_01a *light_table_club_shade_04a
*light_table_club_shade_05a *light_table_cordless_drum_01a *light_table_cordless_drum_02a *light_table_cube_01a *light_table_cylinder_02a
*light_table_liquid_lamp_01a *light_table_task_02a *light_table_task_swing_02a *light_table_urn_02a *light_table_urn_03a *light_table_urn_08a
*light_track_04 *light_track_04_a *light_track_04_head *light_track_04_head_a *light_track_05 *light_track_05_head *light_track_05_head_a
*light_track_06_head *light_under_cabinet_02b *light_under_cabinet_03a *light_under_cabinet_03b *light_utility_fluoro_01a *light_utility_fluoro_01b
*light_utility_fluoro_02a *light_utility_fluoro_02b *light_utility_fluoro_02c *light_utility_fluoro_02d *light_utility_fluoro_02f
*light_utility_fluoro_03c *light_utility_fluoro_03e *light_utility_fluoro_04b *light_utility_fluoro_diff_01a *light_utility_fluoro_diff_01d
*light_utility_fluoro_diff_02a *light_utility_led_01a *light_wall_18a *light_wall_utility_01a *light_wall_utility_02a *lighter_01a *lighter_02a
*lighthouse_bulb *lighting_emergency_01a *lighttower_01a *lighttower_02a *lime_01a *lime_bags_01a *lime_bags_01b *lime_bags_01d
*liquor_stock_combo_01a *liquor_stock_combo_03a *liquor_stock_combo_05a *loader_uld_01a *lobster_boxes_01a *lobster_boxes_02a *lobster_boxes_03a
*lobstertrap_01a *locker_02b *log_02a *log_03a *log_kit_01c *logcluster_01a *lotion_body_pharaoh_01a *lotto_counter_01a *lounger_01a *lounger_01b
*lounger_01c *lounger_02a *lounger_02b *lounger_02c *lounger_03a *lounger_04a *lounger_05a *lounger_06a *lounger_08a *lounger_08b *lounger_08c
*lounger_11a *lounger_12a *lounger_16a *lounger_18a *lounger_19a *lounger_23a *lounger_24a *lounger_24b *lounger_26a *lounger_27b *lounger_28a
*lounger_30a *lounger_30c *lounger_30d *lounger_30e *lounger_31e *lounger_bed_02a *lounger_bed_02b *lounger_shade_01a *luggage_01a *luggage_01b
*luggage_02a *luggage_02b *luggage_03a *luggage_03b *luggage_04a *luggage_06a *luggage_09a *luggage_11a *luggage_13a *luggage_13b *luggage_14a
*luggage_14b *lumber_storage_01a *machinery_arm_02a *mag_rack_01a *magazine_artisan_01a *magazine_artisan_02a *magazine_artisan_03a
*magazine_artisan_03b *magazine_artisan_04a *magazine_auto_01a *magazine_auto_05a *magazine_erotic_01a *magazine_erotic_01b *magazine_erotic_01c
*magazine_erotic_02b *magazine_erotic_03a *magazine_erotic_03b *magazine_erotic_04a *magazine_erotic_04c *magazine_erotic_05a *magazine_erotic_05b
*magazine_erotic_06d *magazine_erotic_07a *magazine_fashion_01a *magazine_fashion_01b *magazine_fashion_02a *magazine_fashion_02b *magazine_gossip_01a
*magazine_gossip_02a *magazine_hunting_01a *magazine_hunting_01b *magazine_motorbike_01a *magazine_pile_01a *magazine_property_01a *magazine_rack_01a
*magazine_rack_02a *magazine_sport_01a *magazine_wellness_01a *magazine_wellness_01b *mailbox_01a *mailbox_02a *mailbox_res_01a *mailbox_res_01b
*mailbox_res_02a *mailbox_res_03a *mailbox_res_04b *mailbox_res_06a *mailbox_res_21b *mailbox_rural_01a *maitre_stand_01a *maitre_stand_02a *mango_01a
*mannequin_01a *mannequin_01b *mannequin_02a *mannequin_03a *mannequin_04a *mannequin_05a *mannequin_06a *map_vintage_01a *marina_bin_01a
*marina_firehose_01a *marina_firehose_01b *marina_gaspump_01a *marina_gastank_01a *marina_power_01a *marina_storebox_01a *marker_01a *mat_bamboo_01a
*mattress_double_02a *medical_deludamol_box_01a *medical_ecg_01a *medical_flacibo_box_01a *medical_ivbag_01a *medical_sample_urine_01a
*medical_transferboard_01a *medicine_bottle_01a *medicine_bottle_02a *medicine_bottle_03a *medicine_bottle_04a *medicine_chesty_01a
*medicine_chesty_01b *membrane_roll_01a *membrane_roll_01b *menu_bar_generic_01a *menu_stand_10a *menu_stand_11a *menu_stand_atlantis_01a
*menu_stand_capriclub_01a *menu_stand_lazysundae_01a *menu_stand_luccianos_01a *menu_stand_massimo_01a *menu_stand_obistro_01a
*menu_stand_yellowjack_01a *menu_table_book_01a *menu_table_book_01b *menu_table_book_01c *menu_table_book_01d *menu_table_cortez_01a
*menu_table_pattysoysters_02a *menu_table_seahorse_01a *menu_wall_01a *metal_table_01a *microphone_stand_01a *microphone_stand_02a
*microphone_tabletop_02a *microwave_01a *microwave_01b *microwave_04a *military_crate_01a *milk_carton_01b *milk_jug_01a *milk_jug_02a *modem_01a
*modshop_magazines_01a *moisturizer_karenne_01a *monitor_crt_01a *monitor_lcd_01a *monitor_lcd_01d *monitor_lcd_01g *mopbucket_01a *mopbucket_02a
*motionsensor_01a *mouthwash_oralite_01a *mug_brushes_01a *napkin_cloth_03a *napkin_cloth_07a *napkin_cloth_used_01a *napkin_disp_01a *napkin_disp_02a
*napkin_disp_03a *napkin_paper_01a *napkin_paper_used_01a *napkin_paper_used_01b *navlight_02a *netting_gate_01a_l *netting_gate_01a_r *newsbox_01a
*newsbox_01b *notebook_01a *notebook_02b *notebook_03a *notepad_01a *oar_01a *oil_can_01a *oil_container_01a *oil_container_02a *oil_container_03a
*oil_container_04a *oil_container_05a *oil_drain_tank_01a *orange_01a *orn_bowl_02a *orn_car_05a *orn_clown_01a *orn_clown_01b *orn_crystal_02a
*orn_crystal_ball_01a *orn_dancer_01a *orn_elephant_01a *orn_figure_01a *orn_figurine_01a *orn_figurine_03a *orn_figurine_04a *orn_fish_02a
*orn_flamenco_01a *orn_girl_01a *orn_glasspot_01a *orn_horse_01b *orn_modern_04a *orn_modern_05a *orn_obelisk_01a *orn_plate_01a *orn_rooster_01a
*orn_shell_03a *orn_spiritual_01a *orn_spiritual_bowl_singing_01a *orn_spiritual_crystal_grid_01a *orn_spiritual_incence_01a *orn_stones_01b
*orn_surf_01a *orn_tray_01a *outboard_motor_01a *outboard_motor_02a *outboard_motor_03a *outboard_rack_01a *paddlingpool_02a *paint_tin_01a
*paint_tin_01b *paint_tin_02a *paint_tin_02b *paint_tray_01a *paint_tub_01a *paint_tub_01b *paint_tub_02a *paintings_wrapped_02a
*paintings_wrapped_03a *paintings_wrapped_05a *pallet_01a *pallet_02a *pallet_03a *pallet_04a *pallet_05a *pallet_bag_01a *pallet_bag_02a
*pallet_bag_02b *pallet_beer_01a *pallet_box_01a *pallet_box_01b *pallet_box_01c *pallet_box_02a *pallet_box_02b *pallet_box_02c *pallet_box_03a
*pallet_box_04a *pallet_box_05a *pallet_box_05b *pallet_box_05c *pallet_box_06a *pallet_box_07a *pallet_box_09a *pallet_box_10a *pallet_box_15a
*pallet_box_18a *pallet_box_18b *pallet_box_20a *pallet_box_20b *pallet_box_21a *pallet_broken_01a *pallet_broken_01b *pallet_broken_01c
*pallet_fruit_box_01a *pallet_pile_01a *pallet_pile_01b *pallet_pile_02a *pallet_rooftiles_01a *pallet_stack_01a *pallet_stack_01c *pallet_tub_01a
*pallet_tub_01b *pallet_tub_02a *pallet_tub_02b *pallet_tyres_01a *pallet_tyres_01b *pan_01a *paperroll_02b *paperroll_stacked_04a *parasol_01a
*parasol_02a *parasol_03a *parasol_03a_lights *parasol_03b *parasol_03b_bolted *parasol_03c *parasol_04a *parasol_04k *parasol_05a *parasol_06a
*parasol_06a_bolted *parasol_07a *parasol_07b *parasol_07h *parasol_08a *parasol_08b *parasol_09b *parasol_12a *parasol_13b *parasol_aldentes_01a
*parasol_atlantishotel_01b *parasol_beach_01a *parasol_beach_01b *parasol_beach_02a *parasol_beach_02b *parasol_beach_03a *parasol_beach_03b
*parasol_beach_03c *parasol_beach_04a *parasol_beach_04b *parasol_beach_04c *parasol_beanmachine_02a *parasol_cazzotto_01a
*parasol_charlestonhotelbar_01a *parasol_coolbeans_01a *parasol_cordeliahotel_01b *parasol_deliciosogrill_01a *parasol_divino_01a *parasol_ecola_01a
*parasol_hoteldixon_01a *parasol_imperialhotel_01b *parasol_mimi_01a *parasol_oceanviewhotel_01a *parasol_pisswasser_01a *parasol_ramensushibar_01a
*parasol_ricecity_01b *parasol_seahorsehotel_01b *parasol_shermanhotel_01b *parasol_thebuckingham_01a *parasol_zoomburger_01a *parking_meter_01a
*parking_meter_03a *parking_valet_01a *parking_valet_03a *partition_office_02a *pathlight_01a *pathlight_02a *pathlight_06a *pathlight_14a
*patio_heater_01a *patio_heater_03a *pc_01a *pc_01b *pc_keyboard_01a *pc_mouse_01a *pc_mouse_03a *pc_tower_01a *pc_tower_02a *pc_tower_04a
*ped_cigar_01a *ped_clipboard_prof_01a *ped_flare_01a *ped_glass_pint_01a *ped_handcuffs_fuzzy_01a *ped_makeup_eyeshadow_02a
*ped_makeup_foundation_01a *ped_makeup_lipstick_01a *ped_makeup_mascara_01a *ped_makeup_mascara_brush_01a *ped_map_oceanbeach_01a *ped_mug_01a
*ped_notepad_paper_01a *ped_pen_01a *ped_poo_dog_01a *ped_pressurewasher_anim_01a *ped_pressurewasher_wand_anim_01a *ped_protein_01a *ped_prybar_01a
*ped_weldingtorch_anim_01a *pedcrossing_01a *pedcrossing_02a *pencil_01a *phone_desk_01a *phone_desk_02a *phone_desk_03a *phone_wall_02a *phonebox_01a
*phonebox_03a *phonebox_04a *phonebox_06b *phonebox_06c *piano_keyboard_02a *pill_packet_01a *pineapple_01a *pipes_concrete_01a *pipes_concrete_01b
*pipes_concrete_02a *pipes_stack_01a *pipes_stack_04a *pipes_stack_05b *pipes_stack_07a *pipes_stack_08a *pipes_stack_08b *pipes_stack_09a
*pipes_stack_10a *pitcher_01a *pitchfork_01a *plastic_tub_01a *plastic_tub_01b *plastic_tub_01c *plastic_tub_row_2_2m_a *plastic_wrap_01a
*plasticpipe_coil_01a *plate_02a *plate_04a *plate_cake_01a *plate_food_l_01a *plate_fruit_01a *plate_saucer_02a *plate_stack_01a *platform_01a
*player_parachute_ram_bag_01a *playing_cards_01a *playing_cards_01b *playing_cards_01c *playing_cards_02a *playing_cards_02b *playing_cards_02c
*plywood_stack_01a *plywood_stack_02a *police_tape_crimescene_01a *pool_cue_01a *pool_skimmer_01a *pool_table_01a *pool_triangle_01a *portobog_01a
*postcard_rack_01a *postcard_rack_mar03_01a *poster_tube_01a *poster_tube_01b *pot_01c *pot_01d *pot_02b *pot_03a *pot_04a *pot_roman_01a
*pot_roman_02a *pot_roman_08a *pressurewasher_electric_01a *pressurewasher_industrial_01a *printer_02a *produce_box_m_apple_01a
*produce_box_m_orange_01b *produce_box_s_strawberry_01a *produce_box_s_strawberry_01b *produce_bucket_orange_01a *produce_bucket_potato_01a
*produce_crate_l_apple_01a *produce_crate_l_avacado_01a *produce_crate_l_corn_01a *produce_crate_l_grapes_01a *produce_crate_l_orange_01a
*produce_crate_m_avacado_01a *produce_crate_s_orange_pile_01a *produce_crate_s_tomato_01a *produce_punnet_s_strawberry_01a *produce_sack_onion_01a
*produce_sack_potato_01a *propeller_01a *protein_tub_jackhammer_01a *proteinbar_egochaser_bar_01a *pu_ammo_box_smg_01b *pu_cigarbox_macizo_01a
*pu_player_armour_01a *pu_player_bag_parachute_01a *pullup_bar_02a *pumpkin_01a *pumpkin_01b *punching_bag_01a *pushbuttonswitch_01a
*racing_barrier_01a *racing_barrier_02a *racing_barrier_07a *racing_barrier_07b *racing_barrier_07c *racing_barrier_07d *racing_barrier_07e
*racing_barrier_07g *racing_barrier_07h *racing_barrier_07j *racing_gazeebo_01a *racing_sign_01b *racing_sign_01e *racing_sign_01k *racing_sign_rc_01a
*racing_sign_rc_01b *racing_speaker_01a *radio_01a *radio_alarm_01a *radio_alarm_01b *radio_comms_01a *rail_signals_03a *rail_signals_04a
*rail_signals_05a *rail_sleepers_01a *rail_sleepers_02a *rail_sleepers_03a *rail_sleepers_04b *railcar_well_01b *rake_shrub_01a
*read_book_hollowearth_01a *read_book_hollowearth_02a *reading_glass_stand_01a *readymeal_row_1m_01a *rebar_01a *rfidscanner_01a *roadcone_01a
*roadcone_01b *roadcone_01c *roadcone_02a *roadcone_02b *roadcone_02c *roadcone_03a *roadcone_light_01a *roadcone_light_02a *rob_alarm_silent_01a
*rob_drawers_secure_01b *rob_lockbox_03a *rob_lockbox_03b *rob_lockbox_yacht_01b *rob_safe_reinforced_large_01a *rob_safe_reinforced_medium_01a
*rod_rack_02a *rod_rack_05a *rod_tripod_01a *rollingpapers_01a *rollingpapers_smokeprince_01a *rollingpapers_smokeprince_01b
*rollingpapers_wrenched_01a *rollingpapers_wrenched_01b *rollingpapers_wrenched_01j *roof_lightningrod_01a *roof_pipe_01a *roof_pipe_02a
*roof_pipe_03a *roof_pipe_04a *roof_pipe_05 *roof_tiles_02a *roof_vent_01a *roof_vent_01b *roof_vent_01c *roof_vent_02a *roof_vent_03b *roof_vent_04a
*roof_vent_06a *roof_vent_07a *roof_vent_08a *roof_vent_09a *roof_vent_09b *roof_vent_10a *roof_vent_10b *roof_vent_11a *roof_vent_13a *roof_vent_14b
*roof_vent_14e *roof_vent_14f *roof_vent_14h *rope_crate_01a *rope_drums_01a *rope_drums_01b *rope_light_01c *rope_light_01e *rope_pile_01a
*rope_spool_01a *ropehook_01a *ropelightpole_01a *ropelightpole_01b *rub_beer_pack_01a *rub_beer_pack_01b *rub_beer_pack_01c *rub_bike_01a
*rub_block_01a *rub_block_01b *rub_blocks_01a *rub_cardboard_01a *rub_cardboard_01b *rub_cardboard_01c *rub_cardboard_02a *rub_cardboard_03a
*rub_cardboard_04a *rub_cardboard_05a *rub_cardboard_05b *rub_cardboard_05c *rub_cardboard_05d *rub_cardboard_05f *rub_cardboard_06a
*rub_cardboard_07a *rub_cardboard_08a *rub_cardboard_12a *rub_cardboard_13a *rub_cardboard_13b *rub_cardboard_14a *rub_cardboard_15a
*rub_cardboard_16a *rub_cardboard_16b *rub_cardboard_flat_01a *rub_cardboard_flat_01b *rub_cardboard_flat_02a *rub_cardboard_flat_03a
*rub_cardboard_flat_04a *rub_cardboard_flat_04b *rub_cardboard_flat_05a *rub_cardboard_flat_06a *rub_cardboard_flat_07a *rub_chair_arm_01a
*rub_chair_plastic_01a *rub_constructionpile_01a *rub_constructionpile_01b *rub_debris_01a *rub_debris_01b *rub_debris_02a *rub_debris_02b
*rub_debris_02c *rub_debris_02d *rub_debris_03a *rub_debris_03b *rub_debris_03c *rub_debris_03d *rub_drawers_01a *rub_drugs_syringe_01a
*rub_fire_damaged_chair_01a *rub_fire_damaged_chair_02a *rub_fire_damaged_cushion_01a *rub_fire_damaged_cushion_02a *rub_fire_damaged_table_01a
*rub_fridge_01a *rub_glass_01a *rub_glass_02a *rub_glass_03a *rub_glass_05a *rub_glass_06a *rub_litter_01a *rub_litter_02a *rub_litter_02b
*rub_litter_02c *rub_litter_02d *rub_litter_03a *rub_litter_04a *rub_litter_04b *rub_litter_05a *rub_litter_06a *rub_litter_07a *rub_litter_07b
*rub_litter_08a *rub_litter_08b *rub_litter_09a *rub_litter_09b *rub_litter_09c *rub_litter_09d *rub_litter_09e *rub_litter_09f *rub_litter_09g
*rub_litter_09h *rub_litter_10a *rub_litter_11a *rub_litter_12a *rub_litter_12b *rub_litter_12c *rub_litter_13a *rub_litter_13b *rub_litter_14a
*rub_litter_14b *rub_litter_15a *rub_litter_15b *rub_litter_15c *rub_litter_16a *rub_litter_17a *rub_litter_17b *rub_litter_18a *rub_litter_19a
*rub_litter_19b *rub_litter_19c *rub_litter_21a *rub_litter_22a *rub_litter_23a *rub_litter_24a *rub_litter_25a *rub_litter_26a *rub_litter_26b
*rub_litter_26c *rub_litter_26d *rub_litter_26e *rub_litter_26f *rub_litter_27a *rub_litter_28a *rub_litter_28b *rub_litter_29a *rub_litter_30c
*rub_litter_30d *rub_litter_30e *rub_litter_31a *rub_litter_31b *rub_litter_32a *rub_litter_32b *rub_litter_33a *rub_litter_34a
*rub_litter_34a_lolr4_01a *rub_litter_35a *rub_litter_36a *rub_litter_36b *rub_litter_37a *rub_litter_37b *rub_litter_38a *rub_litter_38b
*rub_litter_39a *rub_litter_ball_quads_01a *rub_litter_conch_king_01a *rub_litter_event_01a *rub_litter_event_01b *rub_litter_homies_01a
*rub_litter_lid_anim_01a *rub_litter_manman_01a *rub_litter_manman_02a *rub_litter_medallion_01a *rub_litter_medallion_02a *rub_litter_strip_2m_01a
*rub_litter_strip_4m_01a *rub_mattress_01a *rub_oven_01a *rub_polystyrene_01e *rub_rubble_01a *rub_rubble_02a *rub_rubble_03a *rub_scrap_01a
*rub_scrap_01b *rub_scrap_01c *rub_scrap_01d *rub_scrap_01e *rub_scrap_02a *rub_scrap_03a *rub_shelves_01a *rub_shelves_01b *rub_shelves_02a
*rub_sofa_01a *rub_sofa_02a *rub_sofa_03a *rub_table_01a *rub_toilet_chair_01a *rub_trash_01a *rub_trash_01b *rub_trash_02a *rub_trash_02b
*rub_trash_02c *rub_tv_01a *rub_tyre_01a *rub_tyre_01b *rub_tyre_02a *rub_tyre_02b *rub_tyre_02c *rub_tyre_03a *rub_tyre_04a *rub_tyre_debris_01a
*rub_tyre_debris_01b *rub_tyre_debris_02a *rub_tyre_debris_03a *rub_tyre_debris_04a *rub_tyre_debris_04b *rub_tyre_debris_04d *rub_tyre_debris_04e
*rub_tyre_debris_04f *rub_tyre_debris_04g *rub_tyre_debris_04h *rub_tyre_mx_01a *rub_tyre_pile_01a *rub_tyre_pile_02a *rub_tyre_pile_03a
*rub_tyre_pile_04a *rub_washer_01a *rubber_duck_01b *rubbish_motel_chest_01 *rubbish_motel_chest_debris_02 *rubbish_motel_chest_debris_03
*rubbish_motel_table_01 *rubbish_motel_table_02 *rubbish_motel_table_03 *rum_baracoa_bottle_01a *rum_raizdelmal_bottle_03a *rum_saltysquid_bottle_01a
*rum_saltysquid_bottle_01b *rum_stock_02a *sack_coffee_01a *safety_vest_hung_01a *safety_vest_hung_02a *safetyswitch_02a *safetyswitch_03a
*sandbag_01b *sandbag_01c *sandbag_01d *sandwich_01a *sandwich_03a *satellite_dish_01a *satellite_dish_02a *satellite_dish_03a *satellite_dish_03b
*satellite_dish_03c *satellite_dish_03d *satellite_dish_04a *satellite_dish_05a *satellite_dish_l_01a *satellite_dish_l_02a *satellite_dish_l_03a
*sauce_hot_01a *sauce_ketchup_01a *scaffold_01a *scaffold_hanger_01a *scrap_car_axle_01a *scrap_car_bumper_01d *scrap_car_door_01a *scrap_car_door_01b
*scrap_car_exhaust_01a *scrap_car_fender_01b *scrap_car_fender_01c *scrap_car_rim_01a *scrap_car_rim_01b *scrap_parts_carbodyparts_02a
*scrap_parts_carbodyparts_04a *scrap_truck_battery_01a *scrap_truck_door_01a *scrap_truck_exhaust_01a *scrap_truck_rim_01b *scrap_truck_seat_01a
*scrap_truck_susp_01b *scrap_truck_tyre_01a *scrap_truck_wheel_01a *seasoning_grinder_01a *seasoning_grinder_01b *seasoning_shaker_01a
*seltzer_thaw_01a *seltzer_thaw_pack_01a *server_01a *server_02a *server_04b *server_05a *server_06a *server_07a *server_small_01a *shaker_bar_01a
*shaker_cocktail_01a *shaker_sugar_01a *shampoo_01a *shelf_1m_gas_01a *shelf_1m_grocery_01a *shelf_1m_snacks_01a *shelf_2m_grocery_01a
*shelf_2m_grocery_01b *shelf_2m_grocery_01c *shelf_autoproducts_02a *shelf_book_01a *shelf_book_02a *shelf_boxes_02a *shelf_com_01a *shelf_com_03b
*shelf_com_w_03c *shelf_com_w_04a *shelf_end_stand_03a *shelf_end_stand_03b *shelf_forecourt_01a *shelf_fruit_crate_01a *shelf_loose_2m_01a
*shelf_magazine_01a *shelf_metal_01a *shelf_metal_05b *shelf_metal_11b *shelf_metal_12b *shelf_metal_13a *shelf_metal_14a *shelf_metal_17b
*shelf_plastic_01a *shelf_plastic_02b *shelf_single_01a *shelf_storage_01a *shelf_trolley_01a *shelf_tyres_01a *shelf_wireframe_fruit_01a
*shelving_single_01a *ship_keelblock_01a *ship_wheel_01a *shit_cow_01a *shit_horse_01a *shoe_box_01a *shoe_box_01b *shoe_box_1_2m_01a
*shoe_box_1_2m_01b *shoe_box_1m_01a *shoe_box_1m_01b *shoe_box_1m_01c *shoe_box_1m_01d *shoe_box_1m_02a *shopfront_01a_door_r *shopping_bag_01a
*shopping_bag_02a *shopping_bag_03a *shopping_basket_01a *shopping_basket_01b *shopping_basket_01d *showroom_leaflets_01a *shredder_01a
*shuttering_01a *sign_aframe_01a *sign_aframe_02a *sign_aframe_11a *sign_aframe_15a *sign_aframe_ammunation_01a *sign_aframe_andriacoffee_01a
*sign_aframe_annaackles_01a *sign_aframe_cafecarraway_01a *sign_aframe_dirtyoar_01a *sign_aframe_fh_shl_preacher_01a *sign_aframe_flipflop_01a
*sign_aframe_fruitshots_01a *sign_aframe_goldenkoi_1a *sign_aframe_islanddreams_01a *sign_aframe_jetski_01a *sign_aframe_joeyssfkitchen_01a
*sign_aframe_joyeria_01a *sign_aframe_lucre_01a *sign_aframe_mrsbs_01a *sign_aframe_perkinsdeli_01a *sign_aframe_theredlotus_01a
*sign_aframe_valet_01a *sign_aframe_viceseven_01a *sign_aframe_voodootiki_01a *sign_aframe_voodootiki_02a *sign_aframe_wofl_01a
*sign_airport_right_01a *sign_authorizedvehicleonly_01a *sign_beach_rules_03a *sign_bk_noentry_01a *sign_boat_ramp_01a *sign_boat_right_01a
*sign_busstop_02a *sign_cardboard_no_parking_01a *sign_caution_flood_01a *sign_cctv_01a *sign_cctv_02a *sign_chacey_arm_01a *sign_clearancebar_02b
*sign_construction_01a *sign_crossing_peds_01a *sign_crossing_peds_01b *sign_crossroad_01a *sign_drbridge_01a *sign_election_krever_a_01a
*sign_election_krever_a_01c *sign_election_krever_a_01d *sign_election_krever_b_01a *sign_exit_01a *sign_exit_01d *sign_exit_01e *sign_exit_03a
*sign_exitonly_01a *sign_fire_elevator_01a *sign_garage_01a *sign_hanging_08b *sign_hanging_elevator_01a *sign_homeforsale_01a *sign_hospital_left_01a
*sign_hypercarsale_01a *sign_laneend_right_01a *sign_mall_03a *sign_mall_gatorplaza_01a *sign_mall_gatorplaza_01d *sign_marlinsbaitshop_01a
*sign_merge_right_01a *sign_metro_ahead_01a *sign_mh_01a *sign_neon_benedict_01a *sign_neon_blarneys_01a *sign_neon_cocktail_01a *sign_neon_open_02a
*sign_neon_open_03a *sign_neon_open_04a *sign_neon_patriot_01a *sign_neon_patriotbeer_01a *sign_no_smoking_02a *sign_no_trespass_01a
*sign_nocamping_01a *sign_noenter_01a *sign_noenter_01b *sign_noloitering_02a *sign_noswimming_02a *sign_obstructions_01a
*sign_obstructions_adjacent_01a *sign_parking_02e *sign_parking_02f *sign_parking_boattrailer_01a *sign_parking_customer_01a
*sign_parking_electric_01a *sign_parking_hotelguest_01a *sign_parking_left_01a *sign_parking_payatmeter_01a *sign_parking_permit_01a
*sign_parking_right_01a *sign_parking_valet_01a *sign_parking_visitor_01a *sign_private_01a *sign_publicpark_time_01a *sign_reg_dontblock_01a
*sign_reg_keepright_01a *sign_reg_noleftturn_01a *sign_reg_noparking_01a *sign_reg_noparking_02a *sign_reg_norightturn_01a *sign_reg_nostanding_01a
*sign_reg_notrucks_01a *sign_reg_nouturn_right_01a *sign_reg_oneway_left_01a *sign_reg_oneway_right_01a *sign_reg_parking_reserved_01a
*sign_reg_parking_reserved_03a *sign_reg_railroad_01a *sign_reg_speed_05_01a *sign_reg_speed_10_01a *sign_reg_speed_15_01a *sign_reg_speed_25_01a
*sign_reg_speed_30_01a *sign_reg_speed_35_01a *sign_reg_speed_40_01a *sign_reg_speed_40_01b *sign_reg_speed_55_01a *sign_reg_stop_01a
*sign_reg_stop_01b *sign_reg_towzone_01a *sign_reg_turnright_01a *sign_reg_yield_01a *sign_restaurant_01a *sign_restrictedarea_01a
*sign_road_reg_fine_01a *sign_road_side_left_01a *sign_road_side_right_01a *sign_road_stripes_01a *sign_road_stripes_01b *sign_roadhazard_01a
*sign_roundabout_01b *sign_signalahead_01a *sign_spin_sale_01a *sign_spin_tattoo_01a *sign_spingy_01a *sign_ss_72_chaceys_drivethru_01a
*sign_starlet_sheep_01a *sign_stop_01a *sign_swing_mb_01a *sign_trafficlight_01a *sign_trafficlight_02b *sign_trespass_01a *sign_trolleystop_capri_01a
*sign_turn_leftcurve_01a *sign_turn_leftcurve_03b *sign_turn_lonly_01a *sign_turn_rightcurve_01b *sign_turn_ronly_01a *sign_turn_sharpcurve_01a
*sign_valet_05a *sign_valet_viceseven_01a *sign_warning_01a *sign_warning_bicycle_01a *sign_warning_bicycle_02a *sign_warning_bicycle_07a
*sign_warning_intersection_01a *sign_warning_monitoring_01a *sign_water_danger_01a *sign_water_direction_01a *sign_water_noaccess_01a
*sign_water_noswimming_01a *sign_water_slowspeed_03a *sign_wetfloor_01a *sign_wetfloor_02a *sign_yield_low_01a *signboard_01a *signboard_03a
*signs_noswim_01a *sipper_bottle_01a *sketch_pad_01a *smartphone_01a *smartphone_02a *smartphone_03a *smartphone_04a *smartphone_05a *smartphone_06a
*snack_candy_bar_box_twankiep_01b *snack_candy_bar_candybox_01a *snack_candy_bar_cpt_log_01a *snack_candy_bar_earthquakes_01a
*snack_candy_bar_meteorite_01a *snack_candy_box_jellosos_01a *snack_chips_parabocadillos_01a *snack_chips_phat_bag_01a *snack_chips_quads_bag_01a_open
*snack_dryfruits_row_01a *snack_protein_bar_throb_01a *snacks_chips_jesters_01a *snacks_chips_jesters_01b *snacks_chips_jesters_01c
*snacks_chips_maizeballs_bag_01a *snacks_chips_quads_bag_01a *snacks_chips_quads_row_01a *snacks_jerky_bittybangers_01a *snacks_jerky_bittybangers_02a
*soap_bottle_01a *soap_bottle_01b *soap_bottle_02a *soap_dish_01a *soccer_goal_mini_01a *soccerball_01a *soda_aztecagold_pack_01c
*soda_bottle_row_1m_b *soda_brownsteins_can_01a *soda_can_row_1m_a *soda_ecola_bottle_01a *soda_ecola_can_01a *soda_ecola_can_01a_open
*soda_ecola_light_can_01a *soda_ecola_light_pack_01a *soda_ecola_pack_01a *soda_ecola_pack_01b *soda_fizzazz_can_01e *soda_fizzazz_can_01e_open
*soda_mrenigma_can_01b *soda_mrenigma_pack_01a *soda_pack_zesta_01b *soda_raptorade_01a *soda_sprunk_1l_01a *soda_sprunk_bottle_01a
*soda_sprunk_can_01a *soda_sprunk_can_01b *soda_sprunk_can_01c *soda_sprunk_pack_01a *soda_zesta_pack_01a *sofa_01a_3s *sofa_02a_2s *sofa_02a_3s
*sofa_03a_1s *sofa_03a_2s *sofa_05a_3s *sofa_08a_2s *sofa_08a_3s *sofa_10a_1s *sofa_10a_2s *sofa_11a_3s *sofa_13a_2s *sofa_15a_3s *sofa_20a_3s
*sofa_21a_2s *sofa_23b_2s *sofa_25a_2s *sofa_28a_3s *sofa_33a_1s *sofa_33a_3s *sofa_34a_1s *sofa_34a_2s *sofa_34a_3s *sofa_35a_1s *sofa_35a_2s
*sofa_36a_1s *sofa_36a_2s *sofa_38a_l *sofa_38b_l *sofa_39a_4s *sofa_41a_2s *sofa_42a_2s *sofa_corner_01a *sofa_corner_01b *sofa_corner_01c
*sofa_corner_02a *sofa_corner_03a *sofa_corner_05a *sofa_foam_01a_1s *sofa_ratan_01a_1s *sofa_ratan_01a_2s *sofa_ratan_corner_01a *solarpanel_03a
*solvent_container_01a *speaker_01a *speaker_03a *speaker_04a *speaker_07a *speaker_08a *speaker_09a *speaker_portable_01a *speaker_portable_02a
*speaker_stage_01a *speaker_stage_01c *speaker_wall_01a *spirit_row_01a *spirit_row_01b *spirit_row_01c *spirit_row_03a *spirit_row_04a
*spirit_row_04c *spirit_row_04d *spirit_row_05b *spirit_row_05c *sport_elegy_shell_01a *spray_invade_01a *spray_medical_01a *spray_squrt_01a
*spray_suncream_lefoutre_01a *sprayer_pressure_01a *spraypaint_01a *spraypaint_01b *spraypaint_box_01a *spreads_jam_01a *stage_light_02a
*stage_light_02b *stall_empty_02a *stall_empty_02b *stall_fruit_03e *stand_dips_01a *standpipe_01a *standpipe_01b *standpipe_04a *standpipe_04b
*standpipe_05a *steel_sheet_01a *steel_sheet_02b *steelstack_01a *step_platform_01a *step_roller_01a *stepladder_02a *stepladder_02b *stepladder_03a
*stepladder_04a *stepladder_05a *stepladder_06a *stepladder_07a *stepladder_08a *stepladder_09a *stereo_02a *stereo_03a *sticazzi_vermouth_bottle_03a
*stirrers_01a *stirrers_bar_01a *stock_food_01a *stock_food_02a *stock_grocery_01a *stock_grocery_02a *stool_shoe_01a *storage_cabinet_01a
*storage_medical_01b *storage_shelf_03a *storage_shelf_03e *storage_tub_01a *storage_tub_01b *storage_tub_03a *streetlight_01a *streetlight_01b
*streetlight_02a *streetlight_02b *streetlight_03a *streetlight_04a *streetlight_04b *streetlight_05a *streetlight_06a *streetlight_07a
*streetlight_08a *streetlight_11a *streetlight_12a *streetlight_12b *streetlight_13a *streetlight_13b *streetlight_14a *streetlight_14b
*streetlight_15a *streetlight_16a *streetlight_18a *streetlight_25a *streetlight_27a *streetlight_28a *streetlight_31a *streetlight_32b
*streetlight_34a *streetlight_40a *streetlight_43a *streetlight_47a *stud_pile_01a *stud_pile_01b *studio_mixing_01a *sugar_caddy_01a *sugar_caddy_02a
*sun_glass_stand_01a *sun_glass_stand_01b *suncream_bombon_01a *suncream_eclipse_01a *suncream_eclipse_01b *suncream_lefourte_01a
*suncream_pharaoh_01a *suncream_tropicarcinoma_01a *super_furia_wheel_01a *surfboard_01a *surfboard_02a *surfboard_03a *swissball_01a
*switch_industrial_01a *table_01a *table_02a *table_03a *table_04a *table_05a *table_05b *table_05c *table_05d *table_05e *table_08a *table_09a
*table_12a *table_16a *table_16b *table_barrel_01a *table_cloth_02a *table_coffee_01a *table_coffee_02a *table_coffee_02b *table_coffee_03a
*table_coffee_05a *table_coffee_09a *table_coffee_12a *table_coffee_13a *table_coffee_16a *table_coffee_17a *table_coffee_23a *table_coffee_26a
*table_coffee_26b *table_coffee_27a *table_coffee_27b *table_coffee_34a *table_coffee_modshop_01a *table_console_02a *table_console_03a
*table_console_04a *table_console_05a *table_console_06a *table_console_08a *table_dining_01b *table_dining_02a *table_dining_02b *table_dining_04a
*table_dining_04b *table_dining_05c *table_dining_05d *table_dining_06a *table_dining_06a_folded *table_dining_07c *table_dining_08a *table_dining_09a
*table_dining_10b *table_dining_12b *table_dining_13b *table_dining_17c *table_dining_20a *table_dining_24b *table_dressing_01a *table_fastfood_01a
*table_garden_03a *table_garden_05a *table_garden_06a *table_glass_01a *table_hipster_01a *table_metal_03a *table_metalpatio_01a *table_metalpatio_02a
*table_modern_02d *table_paints_01a *table_parasol_01a *table_picnic_01a *table_picnic_02a *table_picnic_03a *table_picnic_06a *table_picnic_06b
*table_picnic_07a *table_plastic_01a *table_plastic_02a *table_plastic_03a *table_plastic_03c *table_plastic_04a *table_plastic_folding_01a
*table_side_11a *table_side_13a *table_side_15a *table_side_18a *table_side_small_01a *table_side_small_03a *table_side_small_04a
*table_side_small_05a *table_side_small_06a *table_side_small_07a *table_side_small_08a *table_side_small_09a *table_side_small_10b
*table_side_small_12a *table_side_small_13a *table_side_small_14a *table_side_small_14b *table_side_small_17a *table_side_small_19a
*table_sign_reserved_01a *table_tennis_01a *table_wicker_01a *table_wicker_01b *table_wicker_01c *table_wicker_02a *table_wood_05a *table_wood_05b
*table_wood_06a *table_wood_07a *table_wood_09a *table_wood_cafe_01a *tablet_01a *tablet_02a *tank_fuel_04a *tank_fuel_06a *tank_gas_01a *tank_gas_02c
*tank_gas_03a *tank_gas_03b *tank_gas_03c *tank_gas_03d *tank_gas_03e *tank_gas_04a *tank_gas_04b *tank_gas_05b *tank_gas_06a *tank_gas_06b
*tank_gas_cage_01a *tank_gas_cage_02a *tank_plastic_01a *tank_plastic_01b *tank_plastic_01c *tank_scuba_01a *tank_scuba_01b *tanningoil_bombon_01a
*tape_dispenser_01a *tennis_ball_01a *tennis_balllobber_01a *tennis_net_01a *tennis_racket_01a *tequila_cazafortunas_bottle_02a
*tequila_chingon_bottle_01a *tequila_chingon_bottle_02a *tequila_sinsimito_bottle_01a *thrift_shelving_02b *thrift_shelving_03d
*tickets_kiosk_amloco_01a *tilable_wood_01a *tilable_wood_01b *tilable_wood_01c *tilable_wood_02a *tilable_wood_02c *tilable_wood_02d
*tilable_wood_02e *tileadhesive_bag_01a *tileadhesive_bag_01b *tiles_floor_01a *till_01a *till_03a *till_04a *till_scanner_01a *tinned_food_02a
*tips_jar_01a *tips_jar_03a *tissue_box_01a *tissue_box_02a *tissue_box_04a *tissue_box_05a *tissue_box_06a *tobacco_dripvape_01a
*tobacco_dripvape_02a *tobacco_vapeamin_02a *tobacco_yukonsnuff_01a *toilet_portable_01a *toiletries_row_2m_b *toiletroll_01a *toiletroll_01b
*toiletroll_02a *toiletroll_pack_01a *toiletroll_pack_02b *toll_payment_01a *tool_bench_01a *tool_blowtorch_01a *tool_broom_01a *tool_broom_01b
*tool_broom_02a *tool_broom_03a *tool_cableroll_01a *tool_cableroll_01b *tool_circularsaw_01a *tool_clamp_01a *tool_clamp_01b *tool_compactor_01a
*tool_cutoff_01a *tool_diagnostic_01a *tool_drawer_01a *tool_drawer_01b *tool_drill_01a *tool_drill_02a *tool_dustpan_01a *tool_dustpan_01b
*tool_dustpan_01c *tool_ear_defenders_01a *tool_generator_01a *tool_generator_02a *tool_grinder_01a *tool_hammer_01a *tool_hammer_02a *tool_hoe_02a
*tool_impact_driver_01a *tool_impactbox_01a *tool_impactbox_02a *tool_impactbox_03a *tool_jigsaw_01a *tool_magnet_01a *tool_magnet_01b
*tool_mallet_01a *tool_mitresaw_01a *tool_mitresaw_01b *tool_nailgun_01a *tool_paintbrush_01b *tool_paintroller_01a *tool_paintroller_02a
*tool_pegboard_01a *tool_pipe_01a *tool_pliers_01a *tool_pliers_01b *tool_pliers_01c *tool_pouch_01a *tool_powerreel_01a *tool_rake_01a *tool_rake_02a
*tool_ratchet_01g *tool_recipsaw_01a *tool_sawhorse_01a *tool_sawhorse_02a *tool_scraper_01a *tool_screwdriver_02a *tool_shears_01a *tool_shovel_01a
*tool_shovel_02a *tool_sledgehammer_01a *tool_spade_01a *tool_spade_02a *tool_spanner_03a *tool_spanner_04a *tool_spanner_04b *tool_spanner_04c
*tool_sprayoil_01a *tool_survey_01a *tool_table_01a *tool_tape_01a *tool_tape_plumber_01a *tool_topchest_01a *tool_trolley_01a *tool_trolley_02a
*tool_trowel_01a *tool_vacuum_01a *tool_vacuum_02a *tool_wrench_01a *tool_wrench_01b *toolbox_01a *toolbox_02a *toolbox_02a_anim *toolbox_02b
*toolbox_03a *toolbox_04a *toolbox_05a *torch_01a *torch_02a *torch_tiki_01a *torch_tiki_02a *tote_bag_souv_01a *tote_bag_souv_01b *towbar_airport_02a
*towel_01a *towel_01b *towel_02a *towel_02b *towel_beach_02a *towel_pile_1h_01a *towel_pile_2h_01a *towel_pile_3h_01c *towel_pile_3h_01d
*towel_pile_3h_01e *towel_pile_4h_01a *towel_pile_6h_01a *towel_roll_01a *towel_roll_02a *towel_roll_03a *towel_roll_04a *towels_hanging_01b
*towels_hanging_02b *trafficbarricade_01a *trafficbarricade_01b *trafficbarricade_01c *trafficbarricade_01d *trafficbarricade_02a
*trafficbarricade_02b *trafficbarricade_02c *trafficbarricade_02d *trafficdrum_01a *trafficdrum_01b *trafficdrum_01c *trafficdrum_01d
*trafficlight_01a *trafficlight_01b *trafficlight_01d *trafficlight_01e *trafficlight_02a *trafficlight_02b *trafficlight_02d *trafficlight_03a
*trafficlight_03b *trafficlight_08a *trafficlight_09c *trafficlight_10a *trafficlight_12a *trafficlight_12c *trafficlight_12d *trafficlight_13a
*trafficlight_14a *trafficlight_15a *trailer_box_farm_01a *trailer_generator_01a *trailer_grain_01a *trailer_stairs_02a *training_cone_01a
*training_foam_box_30cm *training_foam_box_45cm *training_marker_01a *tray_filing_01a *tray_metal_01b *tray_metal_02b *tray_plastic_01a
*tray_plastic_01b *tray_plastic_stack_01a *tray_waiter_01a *tray_waiter_01b *trolley_cage_01a *trolley_cage_01b *trolley_cage_01c *trolley_cage_01d
*trolley_cage_01e *trolley_cart_01a *trolley_carwash_01a *trolley_flatbed_01a *trolley_flatbed_01b *trolley_flatbed_02a *trolley_flatbed_02b
*trolley_flatbed_02c *trolley_luggage_01a *trolley_narrow_01a *trolley_porter_01a *trolley_porter_01b *trophy_deer_01a *trophy_deer_antler_02a
*trophy_fish_01a *trophy_fish_02a *trophy_fish_03a *trophy_fish_05a *trophy_fish_06a *trophy_fish_07a *trophy_fish_08a *trophy_fish_09a
*trophy_generic_03a *truck_pallet_01a *truck_pallet_01b *truck_pallet_01c *truck_sack_01a *truck_sack_01b *tshirt_stock_01a *tshirts_rack_01a
*tub_wallfiller_01a *tube_cardboard_01a *turfbale_tube_01a *turnstile_01a *turntable_02b *turntable_box_01a *tv_01a *tv_02b *tv_02d *tv_03a *tv_03b
*tv_04b *tv_05a *tv_07a *tv_08b *tv_10a *tv_ariel_01a *tv_boxed_01a *tv_cablebox_01a *tv_menu_01a *tv_remote_01a *tyre_new_01a *tyre_new_01b
*tyre_new_01c *uld_01b *uld_02a *uld_03a *uld_04a *uld_05a *umbrella_souv_01a *usb_drive_01a *utensils_01a *utensils_holder_01a *utensils_spoon_01a
*utilitypipe_01a *utilitypipe_02a *utilitypipe_03a *utilitypipe_04a *utilitypipe_05a *utilitypole_01b *utilitypole_01d *utilitypole_02a
*utilitypole_02b *utilitypole_02c *utilitypole_02d *utilitypole_02e *utilitypole_02f *utilitypole_02g *utilitypole_02h *utilitypole_03b
*utilitypole_04a *utilitypole_04c *utilitypole_04e *utilitypole_06a *utilitypole_06b *utilitypole_06c *utilitypole_06d *utilitypole_07a
*utilitypole_07b *utilitypole_13a *utilitypole_13b *utilitypole_13e *utilitypole_13f *utilitypole_13h *utilitypole_13i *utilitypole_13j
*utilitypole_16f *utilitypole_17b *utilitypole_17c *utilitypole_18c *utilitypole_18e *utilitypole_cableatt_01a *utilitypole_cableatt_04a
*utilitypole_cableatt_04b *utilitypole_cableatt_04c *utilitypole_cableatt_04d *utilitypole_cableatt_04e *utilitypole_cableatt_04f
*utilitypole_cableatt_05a *utilitypole_cableatt_05c *utilitypole_cover_01a *utilitypole_elec_02a *utilitypole_floodlight_02a *utilitypole_top_02a
*utilitypole_top_03a *utilitypole_wall_01a *utilitypole_wall_01b *utilitypole_wall_02a *utilitypole_wall_03a *utilitypole_wall_03b
*utilitypole_wall_03c *utilitypole_wall_05a *utilitypole_wall_06a *utilitypole_wall_07a *utilitypole_wall_08a *utilitypole_wall_09b *vacuum_01a
*vacuum_bottle_leonida_01a *vacuum_industrial_01a *valve_wall_01a *vape_01b *vape_02a *vape_02b *vase_01a *vase_06a *vase_08a *vase_19b
*vase_bamboo_01a *vcr_01a *vending_coffee_01a *vending_snacks_01a *vending_soda_01a *vending_soda_02a *vending_water_01a *vent_wall_01a *vent_wall_02a
*vent_wall_03a *vent_wall_04a *viewingscope_01a *vodka_cherenkov_bottle_01a *vodka_cherenkov_bottle_01b *vodka_pilok_bottle_01a
*vodka_starling_bottle_01a *vodka_stock_02a *vodka_stock_02b *vodka_stock_03a *volleyball_01a *volleyball_net_01a *voltmeter_01a *waiter_station_02a
*waiter_tray_stand_01a *walkie_talkie_01a *wall_board_cork_01a *wall_board_cork_01b *wall_board_cork_02a *wall_brick_01a_right *wall_deco_debris_01a
*wall_deco_dmg_01a *wall_dn_13_02a *wall_fridge_combo_03c *wall_fridge_combo_03c_filler_01b *wall_fridge_combo_03c_filler_01c
*wall_fridge_combo_03c_filler_01d *wall_fridge_combo_04a *wall_fridge_combo_04a_filler_01a *wall_fridge_combo_04a_filler_01b
*wall_fridge_combo_04a_filler_01c *wall_fridge_combo_04a_filler_01d *wall_fridge_combo_04a_filler_01e *wall_fridge_combo_04a_filler_01f
*wall_fridge_combo_04a_filler_01g *wall_plaster_clean_med_cor_01a *wall_plaster_clean_med_end_01a *wall_plaster_clean_med_l_con_01a
*wall_plaster_clean_med_mid_01a *wall_plaster_clean_med_mid_01b *wall_plaster_clean_med_r_con_01a *wall_plaster_clean_sml_cor_01a
*wall_plaster_clean_sml_end_01a *wall_plaster_clean_sml_inv_01a *wall_plaster_clean_sml_mid_01a *wall_plaster_clean_sml_right_01a
*wall_plaster_clean_tall_mid_01b *wallet_mens_01a *walllight_01a *walllight_01b *walllight_02a *walllight_02b *walllight_03a *walllight_04a
*walllight_04b *walllight_04c *walllight_05a *walllight_06a *walllight_06b *walllight_07a *walllight_07b *walllight_08a *walllight_08b *walllight_08c
*walllight_09a *walllight_10a *walllight_11a *walllight_12a *walllight_12b *walllight_12c *walllight_13a *walllight_13b *walllight_14a *walllight_15a
*walllight_15b *walllight_17a *walllight_18a *walllight_18b *walllight_19a *walllight_20a *walllight_21b *walllight_22a *walllight_23a *walllight_23b
*walllight_25a *walllight_28a *walllight_29a *walllight_29b *walllight_32a *walllight_33a *walllight_35a *walllight_36a *walllight_37a *walllight_37b
*walllight_38a *walllight_38b *walllight_40a *walllight_41a *walllight_43a *walllight_43b *walllight_44a *walllight_44b *walllight_45a *walllight_45b
*walllight_47a *walllight_49a *walllight_49b *walllight_51a *walllight_52a *walllight_54a *walllight_55a *walllight_57a *walllight_58a *walllight_58b
*walllight_showcase_01a *warmer_peanut_01a *washing_basket_01a *washing_basket_02a *washing_basket_03a *washing_machine_02a *water_container_01a
*water_flow_bottle_01a *water_fountain_02a *water_raine_bottle_01a *water_raine_bottle_02a *water_raine_bottle_open_01a *water_raine_box_01a
*water_raine_pack_01a *water_raine_pallet_01a *water_raine_row_01a *water_station_01a *watercooler_01a *watercooler_bottle_01a *watering_spray_01a
*wateringcan_01a *watermelon_01a *weapon_gunmat_01a *weathervane_01a *weed_bag_01a *weed_grinder_01a *weed_pipe_01a *weedwacker_01a *weight_bell_01a
*weight_bell_01c *weight_bell_01d *weight_bell_01e *weight_bench_01a *weight_bench_01b *weight_plate_01a *weight_plate_01c *weight_plate_03a
*weight_plate_03b *weight_plate_03c *weight_plate_03d *weight_plate_03e *weight_platetree_01a *weight_platetree_01b *weight_rack_01a *welder_01a
*welder_02a *welder_trolley_01a *wetsuit_fin_01a *wetsuit_fin_01b *wetsuit_rack_01a *wheel_cart_01a *wheelbarrow_01a *wheelbarrow_02a
*wheelchair_broken_01a *whiskey_johnsamuels_bottle_01a *whiskey_johnsamuels_bottle_01b *whiskey_macbeth_bottle_01a *whiskey_richards_bottle_01a
*whiskey_satanspit_bottle_01a *whiskey_stock_01b *whiskey_stock_05a *whiskey_thirdleg_bottle_01a *whiskey_thirdleg_bottle_03a *wind_chimes_01a
*wind_chimes_03a *wind_chimes_04a *wind_chimes_05a *window_canopy_01a *window_canopy_01b *window_canopy_01c *window_canopy_01d *window_washer_01b
*window_washer_03a *windpump_01a *windsock_01a *wine_bludgered_bottle_01a *wine_bludgered_bottle_01b *wine_chateau_bottle_01a *wine_chateau_bottle_01b
*wine_chateau_bottle_01c *wine_costadelperro_bottle_01a *wine_displayrack_01a *wine_displayrack_02a *wine_rockfordhill_bottle_01a
*wine_rockfordhill_bottle_01b *wine_row_01a *wine_row_01b *wine_row_01c *wine_row_01d *wine_row_03a *wine_row_04a *wine_sozzelo_carton_01a
*wine_stock_01a *wine_stock_01b *wine_stock_02b *wine_stock_03b *wine_syrah_bottle_01a *wine_vinewood_bottle_01a *winerack_01a *wiper_floor_01a
*wood_plank_01a *wood_plank_01b *wood_plank_ky35_01a *wood_plank_ky35_01b *wood_plank_ky35_02a *wood_planks_01a *wood_planks_02a *wooden_alligator_01a
*woodpile_01a *woodpile_03a *woodpile_07a *woodpile_08a *woodpile_12a *woodpile_14a *woodpile_14b *woodpile_roof_01a *workbench_metal_01a
*workbench_wood_02a *worklight_01a *worklight_01b *worklight_01c *worklight_02a *worklight_04a *worklight_05a *worklight_gen_01a *wreck_boat_01a
*wreck_boat_02a *wreck_boat_04a *wreck_compact_blista2_01a *wreck_muscle_vamos_01a *wreck_pickup_duneloader_01a *wreck_pickup_rancher_01a
*wreck_sedan_emperor_01a *wreck_sedan_emperor_01f *wreck_sedan_stanierg2_01a *yogamat_01a *zesta_soda_bottle_01a sb_23_sj152_scaffolding_ramp
sb_27_mallext2_glassframe
]]

-- Starts it, once, from ZED_DLC.luau. Everything below is inside this function, so nothing of it is loaded before.
function Debug.start(): any
local Core = require("ZED_Core/ZED_Core")
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted only there
local Hud = require("ZED_Core/ZED_Hud")
local Notice = require("ZED_Core/ZED_Notice")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local NPC = require("ZED_Core/ZED_NPC") -- customers, staff, guards, witnesses
local CFG, N, log_, nat, dist = Core.CFG, Core.N, Core.log, Core.nat, Core.dist
local SLOW, VAULTS, LOOK, UI = Core.SLOW, Core.VAULTS, Hud.LOOK, Hud.UI :: any
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local DoorList = require("ZED_Core/ZED_DoorList") -- every door of the big bank
local Input = require("ZED_Core/ZED_Input")
local Focus = require("ZED_Core/ZED_Focus")
local ESP = { borders = false } :: any
local TO_SCREEN = { "GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b" }
local function exists(ent: any): boolean
	if ent == nil then return false end
	local ok, yes = pcall(nat, N.ENTITY_EXISTS, ent)
	return ok and yes == true
end

-- ===== 1. OUR UNITS: labels, police icons, flight path =====
-- Responding-unit ESP is independent from the boundary debug overlay.
ESP.marks = {} :: any
ESP.items = {} :: any
ESP.status = {} :: any
ESP.path = {} :: any

function ESP.units_clear(): ()
	for _, id in pairs(ESP.marks) do
		DeathSquad.blip_away(id) -- asked again until it is gone
	end
	table.clear(ESP.marks)
	for _, id in ipairs(ESP.old_marks or {}) do
		DeathSquad.blip_away(id) -- asked again until it is gone
	end
	ESP.old_marks = {}
end

function ESP.mark(ent: any): ()
	-- Fault-isolated: an ESP blip failure must never abort the tick handler.
	-- BLIP_ADD_FOR_ENTITY returns 0 from plugin calls, so use the same verified
	-- sequence as the helicopter blip: coord blip (persistent cop style) + attach.
	if CFG.responding_unit_esp ~= true or ent == nil then return end
	if ESP.marks[ent] or (DeathSquad.assigned[ent]) then return end -- a red one is there already
	if ESP.marks_failed and ESP.marks_failed[ent] then return end
	ESP.marks_failed = {} :: any
	local ex, ey, ez = nat(N.GET_ENTITY_COORDS, ent, true)
	if type(ex) ~= "number" then return end
	local ok, bid = pcall(vise.native.call, DeathSquad.N_BLIP_ADD_FOR_COORDS[1], DeathSquad.N_BLIP_ADD_FOR_COORDS[2],
		0xE793A75A, ex, ey, ez) -- blip_style_cop_persistent
	if not ok or type(bid) ~= "number" or bid <= 0 then
		ESP.marks_failed[ent] = true
		if LOGS then log_("[ZED_BankHeist] ESP blip creation failed: " .. tostring(bid)) end
		return
	end
	local a_ok, attached = pcall(vise.native.call, DeathSquad.N_BLIP_SET_ATTACHED_ENTITY[1], DeathSquad.N_BLIP_SET_ATTACHED_ENTITY[2],
		bid, ent, 0x48C76438, 0, true)
	if a_ok and type(attached) == "number" and attached > 0 then
		ESP.marks[ent] = attached
	else
		DeathSquad.blip_away(bid) -- asked again until it is gone
		ESP.marks_failed[ent] = true
		if LOGS then log_("[ZED_BankHeist] ESP blip attachment failed: " .. tostring(attached)) end
	end
end

function ESP.unmark(ent: any): ()
	local id = ESP.marks[ent]
	if not id then return end
	DeathSquad.blip_away(id) -- asked again until it is gone
	ESP.marks[ent] = nil
end
DeathSquad.esp = ESP -- a new unit gets its mark at once, an officer with an icon of his own loses it
function ESP.units_empty(): () ESP.items, ESP.status, ESP.path = {}, {}, {} end
function ESP.frame(dt: number?): ()
	-- ESP toggle: ONLY in lib/ZED_Core/ZED_Settings.luau -> responding_unit_esp
	-- (true/false). Never write to CFG here: VISE's config table is read-only and
	-- a write aborts this function every tick.
	if CFG.responding_unit_esp ~= true and CFG.zone_helicopter_path_esp ~= true then
		-- One-time cleanup only. With every diagnostic ESP disabled, do no
		-- per-tick entity scans, allocations, native calls, or projection work.
		if not ESP.cleared then
			ESP.units_clear()
			table.clear(ESP.items)
			table.clear(ESP.status)
			table.clear(ESP.path)
			ESP.cleared = true
		end
		return
	end
	ESP.cleared = false
	if CFG.responding_unit_esp ~= true then
		ESP.units_clear()
	else
		-- Entity labels/blips are populated only when the unit ESP toggle is enabled.
	end
	-- ESP is diagnostic UI, not gameplay logic. Rebuild at 10 Hz instead of
	-- allocating lists and projecting every tracked entity on every game frame.
	ESP.sync_t = (ESP.sync_t or 0.0) + math.max(0.0, dt or 0.0)
	if ESP.sync_t < 0.10 then return end
	ESP.sync_t %= 0.10
	local seen: { [any]: boolean } = {}
	local exists_cache: { [any]: boolean } = {}
	local function exists_once(ent: any): boolean
		if ent == nil then return false end
		local cached = exists_cache[ent]
		if cached ~= nil then return cached end
		local valid = exists(ent)
		exists_cache[ent] = valid
		return valid
	end
	local items, status, heli_path_items = {}, {}, {}
	local sx_buf, sy_buf = buffer.create(4), buffer.create(4)
	local function add_world_dot(wx: number, wy: number, wz: number, kind: string)
		local ok, visible = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2],
			wx, wy, wz, sx_buf, sy_buf)
		if ok and visible == true then
			local px, py = buffer.readf32(sx_buf, 0), buffer.readf32(sy_buf, 0)
			if px >= 0 and px <= 1 and py >= 0 and py <= 1 then
				table.insert(heli_path_items, { x = px, y = py, kind = kind })
			end
		end
	end
	local function add_entity(ent: any, label: string, colour: number, kind: string, no_blip: boolean?)
		if CFG.responding_unit_esp ~= true then return end
		if ent == nil or seen[ent] or not exists_once(ent) then return end
		seen[ent] = true
		if #items >= math.clamp(math.floor(tonumber(CFG.zone_esp_max_labels) or 12), 1, 60) then return end
		if not no_blip then ESP.mark(ent) end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, ent, true)
		if type(ex) ~= "number" then return end
		local ok, visible = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2],
			ex, ey, ez + (kind == "ped" and 1.15 or 1.8), sx_buf, sy_buf)
		if ok and visible == true then
			local px, py = buffer.readf32(sx_buf, 0), buffer.readf32(sy_buf, 0)
			if px >= 0 and px <= 1 and py >= 0 and py <= 1 then
				table.insert(items, { x = px, y = py, text = label, colour = colour })
			end
		end
	end
	local function add_group(bank: number, R: any, is_zone: boolean)
			local cruisers, officers = R.cruisers or {}, R.cops or {}
			local off_map = bank == 99 -- the big bank: only the marksmen have a map icon (ZED_BankState.luau), the labels stay
		local P = R.spawn_state
		if CFG.responding_unit_esp == true then
			for n, vehicle in ipairs(cruisers) do
				add_entity(vehicle, string.format("B%d CRUISER %d", bank, n), 3, "vehicle", off_map)
			end
			for n, officer in ipairs(officers) do
				add_entity(officer, string.format("B%d OFFICER %d", bank, n), 1, "ped", off_map)
			end
			if P then
				if P.vehicle then add_entity(P.vehicle, string.format("B%d CRUISER", bank), 3, "vehicle", off_map) end
				if P.driver then add_entity(P.driver, string.format("B%d OFFICER", bank), 1, "ped", off_map) end
			end
		end
		local cruiser_state = if #cruisers > 0 then tostring(#cruisers) .. " SPAWNED"
			elseif P and P.vehicle then "SPAWNED (OFFICER PENDING)"
			elseif P then "SPAWNING" else "NONE YET"
		local officer_state = if #officers > 0 then tostring(#officers) .. " SPAWNED"
			elseif P and P.driver then "SPAWNED"
			elseif P and P.ped_req then "SPAWNING" else "NONE YET"
		local line = string.format("BANK %d  |  CRUISERS: %s  |  OFFICERS: %s", bank, cruiser_state, officer_state)
		if is_zone then
			local H = R.helicopter
			if CFG.zone_helicopter_path_esp == true then
				local multiplier = math.max(0.1, tonumber(CFG.zone_helicopter_range_multiplier) or 1.0)
				local orbit_radius = math.max(8.0, (CFG.zone_helicopter_orbit_radius or 48.0) * multiplier)
				local altitude = DeathSquad.heli_altitude(R)
				local segments = math.clamp(math.floor(tonumber(CFG.zone_helicopter_path_segments) or 36), 8, 72)
				local two_pi = math.pi * 2.0
				for dot = 0, segments - 1 do
					local angle = two_pi * dot / segments
					add_world_dot(R.x + math.cos(angle) * orbit_radius, R.y + math.sin(angle) * orbit_radius, R.z + altitude, "orbit")
				end
				-- Vertical dotted guide marks the configured altitude above the bank centre.
				local vertical_dots = math.clamp(math.floor(altitude / 5.0), 2, 18)
				for dot = 1, vertical_dots do
					add_world_dot(R.x, R.y, R.z + altitude * dot / vertical_dots, "altitude")
				end
				table.insert(status, string.format("BANK %d  |  HELI PATH: R %.0fm  ALT %.0fm", bank, orbit_radius, altitude))
			end
			local heli_state = if H and H.vehicle and exists_once(H.vehicle) then "SPAWNED"
				elseif H then "SPAWNING" elseif CFG.zone_helicopter_enabled then "WAITING" else "OFF"
			line ..= "  |  POLICE HELI: " .. heli_state
			if H then
				if H.vehicle then add_entity(H.vehicle, string.format("B%d HELI", bank), 3, "vehicle", true) end
				if H.pilot then add_entity(H.pilot, string.format("B%d PILOT", bank), 1, "ped", true) end
			end
		end
		table.insert(status, line)
	end
	for bank, Z in pairs(SLOW.heist.zones) do add_group(Z.i or bank, Z, true) end
	for bank, R in pairs(SLOW.heist.responses) do add_group(bank, R, false) end
	for ent, id in pairs(ESP.marks) do
		if CFG.responding_unit_esp ~= true or not seen[ent] or not exists_once(ent) then
			DeathSquad.blip_away(id) -- asked again until it is gone
			ESP.marks[ent] = nil
		end
	end
	if ESP.marks_failed then
		for ent in pairs(ESP.marks_failed) do
			if not exists_once(ent) then ESP.marks_failed[ent] = nil end
		end
	end
	if CFG.responding_unit_esp == true and not ESP.logged and #items > 0 then
		ESP.logged = true
		if LOGS then log_(string.format("[ZED_BankHeist] unit ESP active: %d labels on screen", #items)) end
	end
	ESP.items, ESP.status = items, status
	ESP.path = heli_path_items
end

-- THE PEN OF ALL ESP (build .240). The game shows 400 pieces a frame for all scripts together and every LETTER is one: with labels, menu and props on, the mod was at the limit all the time
-- (vise.log of build .238: 12,242 warnings "script sprites 360/400"), so labels, and whatever was drawn after them, were missing or came and went. The ESP now draws with VISE's own overlay,
-- which has no such limit, and leaves the 400 to the prompts, signs and puzzles. Without the overlay (enable_overlay = false in vise.ini) it draws as before.
-- pen() = the pen for this frame: Draw.width / height / cap_size / count / rect / shape / text, as with UI.draw. Its pieces are collected in the tick and drawn by the overlay.
local Over = { list = {} :: { any }, n = 0, frame = -1, seen = 0, beat = 0, idle = 0, scale = 0.7 / 0.526 } :: any -- scale: ui_kit counts the em, the overlay the line height
function Over.width(): number return UI.draw.width() end
function Over.height(): number return 1080 end
function Over.cap_size(cap: number, _face: any): number return cap / 0.7 end
function Over.count(): number return 0 end
local function add_piece(kind: number, x: number, y: number, w: any, h: any, c: any, align: any): ()
	local now = Core.frame()
	if Over.frame ~= now then Over.frame, Over.n = now, 0 end
	if Over.n >= 1500 or x ~= x or y ~= y or math.abs(x) > 1e5 or math.abs(y) > 1e5 then return end
	Over.n += 1
	local p = Over.list[Over.n]
	if not p then
		p = {}
		Over.list[Over.n] = p
	end
	p[1], p[2], p[3], p[4], p[5], p[10] = kind, x, y, w, h, align
	if c then p[6], p[7], p[8], p[9] = c[1] / 255, c[2] / 255, c[3] / 255, c[4] or 1 else p[6], p[7], p[8], p[9] = 1, 1, 1, 1 end
end
function Over.rect(x: number, y: number, w: number, h: number, c: any): () add_piece(1, x, y, w, h, c, 0) end
function Over.shape(_name: string, x: number, y: number, w: number, h: number, c: any): () add_piece(1, x, y, w, h, c, 1) end
function Over.text(s: string, x: number, y: number, o: any): () add_piece(2, x, y, tostring(s), (o.size or 14) * Over.scale, o.color, o.align == "center" and 1 or o.align == "right" and 2 or 0) end
local function over_draw(): () -- in the overlay's callback: no question to the game in here
	Over.beat = Core.frame()
	-- the game rests (pause menu, loading): what was drawn last goes away
	if Over.seen ~= Over.frame then Over.seen, Over.idle = Over.frame, 0 else Over.idle += 1 end
	if Over.n == 0 or Over.idle > 12 or Core.frame() - Over.frame > 2 then return end
	local ui = (vise :: any).ui
	local W, H = ui.viewport_size()
	if type(W) ~= "number" or W < 1 or H < 1 then return end
	local kx, ky = W / UI.draw.width(), H / 1080
	for i = 1, Over.n do
		local p = Over.list[i]
		local x, y, a = p[2] * kx, p[3] * ky, p[9]
		if p[1] == 1 then ui.draw_rect(x, y, p[4] * kx, p[5] * ky, p[6], p[7], p[8], a, p[10] == 1 and p[4] * kx / 2 or 0)
		else
			local size = p[5] * ky
			y -= size * 0.285 -- the kit counts from the top of the capitals
			ui.draw_text_px(x + 1, y + 1, p[4], size, 0, 0, 0, a * 0.85, 1, p[10])
			ui.draw_text_px(x, y, p[4], size, p[6], p[7], p[8], a, 1, p[10])
		end
	end
end
if UI and type((vise :: any).ui) == "table" and type((vise :: any).ui.on_hud) == "function" and type((vise :: any).ui.draw_text_px) == "function" and type((vise :: any).ui.viewport_size) == "function" then
	Over.ready = pcall((vise :: any).ui.on_hud, function()
		if Over.broken then return end
		local ok, err = pcall(over_draw)
		if not ok then
			Over.broken = true
			if LOGS then log_("ESP: the overlay does not work, back to the game's own pieces: " .. tostring(err)) end
		end
	end)
end
local function pen(): any
	local over = Over.ready == true and not Over.broken and Over.beat > 0 and Core.frame() - Over.beat < 60
	if over ~= Over.on and Core.frame() > 120 then
		Over.on = over
		if LOGS then log_(over and "ESP: drawn with VISE's overlay, no limit of 400 pieces" or "ESP: VISE's overlay is off, drawn with the game's pieces (400 a frame)") end
	end
	return over and Over or UI.draw
end

-- ALL OF IT off, again: on ("ALL ESP" in the menu, esp_key, Numpad +), without touching the settings. Only where debug_esp = true, so only in
-- DEVELOPMENT; in INSTALL_RELEASES the key does nothing. Off means the switches themselves are false: nothing is searched or drawn meanwhile.
-- What comes back is what was on before. After a restart everything is as the settings say.
ESP.hidden = false
local SWITCHES = { "xyz_esp", "prop_esp", "responding_unit_esp", "show_officer_count", "zone_helicopter_path_esp", "redzone_esp" }
local BIG_SWITCHES = { "door_esp", "card_esp", "room_esp" }
local before = {} :: { [string]: any }
local function turn(cfg: any, names: { string }, on: boolean): ()
	for _, name in ipairs(names) do
		if not on then
			before[name], cfg[name] = cfg[name], false
		elseif before[name] ~= nil then
			cfg[name] = before[name]
		end
	end
end
function ESP.all(on: boolean, quiet: boolean?): ()
	if CFG.debug_esp ~= true or on == not ESP.hidden then return end
	ESP.hidden = not on
	turn(CFG, SWITCHES, on)
	if ESP.big_cfg then turn(ESP.big_cfg, BIG_SWITCHES, on) end -- not loaded yet: ESP.big_one does it
	if not on then
		ESP.units_clear()
		ESP.units_empty()
		ESP.circles_clear()
	end
	if LOGS then log_("all ESP " .. (on and "on" or "off")) end
	if not quiet then Notice.show(on and "esp_on" or "esp_off") end -- the menu shows it itself
end

-- ===== 2. ON THE SCREEN: units, doors, rooms, cards =====
-- Its place in the order of the HUD callbacks is kept on purpose: what is registered last is dropped first.
function ESP.start(): ()
	if UI then
		pcall(function()
			local CustomPrompt = require("ZED_Core/ZED_CustomPrompt") -- its faded prompts are drawn first, so they always get their sprites
			CustomPrompt.after(function(_kit: any, _dt: number, okf: boolean, spent: any)
				if ESP.hidden then return end -- switched off with the key; the prompts above are part of the game
				local Draw = pen()
				local free = Draw == Over -- no limit
				local words = free and Over.text or UI.text
				-- Big One door ESP: same projection + UI.text path as the unit labels below. The list comes from ESP.doors_fill;
				-- switches live in settings big_one (door_esp, ...).
				local DD = ESP.DOORS
				if SLOW.big_ui == true and DD and DD.on and DD.list and #DD.list > 0 then
					local bx, by = buffer.create(4), buffer.create(4)
					-- The game drops UI sprites past 400 a frame (one per letter, shared by every script): spend at most this many here.
					local left = #ESP.items > 0 and 150 or 230
					if ESP.ROOMS and ESP.ROOMS.on then left = #ESP.items > 0 and 60 or 90 end -- leaves room for the boundary dots
					if CFG.xyz_esp == true then left = math.min(left, 60) end -- the xyz numbers need room as well
					if okf then left = math.max(30, left - spent) end
					if free then left = 1e9 end
					local function put(text: string, sx: number, sy: number, colour: any): boolean
						local cost = #string.gsub(text, " ", "")
						if cost > left then return false end
						left -= cost
						words(text, sx, sy, { size = 14, face = "condensed", align = "center", capline = true, tracking = 0.8, color = colour })
						return true
					end
					local shown, full = 0, 0
					for _, d in ipairs(DD.list) do -- nearest first
						local okp, vis = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2], d.x, d.y, d.z, bx, by)
						if okp and vis == true then
							local px, py = buffer.readf32(bx, 0), buffer.readf32(by, 0)
							if px >= 0 and px <= 1 and py >= 0 and py <= 1 then
								local sx, sy = px * Draw.width(), py * Draw.height()
								local colour = d.open and { 120, 255, 140, 1 } or d.snap and { 255, 190, 70, 1 } or { 255, 110, 100, 1 }
								-- far doors show only their name (the colour tells the state), so every door fits into the sprite budget
								if not put(d.d <= 15.0 and string.format("%s %dm", d.text, math.floor(d.d + 0.5)) or d.name, sx, sy, colour) then break end
								shown += 1
								-- the two nearest doors on screen also show how they open, where they are and their offset
								if full < 2 and d.d <= DD.detail then
									full += 1
									put(d.line2, sx, sy + 18, colour)
									put(d.line3, sx, sy + 36, { 205, 225, 255, 1 })
									put(d.line4, sx, sy + 54, { 205, 225, 255, 1 })
								end
							end
						end
					end
					DD.frames = (DD.frames or 0) + 1
					if DD.frames == 1 or DD.frames == 600 or DD.frames == 6000 then
						if LOGS then log_(string.format("door ESP hud: frame %d, %d door(s) in range, %d on screen", DD.frames, #DD.list, shown)) end
					end
				end
				-- Big One boundary ESP: dots in the colour of the room kind (list: ESP.rooms_fill).
				local RE = ESP.ROOMS
				if SLOW.big_ui == true and RE and (#RE.list > 0 or (RE.items and #RE.items > 0)) then
					local COL = {
						public = { 60, 255, 90, 1 }, stairs = { 170, 255, 60, 1 }, staff = { 255, 225, 40, 1 }, backstairs = { 255, 140, 30, 1 },
						office = { 70, 140, 255, 1 }, security = { 200, 90, 255, 1 }, server = { 40, 225, 255, 1 }, vault = { 255, 50, 50, 1 },
						garage = { 200, 140, 80, 1 }, roof = { 255, 255, 255, 1 }, outside = { 150, 150, 150, 1 }, redzone = { 255, 70, 170, 1 },
					}
					local cx, cy, cz = nat(N.CAM_COORD)
					local rx, _, rz = nat({ "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3" }, 2)
					local fov = nat({ "CAMERA::GET_FINAL_RENDERED_CAM_FOV", "->f32" })
					if type(cx) == "number" and type(rx) == "number" and type(rz) == "number" and type(fov) == "number" and fov > 1 then
						local W, HH = Draw.width(), Draw.height()
						local focal = HH / 2 / math.tan(math.rad(fov) / 2)
						local sp, cp, sy, cyw = math.sin(rx), math.cos(rx), math.sin(rz), math.cos(rz)
						local function spot(px: number, py: number, pz: number): (number?, number?)
							local dx, dy, dz = px - cx, py - cy, pz - cz
							local depth = -dx * sy * cp + dy * cyw * cp + dz * sp
							if depth < 0.3 then return nil, nil end
							local u = W / 2 + (dx * cyw + dy * sy) / depth * focal
							local v = HH / 2 - (dx * sy * sp - dy * cyw * sp + dz * cp) / depth * focal
							if u < 0 or u > W or v < 0 or v > HH then return nil, nil end
							return u, v
						end
						-- The game allows 400 sprites a frame for all scripts together and VISE warns at 360 (reached with 130 dots, log 2026-12-30).
						-- So the dots take what this frame has left: pieces drawn so far, plus 90 kept free for our own texts and what comes after.
						local budget = #ESP.items > 0 and 45 or 80
						local okd, drawn = pcall(function() return (Draw :: any).count() end)
						if okd and type(drawn) == "number" then budget = math.clamp(250 - drawn, 0, budget) end
						if CFG.xyz_esp == true then budget = math.min(budget, 45) end
						if free then budget = 400 end
						for _, d in RE.list do -- nearest first
							if budget <= 0 then break end
							local u, v = spot(d.x, d.y, d.z)
							if u and v then
								budget -= 1
								local size = math.clamp(34 / math.max(1.0, d.d), 4, 9)
								Draw.shape("circle", u - size / 2, v - size / 2, size, size, COL[d.kind] or COL.outside)
							end
						end
						if RE.labels then
							local shown, used = 0, {}
							for _, l in RE.labels do
								if shown >= 4 then break end
								local u, v = spot(l.x, l.y, l.z)
								if u and v and not used[l.kind] then
									used[l.kind] = true
									words(string.upper(l.name), u, v + shown * 4, { size = 15, face = "condensed", align = "center", capline = true, color = COL[l.kind] or COL.outside })
									shown += 1
								end
							end
						end
						-- card finder: the name on the spot itself, and a line at the bottom that also helps when it is behind her or on another floor
						for i, it in ipairs(RE.items or {}) do
							if i > 3 then break end
							local gold = { 255, 200, 60, 1 }
							local u, v = spot(it.x, it.y, it.z)
							if u and v then
								Draw.shape("circle", u - 5, v - 5, 10, 10, gold)
								words(it.name, u, v - 22, { size = 15, face = "condensed", align = "center", capline = true, color = gold })
							end
							words(string.upper(it.name .. ": " .. it.text), W / 2, HH - 60 - i * 24, { size = 16, face = "condensed", align = "center", capline = true, color = gold })
						end
						if RE.on then words(string.upper("You are in: " .. RE.name .. (RE.free and "" or " - restricted")), W / 2, HH - 60,
							{ size = 17, face = "condensed", align = "center", capline = true, color = COL[RE.here or "outside"] or COL.outside }) end
					end
				end
				if CFG.responding_unit_esp ~= true and CFG.zone_helicopter_path_esp ~= true then return end
				for _, item in ipairs(ESP.items) do
					local x, y = item.x * Draw.width(), item.y * Draw.height()
					local colour = if item.colour == 1 then { 115, 255, 155, 1 } else { 100, 205, 255, 1 }
					local opts = { size = 14, face = "condensed", align = "center", capline = true, tracking = 0.8, color = colour }
					-- No shadow copy: ui_kit draws one sprite per glyph, so it doubled the HUD cost per label.
					words(item.text, x, y, opts)
				end
				for _, dot in ipairs(ESP.path) do
					local x, y = dot.x * Draw.width(), dot.y * Draw.height()
					local colour = if dot.kind == "altitude" then { 255, 205, 90, 1 } else { 100, 205, 255, 1 }
					Draw.rect(x - 2.0, y - 2.0, 4.0, 4.0, colour)
				end
				for n, line in ipairs(ESP.status) do
					words(line, ESP.prop_menu and ESP.prop_menu.open and 296 or 26, 132 + (n - 1) * 23, -- beside the menu
						{ size = 15, face = "condensed", align = "left", capline = true, color = { 105, 220, 255, 1 } })
				end
			end)
		end)
	end
end

-- ===== 2b. XYZ: numbers for moving borders and prompts (as wished by the user, 2026-12-31) =====
-- Always on in DEVELOPMENT (xyz_esp), off and on together with all the others by esp_key (Numpad +); never in INSTALL_RELEASES. xyz_save_key
-- (Numpad *) writes the same numbers to vise.log, ready to paste. On the screen: where she stands, what the middle of the
-- screen points at, and the nearest corners, places and prompts with their names. It takes what the other labels leave of the 400 letters a frame, the nearest first.
--   "B3 PC"            bank 3 of ZED_Vaults.luau, its place "pc" (door, cancel, pc, leave, bank, box)      "B3 AREA 5" = corner 5 of its outline
--   "STAFF #2 CORNER 3"  room 2 of SLOW.BUILT.heist_rooms in ZED_BigData.luau, corner 3
--   "\"USE SECURITY CARD\""  a prompt that is there now; a door's: handle / reader in the door list of ZED_Settings.luau
ESP.points, ESP.aim = {}, nil :: any
local function xyz_on(): boolean return CFG.debug_esp == true and CFG.xyz_esp == true and not ESP.hidden end
-- Where she is, asked every frame. NOT SLOW.at: away from the small banks the main tick rests and does not renew it, so at the big bank the numbers
-- did not show, or stood still (reported by the user, build .183).
ESP.here = nil :: any
local function here_now(): ()
	local her = nat(N.PLAYER_PED_ID)
	local x, y, z = nil, nil, nil
	if her then x, y, z = nat(N.GET_ENTITY_COORDS, her, true) end
	ESP.here = type(x) == "number" and { x = x, y = y, z = z, h = tonumber(nat(N.GET_ENTITY_HEADING, her)) or 0.0, ped = her } or nil
end
local function fresh_points(near: any, x: number, y: number, z: number): ()
	local list = {}
	local function add(name: string, px: any, py: any, pz: any, code: string, reach: number?): ()
		if type(px) ~= "number" or type(py) ~= "number" or type(pz) ~= "number" or math.abs(pz - z) > 3.0 then return end
		local d = math.sqrt((px - x) ^ 2 + (py - y) ^ 2)
		if d <= (reach or 9.0) then list[#list + 1] = { name = name, x = px, y = py, z = pz, d = d, code = code } end
	end
	for _, p in ipairs(require("ZED_Core/ZED_CustomPrompt").each()) do
		add('"' .. p.text .. '"', p.x, p.y, p.z, string.format('prompt "%s" (%s)', p.text, p.slot), 6.0)
	end
	local v = near(x, y, z, 200.0)
	for i, one in VAULTS do
		if one == v then
			for _, what in { "door", "cancel", "pc", "leave", "bank", "box" } do
				local ok, s = pcall(SLOW.spot, v, what)
				local same = nil
				for _, q in list do if ok and type(s) == "table" and q.bank == i and dist(q.x, q.y, q.z, s.x, s.y, s.z) < 0.05 then same = q end end
				if same then -- several places on one spot: one label
					same.name ..= " " .. string.upper(what)
					same.code ..= " + " .. what
				elseif ok and type(s) == "table" then add(string.format("B%d %s", i, string.upper(what)), s.x, s.y, s.z, string.format("bank %d, %s", i, what)) if #list > 0 then list[#list].bank = list[#list].bank or i end end
			end
			for k, a in ipairs(v.area or {}) do add(string.format("B%d AREA %d", i, k), a.x, a.y, a.z, string.format("bank %d, outline corner %d of %d", i, k, #v.area)) end
		end
	end
	for i, r in ESP.room_list and ESP.room_list() or {} do
		for k, a in ipairs(r.pts) do
			add(string.format("%s #%d CORNER %d", string.upper(r.kind), i, k), a.x, a.y, a.z or r.z, string.format("big bank, room %d (%s), corner %d of %d", i, r.kind, k, #r.pts))
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	ESP.points = list
end
-- what the middle of the screen points at
local function fresh_aim(): ()
	ESP.aim = nil
	local cx, cy, cz = nat(N.CAM_COORD)
	local rx, _, rz = nat(N.CAM_ROT, 2)
	if type(cx) ~= "number" or type(rx) ~= "number" or type(rz) ~= "number" then return end
	if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
	local c = math.cos(rx) * 40.0
	local probe = nat(N.LOS_PROBE, cx, cy, cz, cx - math.sin(rz) * c, cy + math.cos(rz) * c, cz + math.sin(rx) * 40.0, -1, ESP.here.ped, 4)
	if type(probe) ~= "number" or probe == 0 then return end
	local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
	if buffer.readi32(hit, 0) == 0 then return end
	local e = buffer.tostring(he)
	ESP.aim = { x = buffer.readf32(hp, 0), y = buffer.readf32(hp, 4), z = buffer.readf32(hp, 8), model = vise.native.handle_valid(e) and nat(N.GET_ENTITY_MODEL, e) or nil }
end
local function xyz_write(): ()
	local at = ESP.here
	if not at then return end
	local h, a = at.h, ESP.aim
	if LOGS then log_(string.format("xyz: she stands at { x = %.3f, y = %.3f, z = %.3f, h = %.4f }", at.x, at.y, at.z, h)) end
	if a then if LOGS then log_(string.format("xyz: she points at { x = %.3f, y = %.3f, z = %.3f }, %s", a.x, a.y, a.z, a.model and "object " .. tostring(a.model) or "part of the building")) end end
	for i = 1, math.min(8, #ESP.points) do
		local p = ESP.points[i]
		if LOGS then log_(string.format("xyz: %s = { x = %.3f, y = %.3f, z = %.3f }, %.2f m from her: %+.3f, %+.3f, %+.3f", p.code, p.x, p.y, p.z, p.d, at.x - p.x, at.y - p.y, at.z - p.z)) end
	end
	if ESP.props_write then ESP.props_write() end
	Notice.show("xyz_saved")
end
local xyz_tick: any = nil -- run in the tick of ESP.overlay
local function xyz_start(near: any): ()
	local wait, frame = 0.0, 0
	xyz_tick = function(dt: number)
		local props = CFG.debug_esp == true and CFG.prop_esp == true and not ESP.hidden
		if not (xyz_on() or props) or not vise.native.available() then ESP.here, ESP.props = nil, {} return end
		here_now()
		if not ESP.here then return end
		frame += 1
		if props then
			local ok, err = pcall(ESP.props_scan, dt or 0.0)
			if not ok then if LOGS then log_("prop ESP: " .. tostring(err)) end end
		else ESP.props = {} end
		if not xyz_on() then
			if SLOW.key_just(CFG.xyz_save_key) then xyz_write() end
			return
		end
		if frame % 3 == 0 then pcall(fresh_aim) end -- twenty times a second
		wait -= dt or 0.0
		if wait <= 0 then
			wait = 0.2
			local ok, err = pcall(fresh_points, near, ESP.here.x, ESP.here.y, ESP.here.z)
			if not ok then if LOGS then log_("xyz ESP: " .. tostring(err)) end end
		end
		if SLOW.key_just(CFG.xyz_save_key) then xyz_write() end
	end
	if not UI then return end
	UI.hud(function(_dt: number)
		local at = ESP.here
		if not at or not xyz_on() or SLOW.big_puzzle or (UI.busy and UI.busy()) then return end
		local Draw = pen()
		local okc, used = pcall(function() return (Draw :: any).count() end)
		local left = Draw == Over and 1e9 or math.clamp(345 - (okc and type(used) == "number" and used or 150), 60, CFG.prop_esp == true and 110 or 170) -- letters
		local size = Draw.cap_size and Draw.cap_size(13, "condensed") or 19
		local function text(s: string, x: number, y: number, c: any, align: string): () left -= #string.gsub(s, " ", "") Draw.text(s, x, y, { size = size, face = "condensed", capline = true, align = align, color = c }) end
		local WHITE, GOLD, CYAN = { 255, 255, 255, 1 }, { 255, 205, 60, 1 }, { 90, 220, 255, 1 }
		text(string.format("YOU %.2f %.2f %.2f H %.2f", at.x, at.y, at.z, at.h), 30, 520, WHITE, "left")
		if ESP.aim then
			text(string.format("AIM %.2f %.2f %.2f", ESP.aim.x, ESP.aim.y, ESP.aim.z), 30, 542, CYAN, "left")
			Draw.shape("circle", Draw.width() / 2 - 3, 537, 6, 6, CYAN)
		end
		local bx, by, shown = buffer.create(4), buffer.create(4), 0
		for _, p in ipairs(ESP.points) do
			if shown >= 5 or left < #p.name + 22 then break end
			local ok, vis = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2], p.x, p.y, p.z, bx, by)
			local u, w = buffer.readf32(bx, 0), buffer.readf32(by, 0)
			if ok and vis == true and u > 0 and u < 1 and w > 0 and w < 1 then
				shown += 1
				local sx, sy = u * Draw.width(), w * 1080
				Draw.shape("circle", sx - 4, sy - 4, 8, 8, GOLD)
				text(p.name, sx, sy - 40, GOLD, "center")
				text(string.format("%.2f %.2f %.2f", p.x, p.y, p.z), sx, sy - 21, WHITE, "center")
			end
		end
	end)
end

-- ===== 2c. PROPS: every object around her (as wished by the user, 2026-12-31) =====
-- prop_esp, switched in the menu (esp_key, Numpad +); never in INSTALL_RELEASES. A dot on every object within prop_esp_range. The game shows 400 letters a
-- frame for all scripts, so not every object can have all its numbers at once: the one nearest to the middle of the screen has name, id, place and offset, the next ones
-- their name and distance. xyz_save_key (Numpad *) writes ALL of them with everything to vise.log.
--   OFF = where it is from her, turned with her: right, forwards, up in metres (minus = left, behind, below)     ORANGE = made by this mod
-- The table of all objects of the game (27,500 places) is only READ, with vise.memory, as for the door scan further down: a read cannot crash the game.
-- NEVER VISE::_POOL_SNAPSHOT with 2 (objects): it has the game make a handle for every object of the map, and the game stopped itself (build .216, a few seconds after the
-- start, launcher.log: 0x80000003 in the game's function that makes handles, called by VISE). Only the prop in the middle of the screen gets one, for its heading.
ESP.props = {} :: { any }
-- MEMORY: VISE gives a script 16 MB. A small table for each of the 10,000 objects of the game was 3 MB and more, and together with the door scan the mod ran out of it (vise.log of build
-- .233, "not enough memory": the puzzle on the roof broke off half open). So they stand in ONE buffer, 32 bytes each: word u32, flags u16 (1 = its place is known), number of its id u16,
-- x y z f32, address of its kind f64. Only what is near her becomes a table.
local PROP = { at = 0, wait = 0.0, round = 0, buf = nil :: any, ids = {} :: { string }, heads = {} :: { [number]: any }, todo_list = {} :: { number }, names = nil :: any, models = {} :: any } :: any
local ROW = 32
local function prop_id(m: any): string return "0x" .. string.upper(string.sub(tostring(m), 3)) end
local function name_key(id: string): number? return tonumber(string.sub(id, -12), 16) end
local function prop_names(): () -- the ids of the known names, 40 in a frame. Only where the name stands in the text is kept: place * 256 + length
	if PROP.names == nil then PROP.names, PROP.name_at = {}, 1 end
	if not PROP.name_at then return end
	for _ = 1, 40 do
		local a, b = string.find(Debug.PROP_NAMES, "%S+", PROP.name_at)
		if not a or not b then PROP.name_at = nil return end
		PROP.name_at = b + 1
		local ok, id = pcall(vise.mm3_64, (string.gsub(string.sub(Debug.PROP_NAMES, a, b), "^%*", "prop_am_")))
		local key = ok and id ~= nil and name_key(prop_id(id))
		if key then PROP.names[key] = a * 256 + (b - a) end
	end
end
local function prop_name(id: string?): string?
	local key = id and name_key(id)
	local at = key and PROP.names[key]
	if not at then return nil end
	local a = math.floor(at / 256)
	return (string.gsub(string.sub(Debug.PROP_NAMES, a, a + at % 256), "^%*", "prop_am_"))
end
local function prop_offset(p: any): (number, number, number)
	local at = ESP.here
	local dx, dy, c, s = p.x - at.x, p.y - at.y, math.cos(at.h), math.sin(at.h)
	return dx * c + dy * s, -dx * s + dy * c, p.z - at.z
end
local function prop_table(): boolean -- where the table is; false = not in this game version
	if not PROP.base then
		local ok, v = pcall(vise.native.call, "VISE::_GAME_IMAGE_BASE", "->u64")
		PROP.base = ok and type((vise :: any).memory) == "table" and tonumber(v) or nil
	end
	local pool = PROP.base and ESP.mem(PROP.base + 0xABBE2E8, 8)
	local head = pool and ESP.mem(ESP.mem_ptr(pool, 0), 0x38)
	if head then
		PROP.items, PROP.stride, PROP.cap = ESP.mem_ptr(head, 0), buffer.readu32(head, 8), buffer.readu32(head, 12)
		PROP.slots, PROP.mask = ESP.mem_ptr(head, 0x28), buffer.readu32(head, 0x30)
		if PROP.cap >= 1 and PROP.cap <= 65536 and (not PROP.buf or buffer.len(PROP.buf) ~= PROP.cap * ROW) then PROP.buf = buffer.create(PROP.cap * ROW) end
	end
	if not head or PROP.stride ~= 0x110 or PROP.cap < 1 or PROP.cap > 65536 or PROP.items < 65536 or PROP.slots < 65536 then
		PROP.wait = 5.0 -- perhaps the game is not ready yet
		if not PROP.told then PROP.told = true if LOGS then log_("prop ESP: the table of the objects is not there (yet), tried again every 5 s") end end
		return false
	end
	return true
end
-- One read costs up to half a millisecond in the game: 60 to 120 of them in every frame took 36 to 125 ms and halved the frames (vise.log, build .217). So now a frame has
-- BUDGET seconds for all of this, measured, and at most READS reads. What was read is remembered: from the second round on only new objects and those near her are read again.
local BUDGET, READS = 0.0008, 3
local WINDOW = 15 -- objects of 0x110 bytes in one read of at most 4096
local function clock(): number
	local ok, t = pcall(function() return (vise :: any).time.clock() end)
	return ok and type(t) == "number" and t or 0.0
end
local function prop_round_end(at: any, range: number): ()
	local M, list, K = ESP.prop_menu, {}, PROP.buf
	local ours = {}
	for e in pairs(SLOW.MINE) do
		local x, y, z = nil, nil, nil
		if exists(e) then x, y, z = nat(N.GET_ENTITY_COORDS, e, true) end
		if type(x) == "number" then -- by its place in squares of 0.2 m: the vault has 300 of them, comparing every prop with each was too much for one frame
			local k = math.floor(x * 5) * 100000 + math.floor(y * 5)
			ours[k] = ours[k] or {}
			table.insert(ours[k], { x, y, z })
		end
	end
	local function is_ours(px: number, py: number, pz: number): boolean?
		for _, dx in { -0.05, 0.05 } do
			for _, dy in { -0.05, 0.05 } do
				for _, q in ours[math.floor((px + dx) * 5) * 100000 + math.floor((py + dy) * 5)] or {} do if dist(px, py, pz, q[1], q[2], q[3]) < 0.05 then return true end end
			end
		end
		return nil
	end
	for _, slot in ipairs(PROP.near) do
		local q = slot * ROW
		do
			local x, y, z = buffer.readf32(K, q + 8), buffer.readf32(K, q + 12), buffer.readf32(K, q + 16)
			local d = math.abs(x - at.x) <= range and math.abs(y - at.y) <= range and dist(at.x, at.y, at.z, x, y, z) or range + 1.0
			if d <= range then
				local id = PROP.ids[buffer.readu16(K, q + 6)]
				list[#list + 1] = { id = id, name = prop_name(id), x = x, y = y, z = z, d = d, h = PROP.heads[slot], slot = slot, ours = is_ours(x, y, z) }
			end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	ESP.props = list
	M.age, M.total = 0.0, PROP.total
	if not PROP.said then
		PROP.said = true
		if LOGS then log_(string.format("prop ESP: %d objects in the game, %d within %.0f m, first look took %.1f s", PROP.total, #list, range, PROP.took)) end
	end
end
function ESP.props_scan(dt: number): ()
	prop_names()
	local M, at = ESP.prop_menu, ESP.here
	-- the heading of the one in the middle of the screen, asked once: the game's own search by model and place gives its handle
	local m = ESP.prop_mid
	if m and m.h == nil and m.id and m.id ~= "?" then
		local e = Props.near(m.x, m.y, m.z, 0.3, m.id)
		m.h = e and vise.native.handle_valid(e) and tonumber(nat(N.GET_ENTITY_HEADING, e)) or false
		PROP.heads[m.slot] = m.h
	end
	if PROP.phase == nil then -- resting
		PROP.wait -= dt
		if not M.now and (not M.auto or PROP.wait > 0.0) then return end
		if not prop_table() then return end
		M.now = false
		PROP.phase, PROP.at, PROP.done, PROP.took, PROP.total = "slots", 0, 0, 0.0, 0
		table.clear(PROP.todo_list)
		PROP.round += 1
	end
	PROP.took += dt
	local start, reads = clock(), 0
	local keep = M.range + 25.0
	while reads < READS and (reads == 0 or clock() - start < BUDGET) do
		if PROP.phase == "slots" then -- which places are taken, 1024 in one read
			local n = math.min(1024, PROP.cap - PROP.at)
			local b = ESP.mem(PROP.slots + PROP.at * 4, n * 4)
			reads += 1
			if b then
				local band, get, mask, K = bit32.band, buffer.readu32, PROP.mask, PROP.buf
				for k = 0, n - 1 do
					local word = get(b, k * 4)
					local slot = PROP.at + k
					local q = slot * ROW
					if word ~= 0 and band(word, mask) == mask then
						PROP.total += 1
						if get(K, q) == word then
							-- one that is near her may have moved, the others now and then
							if band(buffer.readu16(K, q + 4), 1) == 1 and math.abs(buffer.readf32(K, q + 8) - at.x) < keep and math.abs(buffer.readf32(K, q + 12) - at.y) < keep
								or (slot + PROP.round) % 10 == 0 then table.insert(PROP.todo_list, slot) end
						else
							buffer.fill(K, q, 0, ROW)
							buffer.writeu32(K, q, word)
							PROP.heads[slot] = nil
							table.insert(PROP.todo_list, slot)
						end
					elseif get(K, q) ~= 0 then -- not there any more
						buffer.fill(K, q, 0, ROW)
						PROP.heads[slot] = nil
					end
				end
			end
			PROP.at += n
			if PROP.at >= PROP.cap then PROP.phase = "objects" end
		elseif PROP.done < #PROP.todo_list then -- where they are and what they are
			local first = PROP.todo_list[PROP.done + 1]
			local last = first
			local stop = PROP.done + 1
			while stop < #PROP.todo_list and PROP.todo_list[stop + 1] - first < WINDOW do
				stop += 1
				last = PROP.todo_list[stop]
			end
			local b = ESP.mem(PROP.items + first * PROP.stride, (last - first) * PROP.stride + 0x80)
			reads += 1
			for k = PROP.done + 1, stop do
				local slot = PROP.todo_list[k]
				local K, w, q = PROP.buf, slot * ROW, (slot - first) * PROP.stride
				if b and buffer.readu8(b, q + 0x30) == 4 then
					local x = buffer.readf32(b, q + 0x70) + 32.0 * buffer.readi16(b, q + 0x7C)
					local y = buffer.readf32(b, q + 0x74) + 32.0 * buffer.readi16(b, q + 0x7E)
					local z = buffer.readf32(b, q + 0x78)
					if PROP.heads[slot] ~= nil and dist(buffer.readf32(K, w + 8), buffer.readf32(K, w + 12), buffer.readf32(K, w + 16), x, y, z) > 0.05 then PROP.heads[slot] = nil end -- it moved
					buffer.writeu16(K, w + 4, 1)
					buffer.writef32(K, w + 8, x)
					buffer.writef32(K, w + 12, y)
					buffer.writef32(K, w + 16, z)
					local info = ESP.mem_ptr(b, q + 0x20)
					if buffer.readf64(K, w + 20) ~= info then
						buffer.writef64(K, w + 20, info)
						buffer.writeu16(K, w + 6, 0)
					end
				end
			end
			PROP.done = stop
		else -- the ids: only of those near her, each kind of object once
			-- The whole list is walked through once a round, in a frame of its own. Up to build .228 that was once for every new kind of object: near 3000 objects over the
			-- 120000 steps VISE allows, and the ESP stopped (vise.log)
			local K = PROP.buf
			if not PROP.no_id then PROP.no_id, PROP.near, PROP.look = {}, {}, 0 end
			if PROP.look < #PROP.todo_list then -- who is near her: 800 in a frame, the first time there are 10,000 (120000 steps are all VISE allows)
				for i = PROP.look + 1, math.min(PROP.look + 800, #PROP.todo_list) do
					local slot = PROP.todo_list[i]
					local q = slot * ROW
					if buffer.readu16(K, q + 4) == 1 and math.abs(buffer.readf32(K, q + 8) - at.x) < keep and math.abs(buffer.readf32(K, q + 12) - at.y) < keep then
						table.insert(PROP.near, slot)
						if buffer.readu16(K, q + 6) == 0 then table.insert(PROP.no_id, slot) end
					end
				end
				PROP.look += 800
				return
			end
			local want, info = nil, 0
			while not want and #PROP.no_id > 0 do
				local slot = table.remove(PROP.no_id)
				info = buffer.readf64(K, slot * ROW + 20)
				local id = PROP.models[info]
				if id then buffer.writeu16(K, slot * ROW + 6, id) else want = slot end
			end
			if not want then
				if reads > 0 then return end -- the end of the round, too, in a frame of its own
				PROP.phase, PROP.wait, PROP.no_id = nil, 1.0, nil
				prop_round_end(at, M.range)
				PROP.near = nil
				return
			end
			local v = info > 65536 and ESP.mem(info + 0x60, 8)
			reads += 1
			if #PROP.ids < 65000 then
				PROP.ids[#PROP.ids + 1] = v and string.format("0x%08X%08X", buffer.readu32(v, 4), buffer.readu32(v, 0)) or "?"
				PROP.models[info] = #PROP.ids
				buffer.writeu16(K, want * ROW + 6, #PROP.ids)
			end
		end
	end
end
function ESP.props_write(): ()
	if CFG.prop_esp ~= true or not ESP.here then return end
	local at, list = ESP.here, {}
	list[1] = string.format("props: %d within %.0f m of her at %.3f, %.3f, %.3f, heading %.4f", #ESP.props, ESP.prop_menu.range, at.x, at.y, at.z, at.h)
	for i, p in ipairs(ESP.props) do
		local r, f, u = prop_offset(p)
		list[#list + 1] = string.format("props: %d %s id %s { x = %.3f, y = %.3f, z = %.3f%s } %.2f m, offset right %+.3f forward %+.3f up %+.3f%s", i, p.name or "(name not known)", p.id, p.x, p.y, p.z,
			p.h and string.format(", h = %.4f", p.h) or "", dist(at.x, at.y, at.z, p.x, p.y, p.z), r, f, u, p.ours and ", OURS" or "")
	end
	list[#list + 1] = "props: end of the list"
	ESP.lines = list
end
-- THE MENU OF ALL ESP (esp_key, Numpad +, opens and closes it; wished by the user): every one with its own switch, all at once, and for the props how far, look again by
-- hand or by itself. Numpad 8 / 2 = up / down, 4 / 6 = change, 5 = press. The arrows and letters belong to the game. What is switched here stays until the game or the
-- script starts again, then ZED_Settings.luau counts; only how far and by itself or by hand are remembered.
ESP.prop_menu = { open = false, row = 1, range = 15.0, auto = true, now = false, age = 0.0, total = 0 } :: any
local STEPS = { 1, 2, 3, 5, 8, 10, 15, 20, 25, 30, 40, 50, 75, 100 }
local function menu_load(): ()
	local M = ESP.prop_menu
	M.range = math.clamp(tonumber(CFG.prop_esp_range) or 15.0, 1.0, 100.0)
	local ok, v = pcall(vise.storage.get, "zed_prop_esp")
	if ok and type(v) == "table" then
		if type(v.range) == "number" then M.range = math.clamp(v.range, 1.0, 100.0) end
		if type(v.auto) == "boolean" then M.auto = v.auto end
	end
end
local function menu_keep(): () pcall(vise.storage.set, "zed_prop_esp", { range = ESP.prop_menu.range, auto = ESP.prop_menu.auto }) end
-- one switch: its table (the big bank has its own settings, nil = it is not loaded yet), and what has to be tidied up when it goes off
local function switch(name: string, key: string, big: boolean?, off: any?): any
	local function cfg(): any
		if big then return ESP.big_cfg end
		return CFG
	end
	return {
		name = name,
		value = function(): string
			local c = cfg()
			if not c then return "NOT LOADED" end
			return (not ESP.hidden and c[key] == true) and "ON" or "OFF"
		end,
		use = function(): ()
			local c = cfg()
			if not c then return end
			local on = ESP.hidden or c[key] ~= true
			if ESP.hidden then -- all of it was off: only this one comes on
				ESP.all(true, true)
				for _, k in ipairs(SWITCHES) do CFG[k] = false end
				if ESP.big_cfg then for _, k in ipairs(BIG_SWITCHES) do ESP.big_cfg[k] = false end end
				ESP.borders = false
			end
			c[key] = on
			if not on and off then off() end
			if LOGS then log_("ESP menu: " .. name .. (on and " on" or " off")) end
		end,
	}
end
local function units_off(): ()
	ESP.units_clear()
	ESP.units_empty()
end
local ROWS = {
	{ name = "ALL ESP", value = function() return ESP.hidden and "OFF" or "ON" end, use = function() ESP.all(ESP.hidden, true) end },
	switch("POSITION", "xyz_esp"),
	switch("PROPS", "prop_esp"),
	{ name = "- RANGE", value = function() return string.format("%d M", ESP.prop_menu.range) end, step = function(more: boolean)
		local M = ESP.prop_menu
		local new = M.range
		if more then
			for _, s in ipairs(STEPS) do if s > M.range + 0.01 then new = s break end end
		else
			for k = #STEPS, 1, -1 do if STEPS[k] < M.range - 0.01 then new = STEPS[k] break end end
		end
		if new == M.range then return end
		M.range, M.now = new, true
		PROP.phase = nil -- a round that is under way still has the old one
		menu_keep()
	end },
	{ name = "- AUTO SCAN", value = function() return ESP.prop_menu.auto and "ON" or "OFF" end, use = function()
		ESP.prop_menu.auto = not ESP.prop_menu.auto
		menu_keep()
	end },
	{ name = "- SCAN NOW", value = function() return string.format("%d FOUND", #ESP.props) end, press = function() ESP.prop_menu.now, ESP.prop_menu.flash, PROP.phase = true, 0.4, nil end },
	switch("POLICE", "responding_unit_esp", false, units_off),
	switch("KILLS", "show_officer_count"),
	switch("HELI ROUTE", "zone_helicopter_path_esp"),
	switch("BANK CIRCLES", "redzone_esp", false, function() ESP.circles_clear() end),
	{ name = "BANK BORDERS", value = function() return (ESP.borders and not ESP.hidden) and "ON" or "OFF" end, use = function() if not ESP.hidden then ESP.borders = not ESP.borders end end },
	switch("BIG DOORS", "door_esp", true),
	switch("BIG CARDS", "card_esp", true),
	switch("BIG ROOMS", "room_esp", true),
	{ name = "SAVE TO LOG", press = function() xyz_write() end },
} :: { any }
-- does anything of the ESP have to be drawn? Away from the banks the whole drawing sleeps otherwise (ZED_DLC.luau)
function ESP.awake(): boolean
	return CFG.debug_esp == true and (ESP.prop_menu.open or not ESP.hidden and (CFG.prop_esp == true or CFG.xyz_esp == true))
end
function ESP.menu_tick(dt: number): () -- every frame, also while all of it is off
	local M = ESP.prop_menu
	for _ = 1, 10 do -- VISE takes 16 lines in a tick and drops the rest, so a long list goes out bit by bit
		local line = ESP.lines and table.remove(ESP.lines, 1)
		if not line then break end
		if LOGS then log_(line) end
	end
	M.flash = math.max(0.0, (M.flash or 0.0) - dt)
	if CFG.esp_key ~= "" and SLOW.key_just(CFG.esp_key) then
		M.open, M.drawn = not M.open, false
		if LOGS then log_("ESP menu: " .. (M.open and "opened" or "closed")) end
	end
	if not M.open then return end
	-- with Num Lock off Windows calls the numpad keys arrows
	if SLOW.key_just("NUMPAD8") or SLOW.key_just("UP") then M.row = (M.row - 2) % #ROWS + 1 end
	if SLOW.key_just("NUMPAD2") or SLOW.key_just("DOWN") then M.row = M.row % #ROWS + 1 end
	local less, more, press = SLOW.key_just("NUMPAD4") or SLOW.key_just("LEFT"), SLOW.key_just("NUMPAD6") or SLOW.key_just("RIGHT"), SLOW.key_just("NUMPAD5")
	local R = ROWS[M.row]
	if R.step then
		if less or more or press then R.step(not less) end
	elseif R.use then
		if less or more or press then R.use() end
	elseif (press or more) and R.press then R.press() end
end
local function menu_draw(Draw: any): ()
	local M = ESP.prop_menu
	local x, y, w, row = 30, 95, 250, 23 -- top left: the map is below, the position numbers under it
	local size = Draw.cap_size and Draw.cap_size(11, "condensed") or 16
	local WHITE, GREY, PINK, GREEN, RED = { 245, 245, 250, 1 }, { 170, 170, 185, 1 }, { 255, 130, 220, 1 }, { 110, 235, 140, 1 }, { 240, 110, 110, 1 }
	local function text(s: string, tx: number, ty: number, c: any, align: string): () Draw.text(s, tx, ty, { size = size, face = "condensed", capline = true, align = align, color = c }) end
	Draw.rect(x, y, w, 34 + #ROWS * row + 26, { 12, 12, 18, 0.9 })
	Draw.rect(x, y, w, 3, PINK)
	text("ESP", x + 12, y + 13, PINK, "left")
	for k, R in ipairs(ROWS) do
		local ry, on = y + 32 + (k - 1) * row, M.row == k
		if on then Draw.rect(x + 5, ry, w - 10, row - 2, { 255, 130, 220, (M.flash or 0.0) > 0.0 and 0.75 or 0.3 }) end
		text(R.name, x + 13, ry + 5, on and WHITE or GREY, "left")
		local v = R.value and R.value()
		if v then text(v, x + w - 13, ry + 5, v == "ON" and GREEN or v == "OFF" and RED or on and WHITE or GREY, "right") end
	end
	text("NUM 8 2 / 4 6 / 5", x + 13, y + 32 + #ROWS * row + 6, GREY, "left")
	if not M.drawn then
		M.drawn = true
		local okc, used = pcall(function() return (UI.draw :: any).count() end)
		if LOGS then log_("ESP menu: on the screen, the game's pieces in this frame " .. tostring(okc and used)) end
	end
end
local function props_start(): ()
	menu_load()
	if not UI then return end
	UI.hud(function(_dt: number)
		if ESP.prop_menu.open and CFG.debug_esp == true and not SLOW.big_puzzle and not (UI.busy and UI.busy()) then menu_draw(pen()) end
	end)
	UI.hud(function(_dt: number)
		if #ESP.props == 0 or not ESP.here or CFG.prop_esp ~= true or CFG.debug_esp ~= true or ESP.hidden or SLOW.big_puzzle or (UI.busy and UI.busy()) then return end
		local Draw = pen()
		local okc, used = pcall(function() return (Draw :: any).count() end)
		local left = Draw == Over and 1e9 or math.clamp(350 - (okc and type(used) == "number" and used or 250), 0, 200) -- what the others have left
		if left < 20 then ESP.prop_mid = nil return end
		local W, size = Draw.width(), Draw.cap_size and Draw.cap_size(11, "condensed") or 16
		local bx, by, seen, mid, best = buffer.create(4), buffer.create(4), {}, nil, 1e9
		for i, p in ipairs(ESP.props) do
			if i > 80 then break end
			local ok, vis = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2], p.x, p.y, p.z, bx, by)
			local u, w = buffer.readf32(bx, 0), buffer.readf32(by, 0)
			if ok and vis == true and u > 0.02 and u < 0.98 and w > 0.03 and w < 0.95 then
				local s = { p = p, x = u * W, y = w * 1080 }
				seen[#seen + 1] = s
				local off = (s.x - W / 2) ^ 2 + (s.y - 540) ^ 2
				if off < best then mid, best = s, off end
			end
		end
		local ORANGE, PINK, WHITE = { 255, 150, 60, 1 }, { 255, 130, 220, 1 }, { 235, 235, 240, 1 }
		local function text(str: string, x: number, y: number, c: any): boolean
			local cost = #string.gsub(str, " ", "")
			if cost > left then return false end
			left -= cost
			Draw.text(str, x, y, { size = size, face = "condensed", capline = true, align = "center", color = c })
			return true
		end
		local function dot(s: any, r: number): ()
			left -= 1
			Draw.shape("circle", s.x - r, s.y - r, r * 2, r * 2, s.p.ours and ORANGE or PINK)
		end
		ESP.prop_mid = mid and mid.p or nil
		if mid then -- all about the one in the middle
			local p = mid.p
			local r, f, u = prop_offset(p)
			dot(mid, 5)
			text(p.name or "NAME NOT KNOWN", mid.x, mid.y + 12, p.ours and ORANGE or PINK)
			text("ID " .. p.id, mid.x, mid.y + 28, WHITE)
			text(string.format("OFF %.2f %.2f %.2f", r, f, u), mid.x, mid.y + 44, WHITE)
			text(string.format("%.2f %.2f %.2f%s", p.x, p.y, p.z, p.h and string.format(" H %.2f", p.h) or ""), mid.x, mid.y + 60, WHITE)
		end
		for _, s in ipairs(seen) do if s ~= mid and left > 0 then dot(s, 3) end end
		local boxes = mid and { { mid.x, mid.y + 36, 60 } } or {}
		for _, s in ipairs(seen) do -- the others, nearest first, where there is room
			if s ~= mid then
				local free = true
				for _, b in boxes do if math.abs(b[1] - s.x) < 170 and math.abs(b[2] - (s.y + 14)) < b[3] then free = false end end
				if free then
					if not text(string.format("%s %.1fm", s.p.name and string.gsub(s.p.name, "^prop_am_", "") or s.p.id, dist(ESP.here.x, ESP.here.y, ESP.here.z, s.p.x, s.p.y, s.p.z)), s.x, s.y + 8, s.p.ours and ORANGE or PINK) then break end
					boxes[#boxes + 1] = { s.x, s.y + 14, 18 }
				end
			end
		end
	end)
end

-- ===== 3. THE SMALL BANKS: borders, circles on the map =====
-- debug overlay: every boundary around the nearest vault, drawn as dotted outlines (CFG.debug_key)
-- VEHICLE LOGGER (wished by the owner, build .269). Only reads, a few questions a frame, and writes at most four lines a frame (VISE takes 16). Every line begins with "VEHICLE n |". The names of the slots and
-- of the models are from Kerosene (data/vehicle_parts.txt, data/vehicles.txt, MIT License): the game itself only knows numbers.
local VL = { n = 0, queue = {} :: { any }, lines = {} :: { string }, car = nil :: any }
VL.SLOTS = [[
ACE68306=Sheen of paint 1;7F520968=Sheen of paint 2;05271C29=Sheen of paint 3;68DBE4F2=Sheen of paint 4;69D2023B=Sheen of paint 5;32A87BF6=Paint beside the first;5FBD8E4D=Rims;85BE39BE=Tires;9BBFB64C=slot 9BBFB64C;1966440B=slot 1966440B;
1324C9DA=Engine;3A25339A=Brakes;03BC4FB4=Transmission;E6DE018F=Suspension;CF237743=Nitrous / Boost;FB1F80FF=Engine Tune;76694229=Body Armour;C496B855=Tyre Armour;9C0E774C=Weight;
473253EA=Drivetrain;DA2AA669=Induction;BA5DEDEE=Air Intakes;8A4A3454=Race Prep;46E7A30F=Pro Builds;235E97C9=Air Filter;3BE36A74=Camshafts;21637767=Cooling;895FE9CB=Cylinder Head;
3850B474=Performance Exhaust;8A9ADBB6=Exhaust Manifold;53964537=Fuel System;6D5207FA=Ignition;845694EE=Intake Manifold;2B3E2378=Pistons;EFF9F698=Valves;975AC445=Wheels;
70CC453C=Wheel Size;011A656D=Wheel Size (Front);F58F0E57=Wheel Size (Rear);39D5E253=Rim Size;C603838C=Rim Size (Front);8CBB1281=Rim Size (Rear);AFF34718=Wheel Width;
5B3D6626=Wheel Width (Front);3E67C803=Wheel Width (Rear);22102152=Camber;F75A745A=Camber (Front);96C92330=Camber (Rear);2709D15C=Track Width;45331854=Track Width (Front);
7C20A488=Track Width (Rear);6132676B=Rim Offset;53C722E4=Rim Offset (Front);3DB98196=Rim Offset (Rear);8B99C9BC=Wheel Spacing;E2CC7268=Wheel Spacing (Front);
79259AC6=Wheel Spacing (Rear);5DABD1FE=Ride Height (Front);D2BA6A19=Ride Height (Rear);90C4FF07=Tires;113E14BB=Tires (Rear);17937B6A=Tire Sidewall;892F1B11=Tire Tread;
40665BB5=Tire Grip;BCBDA116=Tire Removal;1E262ED5=Tire Lettering;07BE9004=Center Caps;9A861297=Rim Cap Stickers;607F6345=Rim Livery;E3BFB1AC=Rim Colorway;9377C44B=Factory Rims;
69916BD7=Rim Paint Type;814A6407=Brake Discs;E2F7859B=Calipers;DDB76582=Caliper Stickers;EC1EC086=Caliper Angle (Front);13A1A102=Caliper Angle (Rear);7280F71F=Brake Sets;
FDB508CB=Primary Paint;96853611=Secondary Paint;5A3D8325=Pearlescent / Third Paint;E2A9482F=Fourth Paint;CA4430C4=Fifth Paint;6111A819=Primary Premix;0EE0D415=Secondary Premix;
AF7C31EC=Third Premix;6B7CD98D=Fourth Premix;FCC27E2B=Fifth Premix;45080836=Factory Paint;1B060A0C=Paint Type;805D8F10=Livery / Wrap;46268FEE=Livery Layer 2;D2D6ADDC=Trim;
CA4AD6F8=Stickers;22C10B34=Sticker;FA976E8F=Partner Tags;316CE5E1=Boat Name;1A98695D=Boat Number;CBA0B672=Boat Number Removal;578DE5E6=Sign Colour;0DE015EA=Emergency Number;
D73595A6=Flight Number;2F888063=Taxi Number;9DC13F7C=Train Number;62193769=Bus Route Signs;87367F06=Dealer Window Banner;6C5A65DF=Dealer Price Sticker;0E13A5CB=Dealer Window Sticker;
A8729566=Headlight Stickers;39352203=Outboard Stickers;7FB0F9CC=Train Route Signs;655AFDAE=Truck Back Stickers;573F2FF0=Warning Stickers;5D86BFB4=L Plate;B341236F=Side Window Stickers;
AE6293FD=Windscreen Stickers;574AC2CD=Rear Window Stickers;6AE72F96=Sun Strip;9128A436=Rear Window Decal (Pickup);12E67559=Rear Window Decal (Small);9D8534A4=Rear Window Decal (Medium);
90F3C780=Rear Window Decal (Large);24976C6B=Rear Window Decal (Full);129C95B7=Bike Colorway;F7BA2819=Bike Engine Colorway;A111027A=Bike Exhaust Colorway;19B52CA7=Bike Trim Colorway;
EE4632B2=Boat Paint Layout;32E44EFB=Aero Cover Stickers;2B768E01=Badge Stickers;97B2584C=Spoiler Stickers;D1588A4A=Sticker Pack;659DA09B=Hood;B55E9119=Trunk;E7A4B1F5=Front Bumper;
8D48FD33=Rear Bumper;A0E3AB7F=Side Skirts;8CB81681=Spoiler;EF9F3DC2=Fenders;BC96A7E5=Roof;87C4912B=Doors;F6A0EA1C=Aero;EE6777A4=Aerials;7057084C=Bull Bars;661831AD=Snorkel;
8D608FF1=Towing;1C9DD6FE=Truck Bed;D450D996=Cargo;6A3DB192=Curb Feelers;3F7F3587=Badges;A49E0F7D=Plaques;80116E55=Exhaust;2A1B3FE0=Exhaust Flames;232D2B5F=Exterior Props;
63E56DDF=Bodywork;A657751C=Chassis;11AF89BA=Styling;BF7DCC43=Windows;E03DFE17=Factory Suspension;5A6D7716=Factory Truck Bed;1E614435=Headlights;439FDDAC=Rim Lights;253270AB=Roof Lights;
4149E54F=Bed Lights;1EAD7C99=Headlight Tint;95786AEB=Tail Light Tint;A3F3538A=Searchlight;75139CD6=Window Tint (Front);1466F110=Windscreen Tint;312AAB15=Window Tint (Rear);
40C38113=Rear Windscreen Tint;8148C386=Window Tint Layout;A008B82C=Window Tint 1;8ECA95B0=Window Tint 2;A6C3459D=Window Tint 3;8FA5BFC6=Factory Window Tint;216993EA=Interior;
F977AF0D=Seats;74D5E091=Steering Wheel;6EFC5677=Steering Wheel Stickers;4C41A65E=Steering Rack;172FEB5A=Speakers;6E24E5B7=Radio;AC89920D=Interior Props;FC3062EC=Door Props;
3C382D35=Engine Bay Colorway;FB653F49=Engine Bay Layout;7E462AEC=Interior Colorway;3957BE3F=Interior Layout;8C570222=Tracker;290F4879=Sirens;89FF4ACF=Interior Sirens;3DF45510=Light Bar;
6BB95519=Siren Sound;A622A940=Plate Text;5F2AC772=Plate Style;DCCA0177=Animscript Boat Radar;6DA00764=Animscript Boat Wind;EEBEF1A2=Damage Scale;18824E6B=Dirt;3BA81545=Flag;
3BE4D2CC=Rental;F634926D=Spec Level;C120C701=Taxi Ads Anim;C6475E18=Taxi Ads Disable Slots;D71712C2=Taxi Ads Static;75939B79=Wear;5F826643=Wear Lock;]]
VL.MODELS = [[
216cstreamer airbus airgator airmule airtug akane aleutian allander alvinov1 ambulance ambulance2 animus apc aphid arcturus asterope2 astron avarus azure baletrailer baller2 baller8 
bandito banshee benson bfinjection4 biff bison bison1800 bison3800 bison4 bison900 blade500 blast blazer4 blista2 bmx bobcatxl bogan bombora boxville brigade buccaneer buffalo buffalo6 
bulldozer burrito bus2 bus2_dmg bus2_frag buzzard caddy caddy2 calder caracara4x4 carbonizzare carbonrs cargobob cavalcade3 chavosxs cheetah2 chino clarion cliffhanger coach coastguard 
comet7 cometretro contender coquette coquette2 coquette4 crake crane crawler cretacean cruiser crusher cypher declasse500 devanity deviant dibnah digger dinghy dodo dominator 
dominator7 dominator9 dominatorbuggy dominatorclassic dorado double drafter dubsta dump duster duster2 dzy200 dzy80 eboost elegy emerus emperor enduro erode esskey fcr feroci firetruk2 
flatdeck forklift fortune fr36 freight freightcar freightgrain freighttrailer furia furrowtc2350 futo ganado gauntlet4 gauntlet5 golfcarthotrod graintrailer granger granger3600lx 
gresleyxt greta grouse growler guardiantx2 hauler hellion hemming hermes hustler impaler5 impaler6 infernus2 inflatableflamingo inflatabletowring intruder iota italirsx jet jet2 
journey jubilee jugular kamacho kayak landstalker2 lasso lazer lectro lombike lowline lurepredator mallard mambagt mammatus manana manchez marquis marshall maverick mb210 meritlx mesa 
metromule metrotrain2 minivan mobilityscooter montagne montagnepu montagnexl moocher muckspreader mule neon nepa nightblade2 nimbe nimbus outlaw packer paragon parkland patriot3 
penumbra penumbraff phantom3 phoenix picador pmp700 polmav pontoon primo pulsebike quadtrailer ragno raiden rancher rebel reblagts reclaimer reclaimerclassic rentalbus rhino rhode 
riata riataclassic ridgway riot ripley rubble ruiner rumpo sanchez sandking_4dr sandkingxt schafter3 schafters schutzen scorcher seacab seaenchantress seashark seasparrow sedna 
sentinelclassic2 sfb1000 shamal shasa shifter shuttle skivvy slamvan sovereign107 speeder700gt speedo sprayer spreader spritz squalo stallion stanier stanier55 stanierg2 stockade sugoi 
sultan sungrazer supervolito swamp swift taco tailgater2 tankercar tao telehandler tempesta thrax tiptruck torlan toros towtruck tractor2 traileradvert trailerbaggage1 trailerbaggage2 
trailerboats1 trailerboats2 trailerboats3 trailerboats4 trailerboats5 trailerbox trailercar trailerfood trailerfuel trailergenerator trailergooseneck trailerjetfuel trailerlivestock 
trailermotorbike trailers trailersmall trailersmoker trailertip traileruld1 traileruld2 trailerwyman train traincar2 transgressor tribike trotter tulip tulip2 valkyrie vamos vectre 
verus vigero3 vitello vivanite volatus voyager vstr walton wastelander wheelchair willard windsor2 woodland wymankitcar xls yakuruna yosemite yosemite1500 youga2 yougaxl zion2 zombieb 
zorrusso ]]
VL.YES = { "IS_VEHICLE_ON_ALL_WHEELS", "GET_IS_VEHICLE_ENGINE_RUNNING", "IS_VEHICLE_STOLEN", "IS_VEHICLE_ON_FIRE", "IS_VEHICLE_WRECKED", "IS_BIG_VEHICLE", "DOES_VEHICLE_HAVE_WEAPONS", "IS_VEHICLE_ATTACHED_TO_TRAILER",
	"GET_VEHICLE_TYRES_CAN_BURST", "_IS_LAW_ENFORCEMENT_VEHICLE", "IS_VEHICLE_SIREN_ON", "_DOES_VEHICLE_HAVE_A_SEARCHLIGHT", "IS_VEHICLE_SEARCHLIGHT_ON", "GET_IS_LEFT_VEHICLE_HEADLIGHT_DAMAGED",
	"GET_IS_RIGHT_VEHICLE_HEADLIGHT_DAMAGED", "_IS_VEHICLE_OF_HIGH_CLASS", "_IS_VEHICLE_BEAT_UP", "_GET_VEHICLE_WHEELS_CAN_BREAK", "_ARE_ALL_VEHICLE_WINDOWS_UNBROKEN", "_IS_VEHICLE_TREATED_AS_MISSION",
	"_GET_IS_VEHICLE_SCRIPT_CONTROLLED" }
VL.NUMBERS = { { "top speed m/s (the game's estimate)", "GET_VEHICLE_ESTIMATED_MAX_SPEED", "f32" }, { "grip of the wheels", "_GET_VEHICLE_WHEEL_TRACTION", "f32" }, { "engine health", "GET_VEHICLE_ENGINE_HEALTH", "f32" },
	{ "body health", "GET_VEHICLE_BODY_HEALTH", "f32" }, { "tank health", "GET_VEHICLE_PETROL_TANK_HEALTH", "f32" }, { "gears", "_GET_NUM_AVAILABLE_VEHICLE_GEARS", "i32" }, { "class", "GET_VEHICLE_CLASS", "u32" },
	{ "doors", "GET_NUMBER_OF_VEHICLE_DOORS", "i32" }, { "passengers at most", "GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS", "i32" }, { "name", "_GET_VEHICLE_NAME_HASH", "u32" }, { "layout", "GET_VEHICLE_LAYOUT_HASH", "u32" },
	{ "headlight state", "_GET_HEADLIGHT_STATE", "u32" } }
local function vl_ask(name: string, sig: string, ...: any): any
	local ok, a, b = pcall(vise.native.call, name, sig, ...)
	if ok then return a, b end
	return nil
end
local function vl_say(text: string): () VL.lines[#VL.lines + 1] = string.format("VEHICLE %d | %s", VL.n, text) end
local function vl_num(v: any): string
	if type(v) ~= "number" then return v == nil and "no answer" or tostring(v) end
	if v == math.floor(v) then return math.abs(v) >= 65536 and string.format("0x%08X", v % 4294967296) or string.format("%d", v) end
	return string.format("%.4f", v)
end
-- pieces of one list, as many as fit into a line
local function vl_list(what: string, t: { string }): ()
	local line = ""
	for _, s in t do
		if #line + #s > 190 then
			vl_say(what .. ": " .. line)
			line = ""
		end
		line ..= (line == "" and "" or ", ") .. s
	end
	if line ~= "" then vl_say(what .. ": " .. line) end
end
function ESP.vehicle_log(): boolean
	local me = nat(N.PLAYER_PED_ID)
	if not me or #VL.queue > 0 then return false end
	local car = vl_ask("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", me, false)
	local R = require("ZED_Core/ZED_NPC").RENZU -- on foot beside Renzu: his car
	if (type(car) ~= "string" or not vise.native.handle_valid(car)) and R.car and R.spot then
		local x, y, z = nat(N.GET_ENTITY_COORDS, me, true)
		if type(x) == "number" and dist(x, y, z, R.spot.x, R.spot.y, R.spot.z) < 8.0 then car = R.car end
	end
	if type(car) ~= "string" or not vise.native.handle_valid(car) or nat(N.ENTITY_EXISTS, car) ~= true then return false end
	VL.n += 1
	VL.car = car
	local Q = VL.queue
	Q[#Q + 1] = function()
		local key = "0x" .. string.upper(string.sub(tostring(nat(N.GET_ENTITY_MODEL, car)), 3))
		local name = "not in the list"
		for m in string.gmatch(VL.MODELS, "%S+") do if "0x" .. string.upper(string.sub(tostring(vise.mm3_64(m)), 3)) == key then name = m break end end
		VL.name = name
		local buf = buffer.create(64)
		local len = tonumber(vl_ask("VISE::_GET_VEHICLE_PLATE_TEXT", "h,buf,i32->i32", car, buf, 64)) or 0
		local plate = len > 0 and string.match(buffer.readstring(buf, 0, math.min(len, 32)), "^[%w%s%-]+") or "?"
		local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
		vl_say(string.format("model %s, key %s, plate %s, at %.2f, %.2f, %.2f, heading %.1f degrees, %.0f km/h", name, key, plate, tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0,
			math.deg(tonumber(nat(N.GET_ENTITY_HEADING, car)) or 0.0), (tonumber(nat(SLOW.N_GET_ENTITY_SPEED, car)) or 0.0) * 3.6))
		local a, b = buffer.create(32), buffer.create(32)
		pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", key, a, b) -- MISC::GET_MODEL_DIMENSIONS
		local w, l, h = buffer.readf32(b, 0) - buffer.readf32(a, 0), buffer.readf32(b, 4) - buffer.readf32(a, 4), buffer.readf32(b, 8) - buffer.readf32(a, 8)
		vl_say(string.format("size %.2f m wide, %.2f m long, %.2f m high; one of our DQ cruisers: %s", w, l, h, DeathSquad.ours ~= nil and DeathSquad.ours[car] ~= nil and "yes" or "no"))
	end
	Q[#Q + 1] = function()
		local t = {}
		for _, q in VL.NUMBERS do t[#t + 1] = q[1] .. " = " .. vl_num(vl_ask("VEHICLE::" .. q[2], "h->" .. q[3], car)) end
		vl_list("numbers", t)
	end
	Q[#Q + 1] = function()
		local yes, no, none = {}, {}, {}
		for _, q in VL.YES do
			local v = vl_ask("VEHICLE::" .. q, "h->b", car)
			local L = v == true and yes or v == false and no or none
			L[#L + 1] = string.lower((string.gsub(q, "^_", "")))
		end
		vl_list("yes", yes)
		vl_list("no", no)
		vl_list("no answer", none)
	end
	Q[#Q + 1] = function()
		local t = {}
		for s = -1, 14 do
			local p = vl_ask("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", car, s)
			if type(p) == "string" and vise.native.handle_valid(p) and nat(N.ENTITY_EXISTS, p) == true then t[#t + 1] = string.format("%d %s (%s)", s, p == me and "you" or "somebody", tostring(nat(N.GET_ENTITY_MODEL, p))) end
		end
		vl_list("seats taken (-1 = the wheel)", t)
		t = {}
		for d = 0, 5 do
			local v = vl_ask("VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO", "h,i32->f32", car, d)
			if type(v) == "number" then t[#t + 1] = string.format("%s %.2f", ({ "front left", "front right", "rear left", "rear right", "hood", "trunk" })[d + 1], v) end
		end
		vl_list("doors open (0 to 1)", t)
		t = {}
		for w = 0, 7 do t[#t + 1] = string.format("%d %s", w, vl_ask("0x0522993D57192214", "h,i32,b->b", car, w, false) == true and "FLAT" or "ok") end
		vl_list("tyres", t)
	end
	Q[#Q + 1] = function() -- the handling fields VISE knows, each with its value
		local t, buf = {}, buffer.create(64)
		for i = 0, (tonumber(vl_ask("VISE::_GET_VEHICLE_HANDLING_FIELD_COUNT", "->i32")) or 0) - 1 do
			local hash = tonumber(vl_ask("VISE::_GET_VEHICLE_HANDLING_FIELD_AT", "i32->u32", i)) or 0
			local len = tonumber(vl_ask("VISE::_GET_VEHICLE_HANDLING_FIELD_NAME_AT", "i32,buf,i32->i32", i, buf, 64)) or 0
			local has, v = vl_ask("VISE::_GET_VEHICLE_HANDLING_F32", "h,u32->b,f32", car, hash)
			t[#t + 1] = (len > 0 and buffer.readstring(buf, 0, math.min(len, 63)) or vl_num(hash)) .. " = " .. (has == true and vl_num(v) or "not on this one")
		end
		vl_list("handling", t)
	end
	Q[#Q + 1] = function()
		local kit = tonumber(vl_ask("VISE::_GET_VEHICLE_MOD_KIT_HASH", "h->u32", car)) or 0
		local groups = kit ~= 0 and tonumber(vl_ask("VISE::_GET_VEHICLE_MOD_KIT_GROUP_COUNT", "u32->i32", kit)) or 0
		local items = 0
		for g = 0, math.min(groups, 400) - 1 do items += tonumber(vl_ask("VISE::_GET_VEHICLE_MOD_KIT_ITEM_COUNT", "u32,i32->i32", kit, g)) or 0 end
		vl_say(string.format("mod kit 0x%08X: %d groups, %d parts to choose from", kit, groups, items))
		local t = {}
		local n = tonumber(vl_ask("VISE::_GET_VEHICLE_PART_COUNT", "h->i32", car)) or 0
		for i = 0, math.min(n, 120) - 1 do t[#t + 1] = string.format("%08X", tonumber(vl_ask("VISE::_GET_VEHICLE_PART_ID_AT", "h,i32->u32", car, i)) or 0) end
		vl_list(n .. " parts of the body", t)
		-- slots that nobody listed: asked of every part the car can have, 40 a frame
		local known, more, i, g = {}, {}, 0, 0
		for h in string.gmatch(VL.SLOTS, "(%x%x%x%x%x%x%x%x)=") do known[tonumber(h, 16)] = true end
		local function step(): ()
			for _ = 1, 40 do
				if g >= groups then
					vl_list("slots that are in no list", more)
					return
				end
				if i >= (tonumber(vl_ask("VISE::_GET_VEHICLE_MOD_KIT_ITEM_COUNT", "u32,i32->i32", kit, g)) or 0) then
					g, i = g + 1, 0
					continue
				end
				local item = tonumber(vl_ask("VISE::_GET_VEHICLE_MOD_KIT_ITEM_HASH", "u32,i32,i32->u32", kit, g, i)) or 0
				i += 1
				local slot = item ~= 0 and tonumber(vl_ask("VEHICLE::_GET_VEHICLE_MOD_ITEM_SLOT", "u32->u32", item)) or 0
				if slot ~= 0 and slot ~= 0xFFFFFFFF and not known[slot] then
					known[slot] = true
					more[#more + 1] = string.format("%08X holds %08X", slot, tonumber(vl_ask("VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", car, slot)) or 0)
				end
			end
			table.insert(Q, 1, step)
		end
		table.insert(Q, 1, step)
	end
	-- what is fitted in every slot of the mod shops, 20 slots a frame
	local all, got = {}, {}
	for s in string.gmatch(string.gsub(VL.SLOTS, "\n", ""), "[^;]+") do all[#all + 1] = s end
	for from = 1, #all, 20 do
		Q[#Q + 1] = function()
			for i = from, math.min(from + 19, #all) do
				local hash, name = string.match(all[i], "^(%x+)=(.+)$")
				local slot = hash and tonumber(hash, 16)
				local v = slot and tonumber(vl_ask("VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", car, slot)) or 0
				if v ~= 0 and v ~= 0xFFFFFFFF and v ~= slot then got[#got + 1] = string.format("%s %08X", name, v) end
			end
			if from + 20 > #all then
				vl_list(string.format("fitted (%d of %d slots)", #got, #all), got)
				vl_say("end of the list")
				Notice.show("vehicle_logged", VL.name)
			end
		end
	end
	return true
end
local function vl_tick(): () -- every frame: one question block, up to four lines
	local key = CFG.vehicle_log_key
	if CFG.debug_esp == true and type(key) == "string" and key ~= "" and SLOW.key_just(key) then
		if not ESP.vehicle_log() and #VL.queue == 0 then Notice.show("vehicle_none") end
	end
	local f = table.remove(VL.queue, 1)
	if f then
		if VL.car and nat(N.ENTITY_EXISTS, VL.car) == true then
			local ok, why = pcall(f)
			if not ok then vl_say("this part failed: " .. tostring(why)) end
		else VL.queue = {} end
	end
	for _ = 1, 4 do
		local l = table.remove(VL.lines, 1)
		if not l then break end
		if LOGS then log_(l) end
	end
end
function ESP.overlay(nearest_vault: any): ()
	xyz_start(nearest_vault)
	props_start()
	Core.each_frame(function(dt: number) -- VISE allows eight ticks, all are taken
		xyz_tick(dt)
		vl_tick()
		if CFG.debug_esp == true then ESP.menu_tick(dt or 0.0) end
		if CFG.debug_esp == true and SLOW.key_just(CFG.debug_key) then
			ESP.borders = not ESP.borders
			if LOGS then log_("boundary overlay " .. (ESP.borders and "on" or "off")) end
			if SLOW.page then SLOW.page:set_toggle("debug_overlay", ESP.borders) end
			SLOW.save_settings()
		end
	end)
	if UI then
		UI.hud(function(dt: number)
			local f = SLOW.ease("overlay", ESP.borders == true and CFG.debug_esp == true and not ESP.hidden, dt)
			if f <= 0 then return end
			local Draw = pen()
			local cx, cy, cz = nat(N.CAM_COORD)
			local rx, _, rz = nat(N.CAM_ROT, 2)
			local at = SLOW.at
			if type(cx) ~= "number" or type(rx) ~= "number" or not at then return end
			if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
			local v = nearest_vault(at.x, at.y, at.z, 200.0)
			if not v then return end
			local fov = 50
			local focal = 540 / math.tan(math.rad(fov) / 2)
			local W = Draw.width()
			local sx, cxr, sr, cr = math.sin(rx), math.cos(rx), math.sin(rz), math.cos(rz)
			local budget = Draw == Over and 900 or 180
			local function dot(x: number, y: number, z: number, c: any, s: number?)
				local dx, dy, dz = x - cx, y - cy, z - cz
				local depth = -dx * sr * cxr + dy * cr * cxr + dz * sx
				if depth < 0.2 then return end
				local px = W / 2 + (dx * cr + dy * sr) / depth * focal
				local py = 540 - (dx * sr * sx - dy * cr * sx + dz * cxr) / depth * focal
				if px < 0 or px > W or py < 0 or py > 1080 then return end
				local d = s or 5
				if budget <= 0 then return end
				budget -= 1
				Draw.shape("circle", px - d / 2, py - d / 2, d, d, c)
			end
			local function line(x1, y1, z1, x2, y2, z2, c, s: number?)
				local n = math.clamp(math.ceil(dist(x1, y1, z1, x2, y2, z2)), 2, 6)
				for i = 0, n do
					local t = i / n
					dot(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, z1 + (z2 - z1) * t, c, s)
				end
			end
			local function ring(o, r: number, c)
				local n = 16
				for i = 1, n do
					local a = i / n * math.pi * 2
					dot(o.x + math.cos(a) * r, o.y + math.sin(a) * r, o.z - 0.9, c)
				end
			end
			local GREEN, YELLOW, ORANGE = { 60, 255, 90, f }, { 255, 230, 40, f }, { 255, 140, 30, f }
			local CYAN, RED, PURPLE = { 40, 220, 255, f }, { 255, 50, 50, f }, { 200, 90, 255, f }
			local WHITE = { 255, 255, 255, f }

			-- VAULT box: same math as SLOW.in_box
			local h = type(v.door.h) == "number" and v.door.h or 0
			local fx, fy, ux, uy = -math.sin(h), math.cos(h), math.cos(h), math.sin(h)
			local back, front = CFG.protect_start, CFG.protect_start + CFG.protect_depth
			local lo, hi = CFG.protect_side - CFG.protect_width / 2, CFG.protect_side + CFG.protect_width / 2
			local q = {}
			local bx, by, bz = SLOW.center(v, "box")
			for i, k in { { back, lo }, { front, lo }, { front, hi }, { back, hi } } do
				q[i] = { x = bx + fx * k[1] + ux * k[2], y = by + fy * k[1] + uy * k[2] }
			end
			local low, high = bz - 0.9, bz + 2.0
			for i = 1, 4 do
				local a, b = q[i], q[i % 4 + 1]
				line(a.x, a.y, low, b.x, b.y, low, GREEN)
				line(a.x, a.y, high, b.x, b.y, high, GREEN)
				line(a.x, a.y, low, a.x, a.y, high, GREEN)
			end

			ring(SLOW.spot(v, "door"), CFG.door_radius, YELLOW)
			ring(SLOW.spot(v, "cancel"), CFG.cancel_radius, ORANGE)
			if v.pc then ring(SLOW.spot(v, "pc"), CFG.pc_radius, CYAN) end
			ring(SLOW.spot(v, "leave"), CFG.leave_radius, PURPLE)
			-- red and white use the same points: a wide red band first, a thin white line on top of it
			if v.area and #v.area >= 3 then
				for pass = 2, 2 do
					for i = 1, #v.area do
						local a, b = v.area[i], v.area[i % #v.area + 1]
						line(a.x, a.y, a.z - 0.9, b.x, b.y, b.z - 0.9, pass == 1 and RED or WHITE, pass == 1 and 12 or 4)
					end
				end
			else
				ring(SLOW.spot(v, "bank"), CFG.bank_radius, RED)
			end

			local d = dist(at.x, at.y, at.z, v.door.x, v.door.y, v.door.z)
			local function yes(b: boolean): string return b and "  [INSIDE]" or "" end
			local rows = {
				{ GREEN, "VAULT" .. yes(SLOW.in_box(v, at.x, at.y, at.z)) },
				{ YELLOW, "DRILL" .. yes(SLOW.to(v, "door", at.x, at.y, at.z) <= CFG.door_radius) },
				{ ORANGE, "CANCEL" .. yes(SLOW.to(v, "cancel", at.x, at.y, at.z) <= CFG.cancel_radius) },
				{ CYAN, "PC" },
				{ PURPLE, "LEAVE" .. yes(SLOW.to(v, "leave", at.x, at.y, at.z) <= CFG.leave_radius) },
				{ WHITE, "BANK" .. yes(SLOW.in_bank(v, at.x, at.y, at.z)) },
				{ WHITE, string.format("%.1f m", d) },
			}
			local size = Draw.cap_size and Draw.cap_size(14, "condensed") or 20
			for i, r in rows do
				local o = { size = size, face = "condensed", capline = true, color = r[1] }
				local y = 300 + (i - 1) * 26
				Draw.text(r[2], 30, y, o)
			end
		end)
	end
end
function ESP.circles_clear()
	if not ESP.circle_ids then return end
	for idx, id in pairs(ESP.circle_ids) do
		DeathSquad.blip_away(id) -- asked again until it is gone
		ESP.circle_ids[idx] = nil
	end
end
function ESP.circles()
	if not CFG.redzone_esp then
		-- Once cleared, avoid even the cleanup call on every gameplay tick.
		if ESP.circle_ids and next(ESP.circle_ids) ~= nil then ESP.circles_clear() end
		return
	end
	ESP.circle_ids = ESP.circle_ids or {}
	for i = 1, #VAULTS do
		if not ESP.circle_ids[i] then
			local cx, cy, cz, r = SLOW.redzone_coords(i)
			local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", LOOK.zone_style, cx, cy, cz, r, false)
			if ok and type(id) == "number" and id ~= 0 then
				ESP.circle_ids[i] = id
			end
		end
	end
end

-- ===== 4. THE BIG BANK: doors, rooms, cards =====
-- E = what ZED_BigBank.luau hands to every part of the Big One. SLOW, CFG and N are the big bank's OWN tables in here, not the ones above.
function ESP.big_one(E: any): ()
local CFG, LOGN, N, SLOW = E.CFG, E.LOGN, E.N, E.SLOW
if not ESP.big_cfg then
	ESP.big_cfg = CFG
	if ESP.hidden then turn(CFG, BIG_SWITCHES, false) end
end
local dist, log_, nat = E.dist, E.log_, E.nat

-- Door ESP (big_one.door_esp): EVERY known door of the Big One, not only the card doors.
--   D1..D25 = the heist doors, X1..X77 = the other doors of the building: the names in big_one.doors (settings file);
--   V1 = the basement vault; X78.. = any further door the scan finds in the game's own door registry (see ESP.scan_*).
-- LOCKED / UNLOCKED / OPEN is read live from the game. "offset" = middle of the real door object minus its mark in heist_marks.
ESP.DOORS, ESP.doors_build = DoorList.DOORS, DoorList.doors_build
function ESP.door_near(x: number, y: number): boolean
	return (x + 966) ^ 2 + (y + 1242) ^ 2 < 6400
end
-- What opens the door while it is locked. Kicking is the game's own action on any locked card door; the vault only takes the charge.
function ESP.door_opens(rec: any): (string, boolean)
	if rec.kind == "vault" then return "CHARGE ONLY", false end
	if rec.kind == "new" then return ESP.door_kickable(rec.flags) and "KICK / NOT IN LIST" or "SEALED / NOT IN LIST", false end
	if rec.kind == "game" then -- second value: can it be opened without a card (orange instead of red in the ESP)
		local kick = SLOW.door_rule(rec.id).kick ~= false
		return kick and "KICK" or "SEALED", kick
	end
	if rec.kind ~= "card" then return "NO KEY", false end
	local r, how = SLOW.door_rule(rec.id), {}
	if r.button then
		local asks = r.locked ~= false and r.keycard ~= false and not SLOW.cards.open[rec.id]
		return asks and (rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD") .. " AT THE SWITCH" or "THE GAME'S SWITCH", not asks
	end
	if SLOW.door_words(r) then
		local open = string.upper(SLOW.door_words(r))
		if not SLOW.door_need(r) or SLOW.cards.open[rec.id] then return "PROMPT: " .. open, true end
		return (r.keycard ~= false and (rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD") or "LOCKED") .. ", THEN " .. open, r.snap_gun ~= false or r.kick ~= false
	end
	if r.keycard ~= false then how[#how + 1] = rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD" end
	if r.snap_gun ~= false then how[#how + 1] = "SNAP" end
	if r.kick ~= false then how[#how + 1] = "KICK" end
	if SLOW.door_rams(r) then how[#how + 1] = "RAM" end
	if #how == 0 then how[1] = "NOTHING" end
	return table.concat(how, " / "), r.snap_gun ~= false or r.kick ~= false or SLOW.door_rams(r)
end
-- Ties a door object to its line: same model as the line says, and it stands at the line's place. The game is not asked which door it is: that call
-- (OBJECT::_GET_DOOR_FROM_ENTITY) can end the game when the object is no door, or one that is just being taken away.
function ESP.door_claim(e: any, rec: any): ()
	if e == nil or not vise.native.handle_valid(e) then return end
	local m = rec.m
	local model = tostring(nat(N.GET_ENTITY_MODEL, e))
	if type(m.model) ~= "string" or string.upper(model) ~= string.upper(m.model) then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, e, true)
	if type(x) ~= "number" or math.abs(z - m.z) > 2.0 or (x - m.x) ^ 2 + (y - m.y) ^ 2 > 6.8 then return end
	for _, o in ESP.DOORS.all do -- two doors of one model side by side: whose place is nearer gets it
		if o ~= rec and type(o.m.model) == "string" and string.upper(o.m.model) == string.upper(m.model) and math.abs(o.m.z - m.z) < 1.0 then
			local function off(q: any): number return (x - q.x + math.sin(tonumber(q.h) or 0.0) * 0.9) ^ 2 + (y - q.y - math.cos(tonumber(q.h) or 0.0) * 0.9) ^ 2 end
			if o.e == e or not o.e and off(o.m) < off(m) then return end
		end
	end
	ESP.door_bind(rec, e, model)
end
function ESP.door_bind(rec: any, e: any, model: string): ()
	DoorList.door_bind(rec, e, model)
	-- compare the handle point of the settings list with the real door model
	if rec.lo and not rec.told and rec.kind ~= "vault" then
		rec.told = true
		local r = SLOW.door_listed(rec.id)
		local hx = math.abs(rec.lo[1]) > math.abs(rec.hi[1]) and rec.lo[1] + 0.1 or rec.hi[1] - 0.1
		local wx, wy, wz = nat(N.OFFSET_IN_WORLD, e, hx, (rec.lo[2] + rec.hi[2]) / 2, rec.lo[3] + 1.0)
		local g = r and r.handle
		if type(wx) == "number" and type(wy) == "number" and type(wz) == "number" and math.abs(tonumber(nat(N.DOOR_GET_RATIO, rec.id)) or 0.0) < 0.02
			and not (type(g) == "table" and dist(wx, wy, wz, tonumber(g[1]) or 0, tonumber(g[2]) or 0, tonumber(g[3]) or 0) < 0.15) then
			LOGN.n = 0
			if LOGS then log_(string.format("doors: handle of %s: the door model puts it at { %.2f, %.2f, %.2f }", tostring(rec.name), wx, wy, wz)) end
		end
	end
end
-- One listed door every 6 frames: its model next to its mark, else what the ray from the mark hits (the 45 m bulk scan matched none).
function ESP.doors_find(ped, x: number, y: number, z: number): ()
	local D = ESP.DOORS
	if SLOW.FR.n % 6 ~= 0 then return end
	for _ = 1, #D.all do
		D.next = (D.next or 0) % #D.all + 1
		local rec = D.all[D.next]
		local m = rec.m
		if not rec.e and type(m.model) == "string" and #m.model > 3 and dist(x, y, z, m.x, m.y, m.z) < 45.0 then
			ESP.door_claim(Props.near(m.x, m.y, m.z, 2.6, m.model), rec)
			if not rec.e then
				local h = tonumber(m.h) or 0.0
				ESP.door_claim((SLOW.ray(ped, m.x, m.y, m.z + 0.3, m.x - math.sin(h) * 4, m.y + math.cos(h) * 4, m.z + 0.3)), rec)
			end
			return
		end
	end
end
-- DOOR SCAN. Every door of the map stands in one registry of the game (VISE docs, re-deep/world-doors-1.0.2.1.md): door id ->
-- record with the lock flags and the object. It is only READ here, with vise.memory; no door native is called on unknown objects.
-- Layout of build 1.0.2.1: count block at image+0x7C22880, object pool pointer at image+0xABBE2E8.
ESP.SCAN = { wait = 60 } :: any
function ESP.door_kickable(flags: number?): boolean
	-- all of 0x10C0 must be set: kickable doors read 0x..1FC3 far away and 0x..10C3 close by. A single stray bit (0x01000201) is not enough.
	return flags ~= nil and bit32.band(flags, 0x10C0) == 0x10C0
end
function ESP.mem(at: number, size: number): any
	local ok, b = pcall((vise :: any).memory.read, at, size)
	return ok and b or nil
end
function ESP.mem_ptr(b: any, off: number): number
	return buffer.readu32(b, off + 4) * 4294967296 + buffer.readu32(b, off)
end
-- Starts one pass around a point. by_key = the player asked for it: every door in the sphere is written to the log.
function ESP.scan_start(x: number, y: number, z: number, radius: number, by_key: boolean): boolean
	local R = ESP.SCAN
	if R.off then return false end
	if not R.base then
		local ok, v = pcall(vise.native.call, "VISE::_GAME_IMAGE_BASE", "->u64")
		R.base = ok and type((vise :: any).memory) == "table" and tonumber(v) or nil
	end
	local head = R.base and ESP.mem(R.base + 0x7C22880, 16)
	local pool = R.base and ESP.mem(R.base + 0xABBE2E8, 8)
	local groups, count = head and buffer.readu32(head, 0) or 0, head and buffer.readu32(head, 4) or 0
	local first = head and ESP.mem_ptr(head, 8) or 0
	local ph = pool and ESP.mem(ESP.mem_ptr(pool, 0), 0x38)
	if groups < 1 or groups > 65536 or bit32.band(groups, groups - 1) ~= 0 or count > groups * 16 or first < 65536 or not ph then
		R.off = true
		LOGN.n = 0
		if LOGS then log_(string.format("doors: SCAN UNAVAILABLE in this game / VISE build (image base %s, %d groups, %d doors)", tostring(R.base), groups, count)) end
		return false
	end
	R.items, R.stride, R.cap = ESP.mem_ptr(ph, 0), buffer.readu32(ph, 8), buffer.readu32(ph, 12)
	R.slots, R.mask = ESP.mem_ptr(ph, 0x28), buffer.readu32(ph, 0x30)
	-- every door of the map: lo u32, hi u32, address of its record f64. One buffer, used again and again, and filled over several frames (up to build .233 a table for each of them, all in
	-- one frame: that jump used up the 16 MB VISE gives a script)
	if not R.buf or buffer.len(R.buf) < (count + 256) * 16 then R.buf = buffer.create((count + 1024) * 16) end
	R.first, R.groups, R.g, R.n = first, groups, 0, 0
	R.list, R.at, R.hits, R.key = true, 0, {}, by_key
	R.x, R.y, R.z, R.r = x, y, z, radius
	return true
end
function ESP.scan_step(ped, x: number, y: number, z: number): ()
	local R, D = ESP.SCAN, ESP.DOORS
	-- one waiting door per frame: find its object, then its middle, heading and (new doors) the line for the settings file
	local rec = R.queue and table.remove(R.queue)
	if rec then ESP.scan_bind(rec) end
	if not R.list then
		if R.off or CFG.door_scan_auto == false then return end
		R.wait -= 1
		if R.wait > 0 then return end
		R.wait = 300
		if CFG.door_scan_auto ~= false and ESP.door_near(x, y) then ESP.scan_start(x, y, z, tonumber(CFG.door_esp_range) or 80.0, false) end
		return
	end
	if R.g < R.groups then
		local most = buffer.len(R.buf) // 16
		for _ = 1, 6 do -- 90 groups in a frame
			local n = math.min(15, R.groups - R.g)
			if n < 1 then break end
			local b = ESP.mem(R.first + R.g * 0x110, n * 0x110)
			if b then
				for k = 0, n - 1 do
					for i = 0, 15 do
						local ctrl, at = buffer.readu8(b, k * 0x110 + i), k * 0x110 + 16 + i * 16
						local lo = buffer.readu32(b, at)
						if ctrl < 128 and ctrl == bit32.band(lo, 0x7F) and R.n < most then
							buffer.writeu32(R.buf, R.n * 16, lo)
							buffer.writeu32(R.buf, R.n * 16 + 4, buffer.readu32(b, at + 4))
							buffer.writef64(R.buf, R.n * 16 + 8, ESP.mem_ptr(b, at + 8))
							R.n += 1
						end
					end
				end
			end
			R.g += n
		end
		return
	end
	for _ = 1, 120 do
		if R.at >= R.n then break end
		local lo, hi, at = buffer.readu32(R.buf, R.at * 16), buffer.readu32(R.buf, R.at * 16 + 4), buffer.readf64(R.buf, R.at * 16 + 8)
		R.at += 1
		local b = at > 65536 and ESP.mem(at, 0x38)
		if b and buffer.readu32(b, 0x10) == lo and buffer.readu32(b, 0x14) == hi then
			local h = buffer.readu32(b, 0x2C)
			local idx = bit32.band(h, 0x1FFFF)
			local slot = idx < R.cap and ESP.mem(R.slots + idx * 4, 4)
			local word = slot and buffer.readu32(slot, 0) or 0
			if slot and bit32.band(word, R.mask) == R.mask and bit32.band(word, 0x07FE0000) == bit32.band(h, 0xFFFE0000) then
				local o = ESP.mem(R.items + idx * R.stride, 0x80)
				if o and buffer.readu8(o, 0x30) == 4 then
					local ox = buffer.readf32(o, 0x70) + 32.0 * buffer.readi16(o, 0x7C)
					local oy = buffer.readf32(o, 0x74) + 32.0 * buffer.readi16(o, 0x7E)
					local oz = buffer.readf32(o, 0x78)
					if dist(R.x, R.y, R.z, ox, oy, oz) <= R.r then
						R.hits[#R.hits + 1] = { id = string.format("0x%08X%08X", hi, lo), x = ox, y = oy, z = oz, flags = buffer.readu32(b, 0x34) }
					end
				end
			end
		end
	end
	if R.at < R.n then return end
	-- pass finished
	local total, new, known = R.n, 0, 0
	R.list = nil
	R.queue = R.queue or {}
	if not R.names then
		local ok, had = pcall(vise.storage.get, "zed_big_door_names")
		R.names = ok and type(had) == "table" and had or {}
	end
	local top = 0
	for _, n in R.names do top = math.max(top, tonumber(n) or 0) end
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.name) == "string" then top = math.max(top, tonumber(string.match(d.name, "^X(%d+)$")) or 0) end
	end
	local saved = false
	for _, hit in R.hits do
		local r = D.by[hit.id]
		if not r and (R.key or (hit.x + 966) ^ 2 + (hit.y + 1242) ^ 2 < 2500) then
			if not R.names[hit.id] then top += 1 R.names[hit.id] = top saved = true end
			r = { id = hit.id, name = "X" .. tostring(R.names[hit.id]), kind = "new", fresh = true, m = { x = hit.x, y = hit.y, z = hit.z + 1.0, h = 0.0, center = true } }
			D.all[#D.all + 1], D.by[hit.id] = r, r
			D.extra += 1
			new += 1
		end
		if r then
			known += 1
			r.flags, r.ox, r.oy, r.oz = hit.flags, hit.x, hit.y, hit.z
			if R.key then r.report = true end
			if (not r.e or r.report) and not table.find(R.queue, r) then table.insert(R.queue, r) end
		end
	end
	if saved then pcall(vise.storage.set, "zed_big_door_names", R.names) end
	D.passes += 1
	if R.key or new > 0 then
		LOGN.n = 0
		if LOGS then log_(string.format("doors: SCAN of %.0f m around %.1f, %.1f, %.1f: %d door(s), %d new (the game knows %d on the map)", R.r, R.x, R.y, R.z, #R.hits, new, total)) end
	end
	if R.key then Notice.show("doors_scanned", #R.hits, R.r, new) end
end
function ESP.scan_bind(rec: any): ()
	local ok, e = pcall(vise.native.call, "VISE::_POOL_FIND_NEAREST", "i32,f32,f32,f32,f32->h", 2, rec.ox, rec.oy, rec.oz, 0.1)
	if ok and e ~= nil and vise.native.handle_valid(e) then
		ESP.door_bind(rec, e, tostring(nat(N.GET_ENTITY_MODEL, e)))
		if rec.m.center and rec.kind == "new" then
			local mid = rec.mid or { 0.0, 0.0, 1.0 }
			local cx, cy, cz = nat(N.OFFSET_IN_WORLD, e, mid[1], mid[2], mid[3])
			if type(cx) == "number" and type(cy) == "number" and type(cz) == "number" then rec.m.x, rec.m.y, rec.m.z = cx, cy, cz end
			rec.m.h = tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0
		end
	end
	if not rec.fresh and not rec.report then return end
	local listed = SLOW.door_listed(rec.id) ~= nil or rec.kind == "vault"
	local locked = bit32.band(rec.flags or 0, 1) == 1
	LOGN.n = 0
	if listed then
		if LOGS then log_(string.format("doors: scan: %s already in the list, id %s, %s, flags 0x%08X, at %.2f, %.2f, %.2f", rec.name, rec.id, locked and "locked" or "unlocked", rec.flags or 0, rec.ox, rec.oy, rec.oz)) end
	else
		if LOGS then log_(string.format('doors: scan: NEW, paste into big_one.doors: { id = "%s", name = "%s", modded = false, locked = %s, card1 = true, card2 = false, snap_gun = true, kick = %s, alarm = false, x = %.3f, y = %.3f, z = %.3f, h = %.4f },',
			rec.id, rec.name, tostring(locked), tostring(not locked or ESP.door_kickable(rec.flags)), rec.m.x, rec.m.y, rec.m.z, rec.m.h)) end
		if LOGS then log_(string.format("doors: scan: %s flags 0x%08X, model %s", rec.name, rec.flags or 0, tostring(rec.model))) end
	end
	rec.fresh, rec.report = nil, nil
end
function ESP.doors_fill(x: number, y: number, z: number): ()
	local C, D = SLOW.cards, ESP.DOORS
	D.on = CFG.door_esp == true
	if not D.on then D.list = {} return end
	if not D.all then ESP.doors_build() end
	local list, range = {}, tonumber(CFG.door_esp_range) or 80.0
	D.detail = tonumber(CFG.door_esp_label_range) or 12.0
	D.fills = (D.fills or 0) + 1
	for n, rec in D.all do
		local m = rec.m
		local gap = dist(x, y, z, m.x, m.y, m.z)
		if gap >= range or (CFG.door_esp_same_floor == true and math.abs(z - m.z) > 2.5) then
			rec.row = nil
		elseif rec.row and gap > 20.0 and (D.fills + n) % 4 ~= 0 then
			rec.row.d = dist(x, y, z, rec.row.x, rec.row.y, rec.row.z - 0.65)
			list[#list + 1] = rec.row
		else
			local h = tonumber(m.h) or 0.0
			local wx, wy, wz = m.x - math.sin(h) * 0.9, m.y + math.cos(h) * 0.9, m.z + 0.2
			if m.center then wx, wy, wz = m.x, m.y, m.z end
			if rec.e and not (vise.native.handle_valid(rec.e) and nat(N.ENTITY_EXISTS, rec.e) == true) then rec.e = nil end
			if rec.e then
				local mid = rec.mid or { 0.0, 0.0, 1.0 }
				local ox, oy, oz = nat(N.OFFSET_IN_WORLD, rec.e, mid[1], mid[2], mid[3])
				if type(ox) == "number" and type(oy) == "number" and type(oz) == "number" then
					wx, wy, wz = ox, oy, oz
					-- the offset is measured once, while the door still hangs shut
					rec.off = rec.off or { ox - m.x, oy - m.y, oz - m.z }
				end
			end
			local locked = nat(N.DOOR_IS_LOCKED, rec.id) == true
			local ratio = math.abs(tonumber(nat(N.DOOR_GET_RATIO, rec.id)) or 0.0)
			if rec.kind == "vault" then locked = ratio <= 0.08 end -- its lock flag reads "unlocked" while it is shut; only the charge moves it
			local state = ratio > 0.08 and "OPEN" or locked and "LOCKED" or "UNLOCKED"
			local opens, snap = ESP.door_opens(rec)
			local kicked = rec.kind == "card" and C.forced and C.forced[rec.id] == true and SLOW.door_rule(rec.id).locked ~= false
			if kicked then state = state .. " KICKED" end
			local d = dist(x, y, z, wx, wy, wz)
			local off = rec.off
			list[#list + 1] = { x = wx, y = wy, z = wz + 0.65, d = d, -- above the handle, clear of the prompts
				 open = not (locked and ratio <= 0.08), snap = snap,
				name = rec.name, text = rec.name .. " " .. state, line2 = (locked or rec.kind == "card") and opens or rec.kind == "new" and "NOT IN LIST" or "FREE",
				line3 = string.format("%.1f %.1f %.1f", wx, wy, wz),
				line4 = off and string.format("OFF %.1f %.1f %.1f", off[1], off[2], off[3]) or "OFF ?" }
			rec.row = list[#list]
			-- one full line per door in the log, again only when its state changes (not for the doors the mod leaves alone)
			local mark_state = tostring(locked) .. tostring(kicked == true) .. tostring(rec.off ~= nil)
			if rec.kind ~= "game" and rec.logged ~= mark_state and (rec.e or D.passes > 1) then
				rec.logged = mark_state
				LOGN.n = 0
				if LOGS then log_(string.format("doors: %s id %s %s | opens with: %s | mark %.2f, %.2f, %.2f heading %.2f | door %.2f, %.2f, %.2f | offset %s | object %s", rec.name, rec.id, state,
					list[#list].line2, m.x, m.y, m.z, h, wx, wy, wz, off and string.format("%.2f, %.2f, %.2f", off[1], off[2], off[3]) or "unknown",
					rec.e and tostring(rec.model) or "not matched yet")) end
			end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	D.list = list
end
-- BOUNDARY ESP (big_one.room_esp): the outline of every room the guards go by, as dots on the floor in the colour of its kind, plus the police
-- red zone around the bank. The dots stand 12 cm inside their room, so two rooms sharing a wall show two lines. Drawn by
-- ESP.start; here only the nearest dots are picked, four times a second.
ESP.ROOMS = { list = {}, labels = {}, on = false } :: any
function ESP.doors_tick(ped: any, x: number, y: number, z: number): () -- every frame in the big bank, from ZED_BigDoors.luau
	if SLOW.FR.n % 15 == 7 then ESP.rooms_fill(x, y, z) end
	if SLOW.FR.n - (ESP.DOORS.at or -100) >= 15 then ESP.DOORS.at = SLOW.FR.n ESP.doors_fill(x, y, z) end
	if ESP.DOORS.on and ESP.DOORS.all and ESP.door_near(x, y) then
		ESP.doors_find(ped, x, y, z)
	end
	if ESP.DOORS.all then
		local key = CFG.door_scan_key
		if type(key) == "string" and key ~= "" then
			local okk, hit = pcall(vise.input.just_pressed, key)
			if okk and hit == true then ESP.SCAN.ask = true end
		end
		if ESP.SCAN.ask and not ESP.SCAN.list then
			ESP.SCAN.ask = nil
			if not ESP.scan_start(x, y, z, tonumber(CFG.door_scan_radius) or 25.0, true) then
				Notice.show("doors_no_scan")
			end
		end
		ESP.scan_step(ped, x, y, z)
	end
end
function ESP.room_list(): any return SLOW.room_load() end -- for the xyz ESP
function ESP.rooms_build(): ()
	local R = ESP.ROOMS
	R.all = {}
	local function row(kind: string, z: number, pts: any, gap: number, inset: number): ()
		local area = 0.0
		for i, a in pts do
			local b = pts[i % #pts + 1]
			area += a.x * b.y - b.x * a.y
		end
		local s = area >= 0 and 1 or -1 -- which side of an edge is inside
		local dots = {}
		for i, a in pts do
			local b = pts[i % #pts + 1]
			local dx, dy = b.x - a.x, b.y - a.y
			local len = math.sqrt(dx * dx + dy * dy)
			local n = math.max(1, math.floor(len / gap + 0.5))
			for k = 0, len > 0.05 and n - 1 or -1 do
				local t = (k + 0.5) / n
				dots[#dots + 1] = { x = a.x + dx * t - dy / len * s * inset, y = a.y + dy * t + dx / len * s * inset, z = (a.z or z) + ((b.z or z) - (a.z or z)) * t - 0.9, kind = kind }
			end
		end
		R.all[#R.all + 1] = { kind = kind, z = z, dots = dots }
	end
	for _, r in SLOW.room_load() do
		if #r.pts >= 3 then row(r.kind, r.z, r.pts, 0.8, 0.12) end
	end
	local ring = {}
	for i = 1, 48 do ring[i] = { x = -960.6 + 45.0 * math.cos(i / 24 * math.pi), y = -1241.0 + 45.0 * math.sin(i / 24 * math.pi) } end
	row("redzone", 5.6, ring, 3.0, 0.0)
end
-- CARD FINDER (big_one.card_esp): the cards she still needs and the computer that writes the blank one, with distance and floor.
function ESP.card_goals(x: number, y: number, z: number): any
	local C, out = SLOW.cards, {}
	if CFG.card_esp ~= true or SLOW.REST.closed then return out end
	for _, m in C.list or {} do
		local role = SLOW.CARD_KIND[m.kind]
		if role and not C.have[role] and not (role == "blank" and C.have.card2) then
			out[#out + 1] = { x = m.x, y = m.y, z = m.z + 0.25, name = SLOW.CARD_NAME[role], text = SLOW.where_text(x, y, z, m) }
		end
	end
	if C.office and C.have.blank and not C.have.card2 then
		out[#out + 1] = { x = C.office.x, y = C.office.y, z = C.office.z + 0.3, name = "CARD WRITER", text = SLOW.where_text(x, y, z, C.office) }
	end
	return out
end
function ESP.rooms_fill(x: number, y: number, z: number): ()
	local R = ESP.ROOMS
	R.items = (x + 960.6) ^ 2 + (y + 1241.0) ^ 2 < 3600.0 and ESP.card_goals(x, y, z) or {}
	R.on = CFG.room_esp == true
	if not R.on then R.list, R.labels = {}, {} return end
	if not R.all then ESP.rooms_build() end
	local range = tonumber(CFG.room_esp_range) or 25.0
	local list, labels = {}, {}
	for _, r in R.all do
		if math.abs(z - r.z) < 2.6 or r.kind == "redzone" then
			local reach = r.kind == "redzone" and 60.0 or range
			local near = nil
			for _, d in r.dots do
				local gap = math.sqrt((d.x - x) ^ 2 + (d.y - y) ^ 2)
				if gap < reach then
					d.d = gap
					list[#list + 1] = d
					if not near or gap < near.d then near = d end
				end
			end
			if near and near.d < 14.0 then labels[#labels + 1] = { x = near.x, y = near.y, z = near.z + 1.0, d = near.d, kind = r.kind, name = r.kind == "redzone" and "Red zone" or SLOW.ROOM_NAME[r.kind] } end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	table.sort(labels, function(a, b) return a.d < b.d end)
	R.list, R.labels = list, labels
	local here = SLOW.room_near(x, y, z)
	local free = NPC.eye_zone(x, y, z)
	R.here, R.free = here and here.kind or nil, free
	R.name = here and SLOW.ROOM_NAME[here.kind] or "No room"
	if not R.told then
		R.told = true
		LOGN.n = 0
		if LOGS then log_(string.format("boundary ESP: %d rooms mapped, %d dots near her, she is in: %s (%s)", #R.all - 1, #list, R.name, free and "allowed" or "restricted")) end
	end
end
end

-- ===== 5. THE KILL COUNTER of the first bank: "1/3 officers" (show_officer_count) =====
if UI then
	local count_text = ""
	UI.hud(function(dt: number)
		if CFG.show_officer_count ~= true or not SLOW.first_count or (UI.busy and UI.busy()) then return end
		local n, need = SLOW.first_count()
		if n then count_text = string.format(Hud.TEXT.officers, n, need) end
		local shown = SLOW.ease("officers", n ~= nil, dt)
		if shown <= 0 then return end
		local Draw, c = UI.draw, LOOK.count_color
		local x, y = Draw.width() - LOOK.count_from_right, LOOK.count_y
		local o = { size = Draw.cap_size and Draw.cap_size(LOOK.count_size, "plain") or LOOK.count_size / 0.7, face = "plain", align = "right",
			capline = true, color = { 0, 0, 0, 0.85 * shown } }
		for _, d in ipairs({ { -1.5, -1.5 }, { 1.5, -1.5 }, { -1.5, 1.5 }, { 1.5, 1.5 } }) do Draw.text(count_text, x + d[1], y + d[2], o) end
		o.color = { c[1], c[2], c[3], (c[4] or 1) * shown }
		Draw.text(count_text, x, y, o)
	end)
end

-- ===== 6. THE MENU: the debug page, and the editor that moves the points and borders of the small banks =====
local Shop = require("ZED_Core/ZED_Shop")
SLOW.PAGES = {
	{ id = "door", name = "Vault door (location)", loc = true },
	{ id = "pc", name = "Security PC (location)", loc = true },
	{ id = "server", name = "Server rack (location)", loc = true },
	{ id = "box", name = "Green vault box", sizes = { { "protect_width", "Width", 0.25, 1, 20 }, { "protect_depth", "Depth", 0.25, 1, 20 } } },
	{ id = "door", name = "Yellow drill start ring", sizes = { { "door_radius", "Radius", 0.25, 0.5, 5 } } },
	{ id = "cancel", name = "Orange drill cancel ring", sizes = { { "cancel_radius", "Radius", 0.25, 0.5, 8 } } },
	{ id = "pc", name = "Cyan security PC ring", sizes = { { "pc_radius", "Radius", 0.2, 0.4, 5 } } },
	{ id = "leave", name = "Purple witness ring", sizes = { { "leave_radius", "Radius", 10, 50, 300 } } },
}
SLOW.bank, SLOW.refresh, SLOW.size_def = 1, {}, {}
for _, pg in SLOW.PAGES do
	for _, sz in pg.sizes or {} do SLOW.size_def[sz[1]] = CFG[sz[1]] end
end
function SLOW.redraw(): ()
	for _, f in SLOW.refresh do f() end
end
-- locations move the vault's own point; boundaries only move their offset
function SLOW.move(pg: any, axis: string, d: number): ()
	local v = VAULTS[SLOW.bank]
	if not v then return end
	if pg.loc then
		local t = v[pg.id]
		if not t then return end
		t[axis] += d
		if t.hit then t.hit[axis] += d end
		v.moved = v.moved or {}
		v.moved[pg.id] = v.moved[pg.id] or { x = 0, y = 0, z = 0 }
		v.moved[pg.id][axis] += d
	else
		v.off = v.off or {}
		v.off[pg.id] = v.off[pg.id] or { x = 0, y = 0, z = 0 }
		v.off[pg.id][axis] += d
	end
	SLOW.redraw()
end
function SLOW.value(pg: any, axis: string): string
	local v = VAULTS[SLOW.bank]
	if not v or (pg.id == "pc" and not v.pc) or (pg.loc and not v[pg.id]) then return "-" end
	local t = pg.loc and v[pg.id] or SLOW.spot(v, pg.id)
	return string.format("%.2f", t[axis])
end
function SLOW.xyz_save(): ()
	local out = { sizes = {}, banks = {} }
	for k, def in SLOW.size_def do out.sizes[k] = { v = CFG[k], file = def } end
	for i, v in ipairs(VAULTS) do
		if v.off or v.moved then
			out.banks[tostring(i)] = { off = v.off, moved = v.moved }
			for kind, set in { offset = v.off, moved = v.moved } do
				for name, o in set or {} do
					if LOGS then log_(string.format("xyz: bank %d %s %s = %.2f, %.2f, %.2f", i, name, kind, o.x, o.y, o.z)) end
				end
			end
		end
	end
	for k in SLOW.size_def do if LOGS then log_(string.format("size: %s = %.2f", k, CFG[k])) end end
	local ok = pcall(vise.storage.set, "xyz", out)
	Notice.show(ok and "positions_saved" or "positions_failed")
end
-- back to the file's values for the selected bank and this page
function SLOW.xyz_reset(pg: any): ()
	local v = VAULTS[SLOW.bank]
	if not v then return end
	if pg.loc then
		local m = v.moved and v.moved[pg.id]
		if m then
			for _, axis in { "x", "y", "z" } do SLOW.move(pg, axis, -m[axis]) end
			v.moved[pg.id] = nil
		end
	elseif v.off then
		v.off[pg.id] = nil
	end
	for _, sz in pg.sizes or {} do CFG[sz[1]] = SLOW.size_def[sz[1]] end
	SLOW.redraw()
end
function SLOW.xyz_load(): ()
	local ok, saved = pcall(vise.storage.get, "xyz")
	if ok and type(saved) == "table" then
		for k, e in saved.sizes or {} do
			if SLOW.size_def[k] and math.abs(e.file - SLOW.size_def[k]) < 0.001 then CFG[k] = e.v end
		end
		for i, b in saved.banks or {} do
			local v = VAULTS[tonumber(i) :: number]
			if v then
				v.off = b.off
				v.moved = b.moved
				for name, m in b.moved or {} do
					local t = v[name]
					if t then
						for _, axis in { "x", "y", "z" } do
							t[axis] += m[axis]
							if t.hit then t.hit[axis] += m[axis] end
						end
					end
				end
			end
		end
	end
	SLOW.redraw()
end
function SLOW.xyz_menu(bridge: any): ()
	for n, pg in SLOW.PAGES do
		local page = bridge:add_menu("ZED_Bank_xyz_" .. n, "ZED_BankHeist: " .. pg.name, "X = east, Y = north, Z = up (metres)")
		local function bank_label(): string return "Bank " .. SLOW.bank .. " of " .. #VAULTS .. " (select to change)" end
		page:add_action("bank", bank_label(), "Which bank's values you are editing.", function()
			SLOW.bank = SLOW.bank % math.max(1, #VAULTS) + 1
			SLOW.redraw()
		end)
		table.insert(SLOW.refresh, function() page:set_label("bank", bank_label()) end)
		local function row(id: string, label: () -> string, run: () -> ())
			page:add_action(id, label(), "Applies at once. Press Save to keep it.", run)
			table.insert(SLOW.refresh, function() page:set_label(id, label()) end)
		end
		for _, axis in { "x", "y", "z" } do
			for _, d in { 0.1, -0.1 } do
				row(axis .. (d > 0 and "_up" or "_down"),
					function() return string.format("%s %s 0.1   (now %s)", string.upper(axis), d > 0 and "+" or "-", SLOW.value(pg, axis)) end,
					function() SLOW.move(pg, axis, d) end)
			end
		end
		for _, sz in pg.sizes or {} do
			local key, name, step, lo, hi = sz[1], sz[2], sz[3], sz[4], sz[5]
			for _, dir in { 1, -1 } do
				row(key .. (dir > 0 and "_up" or "_down"),
					function() return string.format("%s %s %s   (now %.2f, all banks)", name, dir > 0 and "+" or "-", tostring(step), CFG[key]) end,
					function()
						CFG[key] = math.clamp(CFG[key] + dir * step, lo, hi)
						SLOW.redraw()
					end)
			end
		end
		page:add_action("save", "Save", "Keeps all positions and sizes after a restart.", SLOW.xyz_save)
		page:add_action("reset", "Reset this page", "Back to the values in ZED_DLC.luau. Press Save to keep that.", function() SLOW.xyz_reset(pg) end)
	end
end
ESP.borders = CFG.debug_overlay == true
function ESP.menu(bridge: any): () -- once, from ZED_Menu.luau
	local page = bridge:add_menu("ZED_Bank_cat_debug", "ZED_BankHeist: Debug & Visuals", "Diagnostic overlays and visual debugging.")
	page:add_toggle("debug_overlay", "Show boundary debug overlay",
		"Draws bank boundary diagnostics. Off by default; bank boundary logic remains active.",
		ESP.borders == true, function(on)
			ESP.borders = on
			Core.SLOW.save_settings()
			if LOGS then Core.log("boundary overlay " .. (on and "on" or "off")) end
		end)
	if Core.CFG.debug_esp == true then -- testing copy only
		page:add_action("yasmani_loud", "Show Yasmani's message (first bank, loud)",
			"Only the picture and the texts, nothing is given or saved. Close the menu to see it.", function() Hud.yasmani(Core.CFG.yasmani_loud) end)
		page:add_action("yasmani_banks", "Show Yasmani's message (three banks)",
			"Only the picture and the texts, nothing is given or saved. Close the menu to see it.", function() Hud.yasmani(Core.CFG.yasmani_banks) end)
		page:add_action("card_focus", "Bank cards in Focus: next look",
			"Goes through the 35 looks the game has for Focus. Tell which number fits, or set card_focus_look.", function()
				local n = Focus.next_look()
				pcall(function() page:set_label("card_focus", "Bank cards in Focus: look " .. n) end)
			end)
	end
	SLOW.xyz_menu(bridge)
end
-- its notices
Notice.LIST.esp_on = { text = "DEBUGGER: ON.", seconds = 3, native = true }
Notice.LIST.esp_off = { text = "DEBUGGER: OFF.", seconds = 3, native = true }
Notice.LIST.vehicle_logged = { text = "Vehicle written to vise.log: %s", seconds = 3, native = true }
Notice.LIST.vehicle_none = { text = "Vehicle log: you are in no vehicle.", seconds = 3, native = true }
Notice.LIST.xyz_saved = { text = "Positions written to vise.log.", seconds = 3, native = true }
Notice.LIST.doors_scanned = { text = "Door scan: %d doors within %d m, %d new. The list is in vise.log.", seconds = 8, native = true }
Notice.LIST.doors_no_scan = { text = "The door scan is not available in this build.", seconds = 8, native = true }
Core.ESP = ESP
ESP.start()
return ESP
end
return Debug
