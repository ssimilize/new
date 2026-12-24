--[[
	Shadow, server: way 9. Late in the day a long shadow lies in the grass, and nobody stands there to throw it. Whoever stands at its feet, as large
	as it is, throws one that covers it: three seconds, three times, each time another size and another place. Then it stands up.

	Save      evenings = n                      how often it has gone home without having met her: from the third on it does not run away
	Global    shades = { [s<n>] = { x, z, size, side, fit = second it began to fit | false, tries, step, heads } }      x, z: its feet; it falls
	                                            to side (1: toward +X, evening; -1: morning); fit after the clock of the server
	Told      shrug { key }                     an ear stuck out
	          stands { key, x, z, size, side, line, stuff }        for each who is there: this one it was

	Two heads: when two were there for whom it was open. It then takes two of the right size; if one of them leaves, one head goes with her.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Odd.Config)
local Rules = require(ReplicatedStorage.Systems.Odd.Rules)

local WAY = "shadow"
local SHADOW = Config.SHADOW
local SEEN = 260
local ROOM = { 5, 8, 14 } -- studs without a tree around its feet: whoever stands there is as large as it is

local Shadow = {}
Shadow.__index = Shadow

local function far(a: any, b: any): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

function Shadow.new(shelf: any): any
	shelf.ctx:Global().shades = {}
	return setmetatable({ shelf = shelf, runs = {}, next = 1 }, Shadow)
end

function Shadow:_show(key: string)
	local run = self.runs[key]
	self.shelf.ctx:Global().shades[key] = if run
		then {
			x = run.x,
			z = run.z,
			size = run.sizes[run.step],
			side = run.side,
			fit = run.fit,
			tries = run.tries,
			step = run.step,
			heads = run.heads,
		}
		else nil
	self.shelf.ctx:DirtyGlobal("shades", key)
end

local function told(self, player: any, news: any)
	news.way = WAY
	self.shelf.ctx.Net:Fire(player, "Told", news)
end

function Shadow:_of(player: any): (string?, any)
	for key, run in self.runs do
		if run.owner == player then
			return key, run
		end
	end
	return nil, nil
end

-- Does it lie well here: level enough along all of its length, and in no water?
function Shadow:_lies(x: number, z: number, side: number, size: number): boolean
	local Land = self.shelf.Land
	local long, y = Big.SIZES[size + 1].studs * SHADOW.long, Land:Height(x, z)
	for step = 1, 4 do
		local high = Land:Height(x + side * long * step / 4, z)
		if high < 0.6 or math.abs(high - y) > 1.5 + long * 0.16 * step / 4 then
			return false
		end
	end
	return true
end

function Shadow:_place(at: any, near: number, reach: number, side: number, size: number): (number?, number)
	for _ = 1, 12 do
		local x, z = self.shelf.Spot(at.x, at.z, near, reach, ROOM[size + 1])
		if x and self:_lies(x, z, side, size) then
			return x, z
		end
	end
	return nil, 0
end

-- ─── It lies there ───────────────────────────────────────────────────────────────────

function Shadow:Begin(player: any): boolean
	local shelf = self.shelf
	local at = shelf.Mount:Where(player)
	if not at or self:_of(player) then
		return false
	end
	local side = if shelf.Land:Hour() < 12 then -1 else 1
	local sizes = Rules.sizes(shelf.ctx.Rng:Next())
	local x, z = self:_place(at, 45, 95, side, 2)
	if not x then
		x, z = shelf.Spot(at.x, at.z, 30, 110, 5)
		if not x then
			return false
		end
	end
	local heads = 1
	for _, other in shelf.Mount:Within(at.x, at.z, SHADOW.near) do
		if other ~= player and shelf.Body(other) and shelf.Open(other, WAY) then
			heads = 2
		end
	end
	local key = "s" .. self.next
	self.next += 1
	local save = shelf.ctx:Section(player)
	self.runs[key] = {
		owner = player,
		x = x,
		z = z,
		home = { x = x, z = z },
		side = side,
		sizes = sizes,
		step = 1,
		fit = false,
		wrong = false,
		tries = 0,
		heads = heads,
		quiet = save ~= nil and (save.evenings or 0) >= 2,
		by = {},
	}
	self:_show(key)
	return true
end

function Shadow:Now(player: any): any
	local _, run = self:_of(player)
	return run
end

local function light(hour: number, capped: boolean): boolean
	return hour >= (if capped then SHADOW.first else SHADOW.hours[1]) and hour < SHADOW.hours[2]
end

function Shadow:Look(_: number, player: any)
	local shelf = self.shelf
	local body = shelf.Body(player)
	if not body or self:_of(player) or not light(shelf.Land:Hour(), shelf.Capped(player, WAY)) then
		return
	end
	for _, run in self.runs do
		if far(run, body) < SEEN * 1.5 then
			return
		end
	end
	self:Begin(player)
end

function Shadow:Where(player: any, land: string?): any
	local _, run = self:_of(player)
	if not run and self:Begin(player) then
		_, run = self:_of(player)
	end
	return if run and (not land or self.shelf.Land:At(run.x, run.z) == land) then run.home else nil
end

-- ─── Two shadows are one ─────────────────────────────────────────────────────────────

function Shadow:_slides(run: any, reach: number)
	local size = run.sizes[run.step]
	local x, z = self:_place(run, reach * 0.8, reach * 1.6, run.side, size)
	if x then
		run.x, run.z = x, z
	end
end

function Shadow:_stands(key: string, run: any)
	local shelf = self.shelf
	local land, size = shelf.Land:At(run.x, run.z), run.sizes[run.step]
	local first
	run.over = shelf.ctx:Exact() + SHADOW.stands
	for _, player in shelf.ctx:Players() do
		local at = shelf.Mount:Where(player)
		if not at or far(run, at) > SEEN then
			continue
		end
		local hers = run.by[player.UserId] and shelf.Wild:Ready(player, WAY)
		local who = shelf.Who(player, WAY, land)
		first = first or who
		local row = if hers then who else first
		told(self, player, {
			what = "stands",
			key = key,
			x = run.x,
			z = run.z,
			size = size,
			side = run.side,
			line = row.line,
			stuff = row.stuff,
		})
		if hers then
			shelf.Give(player, WAY, who, size, SHADOW.stands)
			shelf.ctx:Section(player).evenings = 0
			shelf.ctx:Dirty(player, "evenings")
		end
	end
end

function Shadow:_leaves(key: string, run: any, met: boolean)
	local save = self.shelf.ctx:Section(run.owner)
	if save and met and not run.over then
		save.evenings = (save.evenings or 0) + 1
		self.shelf.ctx:Dirty(run.owner, "evenings")
	end
	self.runs[key] = nil
	self:_show(key)
end

function Shadow:Step(now: number)
	local shelf = self.shelf
	for key, run in self.runs do
		if run.over then
			if now >= run.over then
				self:_leaves(key, run, false)
			end
			continue
		end
		local size = run.sizes[run.step]
		local fits, wrong, near = 0, false, 0
		for _, player in shelf.Mount:Within(run.x, run.z, SEEN) do
			near += 1
			local body = shelf.Body(player)
			if body and far(run, body) <= SHADOW.reach[size + 1] + body.tall * 0.12 then
				if body.size == size then
					fits += 1
					run.by[player.UserId] = true
				else
					wrong = true
				end
			end
		end
		run.met = run.met or near > 0
		if run.heads > 1 then
			local two = 0
			for _, player in shelf.Mount:Within(run.x, run.z, SEEN) do
				two += if shelf.Body(player) then 1 else 0
			end
			if two < 2 then
				run.heads = 1
				self:_show(key)
			end
		end
		if fits >= run.heads then
			run.wrong = false
			if not run.fit then
				run.fit = now
				self:_show(key)
			elseif now - run.fit >= SHADOW.holds then
				run.fit = false
				if run.step >= SHADOW.steps then
					self:_stands(key, run)
				else
					run.step += 1
					self:_slides(run, SHADOW.slides * 1.5)
				end
				self:_show(key)
			end
			continue
		end
		if run.fit then
			run.fit = false -- she has gone, or popped: it breathes out
			self:_show(key)
		end
		if not wrong or fits > 0 then
			run.wrong = false
		elseif not run.wrong then
			run.wrong = now
		elseif now - run.wrong >= SHADOW.waits then
			run.wrong = false
			run.tries += 1
			for _, player in shelf.Mount:Within(run.x, run.z, SEEN) do
				told(self, player, { what = "shrug", key = key })
			end
			if run.tries < SHADOW.lies and not run.quiet then
				self:_slides(run, SHADOW.slides)
			end
			self:_show(key)
		end
		local owner = run.owner
		local capped = shelf.ctx:IsReady(owner) and shelf.Capped(owner, WAY)
		if
			not shelf.ctx:IsReady(owner)
			or not capped and near == 0 and not light(shelf.Land:Hour(), false)
		then
			self:_leaves(key, run, run.met == true)
		elseif not capped and shelf.Land:Hour() >= SHADOW.hours[2] and next(run.by) == nil then
			self:_leaves(key, run, true)
		end
	end
end

return Shadow
