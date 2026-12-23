--[[
	Moments of Clay Canyon, in the order in which a climb meets them. Everything follows `since` (seconds until the flyer is
	there, negative before) and is shown in twelve pictures a second. 22 studs around the way stay free.
]]

local Film = require(script.Parent.Film)

type Any = any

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
local MOUNDS = { "clay/mound_1", "clay/mound_2", "clay/mound_3" }
local hands = {
	name = "hands",
	at = 0.32,
	build = function(place: Any, _: Any, at: Any)
		at.data.hands = {
			place:Put("clay/hand", at.cframe, { shadow = false }),
			place:Put("clay/hand", at.cframe, { shadow = false }),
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
					* CFrame.new(56 + press, 2.5 * math.sin(t * 5 + index), 0)
					* CFrame.Angles(0, 0, 0.05 * math.sin(t * 4) * side)
			)
		end
	end,
}

-- He has a nose and is proud of it. Then comes a thumb.
local wall = {
	name = "face in the wall",
	at = 0.58,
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
	name = "goat",
	at = 0.84,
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

return { hands, wall, goat } :: { Any }
