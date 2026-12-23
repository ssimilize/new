--[[
	The second plays of the three acts (Moments.luau): the same animals and flowers as on the ground, in a new part. Nothing
	here has a recipe of its own. `since` = seconds until the flyer is there, negative before; 22 studs around the way stay free.
]]

type Any = any

local TAU = 2 * math.pi

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- True once, when `since` has come to `when`. Going back in time (a new way) arms it again.
local function once(at: Any, name: string, since: number, when: number): boolean
	local was = at.data[name]
	at.data[name] = since
	return was ~= nil and was < when and since >= when and since < when + 0.5
end

-- The picture as the lens has it: it never looks up steeper than 52 degrees, the way often climbs steeper than that. +z
-- comes towards the lens.
local STEEP = math.rad(52)
local function view(at: Any): CFrame
	local look, spot = at.cframe.LookVector, at.cframe.Position
	local flat = Vector3.new(look.X, 0, look.Z).Unit
	local pitch = math.min(math.asin(look.Y), STEEP)
	return CFrame.lookAt(spot, spot + flat * math.cos(pitch) + Vector3.yAxis * math.sin(pitch))
end

-- ─── Counting sheep ─────────────────────────────────────────────────────────────────

-- They jump from cloud to cloud over the way, one on every beat, and float home below on their backs. The fourth is a snail.
-- Then they see who comes, hang in the air for a moment, as one does, and fall.
local SHEEP, SNAIL = 7, 4
local LEAP = 92 -- from the way to either cloud
local sheep = {
	name = "sheep",
	at = 0.27,
	build = function(place: Any, _: Any, at: Any)
		at.data.view = view(at)
		at.data.flock = {}
		for index = 1, SHEEP do
			at.data.flock[index] = if index == SNAIL
				then place:Put("toon/snail", at.cframe, { scale = 2.6, shadow = false })
				else place:Put("toon/sheep", at.cframe, { scale = 4, shadow = false })
		end
		at.data.clouds = {}
		for index = 1, 2 do
			at.data.clouds[index] = place:Put("toon/puffy", at.cframe, { scale = 1.25, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -9 then
			return
		end
		local d = at.data
		if since < -0.85 or not d.stop then
			d.stop = beat
		end
		if once(at, "seen", since, -0.85) then
			place.Stage.Sound:Play("squeak", { at = at.cframe.Position })
		end
		local fall = math.max(0, since + 0.4)
		for index, thing in d.flock do
			local round = (d.stop + index) / SHEEP % 1
			local cframe
			if round < 0.5 then
				local p = round * 2
				local x = -LEAP + 2 * LEAP * p
				-- In profile; when he comes everybody looks at him.
				local turn = if since > -0.85 then 0.15 else 1.05
				cframe = CFrame.new(x, -8 + 296 * p * (1 - p), 0)
					* CFrame.Angles(0.45, 0, 0) -- seen a little from above, not from below
					* CFrame.Angles(0, turn, 0)
					* CFrame.Angles(if since > -0.85 then 0 else 0.9 * (p - 0.5), 0, 0)
			else
				local p = round * 2 - 1
				cframe = CFrame.new(LEAP - 2 * LEAP * p, -8 - 70 * math.sin(p * math.pi), 0)
					* CFrame.Angles(
						0,
						0.3 * math.sin(d.stop + index),
						math.pi * soft(math.sin(p * math.pi) * 2)
					)
			end
			if fall > 0 then
				local out = Vector3.new(cframe.X, cframe.Y, 0).Unit
				cframe = CFrame.new(out * 60 * fall + Vector3.new(0, 0, 150 * fall * fall))
					* cframe
					* CFrame.Angles(fall * (3 + index % 3), 0, fall * (index % 2 * 4 - 2))
			end
			thing:PivotTo(d.view * cframe)
		end
		for index, cloud in d.clouds do
			local side = index * 2 - 3
			-- It gives way whenever somebody lands or jumps.
			local dip = 5 * (1 - beat % 1) ^ 2
			cloud:PivotTo(
				d.view * CFrame.new(side * (LEAP + 4), -26 - dip, 4) * CFrame.Angles(0, -side * 0.2, 0)
			)
		end
	end,
}

-- ─── The train that chases itself ───────────────────────────────────────────────────

-- An engine runs in a ring after its own last wagon, faster and faster. When the flyer comes it has it.
local WAGONS = 4
local WHEEL = 38 -- radius of the ring, at the wheels
local train = {
	name = "train",
	at = 0.5,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 78)
		at.data.view = view(at)
		at.data.engine = place:Put("toon/engine", at.cframe, { scale = 1.5, shadow = false })
		at.data.wagons, at.data.ducks = {}, {}
		for index = 1, WAGONS do
			at.data.wagons[index] = place:Put("toon/wagon", at.cframe, { scale = 1.9, shadow = false })
			at.data.ducks[index] = place:Put(
				if index == WAGONS then "toon/sheep" else "toon/duck",
				at.cframe,
				{ scale = if index == WAGONS then 2 else 3, shadow = false }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number, dt: number?)
		local _ = dt
		if since > 3 or since < -9 then
			return
		end
		local d = at.data
		-- It hurries in the last three seconds: half a round more.
		local hurry = soft((since + 3.2) / 2.8)
		local lead = -beat / 8 * TAU - hurry * math.pi
		local got = math.max(0, since + 0.45)
		if once(at, "whistle", since, -2.2) then
			place.Stage.Sound:Play("whoosh", { at = at.cframe.Position })
		end
		if once(at, "got", since, -0.45) then
			place.Stage.Sound:Play("squeak", { at = at.cframe.Position })
			place.Stage.Fx:Burst("stars", (at.cframe * CFrame.new(0, WHEEL + 14, 0)).Position, { size = 4 })
			place.Stage.Fx:Burst("poof", (at.cframe * CFrame.new(0, -WHEEL - 14, 0)).Position, { size = 4 })
		end
		-- a: where on the ring; up points outwards, the nose along the ring.
		local function spot(a: number, high: number, turn: number): CFrame
			return d.view
				* CFrame.Angles(0, 0, a)
				* CFrame.new(0, WHEEL + high + 70 * got, 0)
				* CFrame.Angles(0.6, 0, 0) -- one sees who sits in it
				* CFrame.Angles(0, turn, 0)
		end
		d.engine:PivotTo(spot(lead, 1.5 * math.abs(math.sin(beat * TAU)), math.pi / 2 - 0.25))
		for index, wagon in d.wagons do
			-- The gap before its nose closes from 60 degrees to nothing.
			local a = lead + index * (0.93 + 0.27 * hurry) + 0.12
			local hop = 2 * math.abs(math.sin((beat + index * 0.25) * math.pi))
			wagon:PivotTo(spot(a, hop, math.pi / 2))
			-- Whoever sits in it looks at the flyer, and flies out when it bangs.
			d.ducks[index]:PivotTo(
				spot(a, hop + 5 + 60 * got, 0.2 * math.sin(beat + index))
					* CFrame.Angles(got * 6, 0, 0.12 * math.sin(beat * math.pi + index) + got * 3)
			)
		end
	end,
}

-- ─── The door of sunflowers ─────────────────────────────────────────────────────────

-- Six giants sleep with their heads together, right in the way. They wake up at the last moment, and look after him.
local FLOWERS = 6
local TALL = 60 -- from the foot to the middle of the head
local sunflowers = {
	name = "sunflowers",
	at = 0.76,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 90)
		at.data.flowers, at.data.feet = {}, {}
		for index = 1, FLOWERS do
			at.data.flowers[index] = place:Put("toon/sunflower", at.cframe, { scale = 2.9, shadow = false })
			at.data.feet[index] = place:Put("toon/puffy", at.cframe, { scale = 0.9, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -9 then
			return
		end
		local d = at.data
		if once(at, "wake", since, -1.25) then
			place.Stage.Sound:Play("yawn", { at = at.cframe.Position })
			place.Stage.Fx:Burst("petals", at.cframe.Position, { size = 5 })
		end
		for index, flower in d.flowers do
			-- One after another, all of them within half a second.
			local wide = soft((since + 1.3 - index * 0.04) / 0.45)
			local spring = math.exp(-math.max(0, since + 0.85) * 4)
				* math.sin(math.max(0, since + 0.85) * 18)
				* 6
			local nod = (1 - wide) * math.sin(beat * math.pi / 2 + index)
			local far = 25 + 55 * wide + spring * wide + 1.5 * nod
			local frame = at.cframe
				* CFrame.Angles(0, 0, index / FLOWERS * TAU + 0.05 * math.sin(beat * math.pi / 4))
			-- Asleep they hang their heads; awake they turn with him, as they do with the sun.
			local after = math.pi * soft((since + 0.12) / 0.4)
			flower:PivotTo(
				frame
					* CFrame.new(0, far + TALL, -3 * (index % 2))
					* CFrame.Angles(0, after, math.pi + 0.06 * nod)
					* CFrame.Angles(0.1 * (1 - wide), 0, 0)
			)
			d.feet[index]:PivotTo(frame * CFrame.new(0, far + TALL + 4, 4) * CFrame.Angles(0, 0, math.pi))
		end
	end,
}

return { sheep = sheep, train = train, sunflowers = sunflowers }
