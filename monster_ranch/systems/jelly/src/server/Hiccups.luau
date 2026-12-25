--[[
	Hiccups, server: one with the hiccups sits near everybody for whom this way is open (rules: shared/Hic), at the lagoon on the shore
	by the tubs. Everybody sees it and may help: whoever stands in front of it and is no kitten keeps its eyes on herself.

		local way = Hiccups.new({ ctx, Wild, Big, Mount, Friends })
		way:Look()                      every few seconds: is there somebody for whom one should have the hiccups?
		way:Step(now, dt)               five times a second
		way:Grew(player, key, was, size)
		way:Begin(player, at?) -> key   for specs too: at = { x, z }
		way.runs[key]                   { beat = of the last hic, till = of the next one, r, crept = { [player] }, tries = { [user] } }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Hic = require(ReplicatedStorage.Systems.Jelly.Hic)
local Place = require(ReplicatedStorage.Systems.Jelly.Place)

local Hiccups = {}
Hiccups.__index = Hiccups

local HIDDEN = 90 -- studs: so far from everybody it arrives
local REACH = 260
local FROM = 0.9 -- seconds a kitten may be gone when the house is there: the message takes its time
local HELPED = 40

function Hiccups.new(env: any): any
	return setmetatable({ env = env, runs = {}, last = {}, count = 0 }, Hiccups)
end

local function spot(self: any, here: any): any
	local env = self.env
	local x, z = here.x, here.z
	if here.land == "jelly" then
		x, z = Place.TUBS.x, Place.TUBS.z
		if (x - here.x) ^ 2 + (z - here.z) ^ 2 > 500 * 500 then
			return nil
		end
	end
	for _, one in env.Wild:Clearing(x, z, REACH) do
		if #env.Mount:Within(one.x, one.z, HIDDEN) == 0 then
			return one
		end
	end
	return nil
end

function Hiccups:Begin(player: any, at: any?): string?
	local env = self.env
	local here = env.Mount:Where(player)
	local wish = here and env.Friends:Wish(player, Hic.LINES, here.land)
	local to = wish and (at or spot(self, here))
	if not to then
		return nil
	end
	self.count += 1
	local seed = player.UserId % 97 + self.count
	local r = seed % 6
	local key = env.Wild:Spawn({
		line = wish.line,
		stuff = wish.stuff,
		size = 1,
		x = to.x,
		z = to.z,
		r = r,
		way = Hic.WAY,
		life = Hic.LIFE,
	})
	if key then
		local now = env.ctx:Exact()
		local beat = math.ceil(now * 2) + 6
		self.runs[key] = {
			line = wish.line,
			land = here.land,
			x = to.x,
			z = to.z,
			seed = seed,
			n = 0,
			beat = beat - 6,
			till = beat,
			r = r,
			turns = now + Hic.LISTENS,
			calm = now + 3,
			crept = {},
			small = {},
			tries = {},
		}
	end
	return key
end

function Hiccups:Look()
	local env = self.env
	for _, player in env.ctx:Players() do
		local here = env.Mount:Where(player)
		if here and env.Wild:Ready(player, Hic.WAY) and env.Wild:Played(player) >= Hic.OPENS then
			local taken = false
			for _, run in self.runs do
				taken = taken or run.land == here.land
			end
			if not taken then
				self:Begin(player)
			end
		end
	end
end

-- Two or three steps, and it looks the other way; it never strays from its place.
local function turn(self: any, key: string, run: any, one: any, r: number, now: number)
	local x, z = one.x - math.sin(r) * 3, one.z - math.cos(r) * 3
	if (x - run.x) ^ 2 + (z - run.z) ^ 2 > 14 * 14 then
		r = math.atan2(-(run.x - one.x), -(run.z - one.z))
		x, z = one.x - math.sin(r) * 3, one.z - math.cos(r) * 3
	end
	run.r, run.turns = r, now + Hic.LISTENS
	self.env.Wild:Tell(key, "sit", 30, x, z)
end

local function slip(self: any, key: string, run: any, player: any, now: number)
	run.tries[player.UserId] = (run.tries[player.UserId] or 0) + 1
	table.clear(run.crept)
	run.calm, run.shy = now + Hic.AGAIN, true
	self.env.Wild:Tell(key, "surprised", 3)
end

local function cured(self: any, key: string, run: any, player: any)
	local env = self.env
	local one = env.Wild:Get(key)
	self.runs[key] = nil
	env.Wild:Tell(key, "cheer", 2)
	env.Wild:Remove(key, "joined")
	-- Whoever made faces has frightened it as well. And nobody is given it whose own way still rests, not even who cured it.
	for _, friend in env.Mount:Within(one.x, one.z, HELPED) do
		if env.Wild:Ready(friend, Hic.WAY) then
			local wish = env.Friends:Wish(friend, { run.line, table.unpack(Hic.LINES) }, run.land)
			env.Wild:Rest(friend, Hic.WAY) -- first: whatever asks again meanwhile finds the way closed
			env.Wild:Give(friend, Hic.WAY, wish or { line = run.line, known = true }, 0)
		end
	end
	env.ctx.Bus:Publish("Cured", player, { line = run.line })
end

function Hiccups:Grew(player: any, key: string, was: number, size: number)
	local env = self.env
	if size - was < Hic.BIGGER or env.Mount:Lead(player) ~= key then
		return
	end
	local here, now = env.Mount:Where(player), env.ctx:Exact()
	for id, run in self.runs do
		local one = env.Wild:Get(id)
		local small = run.small[player]
		if one and small and now - small < FROM and now >= run.calm then
			if (here.x - one.x) ^ 2 + (here.z - one.z) ^ 2 < (Hic.NEAR + 4) ^ 2 then
				local beat = now * 2
				local what = Hic.fright(
					run.crept[player] or 0,
					beat - run.beat,
					run.till - beat,
					run.tries[player.UserId] or 0
				)
				if what == "cured" then
					cured(self, id, run, player)
				else
					slip(self, id, run, player, now)
				end
			end
		end
	end
end

function Hiccups:Step(now: number, dt: number)
	local env = self.env
	local speeds = {}
	for _, player in env.ctx:Players() do
		local at, last = env.Mount:Where(player), self.last[player]
		if at then
			speeds[player] = if last then math.sqrt((at.x - last.x) ^ 2 + (at.z - last.z) ^ 2) / dt else 0
			self.last[player] = { x = at.x, z = at.z }
		end
	end
	for player in self.last do
		if not speeds[player] then
			self.last[player] = nil
		end
	end
	for key, run in self.runs do
		local one = env.Wild:Get(key)
		if not one then
			self.runs[key] = nil
			continue
		end
		local beat = now * 2
		if beat >= run.till then
			run.n += 1
			run.beat, run.till = run.till, run.till + Hic.gap(run.seed, run.n)
			run.down = now + 1
			env.Wild:Tell(key, "boing", 1)
		elseif run.down and now >= run.down then
			run.down = nil
			env.Wild:Tell(key, "sit", 30)
		end
		local faces, nearest = nil, Hic.FACES
		for _, player in env.Mount:Within(one.x, one.z, Hic.FACES) do
			local at = env.Mount:Where(player)
			local lead = env.Mount:Lead(player)
			local size = if lead then env.Big:Size(lead) else 0
			local dx, dz = at.x - one.x, at.z - one.z
			local far = math.sqrt(dx * dx + dz * dz)
			if size > 0 then
				if far < nearest and not run.small[player] then
					faces, nearest = at, far
				end
			elseif now < run.calm then
				run.small[player] = nil
			elseif Hic.sneaks(dx, dz, one.r, size, speeds[player] or 0) then
				run.small[player] = now
				run.crept[player] = (run.crept[player] or 0) + dt
			elseif (run.crept[player] or 0) > 0.6 and Hic.caught(dx, dz, one.r, size) then
				slip(self, key, run, player, now)
			end
		end
		for player, small in run.small do
			if now - small > 3 then
				run.small[player], run.crept[player] = nil, nil
			end
		end
		if run.shy and now >= run.calm - 1 then
			run.shy = false
			turn(self, key, run, one, Hic.around(one.r, env.ctx.Rng:Next()), now)
		elseif not run.down and now >= run.turns and run.till - beat > 3 then
			if faces then
				turn(self, key, run, one, math.atan2(-(faces.x - one.x), -(faces.z - one.z)), now)
			else
				turn(self, key, run, one, Hic.around(one.r, env.ctx.Rng:Next()), now)
			end
		end
	end
end

return Hiccups
