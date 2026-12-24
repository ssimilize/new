--!native
--[[
	Full of Air: a gown of eight chambers of mirror foil, red and golden in turn like the balloon at the fair that takes people up. It
	never hangs: it stands off, narrower again at its hem, and bobs up behind her. Under it leggings in stripes.
	Page: design/hero/lands/foil.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Foil = require(Build.Foil)
local Jelly = require(Build.Jelly)
local Skirt = require(Build.Skirt)
local Tights = require(Build.Tights)
local V = Vector3.new

return {
	id = "fullofair",
	slot = "bottom",
	name = "Full of Air",
	set = "dontletgo",
	tier = 4,
	channels = { "main", "second", "metal", "glow" },
	make = function(w)
		local c, mix = w.colours, w.Colour.mix
		local cream = mix(c.metal, 0xFFFFFF, 0.55)
		Tights.put(w, { colour = cream, stripe = c.main, every = 0.24, share = 0.5 })

		local gown = Foil.gores(w, {
			many = 8,
			puff = 0.2,
			turn = 22.5,
			rows = {
				{ 2.08, 0.4, 0.36, 0.37, 0 },
				{ 1.86, 0.5, 0.58, 0.63, 0 },
				{ 1.6, 0.55, 0.74, 0.86, 0.02 },
				{ 1.36, 0.55, 0.74, 0.88, 0.04 },
				{ 1.17, 0.47, 0.6, 0.72, 0.05 },
			},
			-- Its hem bobs up at the back.
			lift = function(degrees: number): number
				return 0.07 - 0.09 * math.cos(math.rad(degrees))
			end,
		})
		local late = Jelly.late(w, {
			name = "gown",
			above = "root",
			at = V(0, 1.75, 0),
			much = 1.1,
			quick = 7,
			calm = 0.16,
			spots = {
				V(0.75, 1.45, 0),
				V(0.45, 1.45, 0.72),
				V(-0.45, 1.45, 0.72),
				V(-0.75, 1.45, 0),
				V(-0.4, 1.45, -0.7),
				V(0.4, 1.45, -0.7),
			},
		})
		local put = {
			name = "gown",
			far = true,
			line = 0.034,
			thin = false,
			tones = false,
			bind = late(Skirt.hang(w, nil, 0.31), function(_: number, y: number, _: number): number
				return math.clamp((2.06 - y) / 0.8, 0, 1) ^ 1.2 * 0.75
			end),
		}
		gown:Shell(put, {
			colour = function(chamber: number): number
				return if chamber % 2 == 0 then c.main else c.second
			end,
			inside = mix(c.main, w.ink, 0.42),
			rows = 8,
		})
		local hem = table.clone(put)
		hem.name, hem.line = "hem", 0.026
		gown:Hem(hem, { r = 0.042, colour = mix(c.metal, 0xFFFFFF, 0.2) })
	end,
}
