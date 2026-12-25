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
