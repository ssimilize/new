--[[
	The second plays of the three acts (Moments.luau): the people of the lagoon in a new part. Nothing here has a recipe of
	its own. `since` = seconds until the flyer is there, negative before; 22 studs around the way stay free.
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

-- Level, at a spot of the picture, looking at whoever comes.
local function beside(at: Any, side: number, up: number, ahead: number): CFrame
	local lens = view(at)
	local spot = (lens * CFrame.new(side, up, -ahead)).Position
	return CFrame.lookAt(spot, spot + lens.LookVector * Vector3.new(1, 0, 1))
end

-- ─── Cow bomb ───────────────────────────────────────────────────────────────────────

-- A cow with a swimming ring stands on the highest plate, bends her knees twice, and goes. She passes the flyer on her way
-- down, very pleased. Three bears hold their breath, then they cheer.
local cow = {
	name = "cow",
	at = 0.3,
	build = function(place: Any, _: Any, at: Any)
		local board = beside(at, -88, -34, 24)
		at.data.board = board
		place:Clear(board.Position, 80)
		at.data.plate = place:Put("jelly/plate", board, { scale = 0.72, shadow = false })
		at.data.cow = place:Put("jelly/cow", board, { scale = 1.05, shadow = false })
		at.data.bears = {}
		for index = 1, 3 do
			at.data.bears[index] = place:Put("jelly/gummy", board, {
				scale = 0.5,
				colour = Color3.fromHSV(index / 3, 0.62, 1),
				shadow = false,
			})
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -9 then
			return
		end
		local d = at.data
		local air = since + 0.95 -- seconds since she jumped
		local swing = if air < 0
			then math.abs(math.sin(beat * math.pi))
			else math.exp(-air * 2) * math.cos(air * 12)
		d.plate:PivotTo(d.board * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, -0.05 * swing))
		if once(at, "jump", since, -0.95) then
			place.Stage.Sound:Play("bounce", { at = d.board.Position })
		end
		if once(at, "past", since, -0.2) then
			place.Stage.Sound:Play("whoosh", { at = at.cframe.Position })
			for index, bear in d.bears do
				d.bears[index] = place:Swap(bear, "jelly/gummy_glad")
			end
		end
		if once(at, "splash", since, 0.6) then
			place.Stage.Sound:Play("splash", { volume = 0.8 })
			place.Stage.Fx:Burst("bubbles", (at.cframe * CFrame.new(0, -20, -60)).Position, { size = 5 })
		end
		local ledge = d.board * CFrame.new(20, 33, 8)
		if air < 0 then
			d.cow:PivotTo(ledge * CFrame.new(0, 7 * swing, 0) * CFrame.Angles(0, 0.35, -0.04 * swing))
		else
			-- Up, over, and down on the near side of the way: 60 studs beside it when she meets the flyer.
			local meet = (view(at) * CFrame.new(-66, -16, 14)).Position
			local p = math.min(air / 0.95, 2.6)
			local flat = ledge.Position:Lerp(meet, math.min(p, 1.4))
			local spot = flat + Vector3.yAxis * (190 * p * (1 - p))
			d.cow:PivotTo(
				CFrame.new(spot)
					-- She turns her face to the lens, which looks up at 52 degrees.
					* (d.board - d.board.Position)
					* CFrame.Angles(math.rad(48) * soft(p * 2), 0.25, 0)
					* CFrame.Angles(0, 0, -TAU * soft(p))
			)
		end
		for index, bear in d.bears do
			local hop = if since > -0.2 then 9 * math.abs(math.sin((beat + index / 3) * math.pi)) else 0
			local a = (index - 2) * 0.55 - 0.7
			bear:PivotTo(
				d.board
					* CFrame.new(math.sin(a) * 34, 20 + hop, math.cos(a) * 18 - 14)
					* CFrame.Angles(0, 0.4, 0.08 * math.sin(beat * math.pi / 2 + index))
			)
		end
	end,
}

-- ─── The juggler ────────────────────────────────────────────────────────────────────

-- An octopus as big as a house keeps seven things in the air, right around the way: one comes down on every beat and is a
-- note. Then somebody flies through the middle of it.
local TUNE = { 0, 4, 7, 12, 9, 7, 4 }
local THROWN = {
	{ "jelly/cherry", 2.6 },
	{ "jelly/duck", 0.75 },
	{ "jelly/gummy", 0.44 },
	{ "jelly/lolly", 1.5 },
	{ "jelly/fish", 0.8 },
	{ "jelly/medusa", 1.5 },
	{ "jelly/sock", 0.6 },
}
local juggler = {
	name = "juggler",
	at = 0.5,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 96)
		at.data.octo = place:Put("jelly/octo", at.cframe, { scale = 1.35, shadow = false })
		at.data.thrown = {}
		for index, row in THROWN do
			at.data.thrown[index] = place:Put(row[1], at.cframe, {
				scale = row[2],
				colour = if row[1] == "jelly/gummy" then Color3.fromRGB(255, 170, 70) else nil,
				shadow = false,
			})
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -9 then
			return
		end
		local d = at.data
		local count = #THROWN
		local lost = math.max(0, since + 0.35)
		-- Whoever comes down on this beat.
		local whole = math.floor(beat)
		if d.beat and whole ~= d.beat and lost == 0 and since > -4 then
			place.Stage.Sound:Note(TUNE[whole % count + 1], { volume = 0.6, grid = 0.25 })
		end
		d.beat = whole
		if once(at, "lost", since, -0.35) then
			place.Stage.Sound:Play("wobble", { at = at.cframe.Position })
		end
		for index, thing in d.thrown do
			-- 0 = in the hands, at the bottom; up on the left, down on the right, slower at the top.
			local round = (beat - index) / count % 1
			local a = round * TAU
			local x, y = -47 * math.sin(a), -48 * math.cos(a) + 5 * (1 - math.cos(a))
			local out = Vector3.new(x, y, 0).Unit
			local spin = beat * (0.6 + index % 3 * 0.35)
			thing:PivotTo(
				at.cframe
					* CFrame.new(Vector3.new(x, y, 0) + out * 95 * lost)
					* CFrame.Angles(0, 0.5 * math.sin(spin), 0)
					* CFrame.Angles(0, 0, 0.7 * math.sin(spin * 1.3) + lost * 7)
			)
		end
		-- It bobs under every catch; when all is lost it jumps out of its cup of tea.
		local catch = (1 - beat % 1) ^ 2
		local hop = 26 * math.sin(math.clamp(lost / 0.7, 0, 1) * math.pi)
		d.octo:PivotTo(
			at.cframe
				* CFrame.new(3 * math.sin(beat * math.pi), -124 - 4 * catch + hop * 0.4, -14)
				* CFrame.Angles(-0.25, 0, 0.06 * math.sin(beat * math.pi))
		)
	end,
}

-- ─── Synchronised swimming ──────────────────────────────────────────────────────────

-- Five young whales in a ring open and close like a flower and roll over, all on the same beat. The sixth is a cow with a
-- swimming ring. She does everything too, half a beat later and the other way round.
local TEAM, COW = 6, 6
local swimmers = {
	name = "swimmers",
	at = 0.8,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 98)
		at.data.team = {}
		for index = 1, TEAM do
			at.data.team[index] = if index == COW
				then place:Put("jelly/cow", at.cframe, { scale = 0.8, shadow = false })
				else place:Put("jelly/calf", at.cframe, { scale = 0.6, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -9 then
			return
		end
		if once(at, "bow", since, -0.5) then
			place.Stage.Sound:Play("cheer", { at = at.cframe.Position })
			place.Stage.Fx:Burst("bubbles", at.cframe.Position, { size = 5 })
		end
		-- For him they open as wide as they can.
		local wide = soft((since + 0.9) / 0.5)
		for index, one in at.data.team do
			local cow_ = index == COW
			local b = if cow_ then beat - 0.5 else beat
			local bar = b / 4 % 1 -- open, roll, close, roll
			local open = soft(math.sin(b / 2 * math.pi) * 0.5 + 0.5)
			-- A whole turn around itself in the second half of every bar.
			local roll = TAU * soft((bar - 0.5) * 2.6) * (if cow_ then -1 else 1)
			local a = index / TEAM * TAU - beat / 16 * TAU
			local far = 54 + 13 * open + 26 * wide
			one:PivotTo(
				at.cframe
					* CFrame.Angles(0, 0, a)
					* CFrame.new(0, far, 0)
					* CFrame.Angles(-0.35 + 0.5 * open, 0, 0)
					* CFrame.Angles(0, roll, 0)
			)
		end
	end,
}

return { cow = cow, juggler = juggler, swimmers = swimmers }
