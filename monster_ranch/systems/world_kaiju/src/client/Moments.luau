--[[
	Moments of Kaiju Bay. Three on the way up, one on the way down; everything follows the course clock (`since` = seconds
	until the flyer is there, negative before). 22 studs around the way stay free. In the frame of the way: x away from the
	tower, y up in the picture, -z ahead.

		roofs  (0.18)   a street in the air: the wind of the flyer takes one roof after the other, the houses catch them again
		sneeze (0.5)    a skyscraper of rubber in the way, a baby as large as a mountain beside it: AH... AH... CHOO! and it bends
		mask   (0.8)    the most dreadful monster of all opens its mouth; in it, on sticks, the player's own pets hold it up and cheer
		trains (dive)   three loops of rails around the way, a train goes round in each
]]

type Any = any

local TAU = 2 * math.pi

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end
Moments.Calm = function(): boolean -- reduced motion: nothing flashes
	return false
end
Moments.Pets = function(): { any } -- and the player's own pets here: { line, kg, coat }, the heaviest first
	return {}
end

local CREAM = Color3.fromRGB(255, 241, 208)
local GOLD = Color3.fromRGB(255, 201, 58)
local BOARD = Color3.fromRGB(226, 165, 100)
local SPRAY = Color3.fromRGB(150, 226, 244)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function once(at: Any, key: string, since: number, when: number): boolean
	if since >= when and since < when + 0.5 and not at.data[key] then
		at.data[key] = true
		return true
	end
	return false
end

-- The lens looks at most 52 degrees up while the way goes steeper: what one flies through faces the lens, not the way.
-- -> that frame at a point of the way: +z to the lens, y up in the picture.
local STEEP = math.rad(52)
local function facing(cframe: CFrame): CFrame
	local look, right = cframe.LookVector, cframe.RightVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.01 or look.Y < math.sin(STEEP) then
		return cframe
	end
	local aim = flat.Unit * math.cos(STEEP) + Vector3.yAxis * math.sin(STEEP)
	local x = (right - aim * right:Dot(aim)).Unit
	return CFrame.fromMatrix(cframe.Position, x, x:Cross(aim), -aim)
end

local function shout(
	place: Any,
	at: Any,
	words: string,
	up: number,
	colour: Color3?,
	size: number?,
	far: number?,
	right: number?,
	life: number?
)
	place.Stage.Fx:Pop(
		Moments.Say(words),
		facing(at.cframe) * CFrame.new(right or 0, up, -(far or 0)),
		{ colour = colour or CREAM, size = size or 1.15, life = life or 1 }
	)
end

local function idle(since: number): boolean
	return since > 3.5 or since < -8
end

local function speed(way: Any, at: Any): number
	return (way:Up(at.t + 0.1).Position - way:Up(at.t - 0.1).Position).Magnitude / 0.2
end

local GONE = CFrame.new(0, 0, 40000)

-- ─── The roofs ──────────────────────────────────────────────────────────────────────

local HOUSES, APART = 5, 31 -- studs from one to the next
local SIZE_HOUSE = 2

local roofs = {
	name = "roofs",
	at = 0.18,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 120)
		at.data.houses = {}
		local pace = speed(way, at)
		for index = 1, HOUSES do
			local when = (index - (HOUSES + 1) / 2) * APART / pace
			local side = if index % 2 == 0 then 1 else -1
			-- Left and right of the way in turn, no two at the same height, their faces to whoever comes. The street grows wider
			-- towards its end: there one shall see who is about to sneeze.
			local home = facing(way:Up(at.t + when))
				* CFrame.new(side * (47 + 10 * index), -26 + 9 * math.sin(index * 1.7), 0)
				* CFrame.Angles(0.1, -side * 0.42, side * -0.07)
			at.data.houses[index] = {
				when = when,
				side = side,
				home = home,
				house = place:Put("kaiju/house", home, { scale = SIZE_HOUSE, shadow = false }),
				roof = place:Put("kaiju/roof", home, { scale = SIZE_HOUSE, shadow = false }),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		for index, one in at.data.houses do
			local own = since - one.when
			-- They tremble before it is their turn, jump after their roof, and have it back a second later.
			local fear = if own < 0 and own > -1.2 then 0.035 * math.sin(own * 60 + index) else 0
			local up = math.clamp((own + 0.42) / 1.5, 0, 1)
			local flown = math.sin(up * math.pi) ^ 0.8
			local leap = 7 * math.max(0, math.sin(math.clamp((own + 0.2) / 0.9, 0, 1) * math.pi))
			local here = one.home
				* CFrame.new(0, 1.6 * math.sin(beat * math.pi / 2 + index) + leap, 0)
				* CFrame.Angles(0, 0, fear)
			one.house:PivotTo(here)
			one.roof:PivotTo(
				here
					* CFrame.new(
						one.side * 16 * flown,
						(13.4 * SIZE_HOUSE) + 34 * flown - leap * 0.6,
						-6 * flown
					)
					* CFrame.Angles(
						flown * 0.5,
						up * TAU * (if flown > 0 then 1 else 0),
						one.side * -0.9 * flown
					)
			)
			if once(at, "roof" .. index, own, -0.42) then
				place.Stage.Sound:Play("pop", {
					at = one.home.Position,
					volume = 0.7,
					pitch = 0.8 * 2 ^ (index / 12),
				})
				place.Stage.Fx:Burst(
					"confetti",
					one.home * CFrame.new(0, 28, 0),
					{ colour = BOARD, size = 2.6 }
				)
			end
		end
	end,
}

-- ─── The sneeze ─────────────────────────────────────────────────────────────────────

local FLOORS = 8
local SIZE_FLOOR = 2.5
local TALL = 16.4 * SIZE_FLOOR -- one floor
local CHOO = -0.62
local BABY = 5.2
-- What comes out of it: clouds of paper, and the roofs of the street. { up or down at the end, size, seconds later }
local BLAST =
	{ { 0, 6, 0 }, { 40, 5, 0.04 }, { -36, 6.5, 0.07 }, { 66, 4, 0.11 }, { 10, 7, 0.15 }, { -66, 4.5, 0.18 } }
local BLOWN = 3 -- roofs
-- Studs which the baby comes nearer before it sneezes: it is what one shall look at. Less for who flies slowly, they are near themselves.
local function closer(pace: number): number
	return math.min(60, 0.2 * pace)
end

local sneeze = {
	name = "sneeze",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 130)
		local data = at.data
		-- The way goes steeper than the lens looks: a thing on it stands high in the picture. So it stands lower while one is far away.
		data.pace, data.low = speed(way, at), facing(at.cframe).LookVector - at.cframe.LookVector
		data.home = facing(at.cframe)
		data.floors = {}
		for index = 1, FLOORS do
			data.floors[index] = place:Put(
				if index == FLOORS then "kaiju/floor_top" else "kaiju/floor",
				at.cframe,
				{ scale = SIZE_FLOOR, shadow = false }
			)
		end
		data.baby = place:Put("kaiju/bun", at.cframe, { scale = BABY, shadow = false })
		data.face = place:Put("kaiju/face_ah", at.cframe, { scale = BABY, shadow = false })
		data.arms = {}
		for side = 1, 2 do
			data.arms[side] = place:Put("kaiju/bun_arm", at.cframe, { scale = BABY, shadow = false })
		end
		data.blast, data.roofs = {}, {}
		for index, one in BLAST do
			data.blast[index] = place:Put("kaiju/puff", at.cframe * GONE, { scale = one[2], shadow = false })
		end
		for index = 1, BLOWN do
			data.roofs[index] = place:Put("kaiju/roof", at.cframe * GONE, { scale = 1.5, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		local data = at.data
		if once(at, "ah", since, -1.02) then
			shout(place, at, "AH... AH...", -14, nil, 1.5, 20, 62, 0.42)
			place.Stage.Sound:Play("whoosh", { at = at.cframe.Position, volume = 0.7, pitch = 0.6 })
		end
		local out = since - CHOO -- seconds since the sneeze
		if out > 0 and not data.out then
			data.out = true
			data.face = place:Swap(data.face, "kaiju/face_choo") or data.face
			place.Stage.Band:Hit("tom", { pitch = 0.5, gain = 1.3 })
			place.Stage.Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.7 })
			place.Stage.Camera:Kick({ fov = 5 })
			-- Spray, out to the left. The word stands beside the face, never on it.
			local mouth = data.home
				* CFrame.new(44, -34, 26 + closer(data.pace))
				* CFrame.Angles(0, 0, math.pi / 2)
			if not Moments.Calm() then
				place.Stage.Fx:Burst("splash", mouth, { colour = SPRAY, size = 9, count = 2 })
				place.Stage.Fx:Burst("splash", mouth, { colour = CREAM, size = 6 })
			end
			shout(place, at, "CHOO!", -26, GOLD, 2.4, 50, -46, 0.62)
		elseif out > 1.7 and data.out == true then
			data.out = "done"
			data.face = place:Swap(data.face, "kaiju/face_happy") or data.face
		end
		local far = math.clamp(-since - 0.35, 0, 1.2)
		local home = data.home + data.low * (0.8 * data.pace * far)

		-- The baby: draws breath, leans back, and out with it.
		local breath = soft((since + 2.2) / 1.5)
		local lean = if out < 0
			then 0.3 * breath + 0.03 * math.sin(since * 34) * breath
			else 0.3 - 0.72 * soft(out / 0.12) + 0.5 * soft((out - 0.2) / 0.4)
		-- It comes close with its nose full, and its own sneeze throws it back, out of the way of what comes next.
		local thrown = soft((out - 0.07) / 0.28)
		local close = closer(data.pace) * soft((since + 1.6) / 0.5) * (1 - thrown)
		local baby = home
			* CFrame.new(98 + 56 * thrown, -96, -26 + close)
			* CFrame.Angles(0, -0.72, 0)
			* CFrame.Angles(-lean, 0, 0)
			* CFrame.new(0, 2 * breath, 0)
		data.baby:PivotTo(baby)
		data.face:PivotTo(baby)
		for side, arm in data.arms do
			local x = if side == 1 then -1 else 1
			arm:PivotTo(
				baby
					* CFrame.new(x * 5.4 * BABY, 9.4 * BABY, 1.8 * BABY)
					* CFrame.Angles(
						if out > 0 then -0.5 else 0.2 * breath,
						0,
						-x * (0.5 + 0.9 * breath - (if out > 0 then 0.6 else 0))
					)
			)
		end

		-- The tower of rubber: each floor sits on the one below and leans a little more than that.
		local blown = if out < 0
			then -0.06 * breath * math.sin(since * 9)
			else 1.35 * soft(out / 0.2) * (1 - soft((out - 1.35) / 0.35)) + 0.24 * math.exp(
				-math.max(0, out - 1.7) * 3
			) * math.sin(math.max(0, out - 1.7) * 20)
		local each = blown / (FLOORS - 1) * 1.5
		local spot = home * CFrame.new(-6 - 64 * soft(out / 0.3) * (1 - soft((out - 1.35) / 0.35)), -168, -8)
		for index, thing in data.floors do
			local bob = 0.012 * math.sin(beat * math.pi + index * 0.6)
			thing:PivotTo(spot * CFrame.Angles(0, 0.16, 0))
			spot = spot
				* CFrame.new(0, TALL, 0)
				* CFrame.Angles(0, 0, each * (if index < 2 then 0.4 else 1) + bob)
		end

		-- The blast: clouds of paper from the mouth across the whole picture, gone before the flyer is there; roofs tumble with them.
		local mouth = Vector3.new(40, -34, 14 + closer(data.pace))
		for index, one in BLAST do
			local u = (out - one[3]) / 0.36
			local gone = u <= 0 or u >= 1
			local far = 1 - (1 - math.clamp(u, 0, 1)) ^ 2
			data.blast[index]:PivotTo(
				home
					* (
						if gone
							then GONE
							else CFrame.new(mouth:Lerp(Vector3.new(-190, one[1], 4 + index * 3), far))
								* CFrame.Angles(0, 0, index + u * 1.4)
					)
			)
		end
		for index, thing in data.roofs do
			local u = (out - 0.03 * index) / 0.42
			local gone = u <= 0 or u >= 1
			thing:PivotTo(
				home
					* (
						if gone
							then GONE
							else CFrame.new(
								Vector3.new(40, -34, -20):Lerp(Vector3.new(-230, 60 * index - 100, -50), u) -- behind the clouds
									+ Vector3.yAxis * 40 * math.sin(u * math.pi)
							) * CFrame.Angles(u * 7 + index, u * 5, u * 3)
					)
			)
		end
	end,
}

-- ─── The mask ───────────────────────────────────────────────────────────────────────

local MASK = 5
local ROAR = -1.1 -- from then on its mouth opens: a gap first, in which somebody stands; then wide enough to fly through
local LUNGE = 0.16 -- it jumps at the flyer by this share of a second and backs away again: so it is large for longer
local LOWER = 16 -- studs, while one looks into its mouth
local BURST = 140 -- studs, half of the sun of cardboard behind it: what stands before it is seen against any sky

-- Where they stand behind it, and how high they are: two beside, and the heaviest in the middle, further back, over their heads.
local STAND = { { 0, -74, -92, 136 }, { -84, -66, -48, 108 }, { 84, -66, -48, 108 } }

local mask = {
	name = "mask",
	at = 0.8, -- not later: the floor of the next world would hang between the pets and their sun
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 130)
		place:Clear(at.cframe.Position + at.cframe.LookVector * 110, 120)
		local data = at.data
		data.pace, data.low = speed(way, at), facing(at.cframe).LookVector - at.cframe.LookVector
		data.home = facing(at.cframe)
		data.suns = {}
		for side = 1, 2 do
			data.suns[side] =
				place:Put("kaiju/burst", at.cframe * GONE, { scale = BURST / 40, shadow = false })
		end
		data.head = place:Put("kaiju/mask", at.cframe, { scale = MASK, shadow = false })
		data.jaw = place:Put("kaiju/mask_jaw", at.cframe, { scale = MASK, shadow = false })
		data.pets = {}
		local mine = Moments.Pets()
		for index, spot in STAND do
			local pet = mine[index]
			local made = nil
			if pet and place.Critters then
				made = place.Critters.New({
					line = pet.line,
					kg = pet.kg,
					coat = pet.coat,
					size = spot[4],
					own = true,
					quiet = true,
					still = true,
					parent = place.Folder,
				})
				made:Place(at.cframe * GONE)
				made:Mood("excited")
				place:Own(function()
					made:Destroy()
				end)
			end
			-- Whoever has no three pets yet meets the neighbours.
			data.pets[index] = {
				spot = spot,
				pet = made,
				cloud = place:Put("kaiju/puff", at.cframe * GONE, { scale = spot[4] / 12, shadow = false }),
				thing = if made
					then nil
					else place:Put(
						({ "kaiju/cat", "kaiju/duck", "kaiju/bun" })[index],
						at.cframe * GONE,
						{
							scale = spot[4] / 21,
							shadow = false,
						}
					),
				face = if made
					then nil
					else place:Put(
						({ "kaiju/face_happy", "kaiju/face_beak", "kaiju/face_happy" })[index],
						at.cframe * GONE,
						{
							scale = spot[4] / 21,
							shadow = false,
						}
					),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		local data = at.data
		-- Who flies slowly is near for longer: for them it opens earlier.
		local slow = math.clamp(290 / data.pace, 1, 1.35)
		if once(at, "roar", since, ROAR * slow) then
			place.Stage.Band:Hit("tom", { pitch = 0.4, gain = 1.4 })
			place.Stage.Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.5 })
			place.Stage.Camera:Kick({ fov = 4 })
		end
		if once(at, "title", since, -0.75) then
			shout(place, at, "SURPRISE!", -94, GOLD, 2.1, 0, 0, 0.66)
		end
		local far = math.clamp(-since - 0.3, 0, 1.2)
		local lunge = LUNGE * data.pace * soft((since + 1.3) / 0.45) * soft(-(since + 0.2) / 0.6)
		local gap, open = soft((since - ROAR * slow) / 0.28), soft((since + 0.7 * slow) / 0.3)
		local wide = 0.6 * gap + 0.4 * open
		local up = 0.34 * gap + 0.66 * open -- the upper teeth stay in the picture: without them the lower ones are a fence
		local home = data.home
			+ data.low * (0.8 * data.pace * far)
			- data.home.LookVector * lunge
			- data.home.UpVector * (LOWER * gap * (1 - open))
		-- It shakes while it roars, as something does that is held up on sticks.
		local shake = if since > ROAR * slow and since < -0.55
			then 0.02 * math.sin(since * 47)
			else 0.015 * math.sin(beat * math.pi)
		local held = home * CFrame.Angles(0, shake, shake)
		data.head:PivotTo(held * CFrame.new(0, 26 + 78 * up, 0) * CFrame.Angles(-0.16 * up, 0, 0))
		data.jaw:PivotTo(held * CFrame.new(0, -20 - 126 * wide, 0) * CFrame.Angles(0.06 * wide, 0, 0))
		-- The sun behind it is two halves, they part like a curtain.
		local part = 200 * soft((since + 0.32) / 0.34)
		for side, half in data.suns do
			local x = if side == 1 then 1 else -1
			half:PivotTo(
				home
					* CFrame.new(x * part, 20, -122)
					* CFrame.Angles(
						0,
						0,
						0.04 * math.sin(beat * math.pi / 2) + (if side == 1 then 0 else math.pi)
					)
			)
		end
		-- Who stands behind it is only seen through the open mouth.
		local seen = since > ROAR * slow + 0.05
		for index, one in data.pets do
			local spot = one.spot
			local jump = 9 * math.abs(math.sin(beat * math.pi + index * 1.1))
			-- The one in the middle ducks when somebody comes through.
			local duck = if index == 1 then 150 * soft((since + 0.2) / 0.32) else 0 -- A neighbour has a long tail and steps back from the way with it.
			local aside = 0.6 * soft((since + 0.4) / 0.36)
			local stand = home
				* CFrame.new(spot[1] * (if one.pet then 1 else 1.3 + aside), spot[2] + jump - duck, spot[3])
				* CFrame.Angles(0, 0, 0.05 * math.sin(beat * math.pi + index))
			if one.pet then
				-- Pets look along -z, the lens is at +z.
				one.pet:Place(if seen then stand * CFrame.Angles(0, math.pi, 0) else home * GONE)
				if seen and not one.cheers then
					one.cheers = true
					one.pet:Do(if index == 1 then "wave" else "cheer", { seconds = 3 })
				end
			elseif one.thing then
				one.thing:PivotTo(if seen then stand else home * GONE)
				one.face:PivotTo(if seen then stand else home * GONE)
			end
			-- A cloud of paper under its feet, as on a stage: it does not jump along.
			one.cloud:PivotTo(
				if seen
					then home * CFrame.new(
						spot[1] * (if one.pet then 1 else 1.3 + aside),
						spot[2] - 12 - duck + 3 * math.sin(beat * math.pi / 2 + index),
						spot[3] + 38
					)
					else home * GONE
			)
		end
	end,
}

-- ─── The trains ─────────────────────────────────────────────────────────────────────

local LOOPS = 3
local SIZE_LOOP = 1.25
local ROUND = 36 * SIZE_LOOP

local trains = {
	name = "trains",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 90)
		at.data.loops = {}
		for index = 1, LOOPS do
			local when = (index - (LOOPS + 1) / 2) * 0.4
			local cframe = way:Down(at.t + when)
			local cars = {}
			for car = 1, 3 do
				cars[car] = place:Put(
					if car == 1 then "kaiju/loco" else "kaiju/wagon",
					cframe,
					{ scale = 1.5, shadow = false }
				)
			end
			at.data.loops[index] = {
				when = when,
				home = cframe,
				cars = cars,
				steam = {
					place:Put("kaiju/puff", cframe, { scale = 1.5, shadow = false }),
					place:Put("kaiju/puff", cframe, { scale = 1.1, shadow = false }),
				},
				rail = place:Put("kaiju/loop", cframe, { scale = SIZE_LOOP, shadow = false }),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if idle(since) then
			return
		end
		if once(at, "title", since, -0.6) then
			shout(place, at, "TOOT TOOT!", -30, GOLD)
			place.Stage.Sound:Play("bell", { at = at.cframe.Position, volume = 0.8, pitch = 0.8 })
		end
		for index, one in at.data.loops do
			local round = since * 4.2 * (if index % 2 == 0 then -1 else 1) + index * 2
			local ahead = if index % 2 == 0 then -1 else 1
			for car, thing in one.cars do
				-- Wheels on the rails, heads to the middle: whoever falls through sees their faces.
				local a = round - (car - 1) * 0.46 * ahead
				local radial = Vector3.new(math.cos(a), math.sin(a), 0)
				local along = Vector3.new(-math.sin(a), math.cos(a), 0) * ahead
				thing:PivotTo(
					one.home
						* CFrame.fromMatrix(radial * (ROUND - 1.4), (-radial):Cross(along), -radial, along)
				)
			end
			-- Its steam hangs behind the chimney, on the side of the lens.
			for index2, thing in one.steam do
				local a = round - (0.02 + 0.2 * index2) * ahead
				thing:PivotTo(
					one.home
						* CFrame.new(math.cos(a) * (ROUND - 12), math.sin(a) * (ROUND - 12), 13 + 5 * index2)
						* CFrame.Angles(0, 0, math.sin(since * 3 + index2))
				)
			end
		end
	end,
}

Moments.List = { roofs, sneeze, mask, trains }

return Moments
