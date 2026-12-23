--[[
	Moments of Clay Canyon, in the order in which a climb meets them. Everything follows `since` (seconds until the flyer is
	there, negative before) and is shown in twelve pictures a second. 22 studs around the way stay free.
]]

local Film = require(script.Parent.Film)

type Any = any

local TAU = 2 * math.pi
local SNAIL, HURRY = 3.4, 2.5 -- its size; how much faster than the flyer it is
local SEAT = { 38, 56, 45 } -- how high its three passengers sit

-- A frame `side` studs off the way (positive = away from the tower) with its +z towards whoever comes. bend = how far it leans
-- down to him: 0 stands level, 1 looks him in the eye. He climbs steeply: what stands level shows him its shoes.
local function beside(at: Any, side: number, dy: number, bend: number): CFrame
	local look = at.cframe.LookVector
	local flat = Vector3.new(look.X, 0, look.Z).Unit
	local out = look:Cross(Vector3.yAxis).Unit
	if out:Dot(at.cframe.Position) < 0 then
		out = -out
	end
	local spot = at.cframe.Position + out * side + Vector3.yAxis * dy
	return CFrame.lookAt(spot, spot + flat:Lerp(look, bend))
end

-- Between two pictures nothing moves; the first call always shows one.
local function same(at: Any, since: number, from: number, till: number): boolean
	if since < from or since > till then
		return true
	end
	local picture = Film.Picture(since)
	if at.data.picture == picture then
		return true
	end
	at.data.picture = picture
	return false
end

-- A noise that belongs to one picture: once, and only when somebody is there to hear it.
local function noise(place: Any, at: Any, key: string, when: number, name: string)
	local late = at.data.picture - when
	if late >= 0 and not at.data[key] then
		at.data[key] = true
		if late < 0.3 and place.Stage.Sound then
			place.Stage.Sound:Play(name)
		end
	end
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Somebody makes a mountain and is not content with it. One flies through between the fingers.
local HAND = 0.7 -- small enough to be seen whole, large enough to fly through between the fingers
local MOUNDS = { "clay/mound_1", "clay/mound_2", "clay/mound_3" }
local hands = {
	build = function(place: Any, _: Any, at: Any)
		at.data.hands = {
			place:Put("clay/hand", at.cframe, { scale = HAND, shadow = false }),
			place:Put("clay/hand", at.cframe, { scale = HAND, shadow = false }),
		}
		at.data.hill = beside(at, -104, 0, 0.7) * CFrame.new(0, -62, -86)
		place:Clear(at.data.hill.Position, 80)
		at.data.mound = Film.new(place, MOUNDS)
		at.data.mound:Show(1, at.data.hill)
	end,
	step = function(place: Any, at: Any, since: number)
		if same(at, since, -9, 4) then
			return
		end
		local t = at.data.picture
		noise(place, at, "second", -2.3, "thud")
		noise(place, at, "third", -1.1, "squeak")
		-- Three tries, each pressed out of the last one.
		local stage = if t < -2.3 then 1 elseif t < -1.1 then 2 else 3
		at.data.mound:Show(stage, at.data.hill * CFrame.Angles(0, 0.05 * math.sin(t * 9), 0))
		local press = 6 * math.sin(t * 5) + 26 * smooth((t - 0.1) * 2)
		for index, hand in at.data.hands do
			local side = if index == 1 then 1 else -1
			hand:PivotTo(
				at.cframe
					* CFrame.Angles(0, if index == 1 then 0 else math.pi, 0)
					* CFrame.new(46 + press, 2.5 * math.sin(t * 5 + index), 0)
					* CFrame.Angles(0, 0, 0.05 * math.sin(t * 4) * side)
			)
		end
	end,
}

-- He has a nose and is proud of it. Then comes a thumb.
local wall = {
	build = function(place: Any, _: Any, at: Any)
		at.data.wall = beside(at, 88, 0, 1)
		place:Clear(at.data.wall.Position, 70)
		at.data.face = Film.new(place, { "clay/face_1", "clay/face_2", "clay/face_3" }, 1.12)
		at.data.face:Show(1, at.data.wall)
		at.data.thumb = place:Put("clay/thumb", at.data.wall * CFrame.new(0, 60, 190), { shadow = false })
	end,
	step = function(place: Any, at: Any, since: number)
		if same(at, since, -9, 4) then
			return
		end
		local t = at.data.picture
		noise(place, at, "press", -2.2, "splat")
		noise(place, at, "jump", -1, "pop")
		local in_ = smooth((t + 2.7) / 0.5) - smooth((t + 1.5) / 0.6)
		local flat = t >= -2.2 and t < -1
		-- The new face comes out with a jump.
		local jump = if t >= -1 then 14 * math.exp(-(t + 1) * 5) * math.cos((t + 1) * 20) else 0
		at.data.face:Show(
			if t < -2.2 then 1 elseif flat then 2 else 3,
			at.data.wall * CFrame.new(0, 0, jump) * CFrame.Angles(0, 0, 0.03 * math.sin(t * 8))
		)
		at.data.thumb:PivotTo(
			at.data.wall
				* CFrame.new(0, 70 * (1 - in_), 12 + 170 * (1 - in_))
				* CFrame.Angles(-0.5 * (1 - in_), 0, 0)
		)
	end,
}

-- She practises throwing. She has been practising for a long time.
local THROWS = {
	-- when it leaves her hand, how long it flies, where it lands on the target's side (x, y, z)
	{ -3.7, 0.7, -34, 26, -3 },
	{ -2.8, 0.7, 25, 38, -3 },
	{ -1.9, 0.7, 6, -24, 3 },
}
local goat = {
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		data.her = beside(at, 84, 0, 0.6) * CFrame.new(0, -24, -20)
		data.target = beside(at, -92, 0, 0.6) * CFrame.new(0, 26, -40)
		place:Clear(data.her.Position, 60)
		place:Clear(data.target.Position, 70)
		place:Put("clay/isle_slab", data.her, { scale = 1.7, shadow = false })
		place:Put("clay/isle_arch", data.target * CFrame.new(0, -40, -14), { scale = 0.95, shadow = false })
		place:Put("clay/target", data.target, { scale = 1.25, shadow = false })
		data.llama =
			place:Put("clay/llama", data.target * CFrame.new(42, -40, 10), { scale = 2.6, shadow = false })
		data.goat = Film.new(place, { "clay/goat", "clay/goat_throw" }, 4.6)
		data.goat:Show(1, data.her)
		data.clods, data.splats = {}, {}
		for index in THROWS do
			data.clods[index] = Film.new(place, { "clay/clod" }, 2.4)
			data.splats[index] = Film.new(place, { "clay/splat" }, if index == 3 then 0.9 else 1.6)
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if same(at, since, -9, 4) then
			return
		end
		local data, t = at.data, at.data.picture
		local pose = 1
		for index, throw in THROWS do
			noise(place, at, "hit" .. index, throw[1] + throw[2], "splat")
			local share = (t - throw[1]) / throw[2]
			if share > -0.1 and share < 0.45 then
				pose = 2
			end
			-- The third one is for the llama, who had nothing to do with it.
			local goal = if index == 3
				then data.target * CFrame.new(42, 10, 34)
				else data.target * CFrame.new(throw[3], throw[4], throw[5])
			if share >= 0 and share < 1 then
				local from = (data.her * CFrame.new(20, 36, 16)).Position
				local spot = from:Lerp(goal.Position, share) + Vector3.yAxis * 60 * share * (1 - share)
				data.clods[index]:Show(1, CFrame.new(spot) * CFrame.Angles(t * 9, t * 7, 0))
			else
				data.clods[index]:Show(nil)
			end
			data.splats[index]:Show(if share >= 1 then 1 else nil, goal * CFrame.Angles(0, 0, index * 2))
		end
		local bounce = if pose == 2 then 4 else 1.2 * math.abs(math.sin(t * 6))
		data.goat:Show(pose, data.her * CFrame.new(0, bounce, 0) * CFrame.Angles(0, -0.45, 0))
	end,
}

-- ─── The other three ────────────────────────────────────────────────────────────────

-- A wheel with twelve little fellows on it. First one sees that they are only figures and that it turns. Then it turns by
-- exactly one of them in every picture, and one fellow hops. That is how everything here is made.
local SLOTS, RIM = 12, 64
local HOPS = { "clay/hop_1", "clay/hop_2", "clay/hop_3", "clay/hop_4" }
local zoetrope = {
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		place:Clear(at.cframe.Position, 90)
		data.ring = place:Put("clay/zoetrope", at.cframe, { shadow = false })
		data.fellows = {}
		for index = 1, SLOTS do
			data.fellows[index] = place:Put(HOPS[index % #HOPS + 1], at.cframe, { scale = 2, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if same(at, since, -9, 4) then
			return
		end
		local data, t = at.data, at.data.picture
		noise(place, at, "start", -2.6, "ratchet")
		noise(place, at, "alive", -1.4, "pop")
		local picture = math.floor(t * 12 + 0.5)
		local alive = -17 -- the picture with which it comes to life
		local turn = if picture < alive then alive + (picture - alive) * 0.28 else picture
		data.ring:PivotTo(at.cframe * CFrame.Angles(0, 0, turn / SLOTS * TAU))
		for index, fellow in data.fellows do
			-- The other way round, so that the next pose comes to the same place.
			local a = (turn - index) / SLOTS * TAU
			fellow:PivotTo(at.cframe * CFrame.Angles(0, 0, a) * CFrame.new(0, -RIM, 0))
		end
	end,
}

-- Beside the way, house up. drift = how far its nose points outside, in radians: that way whoever is behind sees its good side.
local function lane(way: Any, when: number, drift: number): CFrame
	local here = way:Up(when)
	local look = here.LookVector
	local out = look:Cross(Vector3.yAxis).Unit
	if out:Dot(here.Position) < 0 then
		out = -out
	end
	local spot = here.Position + out * 104
	return CFrame.lookAt(spot, spot + look) * CFrame.Angles(0, math.pi / 2 - drift, 0)
end

-- There is something behind you. It is a snail. It is in a hurry, and it has right of way.
local snail = {
	build = function(place: Any, way: Any, at: Any)
		local data = at.data
		data.way = way
		data.snail = place:Put("clay/snail", CFrame.new(0, -4000, 0), { scale = SNAIL, shadow = false })
		-- Nobody stands in its lane.
		for t = -0.4, 1.4, 0.18 do
			local home = lane(way, math.clamp(at.t + HURRY * t, 0.02, way.Climb - 0.02), 0)
			place:Clear(home.Position, 78)
		end
		data.riders = {}
		for index, row in { { "clay/llama", 1.6 }, { "clay/owl", 1.7 }, { "clay/pots", 1.5 } } do
			data.riders[index] =
				place:Put(row[1], CFrame.new(0, -4000, 0), { scale = row[2], shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if same(at, since, -9, 5) then
			return
		end
		local data, t = at.data, at.data.picture
		noise(place, at, "horn", -0.35, "honk")
		noise(place, at, "gone", 0.25, "whoosh")
		-- Side by side at 0.
		local when = math.clamp(at.t + HURRY * t, 0.02, data.way.Climb - 0.02)
		if when < 0.05 or t < -1 or t > 1.9 then
			data.snail:PivotTo(CFrame.new(0, -4000, 0))
			for _, rider in data.riders do
				rider:PivotTo(CFrame.new(0, -4000, 0))
			end
			return
		end
		local home = lane(data.way, when, 0.25 + 1.05 * smooth((t - 0.05) / 0.4))
			* CFrame.new(0, 3 * math.sin(t * 7), 0)
			* CFrame.Angles(0, 0, 0.07 * math.sin(t * 11))
		data.snail:PivotTo(home)
		for index, rider in data.riders do
			rider:PivotTo(
				home
					* CFrame.new(
						(index - 2) * 21 - 10,
						SEAT[index] + 3 * math.abs(math.sin(t * 9 + index)),
						0
					)
					* CFrame.Angles(0, 0, (2 - index) * 0.4)
			)
		end
	end,
}

-- Somebody bowls with himself.
local PINS = { { 0, 0 }, { -13, -20 }, { 13, -20 }, { -26, -40 }, { 0, -40 }, { 26, -40 } }
local STRIKE = -1.25 -- seconds before the flyer is there
local bowling = {
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		-- He starts outside and the pins stand on the side of the tower.
		data.start = beside(at, 98, 0, 0.6) * CFrame.new(0, -18, -20)
		data.lane = beside(at, -100, 0, 0.6) * CFrame.new(0, -14, -34)
		place:Clear(data.start.Position, 60)
		place:Clear(data.lane.Position, 90)
		place:Put("clay/isle_slab", data.start, { scale = 1.7, shadow = false })
		place:Put("clay/isle_slab", data.lane, { scale = 2.6, shadow = false })
		data.side = if data.lane:PointToObjectSpace(data.start.Position).X > 0 then 1 else -1
		data.pins = {}
		for index in PINS do
			data.pins[index] = place:Put("clay/pin", data.lane, { scale = 1.6, shadow = false })
		end
		data.ball = Film.new(place, { "clay/dillo_ball", "clay/dillo" }, 4.4)
	end,
	step = function(place: Any, at: Any, since: number)
		if same(at, since, -9, 4) then
			return
		end
		local data, t = at.data, at.data.picture
		noise(place, at, "roll", STRIKE - 1.3, "roll")
		noise(place, at, "strike", STRIKE, "clunk")
		noise(place, at, "cheer", STRIKE + 0.5, "cheer")
		local after = t - STRIKE
		for index, pin in data.pins do
			local row = PINS[index]
			-- They stand in a triangle whose point looks at him.
			local home = data.lane * CFrame.new(-row[2] * 0.75 * data.side - 14 * data.side, 0, row[1])
			local late = after - index * 0.04
			if late > 0 and index ~= 5 then
				local fall = math.min(late, 3)
				home = home
					* CFrame.new(
						-data.side * 34 * fall,
						70 * fall - 60 * fall * fall,
						(index - 3.5) * 26 * fall
					)
					* CFrame.Angles(fall * (4 + index), fall * 2, fall * (5 - index))
			else
				-- The last one trembles, and stays.
				local fear = if after > 0 then 0.35 * math.exp(-0.5 * after) else 0.06
				home *= CFrame.Angles(0, 0, fear * math.sin(t * 15 + index))
			end
			pin:PivotTo(home)
		end
		-- Over the gap in a high arc, long before the flyer comes; then he sits there and is proud.
		local share = math.clamp((t - STRIKE + 1.1) / 1.1, 0, 1)
		local from, to = data.start * CFrame.new(0, 17, 8), data.lane * CFrame.new(0, 17, 6)
		if share < 1 then
			local spot = from.Position:Lerp(to.Position, share) + Vector3.yAxis * 150 * share * (1 - share)
			local wait = math.min(0, t - STRIKE + 1.1)
			data.ball:Show(1, CFrame.new(spot) * from.Rotation * CFrame.Angles(0, 0, wait * 14 + share * 16))
		else
			local hop = 5 * math.abs(math.sin(t * 6))
			data.ball:Show(2, data.lane * CFrame.new(0, hop, 14) * CFrame.Angles(0, 0.5, 0))
		end
	end,
}

-- ─── Which one ──────────────────────────────────────────────────────────────────────

local Moments = { Force = nil :: number? }

-- Every flight goes to another height; whoever watches from below sees the same as the flyer.
function Moments.Pick(way: Any, act: number, count: number): number
	local n = math.floor((way.Top or 0) * 997 + 0.5) + act * 5
	return (n * 31 // 7 + n) % count + 1
end

local function act(number: number, z: number, list: { Any }): Any
	return {
		name = "act " .. number,
		at = z,
		build = function(place: Any, way: Any, at: Any)
			local choice = list[Moments.Force or Moments.Pick(way, number, #list)]
			choice.build(place, way, at)
			at.data.play = choice
		end,
		step = function(place: Any, at: Any, since: number, beat: number, dt: number)
			at.data.play.step(place, at, since, beat, dt)
		end,
	}
end

Moments.List = {
	act(1, 0.32, { hands, zoetrope }),
	act(2, 0.58, { wall, snail }),
	act(3, 0.84, { goat, bowling }),
} :: { Any }

return Moments
