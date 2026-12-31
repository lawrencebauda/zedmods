--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank LOGS - everything that writes to vise.log. THIS FILE MAY BE MISSING: delete it, and the mod plays the same without a log. INSTALL_RELEASES does not have it.
-- (Two lines always stand in vise.log, also without it: the build and "loaded", from ZED_DLC.luau.)
--
-- Only ZED_Core.luau loads it. In the other files:   local LOGS = Core.LOGS      if LOGS then log_("text") end
-- The "if" is a must: without this file the text is then not even put together, so logging costs nothing.
-- Never do anything else inside a log line (give ammunition, set a text ...): it would not happen without this file. dev/make_release.py looks for that.
-- ============================================================================
local Logs = {} :: any
Logs.on = true -- false = as if this file was not there
Logs.audit = false -- true = every 5 seconds: how often the mod has called the game, and what most

-- the same line at most three times
local seen = {} :: { [string]: number }
function Logs.write(msg: string): ()
	local n = (seen[msg] or 0) + 1
	seen[msg] = n
	if n <= 3 then vise.log("[ZED_BankHeist] " .. msg) end
end
local log_ = Logs.write

function Logs.ms(): number? -- milliseconds, nil = this VISE has no clock
	local perf = (vise :: any).perf
	if type(perf) ~= "table" or type(perf.now_ms) ~= "function" then return nil end
	local ok, t = pcall(perf.now_ms)
	return ok and type(t) == "number" and t or nil
end
-- STOPWATCH: a call into the game that takes 4 ms or more is written down by name, at most 60 of them
function Logs.stopwatch(call: any): any
	if Logs.ms() == nil then return call end
	local now, said = (vise :: any).perf.now_ms, 0
	local function after(name: any, t0: number, ok: boolean, ...: any): ...any
		local took = now() - t0
		if took >= 4.0 and said < 60 then
			said += 1
			log_(string.format("slow call: %.1f ms, %s%s", took, tostring(name), ok and "" or " (failed)"))
		end
		if not ok then error((...), 0) end
		return ...
	end
	return function(name: any, ...: any): ...any return after(name, now(), pcall(call, name, ...)) end
end
-- a call to the game with N.SOMETHING that does not exist: who asked, once for each place
local missing = {} :: { [string]: boolean }
function Logs.missing(...: any): ()
	local frames = {}
	if debug and debug.info then
		for level = 3, 7 do
			local ok, src, line = pcall(debug.info, level, "sl")
			if ok and line then frames[#frames + 1] = tostring(src) .. ":" .. tostring(line) end
		end
	end
	local a1, a2, a3, a4 = ... -- its first arguments often name the caller (a position, a model)
	local where = (#frames > 0 and table.concat(frames, " <- ") or "no debug info") .. " | args: " .. tostring(a1) .. ", " .. tostring(a2) .. ", " .. tostring(a3) .. ", " .. tostring(a4)
	if missing[where] then return end
	missing[where] = true
	log_("native entry is nil (undefined N.* key); caller: " .. where)
end
-- EVERY TEN SECONDS while she plays: how much the mod has asked the game, how many questions it saved (performance.share_answers) and the slowest frame. At most 200 lines
local T = { t = 0.0, frames = 0, calls = 0, saved = 0, worst = 0.0, what = "-", lines = 0, mem = 0 }
function Logs.saved(): () T.saved += 1 end
function Logs.part(what: string, ms: number): () if ms > T.worst then T.worst, T.what = ms, what end end
function Logs.frame(dt: number): ()
	T.t += dt
	T.frames += 1
	if type(gcinfo) == "function" then T.mem = math.max(T.mem, gcinfo()) end
	if T.t < 10.0 then return end
	if T.lines < 200 then
		T.lines += 1
		log_(string.format("performance %d: %.0f calls to the game a frame, %.0f saved (%.0f %%), slowest part %.1f ms (%s), %.0f frames a second, memory at most %.1f of 16 MB", T.lines, T.calls / T.frames, T.saved / T.frames,
			100 * T.saved / math.max(1, T.calls + T.saved), T.worst, T.what, T.frames / T.t, T.mem / 1024))
	end
	T.t, T.frames, T.calls, T.saved, T.worst, T.what, T.mem = 0.0, 0, 0, 0, 0.0, "-", 0
end
-- plugins/ZED_DLC.asi, when it lets the game's own bank alarm ring again: how often it kept it silent
pcall(function() vise.events.on("ZED_DLC_guard_said", function(d: any)
	log_(string.format("bank alarm: the plugin kept the game's own alarm silent %s time(s)", tostring(type(d) == "table" and d.kept or "?")))
end) end)
-- Logs.audit
local total, elapsed, by_name = 0, 0.0, {} :: { [string]: number }
function Logs.count(name: any): ()
	T.calls += 1
	if not Logs.audit then return end
	name = tostring(name)
	total += 1
	by_name[name] = (by_name[name] or 0) + 1
end
function Logs.audit_tick(dt: number): ()
	if not Logs.audit then return end
	elapsed += math.max(0.0, dt or 0.0)
	if elapsed < 5.0 then return end
	local top, parts = {}, {}
	for name, count in pairs(by_name) do table.insert(top, { name = name, count = count }) end
	table.sort(top, function(a, b) return a.count > b.count end)
	for i = 1, math.min(5, #top) do parts[i] = string.format("%s=%d", top[i].name, top[i].count) end
	log_(string.format("native audit: %.1fs total=%d top=[%s] (nat wrapper only)", elapsed, total, table.concat(parts, ", ")))
	total, elapsed = 0, 0.0
	table.clear(by_name)
end
return Logs
