--[[
	Idol: the singer on top of the tower. She turns to whoever flies, sings on the beat, and every hundred metres she sings how
	high they are. When a row of rings breaks, she lets her head hang for a moment, and the whole city says "ooooh".
]]

type Any = any

local Idol = {}

Idol.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end
Idol.Metres = function(_: number): number? -- studs -> metres; init.luau
	return nil
end

local EVERY = 100 -- metres from one sung number to the next
local GOLD = Color3.fromRGB(255, 226, 90)

function Idol.Build(place: Any, cframe: CFrame, scale: number)
	local data = place.Data
	data.idol = {
		home = cframe,
		scale = scale,
		face = 0,
		sad = 0,
		glad = 0,
		parts = {},
	}
	for _, name in { "body", "head", "hair", "arm", "arm_left" } do
		data.idol.parts[name] =
			place:Put("neon/idol_" .. name, cframe, { scale = scale, shadow = false, stay = true })
	end
	Idol.Pose(place, 0, 0)
	place:Own(function()
		data.idol = nil
	end)
end

function Idol.Pose(place: Any, beat: number, dt: number)
	local idol = place.Data.idol
	if not idol then
		return
	end
	local home, s = idol.home, idol.scale
	if idol.guest then
		-- She flies with somebody: from her tower to the side of the way (Moments).
		home = home:Lerp(idol.guest, idol.share)
	end
	-- Towards the one who watches.
	local eye = place:Eye()
	local to = home:PointToObjectSpace(eye)
	local want = math.atan2(to.X, to.Z)
	local off = (want - idol.face + math.pi) % (2 * math.pi) - math.pi
	idol.face += off * math.min(1, dt * 3)
	idol.sad = math.max(0, idol.sad - dt * 0.7)
	idol.glad = math.max(0, idol.glad - dt * 2.5)
	local wave = beat * math.pi
	local hop = (math.abs(math.sin(wave)) * 2.6 + math.sin(idol.glad * math.pi) * 9) * s
	local sway = math.sin(wave) * 0.05
	local body = home * CFrame.Angles(0, idol.face, 0) * CFrame.new(0, hop, 0) * CFrame.Angles(0, 0, sway)
	-- The head looks up to the flyer or down, half as far as it would have to.
	local far = math.sqrt(to.X * to.X + to.Z * to.Z)
	local up = math.clamp(math.atan2(to.Y - 75 * s, math.max(far, 1)), -0.6, 0.55) * 0.7
	local low = math.min(idol.sad, 1) * 0.45
	local head = body * CFrame.new(0, 48 * s, 0) * CFrame.Angles(-up + low, 0, -sway * 1.8)
	idol.now = body
	idol.parts.body:PivotTo(body)
	idol.parts.head:PivotTo(head)
	idol.parts.hair:PivotTo(
		head
			* CFrame.new(0, 30 * s, 0)
			* CFrame.Angles(0, 0, math.sin(wave - 0.9) * 0.06)
			* CFrame.new(0, -30 * s, 0)
	)
	idol.parts.arm:PivotTo(
		body * CFrame.new(10.5 * s, 45 * s, 0) * CFrame.Angles(0, 0, math.sin(wave) * 0.2 - low * 2 + 0.1)
	)
	idol.parts.arm_left:PivotTo(
		body * CFrame.new(-10.5 * s, 45 * s, 0) * CFrame.Angles(math.sin(wave * 2) * 0.08, 0, 0)
	)
end

function Idol.Step(place: Any, beat: number, dt: number)
	local idol = place.Data.idol
	if not idol then
		return
	end
	Idol.Pose(place, beat, dt)
	local y = place:Eye().Y
	if place.Still or y < place.Floor or y > place.Top then
		idol.sung = nil
		return
	end
	local metres = Idol.Metres(y)
	if not metres then
		return
	end
	local step = math.floor(metres / EVERY)
	idol.wait = math.max(0, (idol.wait or 0) - dt)
	if idol.sung and step > idol.sung and idol.wait == 0 then
		idol.wait = 1.1 -- one number at a time, however fast they fly
		local words = string.format("%d!", step * EVERY)
		place.Stage.Fx:Pop(
			words,
			(idol.now or idol.home) * CFrame.new(0, 128 * idol.scale, 0),
			{ colour = GOLD, size = 2.6, life = 1.2 }
		)
		place.Stage.Sound:Note(step % 8, { volume = 0.7, grid = 0.25 })
	end
	idol.sung = step
end

-- Where a moment wants her; share 0 = on her tower, 1 = there.
function Idol.Lend(place: Any, cframe: CFrame?, share: number)
	local idol = place.Data.idol
	if idol then
		idol.guest, idol.share = if share > 0 then cframe else nil, share
	end
end

-- A ring was hit: she jumps.
function Idol.Cheer(place: Any)
	local idol = place.Data.idol
	if idol then
		idol.glad = 1
	end
end

-- The row of rings is broken.
function Idol.Sigh(place: Any)
	local idol = place.Data.idol
	if idol then
		idol.sad = 1.6
		place.Stage.Fx:Pop(
			Idol.Say("OOOOH..."),
			idol.home * CFrame.new(0, 128 * idol.scale, 0),
			{ colour = Color3.fromRGB(150, 220, 255), size = 1.8, life = 1.2 }
		)
	end
end

return Idol
