--!native
-- Six wedges of colour, a short brim and a propeller that promises more than it can hold.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Cap = require(Build.Cap)
local Painted = require(Build.Painted)
local Shell = require(Build.Shell)
local Small = require(Build.Small)

-- Every eleven seconds it tries to take off: it whirrs, the cap rises, thinks better of it and drops.
local function try(s: any): number
	return Act.keys(s.time % 11 - 6, { { 0, 0 }, { 1.4, 1 }, { 2.6, 1 }, { 2.75, 0 } })
end

local ACTS = {
	{
		"hat",
		Vector3.new(0, 0.4, 0.08),
		Act.loose({
			much = 1.2,
			at_rest = function(s, own)
				local up = if s.speed > 6 then 0 else try(s)
				local launch = Act.felt(s, "launch")
				if launch then
					up = math.max(up, Act.keys(launch, { { 0, 0 }, { 0.2, 1.5 }, { 1.6, 1.2 }, { 2, 0 } }))
				end
				own.lift = up
				return CFrame.new(0, 0.34 * up, 0)
					* CFrame.Angles(0, 0, math.rad(4 * up * math.sin(s.time * 19)))
			end,
		}),
	},
	{
		"spin",
		Vector3.new(0, 2, 0.08),
		function(s, own)
			local goal = 1.1
				+ 24 * math.max(math.min(own.lift or 0, 1), math.clamp(s.speed / 26, 0, 1), s.lift)
			own.pace = (own.pace or 1) + (goal - (own.pace or 1)) * (1 - math.exp(-s.dt * 2.6))
			own.angle = ((own.angle or 0) + s.dt * own.pace) % (2 * math.pi)
			return CFrame.Angles(0, own.angle, 0)
		end,
		"hat",
	},
}

return {
	id = "propcap",
	slot = "hat",
	name = "Propeller Cap",
	tier = 1,
	channels = {},
	live = require(Live.Whirl),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		if not w.far then
			w:Spot("hub", act.chain, w.M.head + Vector3.new(0, 2.1, 0.08), 2)
			w:Spot("blade", act.chain, w.M.head + Vector3.new(0.9, 2.1, 0.08), 2)
		end
		local mix = w.Colour.mix
		local red, sun, blue, leaf = 0xF2484E, 0xFFC93A, 0x3F8CF0, 0x56C46A
		local ink = 0x2B2140
		local cut = w.Cut.split
		local form = w.Field.egg(0, 0.42, 0.08, 1.56, 1.3, 1.52)
		local function line(turn: number): number
			return 0.36 + 0.24 * math.cos(math.rad(turn))
		end
		Cap.press(w, form, line)
		local WEDGE = { red, sun, blue, red, leaf, blue } -- from the front to her right and around
		local shapes = {}
		local function wedge(a: number, c: number): (number, number)
			local turn = (Shell.turn(a, c - 0.08) + 30) % 360
			return math.floor(turn / 60) + 1, turn % 60
		end
		for _, colour in { sun, blue, leaf } do
			table.insert(shapes, {
				field = function(a, _, c)
					local n, s = wedge(a, c)
					local r = math.sqrt(a * a + (c - 0.08) ^ 2)
					local inside = math.min(s, 60 - s) / 57 * r
					return if WEDGE[n] == colour then inside else -inside
				end,
				colour = colour,
			})
		end
		table.insert(shapes, {
			-- Each colour in the shade: darker, and the same hue.
			field = function(a, b, c)
				return (0.6 * a - 0.56 * (b - 0.4) + 0.34 * c - 0.94) * 0.8
			end,
			colour = function(before)
				return mix(before, 0x3A1E6A, 0.34)
			end,
		})
		table.insert(shapes, {
			field = function(a, b, c)
				-- Sewn: a line between two wedges.
				local _, s = wedge(a, c)
				local r = math.sqrt(a * a + (c - 0.08) ^ 2)
				return if b > 1.66 then -1 else 0.013 - math.min(s, 60 - s) / 57 * r
			end,
			colour = ink,
		})
		table.insert(shapes, {
			field = function(a, b, c)
				return if c > 0
					then -1
					else 0.16 - math.sqrt(
						(a + 0.52) ^ 2 * 0.55 + (b - 1.24 + 0.3 * (a + 0.52)) ^ 2 * 2.6
					)
			end,
			colour = function(before)
				return mix(before, 0xFFFFFF, 0.62)
			end,
		})
		Cap.shell(w, { form = form, line = line, colour = red, shapes = shapes, step = 10 })
		Cap.roll(w, {
			form = form,
			line = line,
			high = 0.1,
			lift = 0.06,
			up = 0.03,
			colour = blue,
			shade = mix(blue, 0x3A1E6A, 0.4),
			step = 14,
			sides = 6,
		})
		-- The brim: a short tongue, bent down at its sides.
		do
			local head = w.M.head
			local wide, many, rows = 56, if w.far then 6 else 14, if w.far then 1 else 3
			local shape = w.Shape.new()
			local owner = shape:Part("ball")
			for _, under in { 0, 1 } do
				for i = 0, many do
					local turn = -wide + 2 * wide * i / many
					local a = math.rad(turn)
					local long = 0.62 * math.max(math.cos(math.rad(turn / wide * 90)), 0) ^ 0.55
					for k = 0, rows do
						local t = k / rows
						local y = line(turn) + 0.07 - 0.05 * under * (1 - t ^ 3)
						local r = Cap.side(form, turn, y) - 0.05 + (0.05 + long) * t
						y += 0.02 - 0.13 * t * t - 0.16 * (turn / wide) ^ 2 * t
						shape:Vertex(head.X + math.sin(a) * r, head.Y + y, head.Z - math.cos(a) * r)
					end
				end
			end
			local n = rows + 1
			local half = (many + 1) * n
			for i = 0, many - 1 do
				local a, b = i * n + 1, (i + 1) * n + 1
				for k = 0, rows - 1 do
					shape:Quad(a + k, a + k + 1, b + k + 1, b + k, sun, -1, owner)
					shape:Quad(
						half + a + k,
						half + b + k,
						half + b + k + 1,
						half + a + k + 1,
						mix(sun, 0xC0602A, 0.5),
						-1,
						owner
					)
				end
				shape:Quad(a + rows, half + a + rows, half + b + rows, b + rows, sun, -1, owner)
			end
			shape:Touch()
			shape = shape:Outward() or shape
			cut(shape, function(x, y, z)
				-- A row of stitches along its edge.
				local a, c = x - head.X, z - head.Z
				local turn = Shell.turn(a, c)
				local long = 0.62
					* math.max(math.cos(math.rad(math.clamp(turn / wide, -1, 1) * 90)), 0) ^ 0.55
				local r = math.sqrt(a * a + c * c) - Cap.side(form, turn, line(turn) + 0.07)
				return math.min(
					0.012 - math.abs(r - long + 0.12),
					0.022 - math.abs((turn * 0.03) % 0.09 - 0.045),
					y - head.Y - line(turn) + 0.3
				)
			end, mix(sun, 0xC0602A, 0.6))
			w:Put(shape, {
				name = "brim",
				bind = "neck",
				home = "neck",
				finish = "matt",
				tones = false,
				line = 0.03,
				far = true,
			})
		end
		-- The propeller.
		local function put(
			name: string,
			shape: any,
			offset: Vector3,
			turn: CFrame?,
			far: boolean,
			line_: any?
		)
			local place = Small.at(w, offset, turn)
			place.name, place.finish, place.tones, place.line, place.far =
				name, "matt", false, line_ or 0.028, far
			if name == "blade" or name == "knob" then
				place.bind = act.spin
			end
			w:Put(shape, place)
		end
		put(
			"post",
			w.Loft.make({ { 1.6, 0.17 }, { 1.74, 0.16 }, { 1.8, 0.07 }, { 2.02, 0.06 } }, {
				sides = 10,
				colour = { sun, sun, mix(sun, 0xC0602A, 0.35) },
				crisp = 50,
				bottom = false,
			}),
			V(0, 0, 0.08),
			nil,
			false
		)
		local outline = Small.smooth({
			{ 0.02, -0.07 },
			{ 0.34, -0.17 },
			{ 0.78, -0.24 },
			{ 1.06, -0.14 },
			{ 1.12, 0.06 },
			{ 0.94, 0.2 },
			{ 0.5, 0.14 },
			{ 0.02, 0.07 },
		}, 2)
		for i, colour in { red, blue } do
			local blade =
				Small.plate(w, outline, { rings = 2, thick = 0.1, middle = { 0.66, -0.02 }, colour = colour })
			cut(blade, function(x, y)
				return -0.06 - y + 0.12 * math.sin(x * 2.6) * 0.4
			end, mix(colour, 0x3A1E6A, 0.32))
			cut(blade, function(x, y, _, _, _, nz)
				return if nz > 0 then -1 else math.min(0.022 - math.abs(y - 0.075), 0.17 - math.abs(x - 0.72))
			end, mix(colour, 0xFFFFFF, 0.65))
			put(
				"blade",
				blade,
				V(0, 2.06, 0.08),
				CFrame.Angles(0, math.rad(-22 + 180 * (i - 1)), 0)
					* CFrame.Angles(math.rad(38), 0, math.rad(7)),
				true
			)
		end
		put(
			"knob",
			Small.bead(w, 0.15, sun, { sides = 9, rows = 6, flat = 0.9 }),
			V(0, 2.08, 0.08),
			nil,
			false
		)
	end,
}
