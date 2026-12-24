--[[
	Twin, server: way 21. The egg belongs to nobody; whoever stands on its left and on its right carries it. The server moves it, between the
	two bodies and never faster than Twin.SPEED, and says when they are of one size.

		local way = Twin.new(env)      way:Look(now)  way:Step(now)  way:Begin(player, path)  way:Where(player, land)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Chords.Config)
local Rules = require(ReplicatedStorage.Systems.Chords.Twin)

local Twin = {}
Twin.__index = Twin

local WAY = Rules.WAY
local HALF = 30 -- studs: so much of a large body counts at most

function Twin.new(env: any): any
	return setmetatable({ env = env, runs = {}, count = 0 }, Twin)
end

function Twin:_line(land: string, near: any): any
	return self.env.Sites:Line(WAY, land, near, Rules.STEPS, Rules.ROOM)
end

function Twin:Where(player: any, land: string?): any
	local here = self.env.Mount:Where(player)
	local to = land or here and here.land
	for _, run in self.runs do
		if run.row.land == to then
			return run.row.path[1]
		end
	end
	local line = to and self:_line(to, if here and here.land == to then here else nil)
	return line and line[1]
end

function Twin:Look(_now: number)
	local env = self.env
	for _, player in env.ctx:Players() do
		local here = env.Mount:Where(player)
		if not here or not env.Wants(player, WAY) then
			continue
		end
		local taken = false
		for _, run in self.runs do
			taken = taken or run.row.land == here.land
		end
		local line = not taken and self:_line(here.land, here)
		if line and env.Near(line, here.x, here.z) < Config.NEAR and env.Unseen({ line[1] }) then
			self:Begin(player, line)
		end
	end
end

-- Any family of this land that she lacks; who carries it with her may lack another one, then the egg is what it is.
function Twin:_who(player: any, land: string): any
	local home, lines = Lands.ById[land], {}
	for _, line in home.homes do
		if not table.find(lines, line) then
			table.insert(lines, line)
		end
	end
	return self.env.Friends:Wish(player, lines, land) or { line = lines[1], stuff = home.stuff }
end

function Twin:Begin(player: any, path: any): string?
	local env = self.env
	local here = env.Mount:Where(player)
	local who = self:_who(player, here.land)
	local _, marks = Rules.long(path)
	local gates = {}
	for n, size in Rules.gates(env.Most(player)) do
		gates[n] = { s = marks[n + 1], size = size, open = false }
	end
	self.count += 1
	local id, now = "t" .. self.count, env.ctx:Exact()
	local row = {
		land = here.land,
		line = who.line,
		stuff = who.stuff,
		path = path,
		gates = gates,
		s = 0,
		a = false,
		b = false,
		phase = "waits",
		at = now,
	}
	self.runs[id] = { row = row, seen = now, last = now, by = {}, most = env.Most(player) }
	env.ctx:Global().twins[id] = row
	env.ctx:DirtyGlobal("twins", id)
	return id
end

function Twin:_drop(id: string)
	local env = self.env
	env.Sites:Drop(WAY, self.runs[id].row.land)
	self.runs[id] = nil
	env.ctx:Global().twins[id] = nil
	env.ctx:DirtyGlobal("twins", id)
end

-- Who holds it: the nearest one on each side. -> { player, side, size, ahead } by side
function Twin:_hands(row: any): any
	local env = self.env
	local x, z, dx, dz = Rules.at(row.path, row.s)
	local hands, best = {}, {}
	for _, player in env.Mount:Within(x, z, Rules.HALF + Rules.HAND + HALF) do
		local at, lead = env.Mount:Where(player), env.Mount:Lead(player)
		if not lead then
			continue
		end
		local size = env.Big:Size(lead)
		local ahead, side = Rules.along(at.x, at.z, x, z, dx, dz)
		if Rules.holds(ahead, side, math.min(HALF, env.Studs(size) / 2)) then
			local which = if side > 0 then 1 else -1
			local far = ahead * ahead + side * side
			if far < (best[which] or math.huge) then
				best[which] = far
				hands[which] = { player = player, side = which, size = size, ahead = ahead }
			end
		end
	end
	return hands
end

-- She is alone with it: the child of the village comes, and is a beat later whatever she is.
function Twin:_child(run: any, hand: any, now: number): any
	local env, row = self.env, run.row
	local x, z = Rules.at(row.path, row.s)
	local with = run.child
	if not with or with.user ~= hand.player.UserId then
		-- Two are enough: then nobody has to come.
		if #env.Mount:Within(x, z, Rules.ALONE) > 1 then
			run.alone = nil
			return nil
		end
		run.alone = run.alone or now
		if now - run.alone < Rules.COMES then
			return nil
		end
		with = { user = hand.player.UserId, size = hand.size }
		run.child = with
	end
	if with.size ~= hand.size then
		with.due = with.due or now + Rules.LATE
		if now >= with.due then
			with.size, with.due = hand.size, nil
		end
	else
		with.due = nil
	end
	return { side = -hand.side, size = with.size, ahead = hand.ahead, child = true }
end

local function shown(hand: any): any
	return hand
			and {
				user = hand.player and hand.player.UserId or false,
				side = hand.side,
				size = hand.size,
				child = hand.child == true,
			}
		or false
end

local function same(a: any, b: any): boolean
	if not a or not b then
		return a == b
	end
	return a.user == b.user and a.side == b.side and a.size == b.size and a.child == b.child
end

function Twin:_phase(id: string, phase: string, now: number)
	local row = self.runs[id].row
	if row.phase ~= phase then
		row.phase, row.at = phase, now
		self.env.ctx:DirtyGlobal("twins", id)
	end
end

function Twin:_carry(id: string, run: any, now: number, dt: number)
	local env, row = self.env, run.row
	local hands = self:_hands(row)
	local a, b = hands[-1], hands[1]
	local one = a or b
	if one and not (a and b) then
		a, b = one, self:_child(run, one, now)
	else
		run.child, run.alone = nil, nil
	end
	local sa, sb = shown(a), shown(b)
	if not same(sa, row.a) or not same(sb, row.b) then
		row.a, row.b = sa, sb
		env.ctx:DirtyGlobal("twins", id)
	end
	if row.phase == "tilts" and now < row.at + Rules.TILTS then
		return
	elseif not a or not b then
		run.odd = nil
		self:_phase(id, "waits", now)
		return
	end
	if a.size ~= b.size then
		run.odd = run.odd or now
		if now - run.odd > Rules.BEAT and not run.fell then
			run.fell = true
			row.s = math.max(0, row.s - Rules.BACK)
			for _, gate in row.gates do -- rolled back out of it: it wants its size again
				if gate.open and row.s < gate.s - Rules.STOP then
					gate.open = false
				end
			end
			row.phase, row.at = "tilts", now
			env.ctx:DirtyGlobal("twins", id)
		end
		return
	end
	run.odd, run.fell = nil, nil
	self:_phase(id, "carried", now)
	for _, hand in { a, b } do
		if hand.player then
			run.by[hand.player.UserId] = true
			-- Somebody with fewer lights helps: the gates ask nothing she cannot be.
			local able = env.Most(hand.player)
			if able < run.most then
				run.most = able
				for n, size in Rules.gates(able) do
					if not row.gates[n].open then
						row.gates[n].size = size
					end
				end
				env.ctx:DirtyGlobal("twins", id)
			end
		end
	end
	local most = Rules.long(row.path)
	for _, gate in row.gates do
		if not gate.open and row.s >= gate.s - Rules.STOP - 0.5 and a.size == gate.size then
			gate.open = true
			env.ctx:DirtyGlobal("twins", id)
		end
		if not gate.open then
			most = math.min(most, gate.s - Rules.STOP)
			break
		end
	end
	local ahead = (a.ahead + b.ahead) / 2
	local step = math.clamp(ahead, 0, Rules.SPEED * dt)
	local to = math.min(most, row.s + step)
	if to > row.s + 0.05 then
		row.s = to
		env.ctx:DirtyGlobal("twins", id)
	end
	if row.s >= Rules.long(row.path) - 0.5 then
		self:_phase(id, "nest", now)
	end
end

function Twin:Step(now: number)
	local env = self.env
	for id, run in table.clone(self.runs) do
		local row = run.row
		local dt = math.min(0.5, now - run.last)
		run.last = now
		local x, z = Rules.at(row.path, row.s)
		if #env.Mount:Within(x, z, Config.GONE) > 0 then
			run.seen = now
		elseif now - run.seen > Config.WAITS then
			self:_drop(id)
			continue
		end
		if row.phase ~= "nest" then
			self:_carry(id, run, now, dt)
		elseif now >= row.at + Rules.HATCHES then
			local by, land = run.by, row.land
			local lines = { row.line, table.unpack(Lands.ById[land].homes) }
			self:_drop(id)
			for user in by do
				local player = env.ctx:PlayerByUserId(user)
				if player and env.Mount:Near(player, x, z, 200) and env.Wild:Ready(player, WAY) then
					env.Give(player, WAY, lines, land, 0)
				end
			end
		end
	end
end

return Twin
