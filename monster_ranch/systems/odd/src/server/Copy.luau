--[[
	Copy, server: way 16, one player too many. Somebody in her clothes does what she does, a beat late. Three different sizes that it has not done
	yet, and it is tangled. Every phone draws it in the clothes of whoever looks, so no player ever sees another one made fun of.

	Global    copies = { [c<n>] = { x, z, size, after = user | false, tries } }        where it stands or trots to; how large it is now
	Told      waves { key }                 it has caught up
	          tangled { key, x, z, line, stuff }        for each who is there: it falls over, and this one sits there and laughs
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Odd.Config)
local Rules = require(ReplicatedStorage.Systems.Odd.Rules)

local WAY = "extraPlayer"
local COPY = Config.COPY
local ALONE = 260 -- studs: nobody so near, nobody there
local ONE = 400 -- studs between two of them

local Copy = {}
Copy.__index = Copy

local function tall(size: number): number
	return Big.SIZES[size + 1].studs
end

local function far(a: any, b: any): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

function Copy.new(shelf: any): any
	shelf.ctx:Global().copies = {}
	return setmetatable({ shelf = shelf, runs = {}, next = 1, at = 0 }, Copy)
end

function Copy:_show(key: string)
	local run = self.runs[key]
	self.shelf.ctx:Global().copies[key] = if run
		then { x = run.x, z = run.z, size = run.size, after = run.after or false, tries = run.tries }
		else nil
	self.shelf.ctx:DirtyGlobal("copies", key)
end

local function told(self, player: any, news: any)
	news.way = WAY
	self.shelf.ctx.Net:Fire(player, "Told", news)
end

-- ─── It comes ────────────────────────────────────────────────────────────────────────

-- Whose it is: the one it came for. Everybody around may play.
function Copy:_of(player: any): (string?, any)
	for key, run in self.runs do
		if run.owner == player then
			return key, run
		end
	end
	return nil, nil
end

function Copy:Begin(player: any): boolean
	local shelf = self.shelf
	local at = shelf.Mount:Where(player)
	if not at or self:_of(player) then
		return false
	end
	local x, z = shelf.Spot(at.x, at.z, COPY.from[1], COPY.from[2], 7)
	if not x then
		return false
	end
	local key = "c" .. self.next
	self.next += 1
	self.runs[key] = {
		owner = player,
		x = x,
		z = z,
		home = { x = x, z = z }, -- over this its cap hangs, wherever it trots
		size = COPY.size,
		after = false,
		tries = 0,
		queue = {},
		seen = shelf.ctx:Exact(),
	}
	self:_show(key)
	return true
end

function Copy:Now(player: any): any
	local _, run = self:_of(player)
	return run
end

function Copy:Look(_: number, player: any)
	local body = self.shelf.Body(player)
	if not body or self:_of(player) then
		return
	end
	for _, run in self.runs do
		if far(run, body) < ONE then
			return -- there is one already; it plays with everybody
		end
	end
	self:Begin(player)
end

function Copy:Where(player: any, land: string?): any
	local _, run = self:_of(player)
	if not run and self:Begin(player) then
		_, run = self:_of(player)
	end
	return if run and (not land or self.shelf.Land:At(run.x, run.z) == land)
		then { x = run.x, z = run.z }
		else nil
end

-- ─── It does what she did ────────────────────────────────────────────────────────────

local function reach(run: any, body: any): number
	return COPY.near + (tall(run.size) + body.tall) / 2
end

function Copy:Sized(player: any, size: number)
	local body = self.shelf.Body(player)
	if not body then
		return
	end
	local now = self.shelf.ctx:Exact()
	for key, run in self.runs do
		if run.over or far(run, body) > reach(run, body) then
			continue
		end
		if run.after ~= player.UserId then
			run.after = player.UserId
			table.clear(run.queue) -- it has eyes for one only: the one who popped last
			self:_show(key)
		end
		run.waves = nil
		local last = run.queue[#run.queue]
		local due = now + Rules.delay(run.tries)
		table.insert(run.queue, { size = size, due = math.max(due, if last then last.due + 0.35 else 0) })
		if Rules.tangled(run.queue) then
			self:_tangled(key, run)
		end
	end
end

function Copy:_tangled(key: string, run: any)
	local shelf = self.shelf
	local land = shelf.Land:At(run.x, run.z)
	run.over = shelf.ctx:Exact() + COPY.falls
	local first = nil
	for _, player in shelf.ctx:Players() do
		local at = shelf.Mount:Where(player)
		if not at or far(run, at) > ALONE then
			continue
		end
		local body = shelf.Body(player)
		local hers = body and far(run, body) < reach(run, body) and shelf.Wild:Ready(player, WAY)
		local who = shelf.Who(player, WAY, land)
		first = first or who
		told(self, player, {
			what = "tangled",
			key = key,
			x = run.x,
			z = run.z,
			line = if hers then who.line else first.line,
			stuff = who.stuff,
		})
		if hers then
			shelf.Give(player, WAY, who, Config.EGG, COPY.falls)
		end
	end
end

-- Whom it looks at: the one it copies, else whoever is nearest.
function Copy:_friend(run: any): any
	local best, most = nil, math.huge
	for _, player in self.shelf.Mount:Within(run.x, run.z, ALONE) do
		local body = self.shelf.Body(player)
		if body then
			local d = far(run, body) * (if player.UserId == run.after then 0.3 else 1)
			if d < most then
				best, most = body, d
			end
		end
	end
	return best
end

-- It trots along when she walks away, and keeps so far from her that one sees both.
function Copy:_trots(key: string, run: any, body: any, dt: number)
	local d = far(run, body)
	local keep = 13 + 0.75 * (body.tall + tall(run.size))
	if d < keep * 1.7 + 8 and not (run.goes and d > keep) then
		run.goes = false
		return
	end
	if d > 200 or not run.after and d > COPY.near then
		return -- it waits where it stands; it knows its place
	end
	run.goes = true
	local step = math.min(Big.SIZES[run.size + 1].speed * 0.8 * dt, d - keep)
	if step > 0 then
		local x, z = run.x + (body.x - run.x) / d * step, run.z + (body.z - run.z) / d * step
		if self.shelf.Land:Floor(x, z) > -0.5 then
			run.x, run.z = x, z
			self:_show(key)
		end
	end
end

function Copy:Step(now: number)
	local dt = math.clamp(now - self.at, 0, 0.6)
	self.at = now
	for key, run in self.runs do
		if run.over then
			if now >= run.over then
				self.runs[key] = nil
				self:_show(key)
			end
			continue
		end
		local late = run.queue[1]
		if late and now >= late.due then
			table.remove(run.queue, 1)
			run.size = late.size
			self:_show(key)
			run.waves = if run.queue[1] then nil else now + COPY.waves
		elseif run.waves and now >= run.waves then
			run.waves = nil
			run.tries += 1
			self:_show(key)
			for _, player in self.shelf.Mount:Within(run.x, run.z, ALONE) do
				told(self, player, { what = "waves", key = key })
			end
		end
		local body = self:_friend(run)
		if body then
			run.seen = now
			self:_trots(key, run, body, dt)
		elseif
			not self.shelf.ctx:IsReady(run.owner)
			or now > run.seen + COPY.leaves and not self.shelf.Capped(run.owner, WAY)
		then
			self.runs[key] = nil
			self:_show(key)
		end
	end
end

function Copy:Gone(player: any)
	for key, run in self.runs do
		if run.after == player.UserId then
			run.after = false
			table.clear(run.queue)
			self:_show(key)
		end
	end
end

return Copy
