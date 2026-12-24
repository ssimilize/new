-- One power, or several, in the four bodies on a bare field: a street of lamps, a bell, a mill, flowers, trees. Used by the scenes here.
--   return require("../tools/four")("bolt" | { "bolt", "slam" }, sizes?, times?)      sizes: a list out of 0 to 3; times[size + 1] = seconds of the pictures
local STUDS = { 2, 8, 26, 96 }
local BACK = { 9, 24, 74, 330 } -- how far the camera stands
local AHEAD = { 6, 29, 14, 40 } -- what it looks at, studs in front of her
local LENS = { 44, 50, 60, 62 }
local STOPS = { { 0.2, 0.6, 1.4, 3 }, { 0.3, 0.7, 1.6, 4 }, { 0.35, 0.8, 1.8, 5 }, { 0.9, 1.8, 3.4, 8 } }

local function field(): { [string]: any }
	local rows, n = {}, 0
	local function put(recipe: string, x: number, z: number, size: number, scale: number?)
		n += 1
		rows["t_toon_" .. n] = { recipe = recipe, x = x, z = z, size = size, scale = scale or 1 }
	end
	put("toon/lantern", 1.5, -10, 0, 0.4)
	for i = 1, 5 do
		put("toon/lantern", if i % 2 == 0 then 7 else -7, -10 - i * 14, 1)
	end
	put("toon/bell", 26, -34, 1)
	put("toon/mill", -46, -62, 2)
	put("toon/treehouse", 44, -74, 2)
	put("toon/flowers", 22, -14, 1, 0.6)
	put("toon/sheep", -20, -26, 1)
	for i = 1, 14 do -- the land around, for the hill
		local a, r = i * 2.4, 130 + i * 24
		local what = ({ "toon/treehouse", "toon/mill", "toon/lantern", "toon/grove" })[i % 4 + 1]
		put(what, math.cos(a) * r, math.sin(a) * r, 2, if what == "toon/lantern" then 3 else 1)
	end
	return rows
end

return function(what: any, sizes: { number }?, times: any?)
	return function(s)
		s:Play({ systems = {}, clients = { "powers" } }, function() end)
		local Client = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Powers
		local Shared = s.game:GetService("ReplicatedStorage")
		local Play = require(Client.Play)
		local Rules, Natures = require(Shared.Systems.Powers.Rules), require(Shared.Systems.Powers.Natures)
		local function whose(power: string): string
			for _, row in require(Shared.Content.Lines).List do
				if row.trick == power then
					return row.id
				end
			end
			return "staticat"
		end
		local Core = s.Core
		Core.Stage.World("toon", 0)
		local floor = Instance.new("Part")
		floor.Anchored, floor.Size, floor.Position = true, Vector3.new(2400, 4, 2400), Vector3.new(0, -2, 0)
		floor.Color, floor.Material = Color3.fromRGB(126, 200, 92), Enum.Material.SmoothPlastic
		s.workspace.Ground:Destroy()
		floor.Parent = s.workspace
		local things, roots, rows = field(), {}, {}
		for key, row in things do
			local root = Core.World.Kit:Put(row.recipe, CFrame.new(row.x, 0, row.z), { scale = row.scale })
			if row.recipe == "toon/mill" then -- its origin is its hub
				root:PivotTo(CFrame.new(row.x, 52 * row.scale, row.z))
			end
			roots[key] = root
			table.insert(rows, {
				key = key,
				x = row.x,
				z = row.z,
				size = row.size,
				natural = row.size,
				nature = Natures.of(row.recipe),
				land = "toon",
			})
		end
		local play = Play.new({
			kit = Core.World.Kit,
			stage = Core.Stage,
			parent = s.workspace,
			say = function(text)
				return text
			end,
			height = function()
				return 0
			end,
			hills = function()
				return { Vector3.new(200, 96, -300), Vector3.new(-260, 96, 100) }
			end,
			thing = function(key)
				return things[key]
			end,
			root = function(key)
				return roots[key]
			end,
		})
		for _, name in if type(what) == "string" then { what } else what do
			local power, only = string.match(name, "^(%l+)(%d?)$") -- "float3" = only the Hill
			local line = whose(power)
			for _, size in if only ~= "" then { tonumber(only) } else sizes or { 0, 1, 2, 3 } do
				local studs, back = STUDS[size + 1], BACK[size + 1]
				local pet = Core.Critters.New({ line = line, form = 3, size = studs, quiet = true })
				pet:Place(CFrame.new())
				s:Camera(
					CFrame.lookAt(
						Vector3.new(back * 0.55, studs * 0.9 + back * 0.32, back),
						Vector3.new(0, studs * 0.5, -AHEAD[size + 1])
					),
					LENS[size + 1]
				)
				s:Step(0.4)
				local told: any = Rules.place(
					0,
					0,
					if size == 0 then 1.5 else 0,
					-10,
					size,
					{ land = "toon", power = power }
				)
				local keys = {}
				for _, row in Rules.hits(told, rows, { power = power }) do
					table.insert(keys, row.key)
				end
				told.id, told.power, told.size, told.keys = 1, power, size, keys
				told.user, told.step, told.awake = 1, 1, 1
				play:Show(told, true)
				pet:Do("trick")
				local at = 0
				for _, stop in (times or STOPS)[size + 1] do
					while at < stop - 0.001 do
						local dt = math.min(1 / 30, stop - at)
						play:Step(dt)
						s:Step(dt, dt)
						at += dt
					end
					s:Shot(string.format("%s %d  %.1f s", power, size, stop))
				end
				play:Clear()
				pet:Destroy()
				s:Step(0.7)
			end
		end
	end
end
