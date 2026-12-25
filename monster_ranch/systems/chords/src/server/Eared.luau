--[[
	Eared, server: way 30. A land where somebody may have this way has one cloud with ears; whoever stands under its rain takes one home.

		local way = Eared.new(env)      way:Look(now)  way:Step(now)  way:Begin(player)  way:Where(player, land)
		way:Soaked(told)                Clouds.Soaked: { land, coat, x, z, under = { userId } }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Systems.Chords.Eared)

local Eared = {}
Eared.__index = Eared

local WAY = Rules.WAY

function Eared.new(env: any): any
	return setmetatable({ env = env, runs = {}, lands = {}, count = 0 }, Eared)
end

function Eared:_clouds(): any
	local Clouds = self.env.ctx:GetSystem("Clouds")
	return Clouds and Clouds.Ear and Clouds or nil
end

-- One sits in the puddle for her already: no second cloud grows ears meanwhile.
function Eared:_sits(player: any): boolean
	for _, run in self.runs do
		if table.find(run.people, player) then
			return true
		end
	end
	return false
end

function Eared:Look(now: number)
	local env, Clouds = self.env, self:_clouds()
	if not Clouds then
		return
	end
	for _, player in env.ctx:Players() do
		local here = env.Mount:Where(player)
		if
			here
			and here.land
			and env.Wants(player, WAY)
			and not self:_sits(player)
			and Clouds:Ear(here.land)
		then
			self.lands[here.land] = now + 30
		end
	end
	for land, till in table.clone(self.lands) do
		local one = Clouds:Eared(land)
		if not one then
			self.lands[land] = nil
		elseif now > till and not one.by then -- nobody loses the cloud that is in her paws
			Clouds:Ear(land, false)
			self.lands[land] = nil
		end
	end
end

function Eared:Where(player: any, land: string?): any
	local here, Clouds = self.env.Mount:Where(player), self:_clouds()
	local to = land or here and here.land
	if not Clouds or not to or not Clouds:Ear(to) then
		return nil
	end
	self.lands[to] = math.max(self.lands[to] or 0, self.env.ctx:Exact() + Rules.KEEPS)
	local one = Clouds:Eared(to)
	return one and { x = one.x, z = one.z }
end

function Eared:Begin(player: any): string?
	local here, Clouds = self.env.Mount:Where(player), self:_clouds()
	local id = Clouds and here and Clouds:Ear(here.land)
	if id then
		self.lands[here.land] = self.env.ctx:Exact() + Rules.KEEPS
	end
	return id
end

function Eared:Soaked(told: any)
	local env, people = self.env, {}
	for _, user in told.under do
		local player = env.ctx:PlayerByUserId(user)
		if player and env.Wild:Ready(player, WAY) then
			table.insert(people, player)
		end
	end
	if not people[1] then
		return
	end
	local wish = env.Friends:Wish(people[1], Rules.LINES, told.land)
	local who = wish or { line = Rules.LINES[1], stuff = env.Home(told.land).stuff }
	local coat = told.coat or nil
	local key = env.Wild:Spawn({
		line = who.line,
		stuff = who.stuff,
		coat = coat,
		size = 0,
		x = told.x,
		z = told.z,
		way = WAY,
		life = 60,
	})
	self.count += 1
	local id, now = "c" .. self.count, env.ctx:Exact()
	local row =
		{ land = told.land, key = key or false, x = told.x, z = told.z, coat = coat or false, at = now }
	self.runs[id] = { row = row, line = who.line, people = people, act = 0 }
	env.ctx:Global().soaked[id] = row
	env.ctx:DirtyGlobal("soaked", id)
end

function Eared:Step(now: number)
	local env = self.env
	for id, run in table.clone(self.runs) do
		local row = run.row
		local step = Rules.ACTS[run.act + 1]
		if step and now >= row.at + step[1] then
			run.act += 1
			if row.key then
				env.Wild:Tell(row.key, step[2], 2)
			end
		end
		if now < row.at + Rules.SITS then
			continue
		end
		self.runs[id] = nil
		env.ctx:Global().soaked[id] = nil
		env.ctx:DirtyGlobal("soaked", id)
		if row.key then
			env.Wild:Remove(row.key, "joined")
		end
		for _, player in run.people do
			if env.ctx:PlayerByUserId(player.UserId) == player and env.Wild:Ready(player, WAY) then
				env.Give(player, WAY, { run.line, table.unpack(Rules.LINES) }, row.land, 0, row.coat or nil)
			end
		end
	end
end

return Eared
