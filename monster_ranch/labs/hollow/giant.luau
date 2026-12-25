--[[
	A giant of the dusk in each of his wishes, as stills without a slot:

		lune run labs/hollow/giant kitten build/giant.json        then python labs/hollow/view.py build/giant.json giant build/shots/giant.jpg

	The true figure and the true table on a kit that only writes down where everything stands.
]]
local fs, process, serde = require("@lune/fs"), require("@lune/process"), require("@lune/serde")
local roblox = require("@lune/roblox")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes = Loader.get("Packages.Craft.Recipes")
local Config, Wishes = Loader.get("Systems.Dusk.Config"), Loader.get("Systems.Dusk.Wishes")
local client = Loader.game:GetService("StarterPlayer").StarterPlayerScripts.Systems.Dusk
local row = Config.ById[process.args[1] or "kitten"]
local Figure =
	Loader.require(client.Figures[string.upper(string.sub(row.figure, 1, 1)) .. string.sub(row.figure, 2)])
local Table = Loader.require(client.Table)

local all: { any } = {}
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
				local one = { name = name, at = at, scale = how.scale or 1 }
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
	Stage = { Fx = { Burst = function() end }, Sound = { Play = function() end } },
}
local names, out, now = {}, { [".poses"] = {} }, 100
for _, list in { Figure.Names(), Table.Names(row) } do
	for _, name in list do
		names[name] = true
	end
end
for _, entry in
	Recipes.collect({
		GetChildren = function()
			return { Loader.game:GetService("ReplicatedStorage").Systems.Dusk }
		end,
	})
do
	if names[entry.name] then
		local pieces = {}
		for i, piece in Recipes.compute(entry).pieces do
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
		out[entry.name] = pieces
	end
end
local figure, board = Figure.new(ctx, row.scale), Table.new(ctx, function()
	return 0
end, row)
local function pose(name: string, mood: string, id: string?, seconds: number)
	local see: any = {
		giant = row.id,
		x = 0,
		z = 0,
		fx = 0,
		fz = -1,
		since = now,
		step = #out[".poses"],
		share = 0,
		spot = 2,
		wish = id,
		mood = mood,
	}
	see.plates = 3
	see.lifts = { { on = true, at = now }, { on = true, at = now }, { on = true, at = now } }
	local on = mood == "wish"
	for i = 1, seconds * 30 do
		now += 1 / 30
		board:Step(1 / 30, now, if on then see else nil)
		local sx, sz = Wishes.star(see, now)
		see.share = i / seconds / 30
		figure:Pose(roblox.CFrame.new(0, 0, 0), {
			now = now,
			mood = mood,
			wish = id,
			squash = 1 + 0.02 * math.sin(now * 9),
			share = if on then see.share else 0,
			hop = 0,
			bare = id == "cherry",
			open = if id == "hug" then 1 elseif id == "tower" then see.share else 0,
			eyes = if id == "race" then roblox.Vector3.new(sx, 8, sz) else roblox.Vector3.new(60, 10, 190),
		})
	end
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
	table.insert(out[".poses"], { name = name, list = list })
end
pose("calm", "comes", nil, 2)
pose("cherry", "wish", "cherry", 4)
pose("race", "wish", "race", 4)
pose("tower", "wish", "tower", 6)
pose("wobble", "wish", "wobble", 5)
pose("hug", "wish", "hug", 4)
pose("joy", "joy", nil, 2)
pose("joy later", "joy", nil, 0.4)
fs.writeFile(process.args[2], serde.encode("json", out))
