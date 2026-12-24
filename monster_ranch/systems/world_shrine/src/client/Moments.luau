--[[
	Moments of Blossom Shrine. Three on the way up, one on the way down; everything follows the course clock (`since` =
	seconds until the flyer is there, negative before). 22 studs around the way stay free. In the frame of the way: x away
	from the tower, y up in the picture, -z ahead.

		gates (0.24)   red gates in a row swing onto the way, one after the other, each with its own drum
		drum  (0.53)   a drum as high as a house, four raccoons beat it; the flyer goes through its skin. BOOM!
		fox   (0.84)   behind it the fox as long as a train: she flies ahead before a golden moon, a ring of fur with nine
		               tails, and looks back; the moon opens like a paper door, and one goes through her
		paws  (dive)   blossoms as large as sails; whoever comes near sees that they are paws of kittens
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)
local Ribbon = require(game:GetService("ReplicatedStorage").Systems.WorldShrine.Ribbon)

type Any = any

local TAU = 2 * math.pi

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local BLOSSOM = Color3.fromRGB(255, 158, 196)
local GOLD = Color3.fromRGB(255, 210, 90)
local PAPER = Color3.fromRGB(255, 244, 224)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Comes in, goes a little too far, comes back.
local function snap(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 + 2.2 * (x - 1) ^ 3 + 1.2 * (x - 1) ^ 2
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
	far: number?
)
	place.Stage.Fx:Pop(
		Moments.Say(words),
		facing(at.cframe) * CFrame.new(0, up, -(far or 0)),
		{ colour = colour or PAPER, size = size or 1.15, life = 1 }
	)
end

local function idle(since: number): boolean
	return since > 3.5 or since < -8
end

-- ─── The gates ──────────────────────────────────────────────────────────────────────

local GATES, APART = 7, 34 -- studs from one to the next
local SIZE_GATE = 1.5
local FOOT = 27 * SIZE_GATE -- the flyer goes through this high over its foot, the lens a little higher
-- A drum for each, up a scale that a child can sing.
local SCALE = { 0, 2, 4, 7, 9, 12, 14 }

local gates = {
	name = "gates",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 120)
		at.data.gates = {}
		-- Studs a second here: they stand evenly, however fast somebody comes.
		local speed = (way:Up(at.t + 0.1).Position - way:Up(at.t - 0.1).Position).Magnitude / 0.2
		for index = 1, GATES do
			local when = (index - (GATES + 1) / 2) * APART / speed
			local home = facing(way:Up(at.t + when)) * CFrame.new(0, -FOOT, 0)
			at.data.gates[index] = {
				when = when,
				home = home,
				thing = place:Put("shrine/gate", home, { scale = SIZE_GATE, shadow = false }),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		for index, gate in at.data.gates do
			-- It swings up from below like a door, before its turn, and nods when somebody has gone through.
			local own = since - gate.when
			local here = snap((own + 1.6) / 0.4)
			local nod = if own > 0 then 0.14 * math.exp(-own * 5) * math.sin(own * 26) else 0
			gate.thing:PivotTo(
				gate.home
					* CFrame.new(0, -90 * (1 - here), 0)
					* CFrame.Angles(-1.5 * (1 - here) + nod, 0, 0.012 * math.sin(beat * 2 + index))
			)
			if once(at, "drum" .. index, own, 0) then
				place.Stage.Band:Hit("tom", { pitch = 2 ^ ((SCALE[index] - 7) / 12), gain = 1 })
				for side = -1, 1, 2 do
					place.Stage.Fx:Burst("petals", gate.home * CFrame.new(side * 36, 60, 0), {
						colour = BLOSSOM,
						size = 2.4,
					})
				end
			end
		end
	end,
}

-- ─── The drum ───────────────────────────────────────────────────────────────────────

local DRUM = 15 -- times drum_small: its skin is 73 across, 45 from one to the other
local OPEN = 36 -- so many studs before its middle the skin tears: it must be open before the lens is there

local drum = {
	name = "drum",
	at = 0.53,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 110)
		local data = at.data
		local speed = (way:Up(at.t + 0.1).Position - way:Up(at.t - 0.1).Position).Magnitude / 0.2
		data.skin = math.clamp(OPEN / speed, 0.08, 0.4)
		data.home = facing(at.cframe) * CFrame.new(0, 5, 0)
		-- The way goes steeper than the lens looks: a thing on it stands at the upper edge of the picture. So the drum hangs
		-- lower while somebody is far away, in the middle, and rises to meet them.
		data.speed, data.low = speed, facing(at.cframe).LookVector - at.cframe.LookVector
		data.whole = place:Put("shrine/drum_small", at.cframe, { scale = DRUM, shadow = false })
		data.torn = place:Put("shrine/drum_torn", CFrame.new(0, 0, 40000), {
			scale = DRUM,
			shadow = false,
		})
		data.band = {}
		for index = 1, 4 do
			data.band[index] = {
				-- Two on each side of it, on nothing at all, sticks up.
				side = if index <= 2 then -1 else 1,
				low = index % 2 == 0,
				thing = place:Put(
					if index % 3 == 1 then "shrine/drummer" else "shrine/foxlet",
					at.cframe,
					{ scale = if index % 3 == 1 then 3 else 2.7, shadow = false }
				),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		local data = at.data
		for index = 1, 4 do
			-- They roll faster and faster.
			local when = -1.4 + 1.24 * (1 - (1 - index / 5) ^ 1.6)
			if once(at, "roll" .. index, since, when) then
				place.Stage.Band:Hit("tom", { pitch = 0.62 + 0.05 * index, gain = 0.8 })
			end
		end
		local through = since > -data.skin
		if through and not data.through then
			data.through = true
			place.Stage.Band:Hit("tom", { pitch = 0.42, gain = 1.4 })
			place.Stage.Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.6 })
			place.Stage.Camera:Kick({ fov = 5 })
			local fx = place.Stage.Fx
			fx:Burst("petals", data.home * CFrame.new(0, 0, 18), { colour = BLOSSOM, size = 6 })
			fx:Burst("confetti", data.home * CFrame.new(0, 0, 10), { colour = PAPER, size = 3 })
			-- Behind it and below the middle: over it stands the name of the world.
			shout(place, at, "BOOM!", -20, GOLD, 2.2, 60)
		end
		local shake = if through then math.exp(-(since + data.skin) * 4) * math.sin(since * 40) * 0.06 else 0
		local sway = CFrame.Angles(shake, shake, 0.03 * math.sin(beat * math.pi / 2))
		local gone = CFrame.new(0, 0, 40000)
		local home = data.home + data.low * (0.9 * data.speed * math.clamp(-data.skin - since, 0, 0.7))
		data.whole:PivotTo(if through then home * gone else home * sway)
		data.torn:PivotTo(if through then home * sway else home * gone)
		for index, one in data.band do
			-- They jump in turn; when it bursts, all of them fly up.
			local jump = 5 * math.abs(math.sin(beat * math.pi + index * math.pi / 2))
			if through then
				local up = since + data.skin
				jump = math.max(0, 70 * up - 60 * up * up)
			end
			one.thing:PivotTo(
				home
					* CFrame.new(
						one.side * (if one.low then 46 else 50),
						(if one.low then -40 else -8) + jump,
						14
					)
					* CFrame.Angles(
						0.2,
						-one.side * 0.5 + (if through then since * 5 else 0),
						one.side * -0.12
					)
			)
		end
	end,
}

-- ─── The fox ────────────────────────────────────────────────────────────────────────

local SIZE = 1.4
local ROUND = 54 -- from the way to the middle of her body
-- How far before the flyer she is, second by second: she comes, flies ahead of them and looks back, then lets them through.
local AHEAD = {
	{ -2.4, 520 },
	{ -1.4, 190 },
	{ -1, 132 },
	{ -0.6, 110 },
	{ -0.3, 86 },
	{ 0, 0 },
	{ 0.3, -90 },
	{ 1.2, -420 },
}

local MOON = 9.6 -- times ten studs
local OPENS = -0.5 -- from then on the moon stays where it is and opens

local function ahead(since: number): number
	for index = 2, #AHEAD do
		local a, b = AHEAD[index - 1], AHEAD[index]
		if since <= b[1] or index == #AHEAD then
			return a[2] + (b[2] - a[2]) * math.clamp((since - a[1]) / (b[1] - a[1]), 0, 1)
		end
	end
	return 0
end

local fox = {
	name = "fox",
	at = 0.84,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 130)
		local data = at.data
		data.way, data.pieces, data.moon = way, {}, {}
		for index, name in { "shrine/moon", "shrine/moon_right" } do
			data.moon[index] = place:Put(name, at.cframe, { scale = MOON, shadow = false })
		end
		for index, piece in Ribbon.PIECES do
			data.pieces[index] = Far.Put(
				place,
				piece.name,
				at.cframe,
				{ scale = piece.scale * SIZE, shadow = false, dim = 300 }
			)
			if piece.kind == "head" then
				data.head = index
				data.lids =
					place:Put("shrine/fox_lids", at.cframe, { scale = piece.scale * SIZE, shadow = false })
			end
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if idle(since) then
			return
		end
		local data = at.data
		if once(at, "bell", since, -1.6) then
			place.Stage.Sound:Play("bell", { at = at.cframe.Position, volume = 0.8 })
		end
		if once(at, "title", since, -0.75) then
			shout(place, at, "HELLO, LITTLE ONE.", -96)
		end
		-- In the middle of the picture while she looks, on the way when somebody comes through.
		local now = math.clamp(at.t + since, 0, data.way.Climb)
		local flyer, far = data.way:Up(now), ahead(since)
		local lens = facing(flyer)
		local on = soft((since + 0.55) / 0.5)
		local centre = (lens * CFrame.new(0, -8, -far)).Position:Lerp(
			(flyer * CFrame.new(0, 0, -far)).Position,
			on
		)
		-- She faces the lens, and lies across the way when somebody comes through, or a leg would hang into it.
		local frame = CFrame.new(centre) * lens.Rotation:Lerp(flyer.Rotation, on)
		local line = Ribbon.ring(frame, {
			radius = ROUND,
			long = Ribbon.LONG * SIZE,
			time = since,
			aside = soft((since + 0.52) / 0.3),
		})
		local eye, up = place:Eye(), frame.UpVector
		local places = Ribbon.lay(line, since, {
			scale = SIZE,
			flat = true,
			head = function(own: CFrame): CFrame
				-- She looks at whoever comes; her face stays upright in the picture.
				local aim = eye - own.Position
				aim = if aim:Dot(frame.ZVector) > 20 then aim.Unit else frame.ZVector
				local x = up:Cross(aim).Unit
				return CFrame.fromMatrix(own.Position, x, aim:Cross(x), aim)
					* CFrame.Angles(0.05 * math.sin(since * 3), 0, 0.09 * math.sin(since * 2.2))
			end,
		})
		for index, one in data.pieces do
			Far.Move(one, places[index])
		end
		-- The moon behind her: its halves slide apart before somebody is there.
		local rise = math.min(since, OPENS)
		local seen = facing(data.way:Up(math.clamp(at.t + rise, 0, data.way.Climb)))
		local open = 15 * soft((since - OPENS) / 0.36)
		for index, half in data.moon do
			half:PivotTo(
				seen
					* CFrame.new(0, 8, -ahead(rise) - 48)
					* CFrame.new((if index == 1 then -1 else 1) * open * MOON, 0, 0)
			)
		end
		-- And smiles when they are near. The lids wait inside of her head.
		local near = soft((since + 0.6) / 0.12)
		data.lids:PivotTo(places[data.head] * CFrame.new(0, 0, -6 * (1 - near) * SIZE))
	end,
}

-- ─── The paws ───────────────────────────────────────────────────────────────────────

local PAWS = 14

local paws = {
	name = "paws",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 90)
		at.data.list = {}
		for index = 1, PAWS do
			local when = (index - (PAWS + 1) / 2) * 0.11
			local cframe = way:Down(at.t + when)
			local a = index * 2.4
			at.data.list[index] = {
				when = when,
				home = cframe * CFrame.new(math.cos(a) * 46, math.sin(a) * 46, 0),
				-- The arm comes from outside, its sole looks at the flyer.
				roll = a - math.pi / 2 + math.pi,
				thing = place:Put("shrine/petals", cframe, { scale = 3.4, shadow = false }),
				size = 3.4,
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		if once(at, "title", since, -0.6) then
			shout(place, at, "PAWS UP!", -30)
		end
		for index, one in at.data.list do
			local own = since - one.when
			-- A blossom turns, and when one sees it from the front again it is a paw.
			local turned = soft((own + 0.75) / 0.3)
			if turned > 0.5 and not one.paw then
				one.paw = true
				one.thing = place:Swap(one.thing, "shrine/paw") or one.thing
				place.Stage.Fx:Burst("petals", one.home.Position, { colour = BLOSSOM, size = 2 })
				if index % 3 == 1 then
					place.Stage.Sound:Play("pop", { at = one.home.Position, volume = 0.6, pitch = 1.2 })
				end
			end
			local grab = if one.paw then 8 * math.max(0, math.sin((own + 0.2) * 7)) else 0
			one.thing:PivotTo(
				one.home
					* CFrame.Angles(0, turned * TAU, 0)
					* CFrame.Angles(0, 0, if one.paw then one.roll else beat * 0.8 + index)
					* CFrame.new(0, grab, 0)
			)
		end
	end,
}

Moments.List = { gates, drum, fox, paws }

return Moments
