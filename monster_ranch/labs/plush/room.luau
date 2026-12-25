-- The room under the quilt as the client builds it, written down for the painter of systems/land/tools/glance (no engine, no slot):
--   python labs/plush/room.py            build/labs/plush_room.jpg
local fs, process, luau, serde =
	require("@lune/fs"), require("@lune/process"), require("@lune/luau"), require("@lune/serde")
local Loader = require("../../scripts/runtime/Loader")
local FixedCFrame = require("../../scripts/runtime/FixedCFrame")
local roblox = require("@lune/roblox") :: any
local Vector3, CFrame = roblox.Vector3, FixedCFrame :: any
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Config, Recipes = Loader.get("Systems.Plush.Config"), Loader.get("Packages.Craft.Recipes")
local L, LAND = Config.LINING, Config.LAND

local kits, parts = {}, {}
local ctx = {
	World = {
		Kit = {
			Put = function(_, name, at, options)
				local thing = { name = name, at = at, scale = options and options.scale or 1 }
				function thing:PivotTo(to)
					self.at = to
				end
				function thing:ScaleTo(to)
					self.scale = to
				end
				table.insert(kits, thing)
				return thing
			end,
			Drop = function() end,
		},
	},
	Stage = {
		Sound = { Play = function() end },
	},
	Get = function()
		return setmetatable({}, {
			__index = function()
				return function() end
			end,
		})
	end,
	Store = {
		Get = function()
			return nil
		end,
	},
}
local source = fs.readFile("systems/plush/src/client/Lining.luau")
local Lining = luau.load(luau.compile(source), {
	debugName = "Lining",
	environment = {
		game = Loader.game,
		require = Loader.require,
		script = { Parent = {} },
		Vector3 = Vector3,
		CFrame = CFrame,
		Color3 = roblox.Color3,
		Enum = roblox.Enum,
		workspace = {},
		Instance = {
			new = function(class)
				local it = { Class = class, Transparency = 0 }
				if class == "Part" then
					table.insert(parts, it)
				end
				return setmetatable(it, {
					__newindex = function(self, key, value)
						rawset(self, key, value)
						if key == "Parent" and class == "SpecialMesh" then
							value.Ball = true
						end
					end,
				})
			end,
		},
	},
})()
local lining = Lining.new(ctx)
lining:Go(true)

local function hex(c)
	return math.round(c.R * 255) * 65536 + math.round(c.G * 255) * 256 + math.round(c.B * 255)
end
local kit, things = {}, {}
local function thing(name, at, scale)
	table.insert(things, { name, { at:GetComponents() }, scale, -1 })
end
local BOX = {
	1,
	3,
	2,
	2,
	3,
	4,
	5,
	6,
	7,
	6,
	8,
	7,
	1,
	2,
	5,
	2,
	6,
	5,
	3,
	7,
	4,
	4,
	7,
	8,
	1,
	5,
	3,
	3,
	5,
	7,
	2,
	4,
	6,
	4,
	8,
	6,
}
for i, it in parts do
	if it.Transparency < 1 then
		local s, x, y, z, f, c = it.Size, {}, {}, {}, {}, {}
		if it.Ball then
			local N, M = 14, 8
			for a = 0, M do
				for b = 0, N - 1 do
					local u, v = a / M * math.pi, b / N * 2 * math.pi
					table.insert(x, math.sin(u) * math.cos(v) * s.X / 2)
					table.insert(y, math.cos(u) * s.Y / 2)
					table.insert(z, math.sin(u) * math.sin(v) * s.Z / 2)
				end
			end
			for a = 0, M - 1 do
				for b = 0, N - 1 do
					local p, q = a * N + b + 1, a * N + (b + 1) % N + 1
					for _, k in { p, q, p + N, q, q + N, p + N } do
						table.insert(f, k)
					end
				end
			end
		else
			for _, a in { -0.5, 0.5 } do
				for _, b in { -0.5, 0.5 } do
					for _, d in { -0.5, 0.5 } do
						table.insert(x, a * s.X)
						table.insert(y, b * s.Y)
						table.insert(z, d * s.Z)
					end
				end
			end
			for _, k in BOX do
				table.insert(f, k)
			end
			-- both sides, whichever way it is seen
			for k = 1, #BOX, 3 do
				for _, n in { BOX[k], BOX[k + 2], BOX[k + 1] } do
					table.insert(f, n)
				end
			end
		end
		for k = 1, #f do
			c[k] = hex(it.Color)
		end
		kit["part" .. i] =
			{ { x = x, y = y, z = z, f = f, c = c, glow = it.Material == roblox.Enum.Material.Neon or nil } }
		thing("part" .. i, it.CFrame, 1)
	end
end
local used = {}
for _, one in kits do
	used[one.name] = true
	thing(one.name, one.at, one.scale)
end
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	if used[entry.name] then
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
		kit[entry.name] = pieces
	end
end
local function view(name, from, to, fov, her)
	local function at(p)
		return { LAND.x + p[1], L.y + p[2], LAND.z + p[3] }
	end
	return {
		name = name,
		eye = at(from),
		to = at(to),
		fov = fov,
		her = her and at(her),
		things = things,
		ground = {},
		tiles = {},
	}
end
fs.writeFile(
	process.args[#process.args],
	serde.encode("json", {
		kit = kit,
		views = {
			view("in at the zip", { -118, 12, 4 }, { -240, 8, -4 }, 70, { -140, 1, 2 }),
			view("up into the tent", { -190, 5, 0 }, { -240, 30, 0 }, 80),
			view("a pocket", { -152, 11, 6 }, { -176, 6, 40 }, 64),
			view("the knot", { -240, 14, 14 }, { -300, 8, 6 }, 66, { -262, 1, 6 }),
			view("behind the knot", { -316, 13, 0 }, { -412, 9, 0 }, 70),
			view("as she sees it", { -204, 7, 3 }, { -260, 7, -2 }, 70, { -216, 1, 2 }),
		},
	})
)
