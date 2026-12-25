--!native
-- A huge soft witch's hat: the brim hangs in waves, stars sit on its underside, the tip bends over and curls up at its end.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

-- The brim, from the head outwards: how far out, how high its underside lies.
local OUT = { { 1, 0.02 }, { 1.5, -0.01 }, { 2.05, -0.03 }, { 2.52, -0.06 } }
-- Waves of the cloth: up beside her brow, down over her right ear, a deep dip in the middle of the front edge.
local function wave(degrees: number, share: number): number
	local a = math.rad(degrees)
	local soft = share * share
	return soft
		* (
			0.12 * math.cos(2 * a)
			- 0.16 * math.max(math.sin(a), 0) ^ 2
			+ 0.05 * math.sin(3 * a + 0.8)
			- 0.46 * math.max(math.cos(a), 0) ^ 7
			- 0.1
		)
end

local ACTS = { { "hat", V(0.02, 0.6, 0.06), Act.loose({ much = 1.3 }) } }

-- Band and rim: the cloth of the hat, a tone lighter and purer (the accent of the set is the yellow of the moons on her back).
local function violet(w: any): number
	return w.Colour.rich(w.Colour.light(w.colours.main, 0.24), 0.5)
end

return {
	id = "moonhat",
	slot = "hat",
	name = "Crescent Hat",
	set = "moonwitch",
	tier = 3,
	channels = { "main", "metal", "glow" },
	-- What a witch's hat does: whatever its tip passes gets a little moon dust.
	live = require(Live.Dust)({
		spot = "hattip",
		sprite = "star",
		colour = "metal",
		rate = 2.2,
		fast = 15,
		awake = 20,
		size = 0.3,
		gravity = 0.8,
		turn = 120,
		life = { 0.7, 1.5 },
		glow = 1,
		felt = { "star", "gift", "cheer", "love" },
		throw = 14,
	}),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c = w.colours
		-- Pushed back a little and down over her right ear.
		local set = CFrame.new(0.02, 0.6, 0.06)
			* CFrame.Angles(math.rad(12), 0, 0)
			* CFrame.Angles(0, 0, math.rad(-7))
		local back = set:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local far = math.sqrt(p.X * p.X + p.Z * p.Z)
			-- Under the brim, which hangs in waves; what comes close to it from below makes a little room.
			local out = math.clamp((far - 1) / 1.52, 0, 1)
			local low = -0.03 - 0.05 * out + wave(math.deg(math.atan2(p.X, -p.Z)), out)
			local free = math.max(low - p.Y, 0)
			if free > 0.2 then
				return -1
			end
			return math.max(
				far - math.max(0.98 - 0.36 * math.max(p.Y, 0) ^ 1.5, 0.1) - free * 7,
				p.Y - 1.1 -- its tip leans over: nothing goes up there
			)
		end)
		local place = Small.at(w, V(0, 0, 0), set)
		local function put(name: string, shape: any, o: any)
			local own = table.clone(place)
			own.name, own.finish, own.line, own.far = name, "matt", 0.03, true
			for k, v in o do
				own[k] = v
			end
			w:Put(shape, own)
		end
		local under = w.Colour.mix(c.main, 0x1A0C3A, 0.34)
		local last = OUT[#OUT]
		local rows, shares = {}, {}
		local function row(r: number, y: number)
			table.insert(rows, { y, r, r * 1.02 })
			table.insert(shares, math.clamp((r - 1) / (last[1] - 1), 0, 1))
		end
		for i, one in OUT do
			if not (w.far and i == 3) then
				row(one[1], one[2])
			end
		end
		row(last[1] + 0.08, last[2] + 0.05)
		row(last[1] + 0.01, last[2] + 0.13)
		row(1.9, 0.1)
		row(1.04, 0.16)
		local edge = #rows - 4 -- the piece from which on it is the round hem
		local brim = w.Loft.make(rows, {
			sides = if w.far then 14 else 34,
			colour = function(r)
				return if r < edge then under elseif r < edge + 2 then violet(w) else c.main
			end,
			crisp = 60,
			bottom = false,
			top = false,
			lift = function(degrees, r)
				return wave(degrees, shares[r])
			end,
		})
		put("brim", brim, { tones = false })
		if not w.far then
			-- Stars of felt under the edge, big enough to read from afar.
			local gold = w.Colour.mix(c.glow, 0xFFC22A, 0.72)
			local outline = {}
			for i = 0, 9 do
				local a = math.rad(i * 36)
				local r = if i % 2 == 0 then 0.33 else 0.19
				outline[i + 1] = { math.sin(a) * r, math.cos(a) * r }
			end
			local star = Small.plate(
				w,
				outline,
				{ rings = 2, middle = { 0, 0 }, colour = gold, thick = 0.13, back = false }
			)
			w.Cut.split(star, function(x, y)
				return -0.05 - x * 0.6 - y * 0.75
			end, w.Colour.mix(gold, 0xE8801C, 0.55))
			local function on(degrees: number, r: number): Vector3
				local a, y = math.rad(degrees), last[2]
				for i = 1, #OUT - 1 do
					if r <= OUT[i + 1][1] then
						y = OUT[i][2]
							+ (OUT[i + 1][2] - OUT[i][2]) * (r - OUT[i][1]) / (OUT[i + 1][1] - OUT[i][1])
						break
					end
				end
				return V(math.sin(a) * r, y + wave(degrees, (r - 1) / (last[1] - 1)), -math.cos(a) * r)
			end
			for _, one in
				{
					{ -38, 2.06, 10, 1 },
					{ -66, 1.94, 40, 0.86 },
					{ 52, 2.08, -20, 1 },
					{ 100, 2.02, 15, 0.8 },
					{ -112, 2.06, -10, 0.9 },
					{ -158, 2, 30, 0.8 },
					{ 150, 2.06, 0, 0.92 },
				}
			do
				local d, r = one[1], one[2]
				local p = on(d, r)
				local along, outwards =
					(on(d + 4, r) - on(d - 4, r)).Unit, (on(d, r + 0.1) - on(d, r - 0.1)).Unit
				local down = along:Cross(outwards).Unit
				if down.Y > 0 then
					down = -down
				end
				if math.abs(d) < 105 then
					-- Those in front lean to whoever looks at her.
					local cloth = down
					down = (down + V(0, 0, -0.55)).Unit
					p += cloth * 0.1
				end
				-- A plate looks to -Z: that is down, away from the cloth.
				local up = (outwards - down * outwards:Dot(down)).Unit
				local turn = CFrame.fromMatrix(p + down * 0.02, up:Cross(-down).Unit, up, -down)
					* CFrame.Angles(0, 0, math.rad(one[3]))
				put("star", w.Shape.new():Place(star, one[4], w.Shape.components(CFrame.identity)), {
					at = place.at * turn,
					line = 0.022,
					far = false,
					tones = false,
				})
			end
		end
		-- The cone: fat below, folded where it bends to her right and back, thin and curled up at the end.
		local way = {
			V(0, 0.02, 0),
			V(-0.02, 0.46, 0.01),
			V(-0.04, 0.98, 0.05),
			V(0.08, 1.46, 0.16),
			V(0.5, 1.76, 0.3),
			V(0.98, 1.62, 0.42),
			V(1.32, 1.28, 0.5),
			V(1.6, 1.04, 0.56),
			V(1.92, 1.08, 0.62),
			V(2.06, 1.36, 0.66),
		}
		local cone, tube = Tube.make(w, {
			path = way,
			wide = { 1.12, 1.02, 0.88, 0.72, 0.52, 0.34, 0.24, 0.17, 0.12, 0.03 },
			sides = 16,
			rings = 20,
			colour = c.main,
			up = V(0, 0, 1),
		})
		local dusk = w.Colour.mix(c.main, 0x1A0C3A, 0.4)
		w.Cut.split(cone, function(x, y, z, nx, ny, nz)
			-- Shade below and on the side away from the light, and two folds in the bend.
			local fold = math.max(
				0.03 - math.abs(y - 1.12 - 0.36 * x - 0.1 * math.sin(z * 4)) - math.max(x - 0.3, 0) * 0.5,
				0.024 - math.abs(y - 0.76 + 0.24 * x) - math.max(0.02 - x, 0)
			)
			return math.max(fold, (-0.5 * nx * 0.4 - ny * 0.7 - nz * 0.12 - 0.42) * 0.3)
		end, dusk)
		local droop: any = "neck"
		if not w.far then
			local real = {}
			for i = 4, #way do
				real[i - 3] = w.M.head + set * way[i]
			end
			local swing, chain = Act.swing(
				w,
				{ path = real, name = "tip", bones = 4, stiff = 0.44, damp = 0.26, heavy = 0.5, wind = 1.1 }
			)
			w:Spot("hattip", chain, real[#real])
			-- (Along the cone, not by what is near: its right side is as near to the tip that hangs there as to its own middle.)
			local function along(x: number, y: number, z: number): (number, Vector3)
				return tube.near(back * (V(x, y, z) - w.M.head))
			end
			droop = w.Bind.mix(act.hat, function(x: number, y: number, z: number, out: any): number
				local _, middle = along(x, y, z)
				local p = w.M.head + set * middle
				return swing(p.X, p.Y, p.Z, out)
			end, function(x, y, z)
				return Act.soft((along(x, y, z) - 0.3) / 0.22)
			end)
		end
		put("cone", cone, { bind = droop })
		-- The band and its buckle.
		local band = w.Loft.make({
			{ 0.12, 1.13 },
			{ 0.17, 1.17 },
			{ 0.52, 1.08 },
			{ 0.56, 1.01 },
		}, { sides = if w.far then 10 else 24, colour = violet(w), crisp = 60, bottom = false, top = false })
		w.Cut.split(band, function(_, y, _, nx, _, nz)
			return 0.012 - math.abs(y - 0.33 - 0.05 * math.sin(math.atan2(nx, nz) * 3))
		end, w.Colour.mix(violet(w), c.main, 0.6))
		put("band", band, {})
		local arc = {}
		for i = 0, 8 do
			local a = math.rad(-128 + 256 * i / 8)
			arc[i + 1] = V(0.33 * math.cos(a) - 0.05, 0.33 * math.sin(a), 0)
		end
		local buckle = Tube.make(w, {
			path = arc,
			wide = { 0.014, 0.1, 0.165, 0.19, 0.165, 0.1, 0.014 },
			sides = 8,
			rings = 12,
			colour = c.metal,
			up = V(0, 0, 1),
		})
		put("buckle", buckle, {
			at = place.at
				* CFrame.new(-0.2, 0.44, -1.16)
				* CFrame.Angles(math.rad(-10), math.rad(-6), math.rad(24)),
			finish = "shine",
			line = 0.026,
			far = false,
		})
	end,
}
