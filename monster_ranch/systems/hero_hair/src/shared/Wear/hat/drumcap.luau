--!native
-- The cap of a tin drummer: a small tall drum of lacquer, wider at the top, a brass band with buttons and a black peak.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)

local SET = CFrame.new(0, 1.17, 0.12) * CFrame.Angles(math.rad(11), 0, 0) * CFrame.Angles(0, 0, math.rad(-3))

-- Wound up: the drum goes round, a tooth of its wheel every half a second, and after sixteen of them it runs down in a whirl.
local function wheel(s: any): number
	local t = s.time % 10
	local tooth = 11.25
	if t > 8 then
		return 16 * tooth + (360 - 16 * tooth) * Act.soft((t - 8) / 1.4)
	end
	local n = t * 2
	local part = n % 1
	return (math.floor(n) + Act.keys(part, { { 0, 0 }, { 0.16, 1.35 }, { 0.3, 0.86 }, { 0.42, 1 } })) * tooth
end

local ACTS = {
	{
		"hat",
		SET.Position,
		Act.loose({
			much = 1.2,
			at_rest = function(s)
				-- A roll on the drum for whatever is worth it.
				local got = Act.felt(s, "star", "gift", "launch", "cheer")
				local much = if got
					then Act.keys(got, { { 0, 0 }, { 0.1, 1 }, { 0.9, 1 }, { 1.1, 0 } })
					else 0
				return CFrame.new(0, 0.05 * much * math.abs(math.sin(s.time * 34)), 0)
			end,
		}),
	},
	{
		"wheel",
		SET.Position,
		function(s, own)
			own.wild = (
				(own.wild or 0) + s.dt * 400 * math.max(math.clamp((s.speed - 14) / 20, 0, 1), s.lift)
			) % 360
			local around = SET.Rotation
			return around * CFrame.Angles(0, math.rad(wheel(s) + own.wild), 0) * around:Inverse()
		end,
		"hat",
	},
}

return {
	id = "drumcap",
	slot = "hat",
	name = "Tin Drummer's Cap",
	set = "windup",
	tier = 2,
	channels = { "main", "metal" },
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c = w.colours
		local mix = w.Colour.mix
		local set = SET
		local back = set:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local far = math.sqrt(p.X * p.X + p.Z * p.Z)
			-- It is small: what stands beside it stays as it is.
			return if p.Y < 0.06 or far > 1 then -1 else math.max(far - 0.5, p.Y - 0.8)
		end)
		local place = Small.at(w, V(0, 0, 0), set)
		local function put(name: string, shape: any, o: any)
			local own = table.clone(place)
			own.name, own.finish, own.line, own.far = name, "matt", 0.032, true
			for k, v in o do
				own[k] = v
			end
			w:Put(shape, own)
		end
		local sides = if w.far then 9 else 26
		-- The drum: straight walls, a rounded brim of lacquer above, its lid a little sunk.
		local drum = w.Loft.make({
			{ 0.3, 0.6 },
			{ 0.9, 0.725 },
			{ 0.97, 0.765 },
			{ 1.04, 0.76 },
			{ 1.08, 0.71 },
			{ 1.03, 0.65 },
			{ 1.02, 0.01 },
		}, { sides = sides, colour = c.main, crisp = 50, bottom = false, top = false })
		-- Lacquer: broad stripes of light and shade that run down the wall.
		local function wall(x: number, z: number): number
			return math.deg(math.atan2(x, -z))
		end
		w.Cut.split(drum, function(x, y, z)
			local t = wall(x, z)
			return if y > 1 and math.sqrt(x * x + z * z) < 0.7
				then 0.1
				else (14 - math.abs((t - 98) / 2.6)) * 0.012
		end, mix(c.main, 0x04304A, 0.42))
		w.Cut.split(drum, function(x, y, z)
			local t = wall(x, z)
			if y > 1.01 then
				return -0.1
			end
			local one = 11 - math.abs(t + 34)
			local two = 3 - math.abs(t + 14)
			return math.max(one, two) * 0.011
		end, mix(c.main, 0xE8FFFF, 0.55))
		w.Cut.split(drum, function(_, y)
			return 0.02 - math.abs(y - 0.925)
		end, mix(c.main, 0x04304A, 0.55))
		put("drum", drum, { tones = false, bind = act.wheel })
		-- The brass band and its buttons.
		local brass, dark = c.metal, mix(c.metal, 0x9A5A10, 0.5)
		local band = w.Loft.make({
			{ 0.02, 0.6 },
			{ 0.05, 0.645 },
			{ 0.34, 0.69 },
			{ 0.39, 0.655 },
			{ 0.39, 0.6 },
		}, { sides = sides, colour = brass, crisp = 60, bottom = false, top = false })
		w.Cut.split(band, function(_, y)
			return math.max(0.016 - math.abs(y - 0.105), 0.016 - math.abs(y - 0.29))
		end, dark)
		w.Cut.split(band, function(x, y, z)
			local t = wall(x, z)
			return (9 - math.abs(t + 32)) * 0.011 - 0 * y
		end, mix(brass, 0xFFFFFF, 0.6))
		put("band", band, { tones = false, bind = act.wheel })
		local button =
			Small.disc(w, { { 0.04, 0.12 }, { -0.03, 0.125 }, { -0.075, 0.085 }, { -0.095, 0 } }, brass, 12)
		w.Cut.split(button, function(x, y)
			return -0.02 - x * 0.7 - y * 0.8
		end, dark)
		for _, turn in { 62, -62, 180 } do
			put("button", button, {
				at = place.at
					* CFrame.Angles(0, math.rad(-turn), 0)
					* CFrame.new(0, 0.2, -0.68)
					* CFrame.Angles(math.rad(-8), 0, 0),
				finish = "gold",
				bind = act.wheel,
				line = 0.022,
				far = false,
			})
		end
		-- The peak: a short black tongue over the parting.
		local black = 0x1B1724
		local peak = w.Loft.make({
			{ -0.02, 0.6, 0.64 },
			{ -0.075, 0.68, 0.98 },
			{ -0.04, 0.7, 1.03 },
			{ 0.0, 0.67, 0.98 },
			{ 0.05, 0.6, 0.62 },
		}, {
			sides = if w.far then 6 else 14,
			from = -72,
			to = 72,
			colour = black,
			crisp = 60,
			bottom = false,
			top = false,
			lift = function(degrees, r)
				return if r > 1 and r < 5 then -0.07 * math.cos(math.rad(degrees * 1.2)) else 0
			end,
		})
		w.Cut.split(peak, function(x, y, z)
			return 0.03
				- math.abs(math.sqrt(x * x + z * z) - 0.82)
				- math.max(math.abs(x + 0.18) - 0.2, 0)
				- math.max(-0.02 - y, 0)
		end, 0x8C86A8)
		put("peak", peak, { tones = false, line = 0.028 })
	end,
}
