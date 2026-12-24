--!native
--[[
	Squelch: rubber boots of clear jelly over short socks of grape. Bubbles climb in the heel; both soles are slices of lemon.
	Page: design/hero/lands/jelly.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Foot = require(Build.Foot)
local Jelly = require(Build.Jelly)
local Lay = require(Build.Lay)
local V = Vector3.new

return {
	id = "squelch",
	slot = "shoes",
	name = "Squelch",
	set = "wobble",
	tier = 3,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local X = 0.34
		local bind = Foot.bind(w, { ankle = 0.5, soft = 0.12, toe = 0.2 })
		local function worn(name: string, more: any?): any
			local put = {
				name = name,
				on = "leg",
				at = w.Figure.bind("righthip"):Inverse(),
				bind = bind,
				far = true,
			}
			for k, v in more or {} do
				put[k] = v
			end
			return put
		end

		-- ── The sock ──
		local sock = Field.column({
			{ 0.13, 0.17, 0.42, 0.2, X, 0, 2.3 },
			{ 0.22, 0.215, 0.48, 0.23, X, 0, 2.3 },
			{ 0.34, 0.205, 0.42, 0.23, X, 0, 2.2 },
			{ 0.44, 0.195, 0.27, 0.225, X },
			{ 0.62, 0.205, 0.225, 0.225, X },
			{ 0.74, 0.225, 0.24, 0.24, X },
		}, 0.05)
		local foot = w.Skin.over(
			sock,
			{ X - 0.33, 0.06, -0.62, X + 0.33, 0.84, 0.36 },
			0.165,
			{ colour = c.second }
		)
		local cuff = mix(c.glow, c.main, 0.12)
		Cut.split(foot, function(_, y)
			return y - 0.6
		end, w.ink)
		Cut.split(foot, function(_, y)
			return y - 0.628
		end, cuff)
		w:Put(Foot.apart(foot, 0.028), worn("sock", { line = 0.028, tones = { tint = Lay.tone } }))
		w:Cover(Field.pair(Field.grow(sock, 0.03)))

		-- ── The boot ──
		local boot = Field.column({ -- (its shell is 0.03 larger: together they stay on their side)
			{ 0.1, 0.285, 0.58, 0.3, X, 0, 2.4 },
			{ 0.2, 0.3, 0.65, 0.335, X + 0.012, 0, 2.4 },
			{ 0.36, 0.297, 0.62, 0.335, X + 0.012, 0, 2.3 },
			{ 0.5, 0.3, 0.44, 0.325, X, 0, 2.1 },
			{ 0.62, 0.29, 0.335, 0.32, X },
			{ 0.8, 0.31, 0.34, 0.335, X },
			{ 0.95, 0.31, 0.375, 0.365, X + 0.012 },
		}, 0.03)
		local _, deep, light = Jelly.colours(w, c.main)
		Jelly.skin(
			w,
			worn("boot"),
			boot,
			{ X - 0.42, 0.04, -0.78, X + 0.42, 1.0, 0.44 },
			if far then 0.24 else 0.18,
			{
				keep = function(_: number, y: number): boolean
					return y < 0.93 and y > 0.1 -- open above; below lies the sole
				end,
				tone = function(_: number, y: number, z: number): number?
					if y < 0.2 or y > 0.86 then
						return deep
					elseif z < -0.4 and y > 0.4 then
						return light
					end
					return nil
				end,
			}
		)
		-- Its rim, thick and wet.
		local many = if far then 7 else 13
		local rim = {}
		for i = 1, many do
			local a = 2 * math.pi * i / many
			local s, k = math.sin(a), -math.cos(a)
			rim[i] = V(X + 0.02 + s * 0.32, 0.95 + 0.03 * k, k * (if k < 0 then 0.375 else 0.365))
		end
		w:Put(
			Foot.apart(Jelly.bead(w, rim, true, 0.045, if far then 3 else 5, light), 0.028),
			worn("rim", { finish = "satin", line = 0.028, tones = { depth = 0.7 }, thin = false })
		)
		-- Wet lights: down the shin at both sides, a comma on the toe.
		local shaft = Jelly.bell(w, {
			rows = {
				{ 0.9, 0.345, 0.37, 0.36, 0, X },
				{ 0.62, 0.3, 0.345, 0.33, 0, X },
				{ 0.5, 0.31, 0.45, 0.335, 0, X },
			},
		})
		shaft:Light(
			worn("light"),
			{ { 42, 0.05, 0.8, 0.032, 2 }, { -46, 0.15, 0.5, 0.02, 0 }, { 150, 0.05, 0.75, 0.03, 2 } }
		)
		Jelly.bubbles(w, worn("bubble"), {
			{ X + 0.26, 0.36, 0.16, 0.036 },
			{ X - 0.04, 0.4, 0.3, 0.032 },
			{ X + 0.22, 0.3, -0.42, 0.036 },
			{ X - 0.17, 0.34, -0.48, 0.028 },
		})

		-- ── The sole: a slice cut lengthwise ──
		local slice, base = Jelly.slice(w, 0.5, { thick = 0.13, many = 9 })
		for i = 1, #slice.x do
			slice.x[i] *= 0.68
		end
		slice._hull = nil
		local under = CFrame.new(X, 0.075, -0.15) * CFrame.Angles(math.rad(-90), 0, 0)
		Foot.apart(slice, 0.03, under)
		w:Put(
			slice,
			worn("sole", {
				at = w.Figure.bind("righthip"):Inverse() * under,
				base = base,
				line = 0.03,
				tones = false,
				thin = false,
			})
		)
	end,
}
