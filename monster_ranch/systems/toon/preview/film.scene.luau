-- The Crow Screen while its film runs: three, two, one, a picture of every act, and the end with who sits there.
--   python tools/shot.py toon/film --strip 3 --size 800x500
return function(s)
	s:Play({ systems = {}, ground = false, clients = { "world_toon", "toon" } }, function() end)
	local Film = require(s.game:GetService("ReplicatedStorage").Systems.Toon.Film)
	local Screen = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Toon.Screen)
	local Kit = s.Core.World.Kit
	local floor = Instance.new("Part")
	floor.Anchored, floor.Size, floor.Position = true, Vector3.new(400, 1, 400), Vector3.new(575, 299.5, 575)
	floor.Color, floor.Material = Color3.fromRGB(125, 181, 87), Enum.Material.SmoothPlastic
	floor.Parent = s.workspace
	Kit:Put("toon/bedsheet", CFrame.new(575, 300, 575) * CFrame.Angles(0, math.rad(225), 0), { scale = 1.3 })
	Kit:Put("toon/scarecrow", CFrame.new(603, 300, 538) * CFrame.Angles(0, math.rad(245), 0), { scale = 4 })
	local function scene(what, line, size, more)
		local one = { what = what, line = line, size = size, user = 1, name = "Robin", stuff = "ink" }
		for key, value in more or {} do
			one[key] = value
		end
		return one
	end
	local SHOTS = {
		{ scene("shot", "staticat", 1), 0.5 },
		{ scene("floated", "bubblin", 0), 0.4 },
		{ scene("gong", "castlet", 2), 0.44 },
		{ scene("dents", "budling", 1), 0.4 },
		{ scene("leant", "staticat", 2), 0.62 },
		{ scene("under", "mochibun", 0), 0.5 },
		{ scene("climbed", "staticat", 0), 0.45 },
		{ scene("touched", "pengling", 1, { prop = "toon/lolly" }), 0.5 },
		{ scene("nosed", "budling", 1, { other = "staticat" }), 0.7 },
	}
	local clock, state = 0, { film = { at = 0, scenes = {} }, riders = {} }
	local function none() end
	local ctx = {
		UI = s.Core.UI,
		Critters = s.Core.Critters,
		World = s.Core.World,
		Player = { UserId = 1 },
		Bin = { Add = none },
		Stage = { Sound = { Play = none }, Fx = { Burst = none } },
		Store = {
			Get = function(_, path)
				return if path == "global.Toon.film" then state.film else state.riders
			end,
		},
		Now = function()
			return clock
		end,
		Get = function(_, name)
			return ({
				Land = {
					Floor = function()
						return 300
					end,
					All = function()
						return {}
					end,
				},
				Mount = {
					Seen = function()
						return { at = Vector3.new(540, 300, 540) }
					end,
				},
				Big = {
					Size = function(_, key)
						return key
					end,
				},
			})[name]
		end,
	}
	local screen = Screen.new(ctx)
	local at = Vector3.new(540, 300, 540)
	s:Camera(CFrame.lookAt(Vector3.new(544, 316, 544), Vector3.new(575, 319, 575)), 50)
	local function shot(name, when)
		clock = when
		for _ = 1, 3 do
			screen:Step(0.1, at, true)
			s:Step(0.2)
			Kit:Ready(nil, 30)
			clock += 0.09
		end
		s:Shot(name)
	end
	state.film.scenes = { SHOTS[1][1] }
	shot("leader", 1.6)
	for i, row in SHOTS do
		state.film = { at = i * 1000, scenes = { row[1] } }
		shot(row[1].what, i * 1000 + Film.LEADER + row[2] * Film.SCENE)
	end
	for i, row in { { "staticat", 0 }, { "budling", 1 }, { "bubblin", 2 }, { "castlet", 3 } } do
		state.riders[i] = { user = i, line = row[1], key = row[2], stuff = "ink" }
	end
	state.film = { at = 90000, scenes = {} }
	shot("end", 90000 + Film.LEADER + 0.7 * Film.END)
end
