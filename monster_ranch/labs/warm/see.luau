--[[
	The kitten as stills, without a slot: lune run labs/warm/see build/warm.json [scene]     then python labs/warm/view.py build/warm.json build/shots/warm.jpg
	The true figure on a kit that only writes down where every piece stands. Scenes: moods (default), sheet.
]]
local fs, process, serde = require("@lune/fs"), require("@lune/process"), require("@lune/serde")
local roblox = require("@lune/roblox")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes = Loader.get("Packages.Craft.Recipes")
local client = Loader.game:GetService("StarterPlayer").StarterPlayerScripts.Systems.Warm
local Kitten = Loader.require(client.Kitten)
local C, V = roblox.CFrame.new, roblox.Vector3.new

local all: { any } = {}
local ctx = {
	World = {
		Kit = {
			Put = function(_, name)
				local part: any = { Size = V(1, 1, 1), CFrame = C(), Color = nil, Transparency = 0 }
				function part.IsA(_, kind)
					return kind == "BasePart"
				end
				local one: any = { name = name, part = part }
				function one.IsA()
					return false
				end
				function one.GetPivot()
					return C()
				end
				function one.GetDescendants()
					return { part }
				end
				table.insert(all, one)
				return one
			end,
			Watch = function()
				return function() end
			end,
			Drop = function(_, one)
				table.remove(all, table.find(all, one))
			end,
		},
	},
}
local out: any = { [".poses"] = {} }
local function write(made: any): { any }
	local pieces = {}
	for i, piece in made.pieces do
		local s = piece.shape
		local corners, p, n = s:Corners(), {}, {}
		for k, v in s.f do
			local m, at = corners.id[k], #p
			p[at + 1], p[at + 2], p[at + 3] = s.x[v], s.y[v], s.z[v]
			n[at + 1], n[at + 2], n[at + 3] = corners.x[m], corners.y[m], corners.z[m]
		end
		pieces[i] =
			{ material = piece.material, clear = piece.transparency or 0, p = p, n = n, c = s.c, g = s.g }
	end
	return pieces
end
for _, entry in
	Recipes.collect({
		GetChildren = function()
			return { Loader.game:GetService("ReplicatedStorage").Systems.Warm }
		end,
	})
do
	if string.find(entry.name, "_far") then
		continue
	end
	out[entry.name] = write(Recipes.compute(entry))
end

local function pose(name: string, eye: any, to: any, fov: number, how: any)
	table.clear(all)
	local kitten = Kitten.new(ctx)
	local from = how.now or 100
	for i = 1, 40 do
		how.now = from + i / 20
		how.foot = how.foot or C()
		how.studs = how.studs or 100
		kitten:Pose(how)
	end
	local list = {}
	for _, one in all do
		local part = one.part
		if part.Transparency < 1 then
			local colour = part.Color
			table.insert(list, {
				name = one.name,
				at = { part.CFrame:GetComponents() },
				scale = { part.Size.X, part.Size.Y, part.Size.Z },
				colour = if colour then { colour.R, colour.G, colour.B } else { 1, 1, 1 },
			})
		end
	end
	table.insert(
		out[".poses"],
		{ name = name, list = list, eye = eye, to = to, fov = fov, dark = how.dark or false }
	)
end
if process.args[2] == "up" then
	-- Her growing and her crown: Ride says where everything is.
	local Ride = Loader.get("Systems.Warm.Ride")
	local function flat()
		return 0
	end
	local view = { land = "toon", x = 0, z = 0, r = math.pi, phase = "rise", since = 0 }
	-- With the name of a land behind it: her true place in it, with everything that stands there.
	local things: { any } = {}
	if process.args[3] then
		local Lands = Loader.get("Content.Lands")
		Lands.choose({ "toon", "plush", "jelly" })
		local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
		local stand = Loader.get("Systems.Warm.Config").STANDS[process.args[3]]
		view.land, view.x, view.z, view.r = process.args[3], stand.x, stand.z, stand.r
		flat = function(x, z)
			return Ground.Floor(x, z)
		end
		local wanted = {}
		for _, row in Things.of(process.args[3]) do
			if (row.x - stand.x) ^ 2 + (row.z - stand.z) ^ 2 < 420 ^ 2 and (row.tall or 0) > 7 then
				wanted[row.recipe] = true
				table.insert(things, row)
			end
		end
		for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
			if wanted[entry.name] and not out[entry.name] then
				out[entry.name] = write(Recipes.compute(entry))
			end
		end
		-- the meadow as one sheet
		local p, n, c, g = {}, {}, {}, {}
		local CELL, HALF = 20, 700
		for x = -HALF, HALF - CELL, CELL do
			for z = -HALF, HALF - CELL, CELL do
				for _, corner in { { 0, 0 }, { 0, 1 }, { 1, 1 }, { 0, 0 }, { 1, 1 }, { 1, 0 } } do
					local px, pz = stand.x + x + corner[1] * CELL, stand.z + z + corner[2] * CELL
					table.insert(p, px)
					table.insert(p, Ground.Floor(px, pz))
					table.insert(p, pz)
					for _, v in { 0, 1, 0 } do
						table.insert(n, v)
					end
				end
				for k = 1, 6 do
					table.insert(c, if (x + z) / CELL % 2 == 0 then 0x8FD468 else 0x86CB62)
					if k < 3 then
						table.insert(g, 0)
					end
				end
			end
		end
		out["meadow"] = { { material = "SmoothPlastic", clear = 0, p = p, n = n, c = c, g = g } }
	end
	local function still(name: string, phase: string, t: number, eye: any, to: any, fov: number, more: any?)
		view.phase = phase
		view.since = 1000 - t
		local head = Ride.head(view, 1000, flat)
		local size = Ride.size(view, 1000)
		local how: any = {
			foot = Ride.foot(view, 1000, flat),
			studs = size,
			head = head,
			glued = if phase == "rise" then Ride.soft((t - 6) / 2) else 1,
			mood = if phase == "rise" and t < 9.6 then "wonder" else "calm",
			paws = if phase == "rise"
				then math.clamp((t - 0.35) / 0.5, 0, 1) * (1 - math.clamp((t - 5.3) / 0.9, 0, 1))
				else 0,
			warm = 1,
			shine = 0.2,
			now = 998,
		}
		local riders = {}
		for n = 1, 5 do
			riders[n] = Ride.path(view, {
				n = n,
				of = 5,
				kind = "rise",
				at = view.since,
				x = view.x + n * 3 - 9,
				y = flat(view.x, view.z),
				z = view.z + 14,
			}, 1000, flat)
		end
		if not eye then
			local at = riders[3]
			to = head * V(0, size * 0.03, size * 0.2)
			local way = (to - at.Position).Unit
			eye = at.Position + V(0, 3.6, 0) - way * 10.4 + V(0, 1.3, 0)
			to = eye + way * 30 + V(0, 1.5, 0)
			if t > 10.5 then
				to = at.Position + at.LookVector * 30 - V(0, 4, 0)
			end
		elseif more and more.head then
			eye, to = head * eye, head * to
		else
			local here = V(view.x, flat(view.x, view.z), view.z)
			eye, to = here + eye, here + to
		end
		pose(name, { eye.X, eye.Y, eye.Z }, { to.X, to.Y, to.Z }, fov, how)
		local list = out[".poses"][#out[".poses"]].list
		local function put(recipe: string, at: any, scale: any, colour: any?)
			table.insert(list, {
				name = recipe,
				at = { at:GetComponents() },
				scale = { scale, scale, scale },
				colour = colour or { 1, 1, 1 },
			})
		end
		for _, at in riders do
			put("warm/paw", at * C(0, 1, 0), 0.12, { 0.3, 0.8, 1 })
		end
		if things[1] then
			put("meadow", C(), 1)
			for _, row in things do
				local y = row.y or flat(row.x, row.z)
				put(row.recipe, C(row.x, y, row.z) * roblox.CFrame.Angles(0, row.r or 0, 0), row.scale or 1)
			end
		end
		for i = 1, if things[1] then 0 else 60 do -- houses
			local a = i * 2.4
			local r = 120 + 60 * math.sqrt(i)
			put("warm/core", C(math.cos(a) * r, 5, math.sin(a) * r), 1.6, { 0.9, 0.5, 0.45 })
		end
		if size > 400 then
			for _, c in Ride.CLOUDS do
				put("warm/step", head * C(c[1], c[2] + 5, c[3]), c[4] / 4.7)
			end
			for k = 1, Ride.STARS do
				local x, y, z, kind = Ride.star(k, 1000)
				put(
					"warm/fish",
					head * C(x, y, z) * roblox.CFrame.Angles(0, k, 0),
					({ 3.2, 5.4, 9 })[kind + 1]
				)
			end
			for _, one in Ride.TUFTS do
				put("warm/tuft", head * C(one.x, one.y, one.z), 4.6, { 1, 0.8, 0.4 })
			end
			for side = -1, 1, 2 do
				for i = 0, 26 do
					local x, y, z = Ride.slide(side, i / 26)
					put("warm/core", head * C(x, y, z), 0.45, { 1, 0.2, 0.9 })
				end
			end
		end
	end
	still("1.2 s", "rise", 1.2, nil, nil, 72)
	still("4 s", "rise", 4, nil, nil, 74)
	still("7 s", "rise", 7, nil, nil, 80)
	still("9 s", "rise", 9, nil, nil, 84)
	still("ground 7 s", "rise", 7, V(60, 6, 300), V(0, 70, 0), 80)
	still("12 s", "rise", 11.9, nil, nil, 76)
	still("crown", "up", 5, V(60, 230, 300), V(0, 90, 0), 60, { head = true })
	still("side", "up", 5, V(420, 110, 160), V(0, 60, 0), 55, { head = true })
	-- As a player sees it: twelve studs behind her, a little above.
	local function eye(name: string, x: number, y: number?, z: number, ax: number, ay: number, az: number)
		local at = V(x, (y or Ride.back(x, z) or 0) + 4, z)
		local way = V(ax, ay, az).Unit
		still(name, "up", 5, at - way * 13 + V(0, 3.5, 0), at + way * 40, 74, { head = true })
	end
	local sx, sz = Ride.seat(1)
	eye("on the brow", sx, nil, sz, 0.1, -0.12, 1)
	eye("back to the ears", 0, nil, 60, 0, 0.12, -1)
	local c = Ride.CLOUDS[2]
	eye("on a cloud", c[1], c[2] + 5, c[3], -c[1], 30, -c[3])
	local px, py, pz = Ride.slide(1, 0.3)
	local qx, qy, qz = Ride.slide(1, 0.4)
	eye("down the ear", px, py, pz, qx - px, qy - py, qz - pz)
	local tx, ty, tz = Ride.star(1, 1000)
	eye("a star", tx * 0.75, nil, tz * 0.75, tx, 10, tz)
	still("whole", "up", 5, V(300, 260, 900), V(0, 190, -60), 50)
	fs.writeFile(process.args[1], serde.encode("json", out))
	print("written")
	return
end
local FRONT, SIDE = { 40, 78, 190 }, { 170, 90, 110 }
local TO = { 0, 48, 0 }
pose("cold", FRONT, TO, 36, { mood = "cold", warm = 0, blanket = 1, look = V(60, 120, 300) })
pose("cold side", SIDE, TO, 36, { mood = "cold", warm = 0.05, blanket = 1, look = V(60, 120, 300) })
pose("rose", FRONT, TO, 36, { mood = "calm", warm = 0.45, blanket = 1, look = V(0, 80, 300) })
pose("gold", { -60, 70, 190 }, TO, 36, { mood = "glad", warm = 0.9, blanket = 1, look = V(-90, 80, 300) })
pose("paws", FRONT, TO, 38, { mood = "wonder", warm = 1, paws = 1 })
pose("proud", { 90, 20, 190 }, TO, 40, { mood = "proud", warm = 1, look = V(0, 80, 300) })
pose("back", { -120, 80, -170 }, TO, 36, { mood = "calm", warm = 0.2 })
pose("sleep", { 40, 78, 190 }, TO, 36, { mood = "sleep", warm = 1, blanket = 1 })
pose(
	"face",
	{ 10, 66, 120 },
	{ 0, 56, 0 },
	36,
	{ mood = "cold", warm = 0, blanket = 1, look = V(10, 90, 300) }
)
fs.writeFile(process.args[1] or "build/warm.json", serde.encode("json", out))
print("written")
