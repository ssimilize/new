--[[
	Relay of lights as one sees it: the track, a mast for each team whose flag climbs by a quarter with every lap, what lies in the way, the light
	that flies from one to the other. The rules: shared/Games/Relay. A game module of Lawn: see there.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Relay = require(ReplicatedStorage.Systems.Plays.Games.Relay)
local Rings = require(script.Parent.Parent.Rings)
local Thing = require(script.Parent.Parent.Thing)

local Game = {}
Game.__index = Game

local COLOURS = { Color3.fromRGB(96, 170, 255), Color3.fromRGB(255, 160, 84) }
local GOLD = Color3.fromRGB(255, 226, 92)
local FAR = { 8, 14, 28, 74 }
local MAST = 26 -- studs that a flag climbs in the four laps
local SIDE = { "a", "b" }

function Game.new(view: any): any
	local ctx = view.ctx
	local self = setmetatable({
		view = view,
		ctx = ctx,
		LONG = Relay.LONG,
		rings = Rings.new(view),
		track = Thing.new(ctx, "plays/track"),
		foot = Thing.new(ctx, "plays/plinth"),
		masts = {},
		flags = {},
		here = {},
		flames = {},
		ways = { {}, {} },
		climbs = { 0, 0 },
		was = {},
		clock = 0,
	}, Game)
	for team = 1, 2 do
		self.masts[team] = Thing.new(ctx, "plays/mast")
		self.flags[team] = Thing.new(ctx, "plays/flag_" .. SIDE[team])
		self.here[team] = Thing.new(ctx, "plays/here")
		self.flames[team] = Thing.new(ctx, "plays/flame")
	end
	return self
end

-- ─── Before it, and in the picture ───────────────────────────────────────────────────

-- One mast in the middle, its flag climbs up and slides down again.
function Game:Sign(_dt: number, now: number, _row: any, at: CFrame, scale: number)
	self:_bare()
	self.playing = false
	self.masts[1]:Put(at, scale)
	local t = now * 0.35 % 1.25
	local s = if t < 1
		then math.floor(t * 4 + 1) / 4 * math.min((t * 4 % 1) * 3, 1) + math.floor(t * 4) / 4 * (1 - math.min(
			(t * 4 % 1) * 3,
			1
		))
		else (1.25 - t) * 4
	self:_flag(1, at, s, scale, now)
	self.masts[2]:Hide()
	self.flags[2]:Hide()
end

function Game:_flag(team: number, at: CFrame, share: number, scale: number, now: number)
	self.flags[team]:Put(
		at
			* CFrame.new(0, (4 + MAST * share) * scale, 0)
			* CFrame.Angles(0, 0.5 + 0.35 * math.sin(now * 2.3 + team), 0.05 * math.sin(now * 5)),
		scale
	)
end

function Game:Photo(_dt: number, now: number, _row: any, at: CFrame, high: number)
	self:_bare()
	self.playing = false
	for team = 1, 2 do
		local place = at * CFrame.new(if team == 1 then -9 else 9, 0, -6)
		self.masts[team]:Put(place, 0.42)
		self:_flag(team, place, 1, 0.42, now)
	end
	self.track:Hide()
	self.foot:Put(at, high / 4.6) -- a step as at a race
end

function Game:Points(key: string, _now: number, row: any): number
	return row.who[key].points
end

function Game:Over(): number
	return 0
end

-- The flags say it.
function Game:Marks(): { any }
	return {}
end

function Game:_mine(row: any): any
	local mine = row.who[self.view.my]
	local teams = row.now and row.now.teams
	return mine and mine.team and teams and teams[mine.team], mine and mine.team
end

function Game:Look(key: string, _now: number, row: any): any
	local size = self.view.Mount:Size()
	local one = self:_mine(row)
	local runs = one and one.run == key
	local pace = if runs then Relay.pace(size, one.push) else Relay.PACE[1]
	local start = nil
	if one and row.phase == "play" then -- whoever has the light sees where to; the others see who has it
		local view = self.view
		local me, runner = view:Body(key), one.run and view:Body(one.run)
		if runs and me then
			local p = view.base:PointToObjectSpace(me.at.Position)
			local x, z = Relay.at(math.atan2(p.X, p.Z) + 0.7, Relay.R)
			start = { id = row.round .. "_" .. one.lap, to = view.base * Vector3.new(x, 0, z) }
		elseif runner then
			start = { id = row.round, to = runner.at.Position }
		end
	end
	return {
		far = FAR[size + 1],
		share = if runs then 0.18 else 0.3,
		start = start,
		pace = math.clamp((1 - pace / Big.SIZES[size + 1].speed) * 2, 0, 1),
	}
end

-- ─── A race ──────────────────────────────────────────────────────────────────────────

function Game:_way(team: number, one: any, seed: number)
	local view, list = self.view, self.ways[team]
	local name = one.lap .. "_" .. seed
	if list.name ~= name then
		self:_clean(team)
		list = { name = name, all = {} }
		self.ways[team] = list
		local kind = Relay.KINDS[one.lap]
		if not kind then
			return
		end
		for n, at in Relay.things(one.lap, seed) do
			local a = Relay.gate(team) + at.a
			local x, z = Relay.at(a, at.r)
			list.all[n] = {
				thing = Thing.new(self.ctx, "plays/" .. kind.name),
				at = view.base * CFrame.new(x, 0, z) * CFrame.Angles(0, a, 0),
				age = -n * 0.06,
				kind = kind,
				hit = false,
			}
		end
	end
end

function Game:_ways(team: number, one: any, dt: number)
	local Stage = self.ctx.Stage
	for n, row in self.ways[team].all or {} do
		row.age += dt
		local s = math.clamp(row.age / 0.35, 0, 1)
		local grow = s * (1 + 0.5 * math.sin(s * math.pi)) -- it pops out of the grass
		local at = row.at
		if one.hit[tostring(n)] and not row.hit then
			row.hit, row.fell = true, 0
			local p = at.Position + Vector3.new(0, 2, 0)
			if self.view:Near() then
				if row.kind.name == "blocks" then
					Stage.Sound:Play("shatter", { at = p })
					Stage.Fx:Burst("stars", p, { size = 9, colour = GOLD })
					Stage.Fx:Burst("impact", p, { size = 8 })
					Stage.Camera:Shake(0.3, p)
				elseif row.kind.name == "puddle" then
					Stage.Sound:Play("splash", { at = p })
					Stage.Fx:Burst("splash", p, { size = 7 })
				elseif row.kind.name == "hurdle" then
					Stage.Sound:Play("clunk", { at = p })
					Stage.Fx:Burst("dust", p, { size = 3 })
				else
					Stage.Sound:Play("rustle", { at = p })
					Stage.Sound:Play("squeak", { at = p, volume = 0.5 })
					Stage.Fx:Burst("petals", p, { size = 3 })
				end
				if self.view.my == one.run then
					Stage.Buzz("medium")
				end
			end
		end
		if row.fell then
			row.fell = math.min(row.fell + dt * 3, 1)
			if row.kind.name == "blocks" then
				grow *= 1 - row.fell
			elseif row.kind.name ~= "puddle" then -- it lies down
				at *= CFrame.Angles(0, 0, 0) * CFrame.Angles(row.fell * 1.35, 0, 0)
			end
		end
		if grow > 0.03 then
			row.thing:Put(at, grow)
		else
			row.thing:Hide()
		end
	end
end

function Game:_clean(team: number)
	for _, row in self.ways[team].all or {} do
		row.thing:Destroy()
	end
	self.ways[team] = {}
end

-- The baton goes over.
function Game:_over(team: number, one: any)
	local view, Stage = self.view, self.ctx.Stage
	local body = one.run and view:Body(one.run)
	if not body then
		return
	end
	local at = body.at.Position + Vector3.new(0, 3, 0)
	Stage.Sound:Play("grow", { at = at, pitch = 1.3 - one.lap * 0.14 })
	Stage.Fx:Burst("impact", at, { size = 3 + one.lap * 2 })
	Stage.Fx:Burst("stars", at, { size = 2 + one.lap, colour = COLOURS[team] })
	Stage.Camera:Shake(0.08 + one.lap * 0.05, at)
	body.critter:Do("hop")
	body.critter:Mood("excited")
	if one.push == "fast" and view:Near() then -- in full flight
		Stage.Sound:Play("perfect", { at = at })
		Stage.Fx:Burst("rocket", at, { size = 3 })
	end
	if body.mine then
		Stage.Buzz("heavy")
		Stage.Camera:Kick({ fov = 7 })
	end
end

function Game:_won(row: any, team: number)
	local view, Stage = self.view, self.ctx.Stage
	local x, z = Relay.at(Relay.gate(team), Relay.R)
	local at = view.base * Vector3.new(x, 14, z)
	Stage.Sound:Play("fanfare", { at = at })
	Stage.Sound:Play("cheer", { at = view.base.Position })
	Stage.Fx:Burst("confetti", at, { size = 9 })
	Stage.Fx:Burst("skyburst", at + Vector3.new(0, 14, 0), { size = 8, colour = COLOURS[team] })
	for key, who in row.who do
		local body = view:Body(key)
		if body then
			body.critter:Mood(if who.team == team then "happy" else "calm")
			body.critter:Do(if who.team == team then "cheer" else "sit")
		end
	end
end

function Game:Step(dt: number, now: number, row: any)
	local view, state = self.view, row.now
	if not state or not state.teams then
		return
	end
	self.clock += dt
	if not self.playing or self.round ~= row.round then
		self.playing, self.round, self.won = true, row.round, nil
		self.was = {}
		self.climbs = { 0, 0 }
		self.foot:Hide()
	end
	self.track:Put(view.base * CFrame.new(0, 0.04, 0), 1)
	for team = 1, 2 do
		local one = state.teams[team]
		local gx, gz = Relay.at(Relay.gate(team), Relay.R - Relay.WIDE - 4)
		local mast = view.base * CFrame.new(gx, 0, gz) * CFrame.Angles(0, Relay.gate(team), 0)
		self.masts[team]:Put(mast, 1)
		local want = if state.won == team then 1 else (one.lap - 1) / Relay.LAPS
		if
			want > self.climbs[team] + 0.001
			and view:Near()
			and math.floor(self.climbs[team] * 12) ~= self["tick" .. team]
		then
			self["tick" .. team] = math.floor(self.climbs[team] * 12)
			self.ctx.Stage.Sound:Play(
				"ratchet",
				{ at = mast.Position, pitch = 0.9 + self.climbs[team] * 0.5, volume = 0.5 }
			)
		end
		self.climbs[team] = math.min(self.climbs[team] + dt * 0.35, want)
		self:_flag(team, mast, self.climbs[team], 1, now)
		if self.was[team] and self.was[team] ~= one.lap and one.lap <= Relay.LAPS then
			self:_over(team, one)
		end
		self.was[team] = one.lap
		self:_way(team, one, state.seed)
		self:_ways(team, one, dt)
		-- the light on the head of whoever runs
		local body = one.run and view:Body(one.run)
		if body and not state.won then
			self.flames[team]:Put(
				CFrame.new(body.at.Position + Vector3.new(0, body.tall * 1.02, 0))
					* CFrame.Angles(0, self.clock * 3 % 6.283, 0.12 * math.sin(self.clock * 9)),
				(1.3 + body.tall * 0.12)
					* (if one.push == "fast" then 1.5 elseif one.push == "slow" then 0.55 else 1)
			)
			if one.push == "fast" and self.clock > (self["trail" .. team] or 0) then
				self["trail" .. team] = self.clock + 0.12
				self.ctx.Stage.Fx:Burst(
					"sparkle",
					body.at.Position + Vector3.new(0, body.tall * 0.4, 0),
					{ size = 1 + body.tall * 0.12 }
				)
			end
		else
			self.flames[team]:Hide()
		end
		-- an arrow: first where the first runner has to begin, then over whoever is next, larger when it is time
		local mate = one.next and one.next ~= one.run and view:Body(one.next)
		if not one.off and not state.won then
			local sx, sz = Relay.at(Relay.gate(team), Relay.R)
			self.here[team]:Put(
				view.base
					* CFrame.new(sx, 2 + 1.6 * math.abs(math.sin(self.clock * 5)), sz)
					* CFrame.Angles(0, self.clock * 2.4 % 6.283, 0),
				3.2
			)
		elseif mate and not state.won then
			local soon = if one.back then 1 else 0
			self.here[team]:Put(
				CFrame.new(
					mate.at.Position
						+ Vector3.new(
							0,
							mate.tall + 1.2 + math.abs(math.sin(self.clock * (4 + 4 * soon))) * (0.8 + soon),
							0
						)
				) * CFrame.Angles(0, self.clock * 2.4 % 6.283, 0),
				1.2 + soon * 0.8
			)
		else
			self.here[team]:Hide()
		end
	end
	if state.won and not self.won then
		self.won = true
		self:_won(row, state.won)
	end
	for key in view.cast.all do
		view.cast:Size(key, Big.SIZES[(row.who[key].size or 0) + 1].studs)
	end
	self.rings:Step(row, self.clock)
end

function Game:_bare()
	self.rings:Bare()
	for team = 1, 2 do
		self:_clean(team)
		self.here[team]:Hide()
		self.flames[team]:Hide()
	end
	self.track:Hide()
	self.foot:Hide()
end

function Game:Rest()
	self:_bare()
end

function Game:Pause(dt: number, now: number, row: any)
	self.clock += dt
	self.track:Put(self.view.base * CFrame.new(0, 0.04, 0), 1)
	for team = 1, 2 do
		local gx, gz = Relay.at(Relay.gate(team), Relay.R - Relay.WIDE - 4)
		local mast = self.view.base * CFrame.new(gx, 0, gz) * CFrame.Angles(0, Relay.gate(team), 0)
		self.climbs[team] = math.max(self.climbs[team] - dt * 0.4, 0)
		self:_flag(team, mast, self.climbs[team], 1, now)
	end
	self.rings:Step(row, self.clock)
end

function Game:Clear()
	self:_bare()
	self.track:Destroy()
	self.foot:Destroy()
	for team = 1, 2 do
		self.masts[team]:Destroy()
		self.flags[team]:Destroy()
		self.here[team]:Destroy()
		self.flames[team]:Destroy()
	end
end

return Game
