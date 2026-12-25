-- The ways of labs/play/scenes (ride, road, giant, toys) without Studio: does the thumb get there, how long does it take, what is in the way?
-- lune run labs/body/route [ride|road|giant|toys]
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local Solids, Motion = Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Mount.Motion")
local solids = Solids.new()
for index, row in Things.of("toon") do
	local shape = Solids.Shape(row.recipe)
	if shape and math.abs(row.pitch or 0) < 0.35 and math.abs(row.roll or 0) < 0.35 then
		local place = Things.place(row, 1)
		local _, yaw = place:ToOrientation()
		local scale = row.scale or 1
		solids:Set(
			row.key or "toon" .. index,
			row.recipe,
			place.X,
			place.Y + shape.foot * scale,
			place.Z,
			yaw,
			scale,
			row
		)
	end
end
local world = { ground = Ground.Height }
for _, name in { "Floor", "Push", "Roof" } do
	world[string.lower(name)] = function(...)
		return solids[name](solids, ...)
	end
end
local me = Motion.new(-445, Ground.Height(-445, 330), 330, 0, 0)
local t = 0
-- to x, z; near; seconds at most; size; jumps at these seconds
local function to(
	name: string,
	x: number,
	z: number,
	near: number,
	most: number,
	size: number?,
	hops: { number }?
)
	if size then
		Motion.resize(me, size)
	end
	local s, bumps, i = 0, {}, 1
	while s < most do
		local dx, dz = x - me.x, z - me.z
		local far = math.sqrt(dx * dx + dz * dz)
		if far < near then
			break
		end
		local press = hops and hops[i] and s >= hops[i]
		if press then
			i += 1
		end
		for _, what in
			Motion.step(me, {
				x = dx / far,
				z = dz / far,
				press = press,
				hold = hops and i > 1 and s < (hops[i - 1] or 0) + 0.3,
			}, 1 / 60, world)
		do
			if what[1] == "bump" then
				bumps[what[2].recipe] = (bumps[what[2].recipe] or 0) + 1
			end
		end
		s += 1 / 60
	end
	t += s
	local text = ""
	for recipe, n in bumps do
		text ..= " " .. recipe .. " x" .. n
	end
	print(
		string.format(
			"%-10s %4.1f s  at %4.0f %4.0f %4.0f  %s%s  (%.1f s so far)",
			name,
			s,
			me.x,
			me.y,
			me.z,
			if s >= most then "NOT THERE" else "there",
			if text ~= "" then " bumped" .. text else "",
			t
		)
	)
end
local function from(x: number, z: number, size: number)
	me, t = Motion.new(x, Ground.Height(x, z), z, 0, size), 0
end
local Rules, Config = Loader.get("Content.Big"), Loader.get("Systems.Mount.Config")
-- A finger on the thing nearest to that place: this size. Whoever stands on it is thrown, as Mount does it (thingSized).
local sizes: { [any]: number } = {}
local function slide(recipe: string, x: number, z: number, size: number)
	local row, near = nil :: any, 30
	solids:Near(x, z, 30, function(one)
		local far = math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2)
		if one.recipe == recipe and far < near then
			row, near = one.tag, far
		end
	end)
	local was = sizes[row] or row.natural
	sizes[row] = size
	local function of(n: number): number
		return Rules.SIZES[n + 1].studs / Rules.SIZES[row.natural + 1].studs
	end
	local tag = me.on and me.on.tag
	if not tag and size > was then
		local top, under = solids:Floor(me.x, me.z, 1e5, 0)
		tag = top and math.abs(top - me.y) < me.tall * 0.6 and under.tag
	end
	local on = tag and (tag.on or tag) == row
	local vy = Config.FLING * (if size < was then was - size else (size - was) * 0.8)
	if on then
		Motion.fling(me, vy)
	end
	local all = { row, table.unpack(row.parts or {}) }
	local own = {}
	solids:Near(x, z, 60, function(one)
		if table.find(all, one.tag) then
			own[one.tag] = one.id
		end
	end)
	for frame = 1, 27 do
		local u = math.min(frame / 60 / Config.CHANGE, 1)
		local k = of(was) + (of(size) - of(was)) * (1 - (1 - u) ^ 3)
		for one, id in own do
			local place, shape = Things.place(one, k), Solids.Shape(one.recipe)
			local _, yaw = place:ToOrientation()
			local scale = (one.scale or 1) * k
			solids:Set(id, one.recipe, place.X, place.Y + shape.foot * scale, place.Z, yaw, scale, one)
		end
		local top, under = solids:Floor(me.x, me.z, 1e5, me.tall)
		if on and size > was and top and top > me.y and (under.tag.on or under.tag) == row then
			me.y, me.vy, me.air = top, math.max(me.vy, vy), true
		end
		Motion.step(me, { x = 0, z = 0 }, 1 / 60, world)
	end
	t += 27 / 60
	print(
		string.format(
			"%s is %d now%s, she at %.0f %.0f %.0f",
			recipe,
			size,
			if on then ", and throws her" else "",
			me.x,
			me.y,
			me.z
		)
	)
end

local function go(name: string, seconds: number, x: number, z: number, press: boolean?)
	local top, bumps = me.y, ""
	for i = 1, seconds * 60 do
		local dx, dz = x - me.x, z - me.z
		local far = math.max(math.sqrt(dx * dx + dz * dz), 1e-3)
		local much = math.min(far / 2, 1)
		for _, what in
			Motion.step(me, {
				x = dx / far * much,
				z = dz / far * much,
				press = press and i == 1,
				hold = press and i < 20,
			}, 1 / 60, world)
		do
			if what[1] == "bump" or what[1] == "land" or what[1] == "bounce" then
				local thing = what[1] == "bump" and what[2] or what[3]
				if type(thing) == "table" and thing.recipe and not string.find(bumps, thing.recipe) then
					bumps ..= " " .. what[1] .. " " .. thing.recipe
				end
			end
		end
		top = math.max(top, me.y)
	end
	t += seconds
	print(
		string.format(
			"%-10s %.1f s  at %.0f %.0f %.0f, highest %.0f, on %s%s",
			name,
			seconds,
			me.x,
			me.y,
			me.z,
			top,
			me.on and me.on.recipe or (if me.air then "air" else "ground"),
			bumps
		)
	)
end
local WAYS: { [string]: () -> () } = {
	ride = function()
		from(-445, 330, 0)
		to("kitten", -445, 245, 6, 6, 0, { 1.2, 2.6 })
		to("horse", -442, 150, 10, 7, 1, { 1.2 })
		to("curve", -385, 105, 10, 7, nil, { 0.9 })
		to("curve", -425, 20, 10, 7)
		to("house", -445, -20, 10, 5, 2)
		to("hill", -250, 60, 20, 6, 3)
		to("back", -398, -18, 7, 8)
	end,
	beside = function() -- both, one after the other
		from(-445, 330, 0)
		to("kitten", -444, 325, 2, 1.5)
		to("horse", -447, 190, 8, 5, 1)
		to("house", -449, 140, 8, 3, 2)
		to("hill", -445, 20, 16, 5, 3)
		to("hill", -480, 170, 16, 5)
		to("kitten", -452, 180, 5, 4, 0)
		from(-436, 321, 1)
		to("his", -434, 190, 8, 5)
		to("his", -429, 140, 6, 3)
		to("his", -411, 60, 6, 4)
		to("his", -405, -20, 6, 4)
		to("his hill", -395, 150, 16, 5, 3)
		to("his", -447, 184, 5, 4, 0)
	end,
	friends = function() -- he comes to her, on a house and a hill together, both to the mushroom
		from(-419, 310, 1)
		to("his", -436, 326, 3, 2)
		from(-445, 330, 2)
		to("house", -445, 190, 10, 7)
		to("hill", -445, 60, 16, 5, 3)
		to("her", -415, 72, 4, 6, 0)
		from(-445, 66, 1)
		to("his", -433, 72, 4, 6)
	end,
	road = function() -- shot 3
		from(14, -470, 0)
		to("kitten", 14, -455, 3, 3)
		to("horse", 15, -400, 9, 5, 1)
		to("curve", -120, -375, 12, 6)
		to("curve", -250, -350, 12, 6, nil, { 0.8 })
	end,
	toys = function() -- shot 6
		from(-316, -276, 0)
		slide("toon/decor_bouncer", -326, -263, 0)
		go("near", 0.6, -323, -267)
		go("up", 0.8, -326, -263, true)
		go("stand", 0.4, -326, -263)
		slide("toon/decor_bouncer", -326, -263, tonumber(process.args[2]) or 2)
		for _ = 1, 9 do
			go("fly", 0.5, -354, -204)
		end
	end,
	brook = function() -- shot 6, second half: a cottage carries her over the brook
		from(-52, 190, 1)
		slide("toon/cottage", -25, 190, 0)
		me.x, me.y, me.z = -25, 4, 190
		go("on it", 0.5, -25, 190)
		slide("toon/cottage", -25, 190, tonumber(process.args[2]) or 2)
		for _ = 1, 8 do
			go("over", 0.5, 50, 187)
		end
	end,
	ink = function() -- the ramp of the ink bath: how far does she fly from its edge, with and without a jump there?
		for size = 0, 3 do
			for _, hop in { false, true } do
				from(-300, 341, size)
				me.x, me.y, me.yaw = -246, 17, -math.pi / 2
				local top, edge, high, over = 0, nil, nil, 0
				for _ = 1, 600 do
					local press = hop and not edge and me.x > -204
					edge = edge or (me.x > -201 or press) and me.x or nil
					high = high or edge and me.y
					Motion.step(me, { x = 1, z = 0, press = press, hold = edge and hop }, 1 / 60, world)
					top = math.max(top, me.y)
					if edge and me.y > 46 then
						over = me.x + 200 -- as far as this she is still above a table of 46
					end
					if edge and not me.air and me.x > -198 then
						break
					end
				end
				print(
					string.format(
						"size %d%s: off at %.0f high, highest %.0f, down at x %.0f y %.0f on %s: %.0f studs, above 46 for %.0f",
						size,
						if hop then ", jump" else "",
						high or 0,
						top,
						me.x,
						me.y,
						me.on and me.on.recipe or "ground",
						me.x + 200,
						over
					)
				)
			end
		end
	end,
	laws = function() -- labs/play/scenes/laws: every law once, around the ink bath
		local Stuffs = Loader.get("Content.Stuffs")
		-- to x, z in so many seconds; the button is held while held(t) says so
		local function law(
			stuff: string,
			x: number,
			z: number,
			near: number,
			most: number,
			held: ((number) -> boolean)?
		)
			me.law = Stuffs.ById[stuff].move
			local s, was, top, seen = 0, false, me.y, {}
			local list = {}
			while s < most and math.sqrt((x - me.x) ^ 2 + (z - me.z) ^ 2) > near do
				local far = math.sqrt((x - me.x) ^ 2 + (z - me.z) ^ 2)
				local hold = held ~= nil and held(s)
				for _, what in
					Motion.step(
						me,
						{ x = (x - me.x) / far, z = (z - me.z) / far, press = hold and not was, hold = hold },
						1 / 60,
						world
					)
				do
					if not seen[what[1]] then
						seen[what[1]] = true
						table.insert(list, string.format("%s %.1f", what[1], s))
					end
				end
				was = hold
				top = math.max(top, me.y)
				s += 1 / 60
			end
			t += s
			print(
				string.format(
					"%-6s %4.1f s  at %4.0f %3.0f %4.0f  highest %3.0f  %s| %s",
					stuff,
					s,
					me.x,
					me.y,
					me.z,
					top,
					if s >= most then "NOT THERE " else "",
					table.concat(list, ", ")
				)
			)
		end
		local function first(from_: number, long: number): (number) -> boolean
			return function(s)
				return s >= from_ and s < from_ + long
			end
		end
		from(-300, 341, 1)
		law("ink", -110, 330, 8, 6)
		law("foil", -96, 262, 8, 6, first(0.4, 9))
		law("jelly", -14, 262, 8, 8, first(0.3, 9))
		law("moon", 58, 262, 8, 6, first(0.2, 0.6))
		for turn = 0, 15 do
			local a = turn * math.pi / 4
			law("paint", 90 + 26 * math.cos(a), 340 + 26 * math.sin(a), 8, 2)
		end
		law("clay", 150, 458, 8, 6)
		law("clay", 238, 458, 8, 6)
		law("plush", 190, 474, 4, 8)
		law("film", 190, 440, 8, 4)
		law("fluff", 284, 416, 5, 6)
	end,
	giant = function() -- shot 10
		from(-150, -420, 3)
		to("village", -290, -330, 20, 9)
		to("through", -375, -310, 20, 9)
		to("road", -440, -100, 25, 12)
		to("gate", -600, 0, 25, 12)
	end,
}
WAYS[process.args[1] or "ride"]()
