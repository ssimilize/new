--[[
	Meadow: the ground of the map. The plots themselves (120 studs around 240) are built by ranch; here is what lies
	between and behind them. Rings around the tower: plaza to 82, ranches 180 to 300, the giants' meadows to 385, rails 412,
	river 470, sleeping giants and fields 520 to 640, hills from 700. Between two ranches runs a brook or a village street, in turn.
	Owns the look of workspace.Ground while it stands.

	What goes round: the sheep express on the rails, a mole on a bale of hay beside it, the ducks on the river. All of
	it is computed from the beat, so it needs no state and is where it should be after every pause.
]]

type Any = any

local GRASS = Color3.fromRGB(134, 202, 98) -- as in Kit/land: 0x86CA62
local TAU = 2 * math.pi
local RAILS, RIVER, BALE = 412, 470, 440

local TINTS = {
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(255, 226, 150),
	Color3.fromRGB(176, 226, 255),
	Color3.fromRGB(255, 190, 214),
	Color3.fromRGB(200, 240, 190),
}
local CROPS = {
	Color3.fromRGB(255, 214, 92),
	Color3.fromRGB(196, 150, 255),
	Color3.fromRGB(120, 226, 92),
	Color3.fromRGB(255, 150, 120),
}

local worn: Any = setmetatable({}, { __mode = "k" }) -- [the ground] = { count = who dressed it, colour, material }
local Meadow = {}

-- On the ground at `angle` turns, turned to look at the tower (+z), plus `yaw` turns.
local function inwards(angle: number, radius: number, yaw: number?): CFrame
	local a = angle * TAU
	return CFrame.new(math.cos(a) * radius, 0, math.sin(a) * radius)
		* CFrame.Angles(0, -math.pi / 2 - a + (yaw or 0) * TAU, 0)
end

-- On a circle, looking ahead; `angle` in radians grows on the way.
local function along(angle: number, radius: number, y: number): CFrame
	return CFrame.new(math.cos(angle) * radius, y, math.sin(angle) * radius) * CFrame.Angles(0, -angle, 0)
end

local function piece(place: Any, name: string, turn: number)
	place:Put(name, CFrame.Angles(0, -turn * TAU, 0), { shadow = false })
end

local function village(place: Any, angle: number, seed: number)
	piece(place, "toon/street", angle)
	for k, at in { { 330, 0.031, 1.15 }, { 352, -0.034, 0.95 }, { 384, 0.03, 0.8 } } do
		local thing, life = place:Put("toon/cottage", inwards(angle + at[2], at[1], -at[2] * 2.4), {
			scale = at[3],
			colour = TINTS[(seed + k) % #TINTS + 1],
			live = { breathe = 0.02, period = 4, far = 420 },
		})
		place:Watch(thing, { life = life, near = 90, turn = 3, hop = 4 })
	end
end

local function folk(place: Any)
	-- Miners look out of their holes, never two at once.
	for index = 1, place:Few(5) do
		local cframe = inwards(index / 5 + 0.034, 128 + 34 * (index % 2))
		place:Put("toon/molehill", cframe, { scale = 1.1, shadow = false, hop = true })
		place:Put("toon/mole", cframe * CFrame.new(0, -3.2, 0), {
			scale = 0.9,
			shadow = false,
			live = { bob = 4.4, period = 14, phase = index * 0.382, far = 380 },
		})
	end
	for index = 1, place:Few(8) do
		local angle = (index - 0.5) / 8 + (if index % 2 == 0 then 0.026 else -0.03)
		local thing, life = place:Put("toon/sunflower", inwards(angle, 296 + 12 * (index % 3)), {
			scale = 0.8 + 0.2 * (index % 3),
			live = { sway = 3, period = 4, far = 420 },
		})
		place:Watch(thing, { life = life, near = 700, turn = 2, tilt = 0.7 })
	end
end

-- The ground ends at 1024; behind it the land goes on into the haze, for those who look from high above. A quarter of it.
function Meadow.Land(place: Any, quarter: number)
	local turn = CFrame.Angles(0, quarter * math.pi / 2, 0)
	place:Put("toon/land_side", turn * CFrame.new(0, -1, 2040), { shadow = false })
	place:Put("toon/land_corner", turn * CFrame.new(2040, -1, 2040), { shadow = false })
end

-- The ground wears grass while the meadow stands, near or as a silhouette. From two worlds up neither stands: a bare slab of
-- 2048 studs would hang in that sky, so it is not seen until somebody comes back. One still stands on it.
function Meadow.Ground(place: Any)
	local ground = workspace:FindFirstChild("Ground") :: Any
	if not ground then
		return
	end
	local was = worn[ground]
	if not was then
		was = { count = 0, colour = ground.Color, material = ground.Material }
		worn[ground] = was
	end
	was.count += 1
	ground.Color, ground.Material, ground.Transparency = GRASS, Enum.Material.SmoothPlastic, 0
	place:Own(function()
		was.count -= 1
		if was.count == 0 then
			ground.Color, ground.Material, ground.Transparency = was.colour, was.material, 1
			worn[ground] = nil
		end
	end)
end

function Meadow.Build(place: Any)
	Meadow.Ground(place)
	-- First of all: whoever dives sees the edge of the map before anything else.
	for quarter = 0, 3 do
		Meadow.Land(place, quarter)
	end
	local rng = place.Rng
	for quarter = 0, 3 do
		place:Put("toon/plaza", CFrame.Angles(0, quarter * math.pi / 2, 0), { shadow = false })
	end
	for slot = 0, 7 do
		local angle, between = slot / 8, (slot + 0.5) / 8
		place:Put("toon/steps", place:At(0, angle, 132), { scale = 0.86, shadow = false })
		piece(place, "toon/river", angle)
		piece(place, "toon/rails", angle)
		place:Put("toon/patch", inwards(angle, 346, 0.5 * (slot % 2)), { scale = 0.86, shadow = false })
		if slot % 2 == 0 then
			piece(place, "toon/brook", between)
		else
			village(place, between, slot)
		end
		for k, radius in { 158, 312, 366 } do
			-- The first bed stands beside the way to a gate, where everybody walks past.
			place:Put(
				"toon/flowers",
				inwards(
					if k == 1 then angle + 0.026 else between + (if k == 2 then 0.022 else -0.028),
					radius + rng:Float(-8, 8),
					rng:Float(0, 1)
				),
				{
					scale = if k == 1 then 0.7 else rng:Float(0.8, 1.3),
					live = { sway = 3, period = 3 },
					hop = k == 1,
				}
			)
		end
		place:Put("toon/lolly", place:At(0, between + 0.044, rng:Float(322, 384)), {
			scale = rng:Float(1.6, 2.4),
			live = { sway = 3, period = 5, far = 500 },
		})
	end
	folk(place)
	for index = 0, 2 do
		place:Put("toon/sleeper", place:At(0, index / 3 + 1 / 16, 560, -6), {
			scale = 1.15,
			shadow = false,
			live = { breathe = 0.025, period = 8, far = 1400 },
		})
		-- Somebody mows faces into the grass, for those who fall.
		place:Put("toon/mown", inwards(index / 3 + 0.23, 556), { scale = 1.2, shadow = false })
		for k = 0, 2 do
			place:Put(
				"toon/field",
				inwards(index / 3 + 0.127 + 0.034 * k, 552 + 26 * (k % 2), 0.02 * (k - 1)),
				{
					scale = 1.05,
					colour = CROPS[(index + k) % #CROPS + 1],
					shadow = false,
				}
			)
		end
	end
	-- Two rows of hills: the painted ones with trees, and between them the pale ones behind.
	for index = 1, 12 do
		place:Put("toon/downs", place:At(0, index / 12, 760 + 60 * (index % 2)), {
			scale = 1.5 + 0.3 * (index % 3),
			shadow = false,
		})
	end
	for index = 1, 8 do
		place:Put("toon/downs_far", place:At(0, (index + 0.4) / 8, 985), {
			scale = 2.3 + 0.3 * (index * 2 % 3),
			shadow = false,
		})
	end

	-- ─── What goes round ───
	local train = { place:Put("toon/engine", along(0, RAILS, 0.8), { scale = 1.3 }) }
	local riders = {}
	for index = 1, place:Few(5) do
		train[index + 1] =
			place:Put("toon/wagon", along(0, RAILS, 0.8), { scale = 1.25, colour = TINTS[index] })
		riders[index] = place:Put("toon/sheep", along(0, RAILS, 5), { scale = 1.3 })
	end
	local ducks = {}
	for index = 1, 5 do
		ducks[index] = place:Put(
			"toon/duck",
			along(0, RIVER, 0),
			{ scale = if index == 1 then 2.6 else 1.2, shadow = false }
		)
	end
	place.Data.round = {
		train = train,
		riders = riders,
		ducks = ducks,
		bale = place:Put("toon/bale", along(0, BALE, 9), { scale = 1.25 }),
		rider = place:Put("toon/mole", along(0, BALE, 18), { scale = 1.3 }),
	}
end

function Meadow.Step(place: Any, beat: number)
	local round = place.Data.round
	if not round then
		return
	end
	-- 20 studs a beat; on every beat the whole train goes chuff.
	local head = beat * 20 / RAILS
	local chuff = math.abs(math.sin(beat * math.pi))
	for index, thing in round.train do
		local at = head - (index - 1) * 21 / RAILS
		thing:PivotTo(along(at, RAILS, 0.8 + 0.5 * math.abs(math.sin((beat - index * 0.25) * math.pi))))
		local rider = round.riders[index - 1]
		if rider then
			-- One of them stands on the wrong side and does not mind.
			local hop = 2.4 * math.abs(math.sin((beat - index * 0.25) * math.pi))
			rider:PivotTo(
				along(at, RAILS, 5.2 + hop)
					* CFrame.Angles(0, if index == 4 then math.pi else 0.5 * math.sin(beat * 0.7 + index), 0)
			)
		end
	end
	local roll = beat * 9
	local at = -roll / BALE
	-- It rolls the other way round, so its rider has to run backwards.
	local bale = along(at, BALE, 8.8)
	round.bale:PivotTo(bale * CFrame.Angles(-roll / 8.8, 0, 0))
	round.rider:PivotTo(
		bale
			* CFrame.new(0, 10.6 + 0.8 * chuff, 0)
			* CFrame.Angles(0.1, 0.25 * math.sin(beat * math.pi), 0.14 * math.sin(beat * math.pi / 2))
	)
	for index, duck in round.ducks do
		local swim = beat * 3 / RIVER
			- (index - 1) * (if index > 1 then 10 else 0) / RIVER
			- (if index > 1 then 0.02 else 0)
		-- The last one is always late and hurries.
		if index == #round.ducks then
			swim -= 0.03 * (0.5 + 0.5 * math.sin(beat * 0.35))
		end
		local wave = 9 * math.sin(swim * 16) + (if index > 1 then 2.5 * math.sin(beat * 0.6 + index) else 0)
		duck:PivotTo(
			along(swim, RIVER + wave, 0.4 + 0.3 * math.sin(beat * math.pi / 2 + index))
				* CFrame.Angles(0, 0, 0.08 * math.sin(beat * math.pi + index))
		)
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
