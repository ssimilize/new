--[[
	Noses, server: two are bigger than one (design/wild/NUMBERS.md 21.13). When the monsters of two players stand before each other and
	look at each other, their noses touch: a kiss, and one light more for each of them for 90 seconds (Big:Shine). Each pair is paid
	once a day of the land, and nobody has more than two such lights; the kiss itself comes every time they meet again.
	A rider of the land does it too, so that an empty server has it as well (Mount:RegisterNoses).

		local noses = Noses.new(ctx, where)      where(player) -> { x, y, z, r, tall } | nil: she rides, stands still and nobody has her
		noses:Register(name, fn(x, z, reach) -> { { id, x, z, r?, tall } })      r: which way it looks; nil: it looks at whoever comes
		noses:Look()                             twice a second
		noses:Gone(player)

	The laziest cheat: walking to and fro before a friend. The pair has its day, the two lights have their number.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rules = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Mount.Config)
local Providers = require(ReplicatedStorage.Packages.Providers)

local sin, cos, max = math.sin, math.cos, math.max

local Noses = {}
Noses.__index = Noses

function Noses.new(ctx: any, where: (any) -> any): any
	return setmetatable({
		ctx = ctx,
		where = where,
		riders = Providers.new("Mount.Noses"),
		paid = {}, -- [pair] = true: today, `day`
		day = 0,
		close = {}, -- [pair] = when it was seen last: they have not parted since
		swept = 0,
		shines = {}, -- [player] = { [who] = when that light goes }
	}, Noses)
end

function Noses:Register(name: string, fn: (number, number, number) -> any)
	return self.riders:Register(name, fn)
end

-- How far it is from nose to nose, in shares of what two noses may have between them: up to 1 they touch.
local function gap(a: any, b: any): number
	local dx, dz = b.x - a.x, b.z - a.z
	local far = math.sqrt(dx * dx + dz * dz)
	local reach = (a.tall + b.tall) * 0.5 * Config.NOSES.reach + Config.NOSES.studs
	if (a.y and b.y) and math.abs(a.y - b.y) > max(a.tall, b.tall) then
		return math.huge
	end
	return far / reach
end

local function sees(a: any, b: any): boolean
	if not a.r then
		return true
	end
	local dx, dz = b.x - a.x, b.z - a.z
	local far = math.sqrt(dx * dx + dz * dz)
	return far > 0.1 and (-sin(a.r) * dx - cos(a.r) * dz) / far > Config.NOSES.sees
end

-- A light for her, unless two of them are there already.
function Noses:_lights(player: any, who: string): boolean
	local now, mine, count = self.ctx:Exact(), self.shines[player] or {}, 0
	for name, till in mine do
		if till <= now then
			mine[name] = nil
		else
			count += 1
		end
	end
	if count >= Config.NOSES.most then
		return false
	end
	mine[who] = now + Rules.BACK
	self.shines[player] = mine
	self.ctx:GetSystem("Big"):Shine(player, 1, "nose_" .. who, Rules.BACK)
	return true
end

function Noses:_meet(pair: string, a: any, b: any)
	local ctx = self.ctx
	if gap(a, b) > (if self.close[pair] then Config.NOSES.part else 1) then
		self.close[pair] = nil
		return
	elseif self.close[pair] then
		self.close[pair] = ctx:Exact()
		return
	elseif not (sees(a, b) and sees(b, a)) then
		return
	end
	self.close[pair] = ctx:Exact()
	local day = math.floor(ctx:Exact() / Lands.DAY)
	if self.day ~= day then -- every day brings new wild ones: yesterday's are forgotten
		self.day = day
		table.clear(self.paid)
	end
	local lights = { false, false }
	if not self.paid[pair] then
		lights[1] = self:_lights(a.player, b.id)
		lights[2] = b.player ~= nil and self:_lights(b.player, a.id)
		if lights[1] or lights[2] then
			self.paid[pair] = true
		end
	end
	ctx.Net:FireAll("Noses", {
		a = a.player.UserId,
		b = if b.player then b.player.UserId else false,
		rider = if b.player then false else b.id,
		x = b.x,
		z = b.z,
		lights = lights,
	})
	ctx.Bus:Publish("Nosed", a.player, { other = b.id, light = lights[1] })
	if b.player then
		ctx.Bus:Publish("Nosed", b.player, { other = a.id, light = lights[2] })
	end
end

function Noses:Look()
	local here = {}
	for _, player in self.ctx:Players() do
		local one = self.where(player)
		if one then
			one.player, one.id = player, "u" .. player.UserId
			table.insert(here, one)
		end
	end
	for index, a in here do
		for other = index + 1, #here do
			local b = here[other]
			self:_meet(if a.id < b.id then a.id .. b.id else b.id .. a.id, a, b)
		end
		for _, list in self.riders:List(a.x, a.z, a.tall * 2 + 60) do
			for _, b in list do
				self:_meet(a.id .. b.id, a, b)
			end
		end
	end
	local now = self.ctx:Exact()
	if now - self.swept > 60 then -- one of the two is far away or no more
		self.swept = now
		for pair, seen in self.close do
			if now - seen > 60 then
				self.close[pair] = nil
			end
		end
	end
end

function Noses:Gone(player: any)
	self.shines[player] = nil
	local id = "u" .. player.UserId
	for pair in self.close do
		if string.find(pair, id, 1, true) then
			self.close[pair] = nil
		end
	end
end

return Noses
