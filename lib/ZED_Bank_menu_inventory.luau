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
-- ZED_BankHeist category: Inventory
return function(page, c)
	page:add_action("give_kit", "Give me the vault kit now",
		"Skips Yasmani: the drill and " .. c.CFG.kit_gift_charges .. " charges, right now.", function()
			if c.KIT.drill then
				c.notice("Bank Heist Mod", "You already have the vault kit (" .. c.KIT.charges .. " charges).")
				return
			end
			c.YAS.at_counter = false
			c.yas_give()
			c.log_("settings: vault kit given from the menu")
		end)
end
