--[[
	Meadow: the ground of the map. The plots themselves (120 studs around 240) are built by ranch; here is what lies
	between and behind them: grass, plaza, steps to every gate, flowers, the hills of the horizon and three sleeping
	giants. Owns the look of workspace.Ground while it stands.
]]

type Any = any

local GRASS = Color3.fromRGB(122, 222, 82)

local Meadow = {}

function Meadow.Build(place: Any)
	local ground = workspace:FindFirstChild("Ground") :: Any
	if ground then
		local colour, material = ground.Color, ground.Material
		ground.Color, ground.Material = GRASS, Enum.Material.SmoothPlastic
		place:Own(function()
			ground.Color, ground.Material = colour, material
		end)
	end
	local rng = place.Rng
	for quarter = 0, 3 do
		place:Put("toon/plaza", CFrame.Angles(0, quarter * math.pi / 2, 0), { shadow = false })
	end
	for slot = 0, 7 do
		local angle = slot / 8
		place:Put("toon/steps", place:At(0, angle, 132), { scale = 0.86, shadow = false })
		-- Between two ranches.
		for k = 1, 3 do
			local a = angle + 1 / 16 + rng:Float(-0.012, 0.012)
			place:Put(
				"toon/flowers",
				place:At(0, a, 90 + k * 52 + rng:Float(-14, 14)) * CFrame.Angles(0, rng:Float(0, 6), 0),
				{
					scale = rng:Float(1, 1.7),
					live = { sway = 5, period = 3 },
				}
			)
		end
		place:Put(
			"toon/patch",
			place:At(0, angle + 1 / 16, 210, 0.02 * (slot % 3)) * CFrame.Angles(0, slot, 0),
			{
				shadow = false,
			}
		)
		place:Put(
			"toon/patch",
			place:At(0, angle + rng:Float(0, 0.12), rng:Float(420, 560)) * CFrame.Angles(0, slot, 0),
			{
				scale = 1.8,
				shadow = false,
			}
		)
		place:Put("toon/lolly", place:At(0, angle + 1 / 16 + 0.02, rng:Float(300, 420)), {
			scale = rng:Float(1.6, 2.6),
			live = { sway = 3, period = 5, far = 500 },
		})
	end
	-- The ground ends at 1024; behind it the land goes on into the haze, for those who look from high above.
	for index = 0, 3 do
		local turn = CFrame.Angles(0, index * math.pi / 2, 0)
		place:Put("toon/land_side", turn * CFrame.new(0, -1, 2040), { shadow = false })
		place:Put("toon/land_corner", turn * CFrame.new(2040, -1, 2040), { shadow = false })
	end
	-- Somebody mows faces into the grass, for those who fall.
	for index = 0, 3 do
		place:Put(
			"toon/mown",
			place:At(0, index / 4 + 0.2, 470, 0.1),
			{ scale = 1.1 + 0.3 * (index % 2), shadow = false }
		)
	end
	for index = 1, 12 do
		place:Put("toon/downs", place:At(0, index / 12, 760 + 60 * (index % 2)), {
			scale = 1.7 + 0.35 * (index % 3),
			shadow = false,
		})
	end
	for index = 0, 2 do
		place:Put("toon/sleeper", place:At(0, index / 3 + 1 / 16, 545, -6), {
			scale = 1.15,
			shadow = false,
			live = { breathe = 0.025, period = 8, far = 1400 },
		})
	end
end

-- The oldest knot of all, at the foot of the stalk. For everybody he turns to the own ranch.
function Meadow.Grandpa(place: Any)
	place:Put("toon/roots", CFrame.new(0, 0, 0), { scale = 1.05 })
	local thing, life = place:Put("toon/grandpa", place:At(0, 0, 0, 27), {
		scale = 1.05,
		live = { breathe = 0.02, period = 7, far = 900 },
	})
	place:Watch(thing, { life = life, near = 420, turn = 3, tilt = 0.12 })
end

return Meadow
