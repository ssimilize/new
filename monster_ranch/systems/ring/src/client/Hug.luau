--[[
	Hug: she has won all of it in the bodies it loves. It cannot stay where it sits: both leap, bump into each other as two kittens,
	roll over each other through the grass and stay there side by side, eyes shut, while small hearts go up. Config.HUG seconds
	longer than any other end.

		local hug = Hug.new(show's stand, mine, it, calm)      two fighters; calm = nobody rolls, they only lie down together
		hug:Step(dt)                    puts both in their places (fighter.pose)
		Hug.at(t, calm?) -> { at, turn, roll, press } for mine, the same for it       pure; t = seconds since the leap, bodies 1 tall
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Places = require(ReplicatedStorage.Systems.Ring.Places)
local Track = require(script.Parent.Track)

local V = Vector3.new
local sin, cos, pi, abs, min, max, clamp =
	math.sin, math.cos, math.pi, math.abs, math.min, math.max, math.clamp

local LEAP, ROLL = 0.42, 1.3 -- seconds in the air, and rolling
local TURNS = 2
local HALF, APART, SIDE = 0.45, 0.36, 0.38 -- of their height: middle over the ground, each from the middle of both, lying side by side
local FROM, TO = -0.75, 0.05 -- where they meet and where they stop, from the middle between the two (in bodies)
local HEARTS = 0.35 -- seconds from one to the next

local Hug = {}
Hug.__index = Hug
Hug.LEAP, Hug.ROLL = LEAP, ROLL

-- One of the two: side -1 = mine at the left, 1 = the other one.
local function rolling(t: number, side: number): any
	local u = 1 - (1 - clamp(t / ROLL, 0, 1)) ^ 1.7 -- fast, then out of breath
	local a = -2 * pi * TURNS * u -- to the right, as a wheel does
	local apart = APART + (SIDE - APART) * u
	local x = FROM + (TO - FROM) * u + side * apart * cos(a)
	local y = HALF + apart * (abs(sin(a)) + side * sin(a)) + 0.1 * sin(pi * min(1, u * 2)) -- the lower one lies on the ground
	return {
		at = V(x, y - HALF, 0.06 * side * (1 - u)),
		turn = -side * (10 + 14 * u),
		roll = -math.deg(a) - side * 5 * u,
		press = 1 - 0.1 * abs(sin(a)) * (1 - u),
	}
end

local function lying(t: number, side: number): any
	local breath = sin(t * 2.6 + (if side > 0 then 0.7 else 0))
	return {
		at = V(TO + side * SIDE, 0, 0),
		turn = -side * 24,
		roll = -side * (5 + 1.5 * breath),
		press = 0.97 + 0.025 * breath,
	}
end

function Hug.at(t: number, calm: boolean?): (any, any)
	if calm or t >= LEAP + ROLL then
		return lying(t, -1), lying(t, 1)
	end
	return rolling(t - LEAP, -1), rolling(t - LEAP, 1)
end

function Hug.new(stand: any, mine: any, it: any, calm: boolean?): any
	return setmetatable({
		stand = stand,
		mine = mine,
		it = it,
		calm = calm,
		t = 0,
		next = LEAP + 0.2,
		rolls = false,
		lies = false,
	}, Hug)
end

function Hug:_says(fighter: any, word: string)
	self.stand.stage.Sound:Voice(fighter.line, word, { body = 0, stuff = fighter.stuff, at = fighter.at })
end

function Hug:Step(dt: number)
	local mine, it, stage = self.mine, self.it, self.stand.stage
	if not self.from then
		if mine.pop or it.pop then
			return -- a house becomes a kitten first
		end
		self.from = { mine = mine.home, it = it.home, a = mine.turn, b = it.turn }
		mine:Stars(0)
		it:Stars(0)
		mine:Act("cheer", LEAP)
		it:Act("cheer", LEAP)
		self:_says(it, "happy")
		stage.Sound:Play("jump", { at = it.home })
	end
	self.t += dt
	local t, tall = self.t, Places.studs(0)
	local middle = (self.from.mine + self.from.it) / 2
	local a, b = Hug.at(max(t, LEAP), self.calm)
	local u = clamp(t / LEAP, 0, 1)
	for fighter, to in { [mine] = a, [it] = b } do
		local home = if fighter == mine then self.from.mine else self.from.it
		local turn = if fighter == mine then self.from.a else self.from.b
		local at = home:Lerp(middle + to.at * tall, u)
		fighter.pose = {
			at = at + V(0, if self.calm then 0 else 0.5 * tall * Track.arc(u), 0),
			turn = turn + (to.turn - turn) * u,
			roll = to.roll * (if u < 1 then u else 1),
			press = 1 + (to.press - 1) * u,
			mid = HALF,
		}
	end
	local heart = middle + V((if t < LEAP + ROLL then FROM * 0.4 else TO) * tall, tall, 0)
	if t >= LEAP and not self.rolls then
		self.rolls = true
		mine:Act("pet", 8)
		it:Act("pet", 8)
		stage.Sound:Play("bounce", { at = mine.at })
		self:_says(mine, "giggle")
		task.delay(0.16, function()
			if it.body.model.Parent then
				self:_says(it, "giggle")
			end
		end)
		stage.Fx:Burst("dust", middle + V(FROM * tall, 0, 0), { size = tall / 3 })
	end
	if t >= LEAP + ROLL and not self.lies then
		self.lies = true
		self:_says(it, "happy")
	end
	if t >= self.next then
		self.next += HEARTS
		stage.Fx:Burst("hearts", heart + V(0.5 * sin(t * 7) * tall, 0, 0), { size = tall / 7, count = 0.4 })
	end
end

return Hug
