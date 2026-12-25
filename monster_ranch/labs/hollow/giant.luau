--[[
	A giant of the dusk as stills without a slot, with players round him who do what he wishes for:

		lune run labs/hollow/giant kitten build/giant.json [calm,mouse,joy]     then python labs/hollow/giant.py build/giant.json build/shots/giant.jpg

	The true rules, the true figure and the true table, on a kit that only writes down where everything stands. Poses: calm, far (his outline from
	the horizon), comes, each of his wishes (wish or wish@seconds), glad, joy, joy2, goes.
]]
local fs, process, serde = require("@lune/fs"), require("@lune/process"), require("@lune/serde")
local roblox = require("@lune/roblox")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes = Loader.get("Packages.Craft.Recipes")
local Shape = Loader.get("Packages.Shape")
local Rng = Loader.get("Packages.Rng")
local Config, Wishes = Loader.get("Systems.Dusk.Config"), Loader.get("Systems.Dusk.Wishes")
local Visit = Loader.get("Systems.Dusk.Visit")
local Bots = require("../../systems/dusk/tests/bots")(Wishes)
local client = Loader.game:GetService("StarterPlayer").StarterPlayerScripts.Systems.Dusk
local row = Config.ById[process.args[1] or "kitten"]
local Figure =
	Loader.require(client.Figures[string.upper(string.sub(row.figure, 1, 1)) .. string.sub(row.figure, 2)])
local Table = Loader.require(client.Table)
local V, CF = roblox.Vector3.new, roblox.CFrame.new

local all: { any } = {}
local function nothing() end
local quiet = setmetatable({}, {
	__index = function()
		return nothing
	end,
})
local ctx = {
	World = {
		Life = {
			Add = function(_, thing)
				return {
					Move = function(_, at)
						thing.at = at
					end,
					Stretch = function(_, size)
						thing.size = size
					end,
				}
			end,
		},
		Kit = {
			Put = function(_, name, at, how)
				local one = { name = name, at = at, scale = how and how.scale or 1 }
				function one.PivotTo(_, to)
					one.at = to
				end
				table.insert(all, one)
				return one
			end,
			Drop = function(_, one)
				table.remove(all, table.find(all, one))
			end,
		},
	},
	Stage = { Fx = quiet, Sound = quiet, Camera = quiet, Ground = quiet },
	Get = function()
		return quiet
	end,
}

-- ─── What they are made of ──────────────────────────────────────────────────────

local names, out = {}, { [".poses"] = {} }
for _, list in { Figure.Names(), Table.Names(row) } do
	for _, name in list do
		names[name] = true
	end
end
local function plain(piece: any): any
	local s = piece.shape
	local corners, p, n = s:Corners(), {}, {}
	for k, v in s.f do
		local m, at = corners.id[k], #p
		p[at + 1], p[at + 2], p[at + 3] = s.x[v], s.y[v], s.z[v]
		n[at + 1], n[at + 2], n[at + 3] = corners.x[m], corners.y[m], corners.z[m]
	end
	return { material = piece.material, clear = piece.transparency or 0, p = p, n = n, c = s.c, g = s.g }
end
for _, entry in
	Recipes.collect({
		GetChildren = function()
			local Systems = Loader.game:GetService("ReplicatedStorage").Systems
			return { Systems.Dusk, Systems.Tasks }
		end,
	})
do
	if names[entry.name] then
		local pieces = {}
		for i, piece in Recipes.compute(entry).pieces do
			pieces[i] = plain(piece)
		end
		out[entry.name] = pieces
	end
end
for name in names do
	assert(out[name], "no recipe " .. name)
end
-- A player: a round thing with ears, one stud high; and the meadow.
for i, colour in { 0x59C36A, 0x57A8F0, 0xF2C14E, 0xC58BF2 } do
	local pet = Shape.puff({
		{ 0, 0.3, 0, 0.32 },
		{ 0, 0.62, 0.1, 0.3 },
		{ -0.16, 0.92, 0.05, 0.09 },
		{ 0.16, 0.92, 0.05, 0.09 },
	}, { detail = 5, blend = 0.3, colour = colour })
	for side = -1, 1, 2 do
		pet:Add(Shape.ball(0.12, 2):Paint(0x1B2A4C), side * 0.13, 0.66, 0.37)
	end
	out["pet" .. i] = { plain({ shape = pet, material = "Plaster" }) }
end
-- In many rings: the drawer leaves out a triangle that reaches behind the eye.
local rings = {}
for r = 0, 1500, 20 do
	table.insert(rings, { r, 0 })
end
out.meadow = {
	plain({
		shape = Shape.lathe(rings, { sides = 90, colour = 0x5DBB46, open = true }),
		material = "Plaster",
	}),
}

-- ─── Moments ────────────────────────────────────────────────────────────────────

local function ground(): number
	return 0
end
local figure, board = Figure.new(ctx, row.scale), Table.new(ctx, ground, row)
local clock = 1000

local function write(name: string, folk: { any }, view: any)
	local list = {}
	for _, one in all do
		local c = { one.at:GetComponents() }
		if math.abs(c[3]) < 5000 and math.abs(c[2]) < 2000 then
			local w = one.size or roblox.Vector3.one
			table.insert(
				list,
				{ name = one.name, at = c, scale = { one.scale * w.X, one.scale * w.Y, one.scale * w.Z } }
			)
		end
	end
	local studs = { [0] = 2, 8, 26, 96 }
	for i, me in folk do
		for k, body in { me, table.unpack(me.pals or {}) } do
			local s = studs[body.size]
			local look = CF(body.x, body.up or 0, body.z)
				* roblox.CFrame.Angles(0, math.atan2(-body.x, -body.z), 0)
			table.insert(
				list,
				{ name = "pet" .. (i + k) % 4 + 1, at = { look:GetComponents() }, scale = { s, s, s } }
			)
		end
	end
	table.insert(out[".poses"], { name = name, list = list, view = view })
end

local function pose(name: string)
	local id, long = string.match(name, "^(%w+)@([%d.]+)$")
	id = id or name
	local visit = Visit.new(row.id, "toon", clock, Rng.new(7))
	local see = visit.see
	see.x, see.z, see.fx, see.fz = 0, 0, 0, -1
	local wish = Wishes.ById[id]
	local folk = Bots.new(see, if wish then 4 else 0)
	if wish then
		visit.list = { id, id, id }
		see.since, see.till = clock - 100, clock
	elseif id ~= "far" and id ~= "comes" then
		see.mood = if id == "calm" then "stands" elseif id == "joy2" then "joy" else id
		see.since, see.till = clock, clock + (if see.mood == "goes" then Config.GOES else Config.JOY)
	end
	local seconds = tonumber(long)
		or (
			if wish
				then 9
				elseif id == "far" then Config.COMES / row.gait.hops * (math.floor(row.gait.hops / 2) + 0.62)
				elseif id == "comes" then Config.COMES / row.gait.hops * (row.gait.hops - 0.4)
				elseif id == "joy2" then 14.3
				else 2.6
		)
	local tick, squash = clock, 1
	board.who = function()
		return folk
	end
	for _ = 1, seconds * 30 do
		clock += 1 / 30
		if wish and clock >= tick then
			tick += 0.25
			Bots.step(folk, see, clock, 0.25)
			visit.need = 1e9 -- it goes on as long as I look
			for _, fact in Visit.step(visit, clock, 0.25, folk) do
				board:Fact(fact)
			end
			see.share = math.min(1, (clock - see.since) / 12)
		end
		local x, z, hop, way = Visit.at(see, clock)
		local want = wish and see.mood == "wish" and see.wish or nil
		local how: any = {
			now = clock,
			see = see,
			mood = see.mood,
			wish = want,
			way = way,
			fly = if way ~= 0 then hop / math.max(1, row.gait.arc) else 0,
			squash = squash + 0.02 * math.sin(clock * 9),
			share = if want then see.share else 0,
			hop = 0,
			bare = want == "cherry",
			open = if want == "hug" then 1 elseif want == "tower" then see.share else 0,
			eyes = V(60, 10, 190),
		}
		if want == "race" then
			local sx, sz = Wishes.star(see, clock)
			how.eyes = V(sx, 8, sz)
		end
		board:Step(1 / 30, clock, if want then see else nil)
		board:Pose(how, see, clock)
		-- He comes along -z and looks into the land, +z.
		figure:Pose(CF(x, hop, z) * roblox.CFrame.Angles(0, if way == -1 then math.pi else 0, 0), how)
	end
	if see.play and see.play.from and see.play.at then
		print(name, "aims", see.play.from - clock, "slams", see.play.at - clock, "n", see.play.n)
	end
	local x, z = Visit.at(see, clock)
	local high = row.high
	write(
		name,
		folk,
		if id == "far"
			then { eye = { 60, 12, z + 1000 }, to = { 0, 150, z }, fov = 34, sky = "far" }
			elseif id == "comes" or id == "goes" then {
				eye = { 130, 10, z + 330 },
				to = { 0, high * 0.75, z },
				fov = 56,
			}
			elseif id == "calm" then { eye = { 70, 7, 190 }, to = { 0, high * 0.55, 0 }, fov = 52 }
			elseif id == "glad" or see.mood == "joy" then {
				eye = { 130, 40, 290 },
				to = { 0, high * 0.7, 10 },
				fov = 52,
			}
			elseif id == "skip" or id == "juggle" then {
				eye = { 190, 130, 330 },
				to = { 0, 40, 40 },
				fov = 52,
			}
			elseif id == "thump" or id == "leap" then {
				eye = { 230, 90, 300 },
				to = { 0, 66, 50 },
				fov = 52,
			}
			elseif id == "shade" then { eye = { 230, 120, -120 }, to = { -10, 40, 130 }, fov = 52 }
			elseif id == "cradle" then { eye = { -40, 70, 380 }, to = { 20, 50, 60 }, fov = 46 }
			else { eye = { 170, 95, 300 }, to = { 0, high * 0.38, 40 }, fov = 46 }
	)
end

local wanted = process.args[3]
if not wanted then
	wanted = "far,comes,calm," .. table.concat(Table.Wishes(row), ",") .. ",glad,joy,joy2"
end
for name in string.gmatch(wanted, "[^,]+") do
	pose(name)
end
fs.writeFile(process.args[2], serde.encode("json", out))
