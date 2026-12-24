--!native
-- A rounded cream helmet with orange stripes, two cat-ear antennas, ear pads and goggles pushed up on the forehead.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Ear = require(Build.Ear)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Shell = require(Build.Shell)
local Small = require(Build.Small)

local ACTS = {
	{ "hat", V(0, 0, 0.05), Act.loose({ much = 0.3 }) },
	{
		-- When it gets fast she pulls the goggles down a little, and up again after the ride.
		"goggles",
		V(0, 0.7, -0.4),
		function(s, own)
			local low = if s.speed > 24 then 9 else -2 * math.sin(s.time * 0.8)
			return CFrame.Angles(math.rad(-Act.spring(own, "low", low, 9, 0.45, s.dt)), 0, 0)
		end,
		"hat",
	},
}

return {
	id = "cometcap",
	slot = "hat",
	name = "Comet Helmet",
	set = "cometunit",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	live = require(Live.Streak)({
		spot = "antenna",
		colour = "glow",
		tip = "accent",
		width = 0.16,
		life = 0.5,
	}),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c = w.colours
		local Field = w.Field
		local form = Field.egg(0, 0.08, 0.05, 1.29, 1.33, 1.27)
		local line = Shell.line({
			{ 0, 0.5 },
			{ 46, 0.46 },
			{ 74, 0.2 },
			{ 92, -0.1 },
			{ 120, -0.36 },
			{ 180, -0.42 },
		})
		Press(w, function(a, b, z)
			local side = math.abs(a)
			if side > 1 and (b + 0.12) ^ 2 + (z - 0.06) ^ 2 < 0.24 then
				return side - 1
			end
			local rim = line(Shell.turn(a, z))
			return if b > rim + 0.02 then form(a, b, z) + 0.09 else -1
		end)
		local shell = Shell.make(w, {
			-- From afar it has few corners: a little wider, so that the hair stays under the flats between them.
			form = if w.far
				then function(a, b, z)
					return form(a, b, z) - 0.07
				end
				else form,
			line = line,
			edge = 0.05,
			thin = 0.7,
			soft = 0.2,
			step = 11,
			back = 14,
			rows = 6,
		})
		local plum = c.second
		local function turn(a: number, z: number): number
			return math.abs(Shell.turn(a, z))
		end
		local LINE = 0.021
		Shell.put(w, shell, {
			name = "helmet",
			colour = c.main,
			finish = "matt",
			ink = 0.03,
			shade = function(a, b, z, nx, ny, _)
				return (-0.35 * nx - 0.75 * ny - 0.3) * 0.5 + 0 * (a + b + z)
			end,
			shapes = {
				-- Orange, curved as on the sheet: over the ear pads from the goggles down and back, and two behind that lean in.
				{
					colour = c.accent,
					field = function(a, b, z)
						local t = turn(a, z)
						local back = math.max(t - 36, 0) / 68
						local slope = 0.86 * back -- it gets steeper: measured across the stripe it stays as broad
						local side = 0.064
							- math.abs(b - 0.8 + 0.43 * back * back) / math.sqrt(1 + slope * slope * 0.6)
						side = math.min(side, (t - 30) * 0.02, (104 - t) * 0.02)
						local up = math.clamp((b - 0.28) / 0.6, 0, 1)
						local rear = math.min(
							0.06 - math.abs(math.abs(a) - 0.5 - 0.2 * math.sin(up * math.pi / 2)),
							b - 0.28,
							0.88 - b
						)
						return math.max(side, if z > 0.3 then rear else -1)
					end,
				},
				-- The joints of the plates.
				{
					colour = w.Colour.mix(c.main, plum, 0.88),
					field = function(a, b, z)
						local t = turn(a, z)
						local rim = LINE - math.abs(b + 0.06)
						rim = math.min(rim, (t - 96) * 0.02)
						local seam = LINE
							- math.abs(math.abs(a) - 0.4 * math.sqrt(math.max(1.44 - b * b, 0.02)) * 0.84)
						seam = math.min(seam, b + 0.06)
						local cross =
							math.min(LINE - math.abs(z - 0.1 - 0.12 * b), b - 0.4, math.abs(a) - 0.36)
						return math.max(rim, if z > 0.12 then seam else -1, cross)
					end,
				},
			},
		})
		-- Pads.
		local pad = Small.disc(w, {
			{ 0.22, 0.34 },
			{ 0.1, 0.45 },
			{ -0.06, 0.44 },
			{ -0.13, 0.36 },
			{ -0.12, 0.28 },
			{ -0.18, 0.2 },
			{ -0.19, 0 },
		}, function(piece)
			return if piece >= 4 then c.main else plum
		end, 14)
		for side = -1, 1, 2 do
			local place = Small.at(w, V(1.27 * side, -0.12, 0.06), CFrame.Angles(0, math.rad(-90 * side), 0))
			place.name, place.finish, place.line, place.far = "pad", "matt", 0.028, true
			w:Put(pad, place)
		end
		-- The goggles: a frame and a dark glass, bent around the helmet.
		local OUT = {
			{ 0, 0.33 },
			{ 0.5, 0.36 },
			{ 0.82, 0.24 },
			{ 0.9, -0.06 },
			{ 0.72, -0.34 },
			{ 0.4, -0.37 },
			{ 0.14, -0.24 },
			{ 0, -0.2 },
		}
		local outline = table.clone(OUT)
		for i = #OUT - 1, 2, -1 do
			table.insert(outline, { -OUT[i][1], OUT[i][2] })
		end
		local line2 = Small.smooth(outline, if w.far then 1 else 2)
		local function bent(shape: any, r: number): any
			for i, x in shape.x do
				local a = x / r
				local out = r - shape.z[i]
				shape.x[i], shape.z[i] = math.sin(a) * out, r - math.cos(a) * out
			end
			shape:Touch()
			return shape
		end
		local frame = Small.plate(w, line2, {
			rings = 3,
			middle = { 0, 0 },
			colour = plum,
			back = false,
			front = function(s)
				return -0.16 * (1 - s ^ 5) ^ 0.5
			end,
		})
		local inner = {}
		for i, p in line2 do
			inner[i] = { p[1] * 0.88, p[2] * 0.74 }
		end
		local glass = Small.plate(w, inner, {
			rings = 2,
			back = false,
			middle = { 0, 0 },
			colour = c.metal,
			front = function(s)
				return -0.13 - 0.08 * (1 - s ^ 4) ^ 0.5
			end,
		})
		local light = w.Colour.mix(c.metal, 0x9CC8FF, 0.72)
		w.Cut.split(glass, function(x, y, z)
			local d = x - y * 0.5
			return if z > 0.2
				then -0.2
				else math.max(
					0.1 - math.abs(d + 0.34),
					0.035 - math.abs(d + 0.13),
					0.05 - math.abs(d - 0.5)
				)
		end, light)
		local tilt = CFrame.Angles(math.rad(20), 0, 0)
		for name, shape in { goggles = bent(frame, 1.22), glass = bent(glass, 1.22) } do
			local place = Small.at(w, V(0, 0.9, -1.06), tilt)
			place.name, place.finish, place.line, place.far =
				name,
				if name == "glass" then "shine" else "matt",
				if name == "glass" then 0.018 else 0.03,
				true
			place.bind = act.goggles
			w:Put(shape, place)
		end
		Ear.put(w, {
			at = { 0.62, 1.14, 0.06 },
			high = 0.66,
			wide = 0.6,
			outline = Ear.CAT,
			lean = 14,
			back = 4,
			look = 14,
			colour = plum,
			inner = c.glow,
			inset = 0.66,
			tuft = 0,
			deep = 0.08,
			rings = 3,
			spot = "antenna",
			stiff = 1,
		})
	end,
}
