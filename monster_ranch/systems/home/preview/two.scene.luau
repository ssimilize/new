-- Two ranches with the same ground and nothing else in common: a jelly playground of giants, and a village of kitten houses.
-- python tools/shot.py home/two --strip 2 --size 1136x640
local GIANTS = { -- recipe, x, z, turn, size
	{ "jelly/isle_cake", 8, -26, 0, 3 },
	{ "jelly_whale", -20, 4, 2, 2 },
	{ "jelly_octo", 24, 8, 6, 2 },
	{ "jelly_arch", 0, 36, 0, 2 },
	{ "jelly_slime", -8, 24, 0, 1 },
	{ "jelly_pudding", 12, 26, 1, 1 },
	{ "jelly/lolly", -34, 16, 0, 2 },
	{ "jelly/lolly", 38, -8, 3, 2 },
	{ "jelly/gummy", -30, 28, 1, 1 },
	{ "jelly/spoon", 32, 24, 5, 2 },
	{ "home_bloom_jelly", -12, 34, 0, 2 },
	{ "foil/balloon", -28, -12, 0, 2 },
}
local VILLAGE = {
	{ "film_train", 26, -14, 2, 1 },
	{ "painted/tree", -30, 8, 0, 1 },
	{ "painted/tree", 34, 20, 3, 1 },
	{ "toon/sheep", -20, 24, 6, 1 },
	{ "toon_fountain", -8, 6, 0, 1 },
	{ "painted_sunflowers", -30, -8, 1, 1 },
	{ "home_seed", 4, 34, 0, 1 },
	{ "toon/mill", 12, -10, 0, 1 },
	{ "moon_cheese", -22, 36, 0, 1 },
}
local HOUSES = {
	"toon/cottage",
	"pixel/village",
	"film/hut",
	"meadow/house",
	"toon/cottage",
	"sugar/cupcake",
	"toys/house",
}
for ring = 1, 2 do
	for index = 0, 6 + ring * 3 do
		local a = index / (7 + ring * 3) * 2 * math.pi
		table.insert(VILLAGE, {
			HOUSES[(index * ring) % #HOUSES + 1],
			17 + math.cos(a) * (5.5 + ring * 3.4),
			21 + math.sin(a) * (5.5 + ring * 3.4),
			math.floor(-a / (2 * math.pi) * 8 + 2.5) % 8,
			0,
		})
	end
end

return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Rules = require(replicated.Systems.Home.Rules)
	local hour, giants = 13, nil :: any
	local lines = { "staticat", "budling", "cometkit", "inklet" }
	local function zero()
		return 0
	end
	local function when()
		return hour
	end
	local function none()
		return nil
	end
	local c = s:Play({
		systems = { "big", "bag", "home", "work" },
		clients = { "big", "bag", "home", "work" },
		stubs = {
			Land = { Height = zero, Hour = when },
			Mount = {
				Where = none,
				Near = function()
					return false
				end,
				Lead = none,
				Busy = none,
			},
			Friends = {
				List = function()
					return { "m1", "m2", "m3", "m4" }
				end,
				Team = function()
					return {}
				end,
				Get = function(_, _, id)
					return {
						line = lines[tonumber(string.sub(id, 2)) :: any],
						stuff = "ink",
						coat = false,
						hat = false,
						name = "",
					}
				end,
				Key = function(_, p, id)
					return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
				end,
				Of = function()
					return nil, nil
				end,
			},
		},
	}, function(c, h, player)
		local Home = h:System("Home")
		Home:RegisterLights("scene", function()
			return 60
		end)
		local other = h:Join()
		giants = Home:Site(other)
		for owner, list in { [player] = VILLAGE, [other] = GIANTS } do
			h:Section(owner, "Home").step = 10
			for _, one in list do
				local slot = Home:Add(owner, one[1], one[2], one[3], one[4])
				if slot then
					h:System("Big"):SetSize(owner, Rules.key(owner.UserId, slot), one[5])
				else
					warn("no room for", one[1])
				end
			end
			h.kernel.State:Dirty(owner, { "profile", "Home" })
		end
		Home:Call(player)
		h:Advance(21)
		h.kernel.State:FlushAll()
		c:Advance(0.1)
	end)
	local get = c.kernel.Get
	c.kernel.Get = function(self, name)
		if name == "Land" then
			return {
				Height = zero,
				Hour = when,
				Things = function()
					return {}
				end,
			}
		end
		return get(self, name)
	end
	local Kit = s.Core.World.Kit
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(6000, 2, 6000), Vector3.new(0, -0.96, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	for _, world in { "toon", "jelly", "film", "painted", "moon", "foil", "pixel", "meadow", "sugar", "toys" } do
		Kit:Ready(Kit:Names(world), 100)
	end
	-- The light of the hour, as the land makes it.
	local Air = require(replicated.Systems.Land.Air)
	s.Core.Stage.Light:Hours(function(base)
		return Air.light(base, hour)
	end)
	local home = c.kernel:Get("Home")
	for index, site in { home:Mine(), giants } do
		local name = if index == 1 then "village" else "giants"
		local frame = Rules.frame(site)
		c.character.PrimaryPart.CFrame = frame * CFrame.new(-4, 3, 36)
		s:Avatar(frame * CFrame.new(-4, 0, 36))
		hour = 13
		s:Step(4)
		s:Camera(frame * CFrame.lookAt(Vector3.new(4, 34, 82), Vector3.new(4, 8, 0)), 60)
		s:Step(0.05)
		s:Shot(name)
		s:Camera(frame * CFrame.lookAt(Vector3.new(2, 9, 52), Vector3.new(14, 4, 12)), 55)
		s:Step(1)
		s:Shot(name .. ", standing in it")
		hour = 22
		s:Step(1.5)
		s:Camera(frame * CFrame.lookAt(Vector3.new(40, 60, 400), Vector3.new(0, 25, 0)), 40)
		s:Step(0.5)
		s:Shot(name .. ", at night from the horizon")
	end
end
