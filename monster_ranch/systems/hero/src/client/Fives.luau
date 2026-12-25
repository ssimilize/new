--[[
	Fives: two people on their own feet who stand before each other clap their hands together, once in a while. HERO.md 7.3 says a hug;
	nobody is hugged here whom nobody has asked (README, Decided here), and a hand is as warm. Each screen sees it by itself.

		local fives = Fives.new(ctx)
		fives:Try(a, b, who) -> boolean      two walkers who are free; who = the key of the other one, for once in a while
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Wear = require(ReplicatedStorage.Packages.Wear)

local Fives = {}
Fives.__index = Fives

local AGAIN = 75 -- seconds until the same two do it again
local LEAST, MOST = 2.2, 4.7 -- studs from feet to feet: nearer their arms have no room, further their hands do not meet
local STEP = 1.2 -- studs one of them may stand higher
local FACES = 0.55 -- cosine: they look at each other
local HIGH = 4.15 -- studs over their feet
local FLAT = Vector3.new(1, 0, 1)

function Fives.new(ctx: any): any
	return setmetatable({ ctx = ctx, last = setmetatable({}, { __mode = "k" }) }, Fives)
end

function Fives:Try(a: any, b: any, who: any): boolean
	if a:Riding() or b:Riding() or os.clock() - (self.last[who] or -AGAIN) < AGAIN then
		return false
	end
	local one, other = a.Hero:Feet(), b.Hero:Feet()
	local way = other.Position - one.Position
	local flat = way * FLAT
	local far = flat.Magnitude
	if far < LEAST or far > MOST or math.abs(way.Y) > STEP then
		return false
	end
	local dir = flat.Unit
	if one.LookVector:Dot(dir) < FACES or other.LookVector:Dot(-dir) < FACES then
		return false
	end
	self.last[who] = os.clock()
	local at = one.Position + way / 2 + Vector3.new(0, HIGH, 0)
	for _, walker in { a, b } do
		walker:Pose("five")
		walker.Hero:Do("five", { at = at })
	end
	task.delay(Wear.Poses.Deeds.LIST.five.hits, function()
		-- One of them may have gone on meanwhile: then the other one has clapped the air.
		if not a.Hero._gone and not b.Hero._gone and a._gesture == "five" and b._gesture == "five" then
			local stage = self.ctx.Stage
			stage.Sound:Play("tap", { at = at, volume = 0.9 })
			stage.Fx:Burst("stars", at, { size = 0.8 })
			if a._own or b._own then
				stage.Buzz("light")
			end
		end
	end)
	return true
end

return Fives
