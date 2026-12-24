--[[
	Fight: the beat of the ring. One clock: 0 is the clash, at 0.5 the wild one changes, at 2.2 the answers close and both run,
	at 2.4 it is 0 again (Rules.TIME). When somebody shrinks, one round is left out and belongs to the show: the last meeting
	plays to its end, the loser pops one body smaller, its lights fly over in a ribbon.

		fight:Pair(a, b)            still, at once               fight:Meet(a, b, iWin?)    one meeting from -0.4 s on
		fight:Begin({ lights = { mine, wild }, stay, brain, seed })       fight:Tap(size) -> did it count
		fight:Step(dt)              fight.rules = the state of Rules     fight.phase = still meet round show over
		fight.t, fight.count        seconds since the clash; the rounds so far
		fight.Changed               fn() when what one may tap has changed (Thumb)
]]

local RS = game:GetService("ReplicatedStorage")
local Clashes = require(script.Parent.Clashes)
local Fighter = require(script.Parent.Fighter)
local Places = require(RS.Systems.RingLab.Places)
local Ribbon = require(script.Parent.Ribbon)
local Rng = require(RS.Packages.Rng)
local Rules = require(RS.Systems.RingLab.Rules)
local Thumb = require(script.Parent.Thumb)
local Track = require(script.Parent.Track)

local TIME = Rules.TIME
local LATE = 1.9 -- nobody answered: it picks one by itself, early enough for a pop
local GROWL = { 1.7, 1.15, 0.75, 0.45 } -- how high it speaks in each body

local Fight = {}
Fight.__index = Fight

function Fight.new(ctx, parts, options)
	local self = setmetatable({
		ctx = ctx,
		arena = parts.arena,
		me = parts.me,
		it = parts.it,
		lens = parts.lens,
		rules = Rules.new({ mine = 4, wild = 3 }),
		rng = Rng.new(options.seed or 7),
		phase = "still",
		t = 0,
		count = 0,
		a = 2,
		b = 2,
		learnt = {},
		clock = 0,
	}, Fight) :: any
	self.ribbon = Ribbon.new(ctx, parts.arena.folder)
	self.thumb = Thumb.new(ctx, self, parts.me.line)
	return self
end

-- ─── Standing ───────────────────────────────────────────────────────────────────────

function Fight:_homes(a: number, b: number)
	self.a, self.b = a, b
	local ha, ta = Places.home("me", a, b)
	local hb, tb = Places.home("it", a, b)
	return ha, ta, hb, tb
end

function Fight:Pair(a: number, b: number)
	local ha, ta, hb, tb = self:_homes(a, b)
	self.phase, self.meeting, self.goal, self.ran = "still", nil, nil, false
	self.me:Set(a, ha, ta)
	self.it:Set(b, hb, tb)
	self.lens:Go(a, b, true)
	self.arena:Spot(self:_middle(), 1, self:_wide())
	self.thumb:Refresh()
end

-- The spot where it will happen: between the two, as far away as the smaller one likes it.
function Fight:_middle(): Vector3
	local ha = Places.home("me", self.a, self.b)
	local hb = Places.home("it", self.a, self.b)
	local za, zb = -ha.Z, -hb.Z
	local z = math.min(za, zb) * 1.18
	return Vector3.new((ha.X / za + hb.X / zb) / 2 * z, 0, -z)
end

function Fight:_wide(): number
	return -self:_middle().Z * 0.13
end

function Fight:_change(who: string, size: number)
	local a, b = if who == "me" then size else self.a, if who == "it" then size else self.b
	local ha, ta, hb, tb = self:_homes(a, b)
	local one = if who == "me" then self.me else self.it
	if self.meeting then
		self.meeting.c.gone[if self.meeting.c.w == one then "w" else "l"] = true
	end
	if who == "me" then
		one:Pop(size, ha, ta)
	else
		one:Pop(size, hb, tb)
	end
	self.goal = { me = ha, it = hb }
	self.lens:Go(a, b)
end

-- Only pops, for looking at it.
function Fight:Try(size: number)
	self:_change("me", size)
end

-- ─── A meeting ──────────────────────────────────────────────────────────────────────

function Fight:_meet(mineWins: boolean, result: any?)
	local w, l = if mineWins then self.me else self.it, if mineWins then self.it else self.me
	local row = Clashes.of(w.size, l.size)
	self.meeting = {
		row = row,
		t = TIME.close - TIME.round,
		cue = 1,
		result = result,
		c = {
			w = w,
			l = l,
			hw = w.home,
			hl = l.home,
			m = l.home:Lerp(w.home, row.meet or 0.5),
			tw = w.turn,
			tl = l.turn,
			dw = Places.SIZES[w.size],
			dl = Places.SIZES[l.size],
			side = if mineWins then 1 else -1,
			stage = self.ctx.Stage,
			gone = {},
		},
	}
	if row.trail then
		self.ribbon:Tail(w)
	end
end

function Fight:Meet(a: number, b: number, mineWins: boolean?)
	local won = Rules.winner(a, b)
	self:Pair(a, b)
	self.phase, self.t = "meet", TIME.close - 0.2
	self.wins = if won == 0 then mineWins ~= false else won == 1
end

function Fight:_meeting(dt: number)
	local m = self.meeting
	if not m then
		return
	end
	local was = m.t
	m.t += dt
	local c, row = m.c, m.row
	local cues = row.cues
	while cues[m.cue] and cues[m.cue][1] <= m.t do
		cues[m.cue][2](c)
		m.cue += 1
	end
	if was < 0 and m.t >= 0 then
		self:_hit(m)
	end
	if m.t >= row.long then
		if not c.gone.w then
			c.w.pose = nil
		end
		if not c.gone.l then
			c.l.pose = nil
		end
		self.meeting = nil
		return
	end
	local w, l = row.pose(c, m.t)
	if not c.gone.w then
		c.w.pose = w
	end
	if not c.gone.l then
		c.l.pose = l
	end
end

function Fight:_hit(m)
	local result = m.result
	if result then
		local loser = if result.loser == "me" then self.me else self.it
		loser:Stars(result.star)
		self.ctx.Stage.Sound:Play("star", { at = loser.at, pitch = 0.8 + 0.2 * result.star })
	end
	self.thumb:Refresh()
end

-- ─── The fight ──────────────────────────────────────────────────────────────────────

function Fight:Begin(options)
	options = options or {}
	local lights = options.lights or { 4, 3 }
	self.options = options
	self.rules = Rules.new({ mine = lights[1], wild = lights[2], stay = { me = options.stay } })
	if options.seed then
		self.rng = Rng.new(options.seed)
	end
	self:Pair(self.rules.me.size, self.rules.it.size)
	self.me:Stars(0)
	self.it:Stars(0)
	self.me:Lights(lights[1])
	self.it:Lights(lights[2])
	self.phase, self.t, self.count = "round", 0, 0
	self:_open()
end

function Fight:_open()
	self.changed, self.answer, self.answeredAt, self.ran, self.plan = false, nil, nil, false, nil
	self.count += 1
	self.thumb:Refresh()
end

-- What I may tap now, and what of it would win.
function Fight:May(size: number): boolean
	return self.phase == "round" and not self.ran and table.find(Rules.choices(self.rules, "me"), size) ~= nil
end

function Fight:Wins(size: number): boolean
	return self.phase == "round" and self.changed and Rules.winner(size, self.wild) == 1
end

function Fight:Tap(size: number): boolean
	if self.phase == "over" then
		if self.t > 1 then
			self:Begin(self.options)
		end
		return true
	end
	if not self:May(size) or self.answer == size then
		self.ctx.Stage.Sound:Play("nope", { volume = 0.5 })
		return false
	end
	self.answer, self.answeredAt = size, self.t
	self:_change("me", size)
	self.thumb:Refresh()
	return true
end

function Fight:_wildChanges()
	self.changed = true
	local list = Rules.choices(self.rules, "it")
	self.wild = list[self.rng:Int(1, #list)]
	self:_change("it", self.wild)
	self.ctx.Stage.Sound:Voice(self.it.line, "asks", { kg = 20 * self.wild ^ 5, at = self.it.home })
	self.ctx.Stage.Sound:Play(
		"effort",
		{ line = self.it.line, pitch = GROWL[self.wild], at = self.it.home, volume = 0.8 }
	)
	if self.wild == 4 then
		self.ctx.Stage.Camera:Shake(0.45)
	end
	local brain = self.options.brain
	if brain then
		local size, seconds = brain(self)
		self.plan = { size = size, at = self.t + seconds }
	end
	self.thumb:Refresh()
end

function Fight:_close()
	self.ran = true
	local tie = self.answer == self.wild
	local result =
		Rules.play(self.rules, self.wild, self.answer, Rules.off(self.answeredAt), self.rng:Next() * 0.3)
	self.last = result
	if result.winner == "me" and not tie then
		self.learnt[self.wild] = true
	end
	self:_meet(result.winner == "me", result)
	self.thumb:Refresh()
end

-- The loser had its last star: smaller by one body, and what it cannot hold any more flies over.
function Fight:_shrink()
	local result = self.last
	self.shrunk = true
	local loser, winner = self.it, self.me
	loser:Stars(0)
	if result.shrank ~= result.now then
		self:_change("it", result.now)
	end
	self.ctx.Stage.Fx:Burst(
		"stars",
		loser.at + Vector3.new(0, loser.tall * 0.5, 0),
		{ size = loser.tall / 6 }
	)
	self.ribbon:Fly(loser, winner, result.lights, function(left, arrived)
		loser:Lights(self.rules.it.lights + left)
		winner:Lights(self.rules.me.lights - result.lights + arrived)
	end)
end

function Fight:_over()
	self.phase, self.t, self.shrunk = "over", 0, false
	local won = self.last.over == "me"
	local up, down = if won then self.me else self.it, if won then self.it else self.me
	down:Act("sit")
	up:Act("dance", 6)
	self.ctx.Stage.Sound:Play(if won then "fanfare" else "giggle", {})
	if won then
		self.ctx.Stage.Fx:Confetti()
	end
	self.thumb:Refresh()
end

function Fight:Step(dt: number)
	self.clock += dt
	local round = TIME.round
	if self.phase ~= "still" then
		self.t += dt
	end
	if self.phase == "meet" then
		if self.t >= TIME.close and not self.ran then
			self.ran = true
			self:_meet(self.wins, self.show)
		end
	elseif self.phase == "round" then
		if self.t >= TIME.change and not self.changed then
			self:_wildChanges()
		end
		if self.plan and self.t >= self.plan.at and not self.ran then
			local plan = self.plan
			self.plan = nil
			self:Tap(plan.size)
		end
		if self.t >= LATE and not self.answer and self.rules.stay.me then
			self.answer, self.answeredAt = self.a, TIME.beat * 2.5 -- who does nothing stays as he is
		elseif self.t >= LATE and not self.answer then
			local list = Rules.choices(self.rules, "me")
			self.answer, self.answeredAt = list[self.rng:Int(1, #list)], TIME.beat * 2.5 -- as far beside the beat as one can be
			self:_change("me", self.answer)
			self.thumb:Refresh()
		end
		if self.t >= TIME.close and not self.ran then
			self:_close()
		end
		if self.t >= round then
			self.t -= round
			if self.last.shrank or self.last.over then
				self.phase, self.shrunk = "show", false
			else
				self:_open()
			end
		end
	elseif self.phase == "show" then
		if self.last.shrank and not self.shrunk and not self.meeting then
			self:_shrink()
		elseif self.last.over and not self.meeting then
			self:_over()
		end
		if self.t >= TIME.show and self.phase == "show" then
			self.t -= TIME.show
			self.phase = "round"
			self:_open()
		end
	end
	self:_meeting(dt)

	-- Whoever is not popping glides to where the new pair wants it.
	if self.goal then
		for _, who in { "me", "it" } do
			local one = self[who]
			if not one.pop then
				one.home = one.home:Lerp(self.goal[who], 1 - math.exp(-dt * 9))
			end
		end
	end
	self.lens:Step(dt)
	local eye = Vector3.new(0, self.lens.at.y, self.lens.at.z)
	self.me:Step(dt, eye)
	self.it:Step(dt, eye)
	if self.phase == "round" and self.changed and not self.ran then
		self.arena:Spot(self:_middle(), Track.at(self.t, { TIME.change, 1, "line", round, 0 }), self:_wide())
	elseif self.phase ~= "still" then
		self.arena:Spot(nil, 0, 0)
	end
	self.arena:Step(dt)
	self.ribbon:Step(dt)
	self.thumb:Step(dt)
end

function Fight:Destroy()
	self.thumb:Destroy()
	self.ribbon:Destroy()
	self.me:Destroy()
	self.it:Destroy()
	self.lens:Destroy()
	self.arena:Destroy()
end

return Fight
