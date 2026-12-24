--[[
	Moments of the Moon, in the order in which a climb meets them: the cow, the oven, the telescope, the old moons at the
	door. All of them are computed from `since` (seconds until the flyer is there, negative before). 22 studs around the way
	stay free.
]]

type Any = any

-- Level, square to the way, pointing away from the tower.
local function outside(cframe: CFrame): Vector3
	local side = cframe.LookVector:Cross(Vector3.yAxis).Unit
	return if side:Dot(cframe.Position) > 0 then side else -side
end

-- She jumped over the Moon once. Then nobody told her to stop.
local COW = 1.7
local cow = {
	name = "cow",
	at = 0.22,
	build = function(place: Any, _: Any, at: Any)
		at.data.side = outside(at.cframe)
		at.data.cow =
			place:Put("moon/cow", at.cframe * CFrame.new(0, -4000, 0), { scale = COW, shadow = false })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < -5 or since > 4 then
			return
		end
		place:Say(at, since, -1.7, "moo")
		-- From the outside to the tower: she crosses the way 1.35 s before the flyer does.
		local s = since + 1.35
		local side = at.data.side
		local function spot(t: number): Vector3
			return at.cframe.Position - side * (t * 78) + Vector3.new(0, 34 - 22 * t * t, 0)
		end
		local here, ahead = spot(s), spot(s + 0.05)
		-- Whoever comes from below would only see her belly: she leans over and shows her side.
		local look = at.cframe.LookVector
		local up = (Vector3.yAxis - look * look.Y * 0.8).Unit
		local cframe = CFrame.lookAt(here, here - (ahead - here), up)
		at.data.cow:PivotTo(cframe * CFrame.Angles(0, 0, 0.09 * math.sin(beat * math.pi)))
	end,
}

-- The hares pull tonight's moon out of the oven, and the flyer goes through it while it is still hot.
local OVEN = 1.5
local AWAY = 157 -- studs from the way to the middle of the oven
local oven = {
	name = "oven",
	at = 0.5,
	build = function(place: Any, _: Any, at: Any)
		local out = outside(at.cframe)
		local hub = at.cframe.Position + out * AWAY
		place:Clear(hub, 130)
		local data = at.data
		-- Its front (+z) looks at the way, and down it: at whoever comes.
		local look = at.cframe.LookVector
		data.oven =
			CFrame.lookAt(hub, hub + out * 0.7 + Vector3.new(look.X, look.Y * 0.35, look.Z).Unit * 0.7)
		data.out = out
		place:Put(
			"moon/oven",
			data.oven,
			{ scale = OVEN, shadow = false, live = { breathe = 0.02, period = 2 } }
		)
		-- The moon stands square to the way, its thick side to the oven.
		local across = -out
		data.moon = CFrame.fromMatrix(at.cframe.Position, across, look:Cross(across).Unit, look)
		data.thing = place:Put("moon/fresh", data.moon, { shadow = false })
		data.level = CFrame.lookAt(at.cframe.Position, at.cframe.Position + out) * CFrame.new(0, -52, -48)
		data.peel = place:Put("moon/peel", data.level, { shadow = false })
		data.baker = place:Put("moon/baker", data.level, { scale = 3.2, shadow = false })
		data.flour = {}
		for index = 1, 3 do
			data.flour[index] =
				place:Put("moon/flour", data.oven * CFrame.new(20, 130, -27), { shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < -9 or since > 6 then
			return
		end
		place:Say(at, since, -2.1, "ding")
		place:Say(at, since, -0.3, "sizzle")
		local data = at.data
		-- Out within a second, a little too far, and back.
		local u = math.clamp((since + 2.1) / 1.4, 0, 1)
		local share = 1 - (1 - u) ^ 3 * math.cos(u * 4)
		local shift = data.out * (118 * (1 - share))
		data.thing:PivotTo(data.moon + shift)
		data.peel:PivotTo(data.level + shift)
		local hop = math.abs(math.sin(beat * math.pi)) * 3
		data.baker:PivotTo(data.level * CFrame.new(0, 2 + hop, -32) + shift)
		for index, puff in data.flour do
			local t = (beat / 8 + index / 3) % 1
			puff:PivotTo(
				data.oven
					* CFrame.new(20 + 16 * math.sin(t * 5 + index), 126 + 70 * t, -27)
					* CFrame.Angles(0, t * 3, 0)
			)
		end
	end,
}

-- The telescope that looks back at the ranch. Its owner sees something very big and very near.
local scope = {
	name = "telescope",
	at = 0.79,
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		place:Clear(at.cframe.Position, 90)
		place:Put("moon/scope", at.cframe * CFrame.Angles(0, math.pi, 0), { shadow = false })
		local out = outside(at.cframe)
		local eyepiece = (at.cframe * CFrame.new(0, 0, -150)).Position
		data.at = eyepiece + out * 48 - Vector3.new(0, 26, 0)
		data.out = out
		place:Clear(data.at, 60)
		data.gazer = place:Put("moon/hare", CFrame.new(data.at), { scale = 7, shadow = false })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < -9 or since > 6 then
			return
		end
		place:Say(at, since, -1.8, "creak", { pitch = 0.8 })
		place:Say(at, since, -0.7, "surprised", { pitch = 0.8 })
		local data = at.data
		local seen = since > -0.75
		if seen ~= data.seen then
			data.seen = seen
			data.gazer = place:Swap(data.gazer, if seen then "moon/gazer_oh" else "moon/hare")
		end
		local fright = math.clamp(since + 0.75, 0, 1.2)
		local at2 = data.at
			+ data.out * 40 * fright
			+ Vector3.new(0, 60 * fright * (1.4 - fright) + math.sin(beat * math.pi) * 0.8, 0)
		-- Looks at the eyepiece, bent down to it.
		data.gazer:PivotTo(
			CFrame.lookAt(at2, at2 + data.out) * CFrame.Angles(if seen then -0.12 else 0.16, 0, 0)
		)
	end,
}

-- Behind the telescope the sky was empty, and the old moons sleep where it is quiet: five in a wreath around the way out.
-- One after another they open their eyes, turn to whoever leaves, and nod them through.
local GUARDS = {
	{ 0.62, 84, nil },
	{ 0.5, 74, Color3.fromRGB(176, 214, 255) },
	{ 0.72, 90, Color3.fromRGB(255, 190, 214) },
	{ 0.44, 72, nil },
	{ 0.56, 80, Color3.fromRGB(190, 178, 255) },
}
local door = {
	name = "door",
	at = 0.93,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 120)
		at.data.moons = {}
		for index, row in GUARDS do
			local angle = (index + 0.3) / #GUARDS * 2 * math.pi
			-- Not all in one plane: one flies into a wreath, not through a hoop.
			local home =
				Vector3.new(math.cos(angle) * row[2], math.sin(angle) * row[2], -34 + index * 13 % 40)
			at.data.moons[index] = {
				home = home,
				wakes = -1.75 + index * 0.24,
				thing = place:Put("moon/old_nap", at.cframe * CFrame.new(home), {
					scale = row[1],
					colour = row[3],
					shadow = false,
				}),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < -9 or since > 5 then
			return
		end
		local eye = place:Eye()
		for index, moon in at.data.moons do
			place:Say(at, since, moon.wakes, "ding", { pitch = 0.8 + 0.12 * index, volume = 0.5 })
			local awake = since > moon.wakes
			if awake ~= moon.awake then
				moon.awake = awake
				moon.thing = place:Swap(moon.thing, if awake then "moon/old_wake" else "moon/old_nap")
			end
			-- Asleep they breathe; awake they look at the flyer, come a little nearer and nod on the beat.
			local open = math.clamp((since - moon.wakes) / 0.35, 0, 1)
			open = 1 - (1 - open) ^ 3
			local sway = beat / 8 * 2 * math.pi + index
			local home = moon.home * Vector3.new(1 - 0.08 * open, 1 - 0.08 * open, 1)
			local spot = (at.cframe * CFrame.new(home + Vector3.new(0, 2.5 * math.sin(sway), 0))).Position
			local away = eye - spot
			local look = if away.Magnitude > 1
				then CFrame.lookAt(spot, spot - away, at.cframe.UpVector)
				else at.cframe
			local nod = math.abs(math.sin((beat + index * 0.5) * math.pi)) * 0.16 * open
			moon.thing:PivotTo(
				look * CFrame.Angles(0.12 * (1 - open) + nod, 0, (0.3 - 0.3 * open) * math.sin(sway * 0.5))
			)
		end
	end,
}

return { cow, oven, scope, door } :: { Any }
