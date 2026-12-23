--[[
	Duets: two tricks shortly after each other make a third thing (the rules: Tally, `use.duet`; both last half as long again).
	Twelve pairs that fit have a finale of their own; for all others the two pets draw a heart, each of them one half.

	  Duets.Of(act, partner) -> finale       act of the second pet, act of the first (or nil)
	  finale.name     what the picture says ("POPCORN!")
	  finale:Step()   every frame, on the clock of act.life; true when it is over

	A finale plays in the sky, DEEP studs behind everything that is caught: it can be large and never covers the way.
	Its hands (f), all in screen heights around the middle of the sky:
	  f.t                              seconds since the button
	  f:Ramp(a, b) f:Hump(a, b) f:Past(second)
	  f:Toy(key, name, x, y, size, turn?, colour?)       turn = CFrame of angles
	  f:Rope(key, points {{x, y}}, thick, colour)        f:Bolt(key, x0, y0, x1, y1, colour)
	  f:Burst(name, x, y, size?, colour?)                f:Sound(name, pitch?, volume?)
	  f:Both(act)                      what both pets do, as long as they are out
	  f:Bang(colour?)                  the punch line: light over the whole sky, a kick, and both colours fly into the flyer
	  f.a f.b                          the colours of the first and the second pet
]]

local Duets = {}

local DEEP = 200
local MIDDLE = 0.05 -- how high over the middle of the screen
Duets.SECONDS = 2.3
local GIVE = 0.3 -- seconds the light needs to the flyer

local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.clamp
local WHITE = Color3.new(1, 1, 1)
local GOLD, PINK, SKY =
	Color3.fromRGB(255, 214, 74), Color3.fromRGB(255, 150, 200), Color3.fromRGB(150, 225, 255)
local ROPE = Color3.fromRGB(255, 240, 200)

-- So far away no lamp reaches, and the sun may stand behind them: these shine in their own colour a little.
local FILL = {
	thundercloud = Color3.fromRGB(130, 146, 220),
	shades = Color3.fromRGB(60, 60, 100),
	sunball = Color3.fromRGB(255, 200, 60),
	maw = Color3.fromRGB(110, 100, 220),
	pillow = Color3.fromRGB(255, 226, 236),
	anvil = Color3.fromRGB(110, 120, 160),
	duck = Color3.fromRGB(255, 222, 60),
	bucket = Color3.fromRGB(255, 100, 100),
	candyfloss = Color3.fromRGB(255, 160, 208),
	bowlingball = Color3.fromRGB(120, 95, 255),
	discoball = Color3.fromRGB(215, 226, 255),
	planet = Color3.fromRGB(110, 210, 190),
	rod = Color3.fromRGB(200, 140, 90),
	boot = Color3.fromRGB(150, 104, 72),
}

local Finale = {}
Finale.__index = Finale

function Finale:Ramp(a: number, b: number): number
	local u = clamp((self.t - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end

function Finale:Hump(a: number, b: number): number
	return sin(clamp((self.t - a) / (b - a), 0, 1) * pi)
end

function Finale:Past(second: number): boolean
	return self.was < second and self.t >= second
end

function Finale:At(x: number, y: number, z: number?): CFrame
	local high = self.high
	return self.act.eye * CFrame.new(x * high, (MIDDLE + y) * high, -DEEP + (z or 0) * high)
end

function Finale:Toy(
	key: string,
	name: string,
	x: number,
	y: number,
	size: number,
	turn: CFrame?,
	colour: Color3?
)
	local at = self:At(x, y)
	local act = self.act
	act:Put(key, "flight/" .. name, if turn then at * turn else at, size * self.high / 4, colour)
	local fill = FILL[name]
	if fill and not self.lights[key] then
		local entry = act._props["finale/" .. key]
		if entry then
			local light = Instance.new("Highlight")
			light.FillColor, light.FillTransparency = fill:Lerp(WHITE, 0.12), 0.42
			light.OutlineColor, light.OutlineTransparency = WHITE, 0
			light.DepthMode = Enum.HighlightDepthMode.Occluded
			light.Adornee = entry.thing.instance
			light.Parent = act._t._folder
			self.lights[key] = light
		end
	end
end

function Finale:Drop(key: string)
	self.act:Drop(key)
	if self.lights[key] then
		self.lights[key]:Destroy()
		self.lights[key] = nil
	end
end

function Finale:Close()
	for _, light in self.lights do
		light:Destroy()
	end
	table.clear(self.lights)
end

function Finale:Rope(key: string, points: { { number } }, thick: number, colour: Color3)
	local list = table.create(#points)
	for index, point in points do
		list[index] = self:At(point[1], point[2]).Position
	end
	self.act:Rope(key, list, thick * self.high, colour)
end

function Finale:Bolt(key: string, x0: number, y0: number, x1: number, y1: number, colour: Color3)
	local high = self.high
	self.act:Bolt(
		key,
		self:At(x0, y0).Position,
		self:At(x1, y1).Position,
		0.03 * high,
		0.012 * high,
		colour,
		4
	)
end

function Finale:Burst(name: string, x: number, y: number, size: number?, colour: Color3?)
	self.act._t.stage.Fx:Burst(name, self:At(x, y, 0.05).Position, {
		size = (size or 1) * self.high / 14,
		colour = colour or self.b,
	})
end

function Finale:Sound(name: string, pitch: number?, volume: number?)
	self.act._t.stage.Sound:Play(name, { pitch = pitch or 1, volume = volume or 0.8 })
end

function Finale:Both(name: string)
	for _, act in { self.act, self.partner } do
		if not act.landed then
			act.critter:Do(name)
		end
	end
end

function Finale:Bang(colour: Color3?)
	local stage = self.act._t.stage
	self.banged = self.t
	stage.Fx:Burst("skyburst", self:At(0, 0, -0.1).Position, { size = 1.1, colour = colour or self.b })
	stage.Fx:Flash(WHITE, 0.08, 0.2)
	stage.Camera:Kick({ fov = 7 })
	self:Both("cheer")
end

-- Two threads of light, one in the colour of each pet, from the sky into the flyer: what they made is yours.
function Finale:_give()
	local u = (self.t - self.banged) / GIVE
	local act = self.act
	if u >= 1 then
		if not self.given then
			self.given = true
			act:Drop("give1")
			act:Drop("give2")
			for _, colour in { self.a, self.b } do
				act._t.stage.Fx:Burst("sparkle", act:Child(), { size = 0.7, colour = colour })
			end
		end
		return
	end
	local from, to = self:At(0, 0).Position, act:Child()
	for index = 1, 2 do
		local side = if index == 1 then -1 else 1
		local points = table.create(5)
		for step = 0, 4 do
			local v = clamp(u - 0.3 + step / 4 * 0.3, 0, 1)
			points[step + 1] = from:Lerp(to, v)
				+ act.eye.RightVector * (side * sin(v * pi) * 0.1 * self.high * (1 - v * 0.8))
		end
		act:Rope("give" .. index, points, 0.5 + (1 - u) * 2, if index == 1 then self.a else self.b)
	end
end

function Finale:Step(): boolean
	self.was, self.t = self.t, self.act.life
	self.high = self.act:Height(DEEP)
	if self.t >= self.seconds then
		return true
	end
	self.play(self)
	if self.banged then
		self:_give()
	end
	return false
end

-- ─── The twelve ──────────────────────────────────────────────────────────────────────

local function spin(z: number): CFrame
	return CFrame.Angles(0, 0, z)
end

local Pairs: { [string]: any } = {}

-- A cloud that is far too cool for this. Then it has to sneeze.
Pairs["bolt+cloud"] = {
	name = "BIG STORM!",
	play = function(f)
		local swell = 0.3 + 0.16 * f:Ramp(0.5, 1.2) - 0.1 * f:Ramp(1.25, 1.35)
		local shake = f:Ramp(0.8, 1.2) * (1 - f:Ramp(1.25, 1.3)) * 0.05 * sin(f.t * 70)
		f:Toy("cloud", "thundercloud", shake * 0.3, 0.02, swell * 1.3, spin(shake))
		f:Toy(
			"shades",
			"shades",
			shake * 0.3,
			0.035 + 0.12 * f:Ramp(1.22, 1.4),
			swell * 0.55,
			spin(shake - 0.7 * f:Ramp(1.22, 1.5))
		)
		if f:Past(0.75) then
			f:Sound("yawn", 0.7)
		end
		if f:Past(1.25) then
			f:Sound("sneeze", 0.7)
			f:Sound("thunder")
			f:Bang(GOLD)
		end
		if f.t > 1.25 and f.t < 1.95 then
			for index = 1, 5 do
				local x = (index - 3) * 0.2
				f:Bolt("bolt" .. index, x * 0.4, -0.08, x, -0.42, if index % 2 == 0 then f.a else f.b)
			end
		else
			for index = 1, 5 do
				f:Drop("bolt" .. index)
			end
		end
	end,
}

-- The sun has got into a soap bubble and likes it there.
Pairs["bubble+comet"] = {
	name = "SUN BUBBLE!",
	play = function(f)
		local bob = 0.02 * sin(f.t * 7)
		local whole = f.t < 1.4
		local swell = 0.3 + 0.12 * f:Ramp(0.4, 1.35)
		local press = 1 + 0.05 * sin(f.t * 20)
		f:Toy(
			"sun",
			"sunball",
			0.05 * sin(f.t * 5) * (if whole then 1 else 0),
			bob + 0.03 * f:Hump(1.4, 1.8),
			(swell * 0.72 + 0.2 * f:Ramp(1.4, 1.5)) * press,
			spin(sin(f.t * 5) * 0.4 + 5 * f:Ramp(1.4, 2.2))
		)
		if whole then
			f:Toy("bubble", "bubble", 0, bob, swell * 1.35)
		elseif f:Past(1.4) then
			f:Drop("bubble")
			f:Sound("pop", 0.7)
			f:Burst("bubbles", 0, 0, 1)
			f:Bang(GOLD)
		end
	end,
}

-- What a tornado picks up in a garden. There is always one boot.
Pairs["bloom+updraft"] = {
	name = "FLOWER TORNADO!",
	play = function(f)
		local up = f:Ramp(0.15, 0.6)
		local open = 1 + 0.9 * f:Ramp(1.35, 1.6)
		for index = 1, 5 do
			local v = (index - 1) / 4
			local wide = (0.05 + 0.17 * v) * up * open
			local points = {}
			for step = 0, 7 do
				local a = step / 7 * 1.7 * pi + f.t * (15 - 5 * v) + index
				points[step + 1] = {
					cos(a) * wide + 0.03 * sin(f.t * 5 + v * 4),
					-0.22 + 0.4 * v * up + sin(a) * wide * 0.3,
				}
			end
			f:Rope("wind" .. index, points, 0.009, if index % 2 == 0 then WHITE else f.a)
		end
		for index = 1, 8 do
			local v = (index / 8 + f.t * 0.5) % 1
			local a = f.t * 8 + index * 2.3
			local wide = (0.09 + 0.2 * v) * up * open
			f:Toy(
				"thing" .. index,
				if index == 4 then "boot" else "flower",
				cos(a) * wide,
				-0.2 + 0.4 * v,
				(if index == 4 then 0.15 else 0.07 + 0.05 * v) * up,
				spin(a),
				if index == 4 then nil elseif index % 2 == 0 then PINK else GOLD
			)
		end
		if f:Past(0.2) then
			f:Sound("whoosh", 0.6)
		elseif f:Past(1.35) then
			f:Sound("rustle", 1.2)
			f:Burst("petals", 0, 0.05, 1.2, PINK)
			f:Bang(PINK)
		end
	end,
}

-- Everybody in the picture, please. One is always upside down.
Pairs["copy+echo"] = {
	name = "SAY CHEESE!",
	play = function(f)
		local snap = 1.3
		for index = 1, 6 do
			local place = (index - 3.5) * 0.095
			local hop = math.abs(sin(f.t * 9 + index * 1.3)) * 0.04 * (1 - f:Ramp(snap - 0.15, snap))
			local fallen = index == 5
			f:Toy(
				"child" .. index,
				"paperchild",
				place
					+ 0.5
						* (if place > 0 then 1 else -1)
						* (1 - f:Ramp(0.1 + index * 0.04, 0.5 + index * 0.05)),
				(if index % 2 == 0 then -0.05 else 0.05) + hop,
				0.19,
				spin(if fallen then pi * f:Ramp(0.9, 1.2) else 0.15 * sin(f.t * 8 + index)),
				if index % 2 == 0 then f.a else f.b
			)
		end
		-- The golden frame falls around them.
		local down = f:Ramp(0.75, 1.15)
		local corner, side = 0.2, 0.34
		local y = 0.6 * (1 - down)
		f:Rope("frame", {
			{ -side, y - corner },
			{ side, y - corner },
			{ side, y + corner },
			{ -side, y + corner },
			{ -side, y - corner },
		}, 0.028, GOLD)
		if f:Past(snap) then
			f:Sound("tick", 0.7)
			f:Sound("perfect")
			f:Bang(WHITE)
			f:Burst("confetti", 0, 0, 0.9)
		end
	end,
}

-- It has eaten a whole sun. That had to come.
Pairs["blackhole+comet"] = {
	name = "COSMIC BURP!",
	play = function(f)
		local gone = f:Ramp(0.35, 0.8)
		local full = f:Ramp(0.75, 1.3)
		local burp = f:Ramp(1.35, 1.45)
		local chew = 0.03 * math.abs(sin(f.t * 16)) * (1 - burp)
		f:Toy(
			"maw",
			"maw",
			0.012 * sin(f.t * 45) * full * (1 - burp),
			0,
			0.32 + chew + 0.14 * full - 0.2 * burp + 0.05 * sin(f.t * 25) * burp * (1 - f:Ramp(1.5, 2)),
			CFrame.Angles(0, 0, f.t * 1.5)
		)
		if gone < 1 then
			f:Toy(
				"sun",
				"sunball",
				0.55 * (1 - gone),
				0.16 * (1 - gone),
				0.24 * (1 - 0.85 * gone),
				spin(f.t * 9)
			)
		else
			f:Drop("sun")
		end
		if f:Past(0.8) then
			f:Sound("gulp", 0.6)
		elseif f:Past(1.35) then
			f:Sound("burp", 0.55)
			f:Bang(f.a)
			f:Burst("poof", 0, 0, 0.7, f.a)
		end
		for index = 1, 7 do -- what was left of dinner
			local far = f:Ramp(1.35, 2.1)
			if far > 0 then
				local a = index / 7 * 2 * pi + 0.3
				f:Toy(
					"star" .. index,
					"star",
					cos(a) * far * 0.55,
					sin(a) * far * 0.3,
					0.14 * (1 - far * 0.5),
					spin(f.t * 8 + index),
					GOLD
				)
			end
		end
	end,
}

-- An anvil and a pillow. The pillow wins.
Pairs["float+slam"] = {
	name = "BOING!",
	play = function(f)
		local first, second = 0.55, 1.3
		local press = f:Hump(first, first + 0.22) + 1.6 * f:Hump(second, second + 0.22)
		local wide = 0.42 + 0.1 * press
		local y
		if f.t < first then
			y = 0.55 - 0.55 * (f.t / first) ^ 2
		elseif f.t < second then
			local u = (f.t - first) / (second - first)
			y = 4 * u * (1 - u) * 0.27
		else
			y = (f.t - second) * 1.1
		end
		f:Toy(
			"pillow",
			"pillow",
			0,
			-0.13 - 0.05 * press,
			wide,
			CFrame.Angles(0.35, 0, 0.12 * sin(f.t * 30) * press)
		)
		f:Toy("anvil", "anvil", 0, y, 0.24, spin(f.t * 1.2 + 9 * f:Ramp(second, 2.2)))
		if f:Past(first) then
			f:Sound("bounce", 0.8)
			f:Burst("feathers", 0, -0.08, 0.5, WHITE)
		elseif f:Past(second) then
			f:Sound("bounce", 0.55)
			f:Sound("release")
			f:Burst("feathers", 0, -0.05, 1.2, WHITE)
			f:Bang()
		end
	end,
}

-- They fish in a black hole. Something big bites.
Pairs["blackhole+lasso"] = {
	name = "BIG CATCH!",
	play = function(f)
		local out = f:Ramp(1.15, 1.45)
		local tug = (1 - out) * 0.03 * sin(f.t * 40) * f:Ramp(0.55, 0.7)
		local hx, hy = 0.12, -0.12
		f:Toy(
			"hole",
			"hole",
			hx,
			hy,
			0.12 + 0.05 * f:Ramp(0.2, 0.5) + 0.06 * f:Hump(1.1, 1.5),
			CFrame.Angles(-0.9, 0, 0)
		)
		f:Toy(
			"rod",
			"rod",
			-0.3,
			0.02 + tug,
			0.36,
			spin(-0.1 - 0.35 * f:Ramp(0.55, 0.8) + 0.6 * out + tug * 3)
		)
		local px, py = hx - 0.12 * out, hy + 0.22 * out + 0.03 * sin(f.t * 9) * out
		f:Rope(
			"line",
			{ { -0.18, 0.17 + tug }, { (px - 0.18) / 2, 0.16 - 0.1 * (1 - out) }, { px, py + 0.1 * out } },
			0.005,
			ROPE
		)
		if out > 0 then
			f:Toy(
				"planet",
				"planet",
				px,
				py,
				0.02 + 0.055 * out,
				CFrame.Angles(f.t * 3, 0.4, 0.3 * sin(f.t * 12))
			)
		end
		if f:Past(0.6) then
			f:Sound("squeak", 0.8)
		elseif f:Past(1.2) then
			f:Sound("pop", 0.5)
			f:Sound("splash")
			f:Burst("splash", hx, hy, 0.9, f.a)
			f:Bang()
		end
	end,
}

-- A bath in the sky, with everything that belongs to it.
Pairs["bubble+float"] = {
	name = "BATH TIME!",
	play = function(f)
		local rise = f:Ramp(0.2, 0.75)
		local bob = 0.02 * sin(f.t * 8)
		local jump = f:Hump(1.3, 1.75) * 0.1
		f:Toy(
			"duck",
			"duck",
			0,
			-0.45 + 0.47 * rise + bob + jump,
			0.34,
			CFrame.Angles(0, -0.5 + 0.35 * sin(f.t * 4), 0.12 * sin(f.t * 8))
				* CFrame.Angles(0, 2 * pi * f:Ramp(1.3, 1.75), 0)
		)
		for index = 1, 9 do
			local a = index / 9 * 2 * pi
			local swell = 0.09 + 0.05 * (index % 3)
			f:Toy(
				"foam" .. index,
				"bubble",
				cos(a) * 0.3 + 0.015 * sin(f.t * 5 + index),
				-0.17
					+ sin(a) * 0.05
					+ bob * 0.5
					+ 0.55 * f:Ramp(1.4 + index * 0.02, 2.3) * (index % 3 + 1) / 3,
				swell * f:Ramp(0.2 + index * 0.03, 0.5 + index * 0.03)
			)
		end
		if f:Past(0.75) then
			f:Sound("squeak", 1)
		elseif f:Past(1.3) then
			f:Sound("squeak", 1.5)
			f:Sound("splash")
			f:Burst("splash", 0, -0.12, 1.1, SKY)
			f:Bang(SKY)
		end
	end,
}

-- Lightning into a bucket of flower seeds.
Pairs["bloom+bolt"] = {
	name = "POPCORN!",
	play = function(f)
		local hot = f:Ramp(0.35, 1.2)
		local rattle = hot * (1 - f:Ramp(1.3, 1.6)) * 0.012 * sin(f.t * 65)
		f:Toy("bucket", "bucket", rattle, -0.16, 0.3 + 0.03 * f:Hump(1.2, 1.4), spin(rattle * 4))
		if f.t > 0.3 and f.t < 0.75 then
			f:Bolt("bolt", 0.1, 0.4, 0, -0.08, f.a)
		else
			f:Drop("bolt")
		end
		if f:Past(0.3) then
			f:Sound("thunder", 1.5, 0.5)
		end
		for index = 1, 14 do
			local begin = if index <= 4 then 0.55 + index * 0.14 else 1.25 + (index % 4) * 0.03
			local age = f.t - begin
			if age > 0 then
				local wide = ((index * 0.618) % 1 - 0.5) * (if index <= 4 then 0.5 else 1.1)
				local high = if index <= 4 then 0.62 else 0.8 + (index % 3) * 0.12
				f:Toy(
					"corn" .. index,
					"popcorn",
					wide * age,
					-0.08 + high * age - 0.95 * age * age,
					0.075 + 0.02 * (index % 3) + 0.05 * math.max(0, 0.2 - age),
					CFrame.Angles(age * 9, index, age * 7)
				)
				if f:Past(begin + 0.001) and index <= 5 then
					f:Sound("pop", 1.1 + index * 0.1, 0.7)
				end
			end
		end
		if f:Past(1.25) then
			f:Sound("release")
			f:Bang(GOLD)
		end
	end,
}

-- A cloud on a stick, turned in the wind until it is lunch.
Pairs["cloud+updraft"] = {
	name = "COTTON CANDY!",
	play = function(f)
		local wound = f:Ramp(0.2, 1.2)
		local bite = f.t > 1.75
		f:Toy(
			"candy",
			"candyfloss",
			0,
			-0.02,
			0.14 + 0.24 * wound + 0.05 * f:Hump(1.3, 1.5),
			CFrame.Angles(0, f.t * 14 * (1 - f:Ramp(1.1, 1.35)), 0.1 * sin(f.t * 6))
		)
		if wound < 1 then
			for index = 1, 3 do
				local points = {}
				for step = 0, 5 do
					local v = step / 5
					local a = f.t * 13 + index * 2.1 + v * 3
					local far = 0.1 + 0.36 * v * (1 - wound * 0.6)
					points[step + 1] = { cos(a) * far, 0.08 + sin(a) * far * 0.4 }
				end
				f:Rope("sugar" .. index, points, 0.012, if index == 2 then WHITE else PINK)
			end
		else
			for index = 1, 3 do
				f:Drop("sugar" .. index)
			end
		end
		if f:Past(0.2) then
			f:Sound("whoosh", 0.8)
		elseif f:Past(1.3) then
			f:Sound("yawn", 1.6, 0.4)
			f:Bang(PINK)
		elseif bite and f:Past(1.75) then
			f:Sound("crack", 1.3, 0.6)
			f:Burst("poof", 0.08, 0.12, 0.5, PINK)
		end
	end,
}

-- Ten clouds had it coming.
Pairs["lasso+slam"] = {
	name = "STRIKE!",
	play = function(f)
		local hit = 1.15
		local roll = clamp((f.t - 0.45) / (hit - 0.45), 0, 1)
		for index = 1, 6 do
			local row = if index == 1 then 1 elseif index <= 3 then 2 else 3
			local place = index - ({ 1, 2.5, 5 })[row]
			local x, y = place * 0.12, -0.12 + row * 0.055
			local age = math.max(0, f.t - hit - row * 0.03)
			local away = place + (if index == 1 then 0.2 else 0)
			f:Toy(
				"pin" .. index,
				"pin",
				x + away * age * 0.5 + 0.004 * sin(f.t * 40 + index) * f:Ramp(0.7, hit),
				y + age * (0.9 + 0.2 * (index % 3)) - age * age * 0.9,
				0.2 - 0.015 * row,
				CFrame.Angles(age * 6, 0, -away * age * 9)
			)
		end
		local spun = f.t * 11
		f:Toy(
			"ball",
			"bowlingball",
			-0.6 + 0.6 * roll + 0.25 * f:Ramp(hit, 2.2),
			-0.2 + 0.05 * roll + 0.03 * sin(roll * pi * 2),
			0.2 - 0.04 * roll,
			CFrame.Angles(spun * 0.3, 0, -spun)
		)
		if f:Past(0.45) then
			f:Sound("wood", 0.5)
		elseif f:Past(hit) then
			f:Sound("shatter", 1.2, 0.6)
			f:Sound("wood", 1.2)
			f:Burst("smack", 0, -0.08, 0.8, WHITE)
			f:Bang()
		end
	end,
}

-- Two of you, one ball of mirrors.
Pairs["comet+echo"] = {
	name = "DISCO!",
	play = function(f)
		local down = f:Ramp(0.1, 0.55)
		local y = 0.45 - 0.38 * down + 0.02 * sin(f.t * 11)
		f:Rope("cord", { { 0, 0.6 }, { 0, y + 0.1 } }, 0.006, WHITE)
		f:Toy("ball", "discoball", 0, y, 0.25 + 0.04 * f:Hump(1.25, 1.45), CFrame.Angles(0, f.t * 3, 0))
		f:Toy("shades", "shades", 0, y - 0.005, 0.24 * f:Ramp(0.6, 0.75), spin(0.12 * sin(f.t * 11)))
		if f.t > 0.55 then
			for index = 1, 6 do
				local a = index / 6 * 2 * pi + sin(f.t * 5) * 0.5
				local far = 0.5 * f:Ramp(0.55, 0.8)
				f:Rope(
					"beam" .. index,
					{ { cos(a) * 0.12, y + sin(a) * 0.12 }, { cos(a) * far, y + sin(a) * far * 0.8 } },
					0.014,
					Color3.fromHSV((index / 6 + math.floor(f.t * 6) * 0.17) % 1, 0.6, 1)
				)
			end
		end
		for index = 1, 4 do
			local side = if index % 2 == 0 then 1 else -1
			local beat = math.floor(f.t * 6) % 2 == 0
			f:Toy(
				"dancer" .. index,
				"paperchild",
				side * (0.16 + 0.12 * math.ceil(index / 2)),
				-0.15 + 0.05 * math.abs(sin(f.t * 9.4 + index)),
				0.17 * f:Ramp(0.3, 0.5),
				spin(if beat then 0.35 * side else -0.35 * side),
				if side > 0 then f.a else f.b
			)
		end
		if f:Past(0.6) then
			f:Both("dance")
			f:Sound("feverEnd", 1.4, 0.5)
		elseif f:Past(1.25) then
			f:Sound("cheer")
			f:Burst("confetti", 0, 0.05, 1)
			f:Bang()
		end
	end,
}

-- For everybody else: one half of a heart from each of them.
local Heart = {
	name = "DUET!",
	play = function(f)
		local drawn = f:Ramp(0.2, 0.85)
		local beat = 1 + 0.18 * f:Hump(0.95, 1.2) + 0.7 * f:Ramp(1.5, 1.7)
		if f.t < 1.7 then
			for index = 1, 2 do
				local side = if index == 1 then -1 else 1
				local points = {}
				for step = 0, 9 do
					local a = pi * (1 - step / 9 * drawn)
					local size = 0.014 * beat
					points[step + 1] = {
						side * 16 * sin(a) ^ 3 * size,
						(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) * size,
					}
				end
				f:Rope("half" .. index, points, 0.02, if index == 1 then f.a else f.b)
			end
		else
			f:Drop("half1")
			f:Drop("half2")
		end
		if f:Past(0.95) then
			f:Sound("heart")
			f:Bang(f.a)
		elseif f:Past(1.65) then
			f:Burst("hearts", 0, 0, 0.8, PINK)
		end
	end,
}

Duets.Pairs = Pairs

local function key(a: string, b: string): string
	return if a < b then a .. "+" .. b else b .. "+" .. a
end

function Duets.Of(act: any, partner: any): any
	local row = Pairs[key(partner.line.trick, act.line.trick)] or Heart
	return setmetatable({
		act = act,
		partner = partner,
		name = row.name,
		play = row.play,
		seconds = Duets.SECONDS,
		lights = {},
		a = partner.glow,
		b = act.glow,
		t = -1,
		was = -1,
		high = act:Height(DEEP),
		banged = nil :: number?,
		given = false,
	}, Finale)
end

return Duets
