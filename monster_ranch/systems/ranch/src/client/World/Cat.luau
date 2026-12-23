--[[
	Cat: she is the gate. Her eyes follow whoever comes, her head leans to him, an ear twitches, she blinks. How she is put
	together: shared/Gate.luau.

		Cat.put(put, own)            put(name, cframe, options) for each piece; options.as names those that move;
		                             own = false: she does not blink
		local cat = Cat.new(ctx, plot, pieces)     pieces = { [as] = thing }
		cat:Step(dt, me)             me = the player in the frame of the plot, or nil
]]
local replicated = game:GetService("ReplicatedStorage")
local Gate = require(replicated.Systems.Ranch.Gate)
local Ranch = require(replicated.Content.Ranch)
local Spring = require(replicated.Packages.Spring)

local Cat = {}
Cat.__index = Cat

local AT = CFrame.new(Ranch.GATE)
local TAIL = CFrame.new(7.4, 0, 1.8)
local NEAR = 48 -- so far she looks after somebody
local AWAY = CFrame.new(0, -60, 0)

function Cat.put(put: any, own: boolean?)
	put("toon/gate", AT)
	local head = AT * CFrame.new(Gate.HEAD)
	put("toon/gate_head", head, { as = "head" })
	for side = 1, 2 do
		put("toon/gate_ear", head * Gate.EAR[side], { as = "ear" .. side, shadow = false })
		if own then
			put("toon/gate_lid", AT * AWAY, { as = "lid" .. side, shadow = false })
		end
	end
	for index = 1, 4 do
		local side, front = index % 2 * 2 - 1, if index > 2 then 1 else -1
		local look = head * Gate.eye(side, front, -0.25 * side, -0.5)
		put("toon/gate_pupil", look, { as = "eye" .. index, shadow = false })
	end
	put("toon/gate_tail", AT * TAIL, { as = "tail", shadow = false })
end

function Cat.new(ctx: any, plot: CFrame, pieces: any): any
	return setmetatable({
		ctx = ctx,
		plot = plot,
		pieces = pieces,
		x = Spring.new(0, 1.6, 0.8),
		y = Spring.new(-0.5, 1.6, 0.8),
		perk = Spring.new(0, 2, 0.35),
		ears = { Spring.new(0, 4.5, 0.25), Spring.new(0, 4.5, 0.25) },
		time = 0,
		twitch = 2,
		blink = 3,
		shut = 0,
		front = -1,
		under = false,
	}, Cat)
end

function Cat:Step(dt: number, me: Vector3?)
	local pieces = self.pieces
	if not pieces.head or not pieces.tail then
		return
	end
	self.time += dt
	local time = self.time
	local close = 0
	if me then
		local way = me - (Ranch.GATE + Gate.HEAD)
		local far = math.sqrt(way.X * way.X + way.Z * way.Z)
		if far < NEAR then
			close = 1 - far / NEAR
			if math.abs(way.Z) > 1.5 then
				self.front = if way.Z > 0 then 1 else -1
			end
			local ahead = math.max(3, math.abs(way.Z))
			self.x.Goal = math.clamp(way.X * self.front / ahead * 1.3, -1, 1)
			self.y.Goal = math.clamp(way.Y / ahead * 1.2, -1, 0.6)
		end
		-- Somebody walks through under her chin.
		local under = far < 7
		if under and not self.under then
			self.perk:Kick(5)
			self.ears[1]:Kick(9)
			self.ears[2]:Kick(-9)
			self.shut = 0.35
			self.ctx.Stage.Sound:Play("purr", { at = (self.plot * AT * CFrame.new(Gate.HEAD)).Position })
		end
		self.under = under
	end
	if close == 0 then
		-- Nobody there: she watches the clouds go by.
		self.x.Goal, self.y.Goal = 0.7 * math.sin(time * 0.31), 0.25 * math.sin(time * 0.23)
	end
	self.perk.Goal = if close > 0.45 then 1 else 0
	if time > self.twitch then
		self.twitch = time + 1.6 + 3.1 * ((time * 0.618) % 1)
		self.ears[1 + math.floor(time * 7) % 2]:Kick(if math.floor(time * 3) % 2 == 0 then 11 else -11)
	end
	if time > self.blink then
		self.blink = time + 2.4 + 3 * ((time * 0.377) % 1)
		self.shut = 0.14
	end
	self.x:Step(dt)
	self.y:Step(dt)
	self.perk:Step(dt)
	self.ears[1]:Step(dt)
	self.ears[2]:Step(dt)
	local wasShut = self.shut > 0
	self.shut = math.max(0, self.shut - dt)
	self.odd = not self.odd
	if self.odd and not wasShut then
		return
	end
	local x, y, perk = self.x.Position, self.y.Position, self.perk.Position
	local much = if self.ctx.Prefs.Motion() then 1 else 0.3
	local lean = -0.07 * x * self.front * much
	local head = self.plot
		* AT
		* CFrame.new(Gate.HEAD + Vector3.new(0, 0.14 * math.sin(time * 1.4) * much + 0.25 * perk, 0))
		* CFrame.Angles(
			-0.05 * y * self.front * much,
			0.16 * x * self.front * much,
			lean + 0.02 * math.sin(time * 0.9) * much
		)
	pieces.head:PivotTo(head)
	for side = 1, 2 do
		local out = if side == 1 then 1 else -1
		pieces["ear" .. side]:PivotTo(
			head * Gate.EAR[side] * CFrame.Angles(0, 0, 0.14 * perk * -out + 0.5 * self.ears[side].Position)
		)
	end
	for index = 1, 4 do
		local side, front = index % 2 * 2 - 1, if index > 2 then 1 else -1
		local thing = pieces["eye" .. index]
		if thing then
			thing:PivotTo(head * Gate.eye(side, front, x, y))
		end
	end
	if wasShut then
		for side = 1, 2 do
			local lid = pieces["lid" .. side]
			lid:PivotTo(
				if self.shut > 0
					then head * Gate.socket(side * 2 - 3, self.front) * CFrame.new(0, 0, 0.3)
					else self.plot * AWAY
			)
		end
	end
	pieces.tail:PivotTo(
		self.plot
			* AT
			* TAIL
			* CFrame.Angles(
				0.05 * math.sin(time * 1.1),
				0.25 * math.sin(time * 0.8),
				(0.09 + 0.08 * perk) * math.sin(time * (1.5 + perk))
			)
	)
end

return Cat
