--[[
	Bowl: way 18, "puddle" (design/wild/WAYS.md). A bowl of stone stands at your gate. Slide one or three of your lights into it: they
	are lent only while you are away. After two hours away somebody sits in it, warm and round: a horse for one light, a house for three.

	Save      bowl = false | { lights = 1 | 3, away = seconds so far, left = unix | false }
	          gate = true: the bowl stands there

		Bowl.new({ ctx, Wild, Big, Mount, Friends, Home }) -> way
		way:Put(player, lights) -> why?     0 takes them out again
		way:Came(player)   way:Left(player)   way:Step(now)      once a second
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Wild.Config)

local Bowl = {}
Bowl.__index = Bowl

local WAY = "puddle"
local LINES = { "twinklet", "nullkit", "cometkit" }

function Bowl.new(env): any
	-- sits = { [player] = { key, wish, size } }, woke = { [player] = { x, z, at } | true = she is up }
	return setmetatable({ env = env, sits = {}, woke = {} }, Bowl)
end

-- She wakes beside the bowl. Whoever sits in it waits until she has taken a step of her own, or for as long as a yawn takes.
local STEP, JUMP, YAWN = 2.5, 60, 25
function Bowl:_up(player: any): boolean
	local was = self.woke[player]
	if was == true then
		return true
	end
	local at, now = self.env.Mount:Where(player), self.env.ctx:Exact()
	if not at then
		return false
	end
	local far = if was then math.sqrt((at.x - was.x) ^ 2 + (at.z - was.z) ^ 2) else 0
	if not was or far > JUMP then -- somebody has put her there: that was no step
		self.woke[player] = { x = at.x, z = at.z, at = if was then was.at else now }
		return false
	elseif far > STEP or now - was.at > YAWN then
		self.woke[player] = true
		return true
	end
	return false
end

local function gate(self, player: any): (number?, number?)
	local Home = self.env.Home()
	if not Home then
		return nil, nil
	end
	return Home:Spot(player, Config.BOWL.x, Config.BOWL.z)
end

local function near(self, player: any): boolean
	local at, x, z = self.env.Mount:Where(player), gate(self, player)
	return at ~= nil and x ~= nil and (at.x - x) ^ 2 + (at.z - (z :: number)) ^ 2 < Config.BOWL.reach ^ 2
end

function Bowl:Put(player: any, lights: number): string?
	local env = self.env
	local save = env.ctx:Section(player)
	if
		lights == 2
		or not near(self, player)
		or self.sits[player]
		or save.bowl and save.bowl.away >= Config.BOWL.away
		or not save.gate
	then
		return "Not just now."
	elseif lights > 0 and not env.Wild:Ready(player, WAY) then
		return "The bowl is still warm. Come back later."
	elseif lights > env.Big:Pool(player) then
		return "Not enough lights yet."
	end
	local was = save.bowl
	save.bowl = if lights == 0
		then false
		else { lights = lights, away = if was then was.away else 0, left = false }
	env.ctx:Dirty(player, "bowl")
	return nil
end

function Bowl:Left(player: any)
	local env = self.env
	self.woke[player] = nil
	local sits = self.sits[player]
	if sits then
		env.Wild:Remove(sits.key, "time") -- it sits there again when she is back
		self.sits[player] = nil
	end
	local bowl = env.ctx:Section(player).bowl
	if bowl then
		bowl.left = env.ctx:Exact()
		env.ctx:Dirty(player, "bowl")
	end
end

-- seen = when the server last saved her: after a crash nobody has written down that she left.
function Bowl:Came(player: any, seen: number?)
	local bowl = self.env.ctx:Section(player).bowl
	local left = bowl and (bowl.left or seen)
	if left then
		bowl.away += math.max(0, self.env.ctx:Exact() - left)
		bowl.left = false
		self.env.ctx:Dirty(player, "bowl")
	end
end

-- In the morning it says so: the bowl hops when somebody lies in it (Home:Morning asks when she wakes at home).
function Bowl:_tell()
	local Home = self.env.Home()
	if self.told or not Home or not Home.Morning then
		return
	end
	self.told = true
	Home:Morning("bowl", function(player)
		local bowl = self.env.ctx:Section(player).bowl
		if not bowl or bowl.away < Config.BOWL.away then
			return nil
		end
		local x, z = gate(self, player)
		return if x then { x = x, z = z, act = "hop" } else nil
	end)
end

function Bowl:Step()
	local env = self.env
	self:_tell()
	for _, player in env.ctx:Players() do
		local save = env.ctx:Section(player)
		local bowl, sits, up = save.bowl, self.sits[player], self:_up(player)
		if not save.gate and env.Wild:Played(player) >= Config.BOWL.after then
			save.gate = true
			env.ctx:Dirty(player, "gate")
		end
		if not bowl or bowl.away < Config.BOWL.away then
			continue
		end
		if not sits then
			local x, z = gate(self, player)
			local at = env.Mount:Where(player)
			if x and at then
				local size = if bowl.lights >= 3 then 2 else 1
				local wish = env.Friends:Wish(player, LINES, at.land)
					or { line = LINES[1], stuff = "ink", known = true }
				local key = env.Wild:Spawn({
					line = wish.line,
					stuff = wish.stuff,
					size = size,
					x = x,
					z = z,
					way = WAY,
					only = player.UserId,
				})
				if key then
					env.Wild:Tell(key, "curl", 1e6)
					self.sits[player] = { key = key, wish = wish, size = size }
				end
			end
		elseif not sits.till and up and near(self, player) then
			-- Its moment: it turns to her and waves, and the lights go into it one by one (client/Bowl).
			sits.till = env.ctx:Exact() + Config.BOWL.moment
			env.Wild:Tell(sits.key, "wave", Config.BOWL.moment + 1)
			local at = env.Mount:Where(player)
			env.Wild:Face(sits.key, at.x, at.z)
		elseif sits.till and env.ctx:Exact() >= sits.till then
			self.sits[player] = nil
			save.bowl = false
			env.ctx:Dirty(player, "bowl")
			env.Wild:Rest(player, WAY)
			env.Wild:Remove(sits.key, "joined")
			env.Wild:Give(player, WAY, sits.wish, sits.size)
		end
	end
end

return Bowl
