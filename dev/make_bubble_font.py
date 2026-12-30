#!/usr/bin/env python3
"""Makes the letters of Yasmani's speech bubble: ZED_Bank_images/bubble_font.png and lib/ZED_Core/ZED_BubbleFont.luau, from Inter Display Regular
(https://github.com/rsms/inter, SIL Open Font License 1.1). The same letters in several sizes, so they are sharp on every screen.
python3 dev/make_bubble_font.py InterDisplay-Regular.ttf     (needs Pillow and fonttools)"""
import pathlib, sys
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont

root = pathlib.Path(__file__).resolve().parent.parent / "INSTALL_DEVELOPMENT/scripts"
ttf = sys.argv[1]
f = TTFont(ttf)
upm, cap_units = f["head"].unitsPerEm, f["OS/2"].sCapHeight
chars = [chr(c) for c in range(33, 127)] + list("¡¿ÄÖÜäöüßÀÁÂÃÇÈÉÊËÌÍÎÏÑÒÓÔÕÙÚÛàáâãçèéêëìíîïñòóôõùúû‘’“”–—…€")
CAPS = [19, 24, 29, 38, 57]  # height of a capital in pixels: screens 720, 900, 1080, 1440, 2160 high
WIDE, HIGH = 1024, 2048  # the height is cut to what is needed
sheet, x, y, row, sizes = Image.new("L", (WIDE, HIGH), 0), 1, 1, 0, []
for cap in CAPS:
    font = ImageFont.truetype(ttf, cap * upm / cap_units, layout_engine=ImageFont.Layout.BASIC)
    out = []
    for ch in chars:
        l, t, r, b = font.getbbox(ch, anchor="ls")
        l, t, r, b = l - 1, t - 1, r + 1, b + 1
        w, h = r - l, b - t
        if x + w + 1 > WIDE:
            x, y, row = 1, y + row + 1, 0
        assert y + h < HIGH, "the sheet is full"
        ImageDraw.Draw(sheet).text((x - l, y - t), ch, font=font, fill=255, anchor="ls")
        out.append(f"{x},{y},{w},{h},{l},{t}")
        x, row = x + w + 1, max(row, h)
    sizes.append((cap, " ".join(out)))
HIGH = (y + row + 1 + 63) // 64 * 64
sheet = sheet.crop((0, 0, WIDE, HIGH))
white = Image.new("RGBA", (WIDE, HIGH), (255, 255, 255, 0))
white.putalpha(sheet)
white.save(root / "ZED_Bank_images/bubble_font.png", optimize=True)

cmap, hmtx = f.getBestCmap(), f["hmtx"]
adv = " ".join(f"{hmtx[cmap[ord(c)]][0] / upm:.4f}".rstrip("0") for c in chars)
text = '''-- ============================================================================
-- ZED_Bank BUBBLE FONT - the letters of Yasmani's speech bubble. Made by dev/make_bubble_font.py, do not edit by hand.
--
--   local Font = require("ZED_Core/ZED_BubbleFont")
--   Font.can(text)                              false = a letter is missing here
--   Font.measure(text, cap)                     width; cap = height of a capital letter, both in screen units (1080 high)
--   Font.draw(Draw, pic, text, x, y, cap, c)    x = left, y = top of the capitals; pic = Font.picture loaded with Draw.picture
-- Inter Display Regular, Copyright (c) 2016-2018 The Inter Project Authors (https://github.com/rsms/inter), SIL Open Font License 1.1, the licence is
-- in ZED_Bank_images/bubble_font_LICENSE.txt. GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Font = { picture = "ZED_Bank_images/bubble_font.png" }
local WIDE, HIGH, CAP_EM = %d, %d, %.5f
local TRACK = -0.024 -- space between the letters in ems, measured on the message the user sent (2026-12-30)
local CODES = { %s }
local ADV = "%s"
-- each letter: x, y, width, height in the picture, then where it sits from the pen (left, top above the base line), all in pixels
local SIZES = {
%s
}
local index, advance = {}, { [32] = %.4f }
for i, code in ipairs(CODES) do index[code] = i end
do
	local i = 0
	for a in string.gmatch(ADV, "%%S+") do
		i += 1
		advance[CODES[i]] = tonumber(a)
	end
end
-- the characters of a text as numbers. By hand: VISE's scripts have no utf8 library (nor os, io, debug, coroutine).
local function codes(text: string): { number }
	local out, i = {}, 1
	while i <= #text do
		local a = string.byte(text, i) or 0
		local more, code = 0, a
		if a >= 0xF0 then more, code = 3, a - 0xF0 elseif a >= 0xE0 then more, code = 2, a - 0xE0 elseif a >= 0xC0 then more, code = 1, a - 0xC0 end
		for k = 1, more do code = code * 64 + (string.byte(text, i + k) or 0x80) - 0x80 end
		out[#out + 1] = code
		i += 1 + more
	end
	return out
end
local function letters(set: any): any
	if set.boxes then return set.boxes end
	local boxes = {}
	for box in string.gmatch(set.data, "%%S+") do
		local b = {}
		for v in string.gmatch(box, "[^,]+") do b[#b + 1] = tonumber(v) end
		boxes[#boxes + 1] = b
	end
	set.boxes = boxes
	return boxes
end
function Font.can(text: string): boolean
	for _, code in ipairs(codes(text)) do
		if not advance[code] then return false end
	end
	return true
end
function Font.measure(text: string, cap: number): number
	local w, n = 0, 0
	for _, code in ipairs(codes(text)) do
		w += advance[code] or 0
		n += 1
	end
	return (w + TRACK * math.max(0, n - 1)) * cap / CAP_EM
end
function Font.draw(Draw: any, pic: any, text: string, x: number, y: number, cap: number, c: any): ()
	local px = (Draw.state and tonumber(Draw.state.screen_h) or 1080) / 1080 -- pixels of the screen per unit
	local want, set = cap * px, SIZES[#SIZES]
	for _, s in ipairs(SIZES) do
		if s.cap >= want - 1.5 then set = s break end
	end
	local boxes, k, em = letters(set), cap / set.cap, cap / CAP_EM
	local base = math.floor((y + cap) * px + 0.5) / px -- the base line on a whole pixel, else the letters are blurred
	for _, code in ipairs(codes(text)) do
		local i = index[code]
		if i then
			local b = boxes[i]
			Draw.image(pic, x + b[5] * k, base + b[6] * k, b[3] * k, b[4] * k, c, { b[1] / WIDE, b[2] / HIGH, (b[1] + b[3]) / WIDE, (b[2] + b[4]) / HIGH })
		end
		x += ((advance[code] or 0) + TRACK) * em
	end
end
return Font
''' % (WIDE, HIGH, cap_units / upm, ", ".join(str(ord(c)) for c in chars), adv,
       "\n".join('\t{ cap = %d, data = "%s" },' % s for s in sizes), hmtx[cmap[32]][0] / upm)
(root / "lib/ZED_Core/ZED_BubbleFont.luau").write_text(text, encoding="utf-8")
print(len(chars), "letters,", len(CAPS), "sizes, sheet", WIDE, "x", HIGH)
