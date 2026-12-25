-- Him in the real meadows, with a home on his back, drawn by the land team's glance in under a minute, without the queue:
--   lune run systems/walk/tools/stroll -- views build/labs/stroll.txt        where to look from
--   python systems/land/tools/glance/glance.py build/labs/stroll.txt        the land (writes build/labs/glance.json)
--   lune run systems/walk/tools/stroll -- add build/labs/glance.json        he walks into it: Giant itself, only the kit is written down
--   python systems/land/tools/glance/glance.py build/labs/stroll.txt --keep --out build/labs/stroll.jpg
local fs = require("@lune/fs")
local process = require("@lune/process")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local get = Loader.get
local Vector3 = (require("@lune/roblox") :: any).Vector3
local CFrame = require("../../../scripts/runtime/FixedCFrame") :: any
local Walk, Ground, Recipes =
	get("Systems.Walk.Walk"), get("Systems.Land.Ground"), get("Packages.Craft.Recipes")
local mode, file = process.args[#process.args - 1], process.args[#process.args]

local PATH, AT = "s3>b_jelly_1", tonumber(process.env.AT) or 36
local function ground(x, z)
	return math.max(Ground.Height(x, z), 0)
end
local row = Walk.row(PATH, 0)
row.sewn = { "toon", "plush" }
local deck = Walk.deck(row, AT, ground)
local EYES = { -- from where, whereto, in his own frame (+z = where he goes), degrees
	{ "ahead", Vector3.new(130, -40, 250), Vector3.new(8, -12, 30), 54 },
	{ "beside", Vector3.new(250, 6, 70), Vector3.new(0, -14, 22), 50 },
}
if mode == "views" then
	local lines = {}
	for _, one in EYES do
		local eye, to = deck * one[2], deck * one[3]
		eye = Vector3.new(eye.X, math.max(eye.Y, ground(eye.X, eye.Z) + 7), eye.Z)
		table.insert(
			lines,
			string.format(
				"%s %.1f %.1f %.1f %.1f %.1f %.1f %d",
				one[1],
				eye.X,
				eye.Z,
				eye.Y,
				to.X,
				to.Z,
				to.Y,
				one[4]
			)
		)
	end
	fs.writeFile(file, table.concat(lines, "\n") .. "\n")
	print(table.concat(lines, "\n"))
	return
end

local up = {}
local function nothing()
	return setmetatable({}, {
		__index = function()
			return function() end
		end,
	})
end
local kit = {
	Put = function(_, name, at, options)
		local thing =
			{ name = name, at = at, scale = options and options.scale, colour = options and options.colour }
		function thing:PivotTo(to)
			self.at = to
		end
		up[thing] = true
		return thing
	end,
	Drop = function(_, thing)
		up[thing] = nil
	end,
}
local source = fs.readFile("systems/walk/src/client/Giant.luau")
source = string.gsub(source, "require%(ReplicatedStorage%.Content%.(%w+)%)", 'get("Content.%1")')
source = string.gsub(source, "require%(ReplicatedStorage%.Systems%.Walk%.(%w+)%)", 'get("Systems.Walk.%1")')
local eye = deck * EYES[1][2]
local Giant = luau.load(luau.compile(source), {
	debugName = "Giant",
	environment = {
		get = get,
		game = Loader.game,
		Vector3 = Vector3,
		CFrame = CFrame,
		workspace = { CurrentCamera = { CFrame = CFrame.new(eye) } },
	},
})()
local giant = Giant.new({
	World = { Kit = kit },
	Stage = {
		Sound = nothing(),
		Fx = nothing(),
		Ground = nothing(),
		Camera = nothing(),
		Buzz = function() end,
	},
}, ground)
for t = AT - 6, AT, 1 / 20 do
	giant:Step(1 / 20, t, row, 200)
end
for _, one in
	{ -- recipe, x, z, turn, scale
		{ "toon/cottage", -20, -14, 30, 1.5 },
		{ "toon/cottage", 26, -20, -30, 1.1 },
		{ "toon/decor_tree", -34, 14, 0, 1.6 },
		{ "toon/decor_tree_crown", -34, 14, 0, 1.6 },
		{ "toon/grove", 36, 8, 70, 0.5 },
		{ "toon/decor_fountain", 2, 18, 0, 1.4 },
		{ "toon/laundry", -10, -34, 0, 1 },
		{ "toon/cottage", 16, 14, 200, 0.8 },
		{ "toon/sunflower", -12, 26, 0, 1.4 },
		{ "toon/sheep", 4, 4, 120, 1 },
		{ "toon/home_gate", 0, 47, 0, 1 },
		{ "toon/home_rim", 0, 0, 0, 1.12 },
	}
do
	kit:Put(
		one[1],
		deck * CFrame.new(one[2], 0, one[3]) * CFrame.Angles(0, math.rad(one[4]), 0),
		{ scale = one[5] }
	)
end

local data = serde.decode("json", fs.readFile(file))
local used = {}
for _, view in data.views do
	for thing in up do
		used[thing.name] = true
		local c = thing.colour
		local hex = if c == nil
			then -1
			elseif type(c) == "number" then c
			else math.round(c.R * 255) * 65536 + math.round(c.G * 255) * 256 + math.round(c.B * 255)
		table.insert(view.things, { thing.name, { thing.at:GetComponents() }, thing.scale or 1, hex })
	end
end
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	if used[entry.name] and not data.kit[entry.name] then
		local pieces = {}
		for _, one in Recipes.compute(entry).pieces do
			local s, c = one.shape, {}
			for i, k in s.c do
				c[i] = if type(k) == "number" then k else 0
			end
			table.insert(pieces, {
				x = s.x,
				y = s.y,
				z = s.z,
				f = s.f,
				c = c,
				glow = one.light or one.material == "Neon" or nil,
				clear = one.transparency,
			})
		end
		data.kit[entry.name] = pieces
		used[entry.name] = nil
	end
end
fs.writeFile(file, serde.encode("json", data))
