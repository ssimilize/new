--!native
-- Clumsy Claws: big black gauntlets with a golden ring and a golden scale on the back of the paw, four cream claws each.
-- The paw is her whole hand: that of the kit is left out, it would look out between the claws.
local Claw = require(script.Parent.Parent.Parent.Build.Claw)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Plate = require(script.Parent.Parent.Parent.Build.Plate)

local INK = 0.034
local V = Vector3.new

return {
	id = "clumsyclaws",
	slot = "gloves",
	name = "Clumsy Claws",
	set = "dragonlord",
	tier = 3,
	channels = { "main", "metal", "accent" },
	make = function(w, look)
		local c = w.colours
		local black, gold, cream = c.main, c.metal, c.accent
		-- { how far down the arm, half width, front, back, x }
		local rows = {
			{ -1.36, 0.1, 0.18, 0.13, 0.13, -0.04 },
			{ -1.32, 0.2, 0.33, 0.27, 0.14, -0.04 },
			{ -1.21, 0.285, 0.43, 0.36, 0.15, -0.03 },
			{ -1.07, 0.315, 0.45, 0.385, 0.155, -0.03 },
			{ -0.94, 0.32, 0.41, 0.36, 0.125, -0.02 },
			{ -0.8, 0.3, 0.335, 0.3, 0.08, -0.01 },
			{ -0.66, 0.285, 0.3, 0.285, 0.065, 0 },
			{ -0.5, 0.275, 0.28, 0.27, 0.065, 0 },
			{ -0.38, 0.2, 0.2, 0.2, 0.04, 0 },
		}
		local paw = w.Loft.make(rows, {
			sides = if w.far then 9 else 13,
			top = false,
			crisp = 100,
			colour = black,
		})
		-- The ring lies high on the outer side, low on the inner one.
		local RING = -0.755
		local function tilt(degrees: number): number
			return 0.1 * math.sin(math.rad(degrees))
		end
		local function up(x: number, y: number): number
			return y - RING - 0.1 * math.clamp((x - 0.12) / 0.27, -1, 1)
		end
		local mail = Plate.new(w, { cloth = black, gold = gold, line = INK })
		-- The scale on the back of the paw; and a thin band on the forearm that ends beside it.
		local back = Plate.shield(0, -0.86, 0.27, 0.27, 0.2)
		mail.scale(paw, function(x, y, z)
			return if x < 0.12 then -0.3 else math.min(back(z + 0.03, y), -up(x, y) - 0.02)
		end, 0.1)
		mail.gold(paw, function(x, y)
			local out = math.clamp((x - 0.2) / 0.15, 0, 1)
			return if y < -0.72 then -0.3 else 0.045 - math.abs(y + 0.53 - 0.12 * (x - 0.1)) - 0.12 * out
		end)
		local shade = mail.shade(function(x: number, y: number): number
			return math.max(0.05 - math.abs(up(x, y) + 0.06), -x - 0.06, -1.26 - y)
		end)
		local options = { on = "arm", bind = "limb", line = INK, name = "gauntlet" }
		local function put(shape: any, more: any)
			for key, value in options do
				if more[key] == nil then
					more[key] = value
				end
			end
			w:Put(shape, more)
		end
		put(paw, { tones = { tint = Lay.tone, drawn = Lay.own(w, "arm", shade) } })
		put(
			Plate.roll(w, {
				y = RING,
				wide = 0.3,
				front = 0.335,
				back = 0.3,
				x = 0.08,
				z = -0.01,
				high = 0.13,
				thick = 0.05,
				lift = tilt,
				sides = 12,
				colour = gold,
			}),
			{
				far = false,
				tones = {
					tint = Lay.tone,
					drawn = Lay.own(w, "arm", function(x, y)
						return math.max(-up(x, y) - 0.03, -x - 0.06)
					end),
				},
			}
		)
		-- Three claws along the outer edge, one of the thumb in front.
		for _, one in
			{
				{ V(0.16, -1.17, 0.22), V(0.17, -1.37, 0.2), V(0.07, -1.54, 0.11), V(1, 0, 0.5) },
				{ V(0.33, -1.15, -0.03), V(0.35, -1.37, -0.05), V(0.2, -1.6, -0.12), V(1, 0, 0) },
				{ V(0.24, -1.17, -0.27), V(0.25, -1.37, -0.33), V(0.12, -1.57, -0.35), V(1, 0, -0.5) },
				{ V(0.02, -1.14, -0.4), V(0.01, -1.29, -0.46), V(0, -1.44, -0.43), V(0.2, 0, -1) },
			} :: { any }
		do
			put(
				Claw.make(w, {
					path = { one[1], one[2], one[3] },
					wide = 0.185,
					out = one[4],
					thick = 1.15,
					rings = 3,
					colour = cream,
				}),
				{ name = "claw", tones = false, thin = false }
			)
		end
		w:Cover(w.Field.pair(w.Field.put(
			w.Field.column({
				{ -1.7, 0.4, 0.5, 0.45, 0.1 },
				{ -0.45, 0.32, 0.34, 0.34, 0.05 },
			}, 0.02),
			w.Figure.bind("rightshoulder")
		)))
		look.body = look.body or {}
		look.body.gloves = true -- last: a pair that failed leaves her hands
	end,
}
