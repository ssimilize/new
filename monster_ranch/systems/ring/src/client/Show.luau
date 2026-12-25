--[[
	Show: one fight as one sees it. It has no rules and decides nothing: it gets the row of the fight (state) and the clashes
	(event Beat), often before they are to be seen, keeps them by the number of the beat, and plays them on the shared clock.
	So it can begin in the middle: whoever comes back gets the row and is in the beat that runs.

		Show.new(ctx, uid, row) -> show           uid = "u<user>"; the seat of the picture. nobody of that name in it = a watcher
		show:Row(row)                             the row has changed          show:Beat(event)        a clash is decided
		show:May(size) -> boolean                 may I become this now?       show:Tap(size) -> { beat } | nil    I do, at once
		show:Back(beat)                           the server said no to that one
		show:Step(dt, now)                        show:Destroy(seconds?)
		show.beat, show.mine, show.its (sizes), show.stars, show.over ("us" | "foe" | nil), show.t (seconds to the clash, below 0)
		show:Nose(event)                          a tie                        show:Shove() -> { beat, off } | nil    I tap in it
		show:Wants() -> size | nil                the very first fight waits for a tap, and this one is right
		show.Changed                              fn(): what one may tap is another now
				show.Landed                               fn(lent): the lights of a shaken one have arrived with me; lent = those of a friend
		show:Friends() -> { person }              mine has sat down: those whose monsters still stand, I may lend to them (Pour)
		show:Lent(from, to, back?)                a light flies from one to the other; back = her hands were full
		show.Loves                                fn(hearts | nil): it has popped; hearts = that was the body it loves
		show:Chest() -> Vector3                   the middle of its body in the world
		show:State(size) -> "now" | "can" | "no"     for the ladder        show:Hint() -> size | nil     teaching: this one
		show:Sees(what)                           { beat, kitten = boolean } or { beat, body }: my trick has seen ahead
		show:Hero() -> CFrame                     where she herself stands

	One beat:   the foe pops at `at` ── I pop when I tap ── both run at ends - 0.2 ── clash at `ends` ── stars, or somebody shrinks
	The last tap before the run counts. Whoever says nothing stays as she is. With somebody new (row.patient) the beat itself
	waits a moment, just before the run; in the very first fight (row.endless) for good: it hiccups, the right silhouette
	breathes, a finger of light taps it. A tie: they stand nose to nose until the event Nose has been answered (Nose.luau).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Clashes = require(script.Parent.Clashes)
local Config = require(ReplicatedStorage.Systems.Ring.Config)
local Fighter = require(script.Parent.Fighter)
local Glass = require(script.Parent.Glass)
local Laws = require(ReplicatedStorage.Systems.Ring.Laws)

local Hug = require(script.Parent.Hug)
local Lens = require(script.Parent.Lens)
local Magic = require(script.Parent.Magic)
local Mark = require(script.Parent.Mark)
local Nose = require(script.Parent.Nose)
local Podium = require(script.Parent.Podium)
local Places = require(ReplicatedStorage.Systems.Ring.Places)
local Ribbon = require(script.Parent.Ribbon)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Rules = require(ReplicatedStorage.Systems.Ring.Rules)
local Side = require(ReplicatedStorage.Systems.Ring.Side)
local Spot = require(script.Parent.Spot)
local Stand = require(script.Parent.Stand)
local Track = require(script.Parent.Track)
local Tricks = require(ReplicatedStorage.Systems.Ring.Tricks)

local RUN = -0.2 -- the run-in of every clash
local LOOMS = 0.12 -- height by distance: an eighth of the picture
local PATIENCE = 0.7 -- seconds they stand nose to nose when the word of the server is late
local LATE = Config.LATE
local HOLD = -0.03 -- the second of a clash in which they touch
local REST = 1.1 -- seconds for whoever sits down, before the next one of the team comes

local Show = {}
Show.__index = Show

local function has(bits: number, size: number): boolean
	return math.floor((bits or 0) / 2 ^ size) % 2 == 1
end

-- What a word needs on its way beyond what the server waits for it.
local function farOff(player: any): number
	local ok, ping = pcall(function()
		return player:GetNetworkPing()
	end)
	return if ok and type(ping) == "number" then math.clamp(ping - 0.12, 0, 0.2) else 0
end

function Show.new(ctx, uid: string, row)
	local land = ctx:Get("Land")
	local folder = Instance.new("Folder")
	folder.Name = "Ring"
	folder.Parent = workspace
	local x, z, yaw = row.x, row.z, 0
	if land then
		x, z, yaw = Side.pick(land, row.x, row.z, row.foe.body, Side.light())
	end
	local stand = Stand.new(ctx, { x = x, z = z, yaw = yaw })
	local self = setmetatable({
		ctx = ctx,
		uid = uid,
		row = row,
		folder = folder,
		stand = stand,
		plans = {}, -- [beat] = { at, ends, foe = body, may, can }
		clashes = {}, -- [beat] = event
		noses = {}, -- [beat] = event
		people = {}, -- [uid] = { fighter, size, stars, act, seat }
		beat = math.max(1, row.beat),
		answer = nil :: any, -- { beat, body } of mine in this beat
		mine = 0,
		its = row.foe.body,
		stars = row.foe.stars,
		max = row.foe.max,
		lights = Big.cost(row.foe.max),
		foeAct = row.foe.act or 1,
		missed = 0, -- beats in a row in which I said nothing
		far = farOff(ctx.Player), -- on a slow line my last word has to leave a little earlier
		dressed = 0, -- the beat for which whoever stands there has been looked up
		over = nil :: string?,
		phase = "wait", -- wait, run, show, over
		t = -9,
		clock = 0,
		rng = Rng.new(row.beat + 11),
		Changed = nil :: any,
	}, Show) :: any
	self.it = Fighter.new(ctx, stand, {
		line = row.foe.line,
		stuff = row.foe.stuff,
		coat = row.foe.coat,
		folder = folder,
		ribbon = if row.kind == "wild"
			then nil
			else Mark.ribbon(ctx, row.foe.user, string.match(row.foe.key or "", "^f_(.+)$")),
	})
	self.ribbon = Ribbon.new(ctx, stand)
	self.spot = Spot.new(stand, folder)
	self.lens = Lens.new(ctx, stand)
	self.magic = Magic.new(ctx, stand, folder)
	self.nose = Nose.new(stand, folder)
	self.glass = Glass.new(stand)
	self.law = Laws.ById[row.law or ""] or {}

	self:Row(row)
	for _, person in self.people do
		person.fighter:Set(person.size, self:_home(person))
	end
	local home, turn = Places.home("it", self.mine, self.its)
	self.it:Set(self.its, home, turn)
	self.it:Want(self.max)
	self.it:Stars(self.stars)
	self.it:Lights(if row.kind == "wild" then self.lights else 0)
	self:_purse()
	self.lens:Go(self.mine, self.its, true)
	stand:Clear(Places.deep(math.max(self.mine, self.its, row.foe.max)))
	stand:Dress()
	if row.beat <= 1 then
		self:_begin() -- the grass lies down when both have landed
	else
		self:_field()
	end
	ctx.Stage.Sound:Play("ring.bow", { body = self.its, stuff = row.foe.stuff, line = row.foe.line })
	if row.law and row.beat <= 1 then
		ctx.Stage.Sound:Play("law." .. (self.law.coat or "golden")) -- the sky over them has a say in this one: its bar, before the first beat
	end
	return self
end

-- ─── Where they stand ────────────────────────────────────────────────────────────────

function Show:_home(person): (Vector3, number)
	return Places.home("me", person.size, self.its, person.seat)
end

function Show:_me(): any
	return self.people[self.uid] or select(2, next(self.people))
end

function Show:Hero(): CFrame
	local at, turn = Places.hero()
	return self.stand:Frame(CFrame.new(at) * CFrame.Angles(0, math.rad(turn) + math.pi, 0))
end

-- Does this wild one (x, z, studs) stand before the lens so large that nobody looks at the two? Small ones may watch from afar.
-- The one she fights is in the picture already: its body of the meadow, and the rough shape that stands in for it, are not.
function Show:Looms(row: any): boolean
	if row.key == self.row.foe.key then
		return true
	end

	local at = self.stand:Local(Vector3.new(row.x, 0, row.z))
	local away = -at.Z
	return away > -row.studs
		and math.abs(at.X) < math.max(away, 0) + row.studs
		and row.studs > math.max(away, 0) * LOOMS
end

function Show:Chest(): Vector3
	return self.stand:World(self.it.at + Vector3.new(0, self.it.tall * 0.55, 0))
end

function Show:_field()
	if self.stand.field then
		self.stand.field:Lay(math.max(self.mine, self.its, self.row.foe.max))
	end
end

-- Another pair: everybody who is not popping glides to where it wants them, the lens nods.
function Show:_pair()
	local me = self:_me()
	self.mine = if me then me.size else 1
	self.lens:Go(self.mine, self.its)
	self.stand:Clear(Places.deep(math.max(self.mine, self.its)))
	if not self.enters then
		self:_field()
	end
end

function Show:_leave(fighter)
	local m = self.meeting
	if m then
		if m.c.w == fighter then
			m.c.gone.w = true
		elseif m.c.l == fighter then
			m.c.gone.l = true
		end
	end
end

function Show:_pop(person, size: number)
	person.size = size
	self:_leave(person.fighter)
	person.fighter:Pop(size, self:_home(person))
	self:_pair()
end

function Show:_popFoe(size: number)
	self.its = size
	self:_leave(self.it)
	self:_pair()
	local home, turn = Places.home("it", self.mine, size)
	self.it:Pop(size, home, turn)
end

-- ─── What the server says ────────────────────────────────────────────────────────────

function Show:_enter(uid: string, side, seat: number?)
	local fighter = Fighter.new(self.ctx, self.stand, {
		line = side.line,
		stuff = side.stuff,
		coat = side.coat,
		own = uid == self.uid,
		patch = if uid == self.uid then "own" else "friend",
		folder = self.folder,
		ribbon = Mark.ribbon(self.ctx, side.user),
	})
	local person = {
		uid = uid,
		fighter = fighter,
		size = math.max(0, side.body),
		act = side.act,
		stars = side.stars,
		seat = seat,
	}
	self.people[uid] = person
	fighter:Watch(self.it)
	fighter:Set(person.size, self:_home(person))
	fighter:Stars(side.stars)
	fighter:Want(3)
	if not seat then
		self.it:Watch(fighter)
	end
end

function Show:Row(row)
	self.row = row
	local names = {}
	for uid in row.sides do
		if not self.people[uid] then
			table.insert(names, uid)
		end
	end
	table.sort(names)
	for _, uid in names do
		local taken = {}
		for _, person in self.people do
			taken[person.seat or 0] = true
		end
		local seat = 0
		while taken[seat] do
			seat += 1
		end
		if uid ~= self.uid and seat == 0 and row.sides[self.uid] then
			seat = 1
		end
		self:_enter(uid, row.sides[uid], if seat > 0 then math.min(seat, 3) else nil)
	end
	for uid, person in self.people do
		if not row.sides[uid] and uid ~= self.uid then
			self:_leave(person.fighter)
			self.glass:Gone(person.fighter)
			self.magic:Gone(person.fighter)
			self.magic:_untrap(person.fighter)
			person.fighter:Destroy()
			self.people[uid] = nil
		end
	end
	if row.beat > 0 and not row.over then
		local plan = self.plans[row.beat]
		-- The first beat may be put off while a body has not come (Ring.Stay): the music goes with it.
		if not plan or row.beat == 1 and math.abs(plan.ends - row.ends) > 0.05 then
			plan = plan or { held = 0 }
			self.plans[row.beat] = plan
			self.ctx.Stage.Band:Ring({
				closes = row.ends,
				beat = Config.beat(math.min(3, row.foe.max)),
				size = row.foe.max,
				heat = row.beat,
			})
		end
		plan.at, plan.ends = row.at, row.ends
		if plan.yawns == nil then
			plan.yawns = row.foe.yawns
		end
		if row.foe.turn == row.beat then
			if plan.turned and plan.foe ~= row.foe.body then
				plan.again = true -- that was a feint
			end
			plan.foe = row.foe.body
			plan.foeAct = row.foe.act
		end
		plan.sides = {}
		for uid, side in row.sides do
			plan.sides[uid] = {
				may = side.may,
				can = side.can,
				stay = side.stay,
				body = if side.answered then side.body else nil,
				act = side.act,
			}
		end
	end
	if self.amiss and self.phase == "wait" and row.beat >= self.beat and not row.over then
		self:_catch()
	end
	if row.beat == self.beat and self.phase == "wait" and self.dressed ~= row.beat then
		self:_dress() -- the row of this beat has come after the clash was seen to its end
	end
	self:_tell()
end

function Show:Beat(event)
	self.clashes[event.beat] = event
	if event.beat < self.beat then
		self.clashes[event.beat] = nil -- I came in after it
		if event.beat == self.skipped then -- or my line stood still, and I have gone on without it
			self.skipped = nil
			if event.over then
				self:_finish(event)
			else
				self.amiss = true -- the row that comes with it knows how things stand
			end
		end
	end
end

function Show:Nose(event)
	if event.beat >= self.beat then
		self.noses[event.beat] = event
	end
end

-- What the server has told of this beat: both bodies stand in either.
function Show:_known(beat: number?): any
	return self.clashes[beat or self.beat] or self.noses[beat or self.beat]
end

function Show:_tell()
	if self.Changed then
		self.Changed()
	end
end

-- ─── My thumb ────────────────────────────────────────────────────────────────────────

function Show:May(size: number): boolean
	local plan = self.plans[self.beat]
	local side = plan and plan.sides[self.uid]
	if side == nil or not self:_open() then
		return false
	elseif self.power then
		return has(self:_can(), size)
	elseif self.named and self:Side().stands > 0 then
		return size == 0 -- whoever hops in is a kitten
	elseif self.named then
		return size <= self.row.sides[self.uid].most
	end
	return has(side.may, size)
end

-- The bodies the trick goes with, of the one that stands there or of the one that hops in.
function Show:_can(): number
	if self.named then
		return self:Side().team[self.named].can
	end
	local plan = self.plans[self.beat]
	local side = plan and plan.sides[self.uid]
	return if side then side.can else 0
end

-- My side in the row, my team.
function Show:Side(): any
	return self.row.sides[self.uid]
end

function Show:State(size: number): string
	if not self:Side() then
		return "no"
	elseif self.phase == "wait" then
		if self:May(size) then
			return if size == self.mine then "now" else "can"
		end
	elseif size == self.mine then
		return "now"
	end
	return "no"
end

-- The very first fight, and it is mine: everything in it waits for me and shows me what to do. A friend beside me only sees it.
function Show:First(): boolean
	return self.row.endless == true and self.row.owner == self.uid
end

-- Does this beat still wait for somebody's tap?
function Show:_waits(plan): boolean
	if self.row.endless and not self:First() then
		local hers = plan.sides[self.row.owner]
		return not (hers and hers.body)
	end
	return not self.answer
end

-- For whoever has let two beats pass, and in the very first fight after a while: the silhouette that wins breathes.
function Show:Hint(): number?
	local plan = self.plans[self.beat]
	if self:First() then
		return if plan and plan.turned and self.now - plan.at >= Config.SWELL then self:Wants() else nil
	end
	return if self.missed >= 2 or self:_quiet() >= Config.WAVE then self:_right() else nil
end

-- For the finger of light, which taps it after a while.
function Show:Wants(): number?
	return if (self:First() or self.row.hush) and self.phase == "wait" then self:_right() else nil
end

-- Since how many seconds has nobody said anything in a fight that waits for me?
function Show:_quiet(): number
	local since = self.row.hush
	return if since
			and self.phase == "wait"
			and not self.answer
			and self.row.beat == self.beat
		then (self.now or since) - since
		else 0
end

function Show:_right(): number?
	local plan = self.plans[self.beat]
	if not plan or not plan.turned or self.answer then
		return nil
	end
	local best, value = nil, -1
	for size = 0, 3 do
		local worth = Rules.beats(self.law, size, self.its)
		if worth > value and self:May(size) then
			best, value = size, worth
		end
	end
	return best
end

-- Only I know this: a slow cloud tells whether it ducks, somebody who floats sees all of it.
function Show:Sees(what)
	local plan = self.plans[what.beat]
	if not plan or what.beat ~= self.beat or plan.turned or self.answer then
		return
	elseif what.body then
		plan.foe = what.body
		plan.at = math.min(plan.at, self.now)
	else
		self.it.hint = if what.kitten then 0.66 else 1.14
		self.it:Act(if what.kitten then "shy" else "proud", 0.8)
		self.stand.stage.Sound:Voice(self.it.line, if what.kitten then "giggle" else "growl", {
			body = if what.kitten then 0 else self.its,
			stuff = self.it.stuff,
			at = self.it.home,
			volume = 0.8,
		})
	end
end

function Show:Team(): any
	local side = self:Side()
	return side and side.team
end

function Show:_open(): boolean
	return self.phase == "wait" and self.t < -Config.CLOSE - self.far and self.plans[self.beat] ~= nil
end

-- Her power goes with this beat; from now on the ladder asks for the bodies that go with it. Pressed again: it does not.
function Show:CanPower(): boolean
	local plan = self.plans[self.beat]
	local side = plan and plan.sides[self.uid]
	if side == nil or not self:_open() then
		return false
	elseif self.power then
		return not self:_sees() -- what looks ahead has looked already
	end
	return self:_can() > 0
end

function Show:_sees(): boolean
	local side = self:Side()
	local monster = side and side.team[self.named or math.max(1, side.act)]
	local trick = monster and Tricks.Powers[monster.power or ""]
	return trick ~= nil and trick.sees ~= nil
end

function Show:Power(): number?
	if not self:CanPower() then
		return nil
	end
	local me = self.people[self.uid]
	self.touched = self.beat
	if self.power then
		self.power = nil
	else
		self.power = true
		me.fighter:Act("trick", 0.7)
		if self.answer and not has(self:_can(), self.answer.body) then
			self.answer = nil -- that body does not go with it: she is asked again
		end
	end
	self:_ready(me)
	self:_tell()
	return self.beat
end

function Show:PowerBack(beat: number)
	if self.beat == beat and self.phase == "wait" then
		self.power = not self.power or nil
		self:_ready(self.people[self.uid])
		self:_tell()
	end
end

-- What I have pressed is seen round my monster until the clash.
function Show:_ready(me)
	local monster = self:Side().team[math.max(1, me.act)]
	local power = if self.power then monster.power else nil
	me.fighter.keeps = power == "copy"
	self.magic:Ready(me.fighter, power, self.it)
end

-- Another one of my three, for this beat: it hops in as a kitten; after somebody has sat down, in any body.
function Show:MaySwap(index: number): boolean
	local side = self:Side()
	if not side or not self:_open() or self.power then
		return false
	elseif index == side.stands or index == self.named then
		return self.named ~= nil and index == side.stands -- back again
	end
	local monster = side.team[index]
	return monster ~= nil and monster.may
end

function Show:Swap(index: number): number?
	if not self:MaySwap(index) then
		return nil
	end
	local me = self.people[self.uid]
	self.named = if index ~= self:Side().stands then index else nil
	self.touched = self.beat
	self.answer = nil
	self:_swap(me, index)
	self:_tell()
	return self.beat
end

-- What the server says to it. A no (two a second are enough): the one stands there again that it knows of.
function Show:Swapped(beat: number, index: number, ok: boolean)
	if self.beat ~= beat or self.phase ~= "wait" or not self:Side() then
		return
	elseif ok then
		self.agreed = index
		return
	end
	local stands = self:Side().stands
	local there = self.agreed or stands
	if (self.named or stands) ~= there then
		self.named = if there ~= stands then there else nil
		self:_swap(self.people[self.uid], there)
		self:_tell()
	end
end

function Show:Tap(size: number): any
	if not self:May(size) then
		return nil
	end
	local me = self.people[self.uid]
	self.answer = { beat = self.beat, body = size, was = me.size, before = self.answer }
	self.missed = 0
	if size ~= me.size or not self.answer.before then
		self:_pop(me, size)
	end
	self:_tell()
	return { beat = self.beat }
end

-- Nose to nose: does a tap mean something now?
function Show:Nosing(): boolean
	local event = self.nose.event
	return event ~= nil and event.who[self.uid] == true and not self.nose.tapped
end

function Show:Shove(): any
	local off = if self:Nosing() then self.nose:Tap(self.now) else nil
	return if off then { beat = self.nose.event.beat, off = math.round(off * 1000) } else nil
end

function Show:Back(beat: number)
	local answer = self.answer
	if answer and answer.beat == beat and self.beat == beat and self.phase == "wait" then
		self.answer = answer.before
		self:_pop(self.people[self.uid], answer.was)
		self:_tell()
	end
end

-- ─── A clash ─────────────────────────────────────────────────────────────────────────

local seen: { [number]: number } = {} -- how often these two sizes have met on this screen

function Show:_meet(person, wins: boolean, of: any?)
	local me, it = person.fighter, self.it
	local w, l = if wins then me else it, if wins then it else me
	local hw, tw = self:_home(person)
	local hl, tl = Places.home("it", person.size, self.its)
	if not wins then
		hw, tw, hl, tl = hl, tl, hw, tw
	end
	local sw, sl = if wins then person.size else self.its, if wins then self.its else person.size
	local pair = sw * 4 + sl
	local times = if of and of.pair == pair then of.times else seen[pair] or 0
	seen[pair] = times + 1
	local row = Clashes.of(sw, sl, times)
	self.meeting = {
		row = row,
		pair = pair,
		times = times,
		t = RUN,
		cue = 1,
		wins = wins,
		person = person,
		beat = if of then of.beat else self.beat,
		ends = if of then of.ends else self.plans[self.beat].ends + self.plans[self.beat].held,
		c = {
			w = w,
			l = l,
			hw = hw,
			hl = hl,
			m = hl:Lerp(hw, row.meet or 0.5),
			tw = tw,
			tl = tl,
			dw = Places.studs(sw),
			dl = Places.studs(sl),
			side = if wins then 1 else -1,
			stage = self.stand.stage,
			gone = {},
		},
	}
	self.trailed = false
end

-- Who wins as far as this side knows: the word of the server, or the rule everybody knows. nil = it is on the beat.
function Show:_wins(person): boolean?
	local event = self.clashes[self.beat]
	local side = event and event.sides[person.uid]
	if side then
		return side.won > 0
	end
	local won = Rules.beats(self.law, person.size, self.its)
	return if won == 0 then nil else won > 0
end

function Show:_run()
	self.phase = "run"
	for _, person in self.people do
		if person.uid == self.uid or not self.people[self.uid] then
			self:_meet(person, self:_wins(person) ~= false)
			break
		end
	end
	for _, person in self.people do
		if not self.meeting or person ~= self.meeting.person then
			person.beside = {
				t = RUN,
				beat = self.beat,
				ends = self.plans[self.beat].ends + self.plans[self.beat].held,
				home = self:_home(person),
				foe = self.it.home,
				tall = Places.studs(person.size),
				turn = person.fighter.turn,
			}
		end
	end
	self:_tell()
end

function Show:_meeting(dt: number)
	local m = self.meeting
	if not m then
		return
	end
	-- Its own beat and its own clock: the next beat may have begun while somebody still lies there flat.
	local event = self.clashes[m.beat]
	local before = m.t < 0 and not m.back
	if not m.back then
		m.t = if before then math.max(m.t, math.min(self.now - m.ends, m.t + dt * 2)) else m.t + dt
	end
	local nose = self.noses[m.beat]
	local patience = if nose then nose.at - m.ends + Config.WIDE + Config.GRACE + 1 else PATIENCE
	if before and m.t >= HOLD and not event and self.now - m.ends < patience then
		m.t = HOLD -- nose to nose: who won is still on its way
		if nose and self.nose.event ~= nose then
			local size = math.max(m.c.dw, m.c.dl)
			local low = math.min(m.c.dw, m.c.dl)
			self.nose:Begin(nose, (m.c.w.at + m.c.l.at) / 2 + Vector3.new(0, low * 0.55, 0), size)
			self:_tell()
		end
	elseif before and event then
		local side = event.sides[m.person.uid]
		self.nose:End()
		if side and side.even and m.row ~= Clashes.EVEN then
			m.row, m.cue = Clashes.EVEN, 1
		end
		-- Film: first it is seen as it would have been without.
		m.film = side ~= nil and not m.again and (side.shows == "film" or event.shows == "film")
		if side and m.wins ~= ((side.won > 0) ~= m.film) then
			-- It was the other way round (a power, a trait, the beat).
			local t, again, film = m.t, m.again, m.film
			self:_meet(m.person, not m.wins, m)
			m = self.meeting
			m.t, m.again, m.film = t, again, film
		end
	end
	if m.film and (m.back or m.t > 0.36) then
		-- Whirr: all of it once more, backwards, and then it comes out differently.
		if not m.back then
			m.back = true
			self.stand.stage.Sound:Play("whoosh", { at = m.c.l.at, pitch = 1.9 })
		end
		m.t -= dt * 2.6
		if m.t <= RUN then
			self:_meet(m.person, not m.wins, m)
			m = self.meeting
			m.again = true
		end
	end
	local c, row = m.c, m.row
	if row.trail and not self.trailed then
		self.trailed = true
		self.ribbon:Tail(c.w)
	end
	if before and m.t >= 0 then
		self:_hit(m)
	end
	local cues = row.cues
	while not m.back and cues[m.cue] and cues[m.cue][1] <= m.t do
		cues[m.cue][2](c)
		m.cue += 1
	end
	local done = m.t >= row.long
	local w, l
	if not done then
		w, l = row.pose(c, m.t)
	end
	if w and self.nose.event and m.t == HOLD then
		local lean, press = self.nose:Lean(self.now)
		w.at += Vector3.new(lean * c.dw, 0, 0)
		l.at += Vector3.new(lean * c.dl, 0, 0)
		w.press, l.press = (w.press or 1) * press, (l.press or 1) * press
	end
	if not c.gone.w then
		c.w.pose = w
	end
	if not c.gone.l then
		c.l.pose = l
	end
	if done then
		self.meeting = nil
	end
end

-- Its power is ready and comes with the next beat: it trembles, and sparks run up it.
-- The very first one has swallowed three lights: it hiccups for as long as nobody taps.
function Show:_hic(plan)
	if not self.row.endless then
		return
	end
	local count = math.floor((self.now - plan.at) / Config.HIC)
	if count > (plan.hics or 0) then
		plan.hics = count
		self.it:Jolt()
		self.stand.stage.Sound:Voice(
			self.it.line,
			"squeak",
			{ body = self.its, stuff = self.it.stuff, at = self.it.home }
		)
		self.stand.stage.Fx:Burst("bubbles", self.it:Mouth(), { size = self.it.tall / 9 })
	end
	if count ~= (plan.told or 0) then
		plan.told = count
		self:_tell()
	end
end

-- ─── The beginning, and silence ──────────────────────────────────────────────────────

-- Both come hopping in from their side while the lens draws back; where they land the grass lies down.
local ENTER, HOPS = 0.95, 3
local EDGE = 1.02 -- of half the picture

function Show:_begin()
	self.enters, self.quick = 0, {}
	self.lens:From(0.34)
	for _, one in self:_all() do
		one.fighter.pose = self:_way(one, 0)
	end
end

function Show:_all(): { any }
	local all = { { fighter = self.it, side = 1 } }
	for _, person in self.people do
		table.insert(all, { fighter = person.fighter, side = -1 })
	end
	return all
end

function Show:_way(one, u: number): any
	local fighter = one.fighter
	local home, tall = fighter.home, fighter.tall
	-- From the edge of the picture, half of it seen already: no picture of a fight is an empty meadow.
	local out = Vector3.new(one.side * EDGE * Places.WEDGE * Places.PHONE * -home.Z, 0, home.Z)
	local hop = (u * HOPS) % 1
	return {
		at = out:Lerp(home, u) + Vector3.new(0, 0.32 * tall * Track.arc(hop), 0),
		turn = fighter.turn + (-one.side * 90 - fighter.turn) * (1 - math.max(0, u * HOPS - (HOPS - 1))),
		press = Track.at(hop, { 0, 0.84, "out", 0.2, 1.1, 0.8, 1.04, "in", 1, 0.84 }),
	}
end

function Show:_enters(dt: number)
	if not self.enters then
		return
	end
	local was = math.floor(self.enters / ENTER * HOPS)
	self.enters += dt
	local u = math.min(1, self.enters / ENTER)
	local stage = self.stand.stage
	for _, one in self:_all() do
		local fighter = one.fighter
		if fighter.pop then
			self.quick[fighter] = true -- a quick thumb: it has popped to its place already
		elseif not self.quick[fighter] then
			fighter.pose = if u < 1 then self:_way(one, u) else nil
		end
		if math.floor(u * HOPS) > was then
			stage.Fx:Burst("dust", fighter.at, { size = 0.4 + fighter.tall / 14 })
			stage.Camera:Shake(0.02 + 0.03 * fighter.size, fighter.at)
		end
	end
	if u == 1 then
		self.enters = nil
		self:_field()
		for _, one in self:_all() do
			if not one.fighter.pop then
				one.fighter:Act("proud", 0.6)
			end
		end
	end
end

-- The bow waits for a body that has not come yet (Config.STAY at most): nobody stands about meanwhile. They circle each other, noses
-- down, and sniff; as soon as the first question is near both are back in their places.
local CIRCLE, ROUND, SNIFF = 15, 1.3, 1.15 -- degrees to both sides, radians a second, seconds between two sniffs
function Show:_sniffs(dt: number)
	local plan = self.plans[self.beat]
	local on = self.beat == 1 and self.phase == "wait" and plan and not plan.turned and not self.enters
	local was = self.circles or 0
	local goal = if on and plan.at - self.now > 0.7 then 1 else 0
	local much = was + (goal - was) * (1 - math.exp(-dt * (if goal == 1 then 4 else 11)))
	local me = self:_me()
	if not on or not me or much < 0.01 then
		if self.circles then
			self.circles, self.sniffed = nil, nil
			for _, one in self:_all() do
				one.fighter.pose = nil
			end
		end
		return
	end
	self.circles = much
	self.sniffed = (self.sniffed or 0) + dt
	local calm = not self.ctx.Prefs.Motion()
	local go = if calm then 0 else much
	local two = { self.it, me.fighter }
	local centre = (two[1].home + two[2].home) / 2
	for index, fighter in two do
		if fighter.pop then
			fighter.pose = nil
			continue
		end
		local beat = (self.sniffed / SNIFF + index / 2) % 1 -- in turns
		local down = Track.arc(math.min(1, beat / 0.45)) * much
		local step = math.abs(math.sin(self.sniffed * ROUND * 4 + index)) * 0.02 * go
		-- A step or two of its own length: beside a house a kitten would run across the whole picture.
		local arm = fighter.home - centre
		local wide = math.min(math.rad(CIRCLE), 0.45 * fighter.tall / math.max(arm.Magnitude, 1)) * go
		local turn = wide * math.sin(self.sniffed * ROUND)
		fighter.pose = {
			at = centre + CFrame.Angles(0, turn, 0) * arm + Vector3.new(0, step * fighter.tall, 0),
			turn = fighter.turn + math.deg(turn),
			run = wide * ROUND * math.abs(math.cos(self.sniffed * ROUND)) * arm.Magnitude,
			pitch = -9 * down,
			mid = 0.1,
			press = 1 - 0.03 * down,
		}
		if beat < dt / SNIFF then
			self.stand.stage.Sound:Play(
				"sniff",
				{ at = fighter.at, volume = 0.5, pitch = 1.25 - 0.2 * fighter.size }
			)
		end
	end
end

-- The first question fills the picture: whoever has popped steps up to the lens as near as its head fits, and goes back again.
local ASK = 0.75

function Show:_question()
	self.asks = 0
	if self.stand.field then
		self.stand.field:Duck()
	end
end

-- How near it may come: its head stays in the picture.
function Show:_room(fighter, most: number): number
	local lens = Places.lens(self.mine, self.its)
	for share = most, 0.05, -0.05 do
		local _, y = Places.see(
			lens,
			fighter.home * (1 - share) + Vector3.new(0, Places.studs(fighter.size), 0),
			Places.PHONE
		)
		if y < 0.94 then
			return share
		end
	end
	return 0
end

function Show:_nears(dt: number)
	local goal = 0
	if self.asks then
		self.asks += dt
		if self.asks > ASK or self.phase ~= "wait" then
			self.asks = nil
		elseif not self.it.pop then
			goal = self:_room(self.it, 0.34)
		end
	elseif self:_quiet() >= Config.WAVE then
		goal = self:_room(self.it, 0.3)
	end
	local near = self.it.near or 0
	near += (goal - near) * (1 - math.exp(-dt * (if goal > near then 11 else 7)))
	self.it.near = if near > 0.004 then near else nil
end

-- Nobody says anything: { seconds since the last word, what it does, its voice }.
local LULL = {
	{ Config.WAVE, "wave", "squeak" },
	{ Config.WAVE + 4, "wave", "squeak" },
	{ Config.YAWN, "yawn", "yawn" },
	{ Config.YAWN + 8, "wave", "giggle" },
	{ Config.SITS, "sit" },
	{ Config.SITS + 12, "yawn", "yawn" },
	{ Config.SITS + 14, "sit" },
	{ Config.SITS + 27, "wave", "squeak" },
	{ Config.SITS + 29, "sit" },
	{ Config.SITS + 42, "yawn", "yawn" },
	{ Config.SITS + 44, "lie" },
}

function Show:_lull()
	local quiet = self:_quiet()
	if quiet < Config.WAVE then
		if self.lulls then
			self.lulls = nil
			if self.phase == "wait" then
				self.it.body:Stop() -- there she is again: up at once
				self.it:Jolt()
			end
		end
		return
	end
	local now = self.lulls or 0
	while LULL[now + 1] and quiet >= LULL[now + 1][1] do
		now += 1
	end
	if now ~= self.lulls then
		self.lulls = now
		local _, act, voice = table.unpack(LULL[now])
		self.it:Act(act)
		if voice then
			self:_says(voice)
		end
		self:_tell()
	end
end

function Show:_says(voice: string)
	self.stand.stage.Sound:Voice(
		self.it.line,
		voice,
		{ body = self.its, stuff = self.it.stuff, at = self.it.home }
	)
end

-- Between two clashes nobody only stands there: as soon as the question is asked both dance on their toes like boxers, in turns, and
-- whoever has answered can hardly wait.
function Show:_dances()
	local plan = self.plans[self.beat]
	local on = self.phase == "wait" and plan and plan.turned and not self.row.hush and not self.enters
	local step = if plan
		then (self.now - (plan.at or self.now)) / (Config.beat(math.max(self.mine, self.its)) / 4)
		else 0
	self.it.eager, self.it.toes = if on then (if self.answer then 0.9 else 0.45) else nil, step + 0.5
	for uid, person in self.people do
		local ready = if uid == self.uid then self.answer else person.done
		person.fighter.eager, person.fighter.toes = if on then (if ready then 1 else 0.3) else nil, step
	end
end

-- It has better things to do: up, a grin into the lens, and off to its side; mine waves after it. Nobody has lost anything.
function Show:_trot()
	self.phase, self.over, self.trots = "over", "both", 0
	self:_verdict(if self.row.gone then "gone" else "bored")
	self.lulls, self.asks = nil, nil
	self.glass:End()
	self.it.body:Stop()
	self:_says("giggle")
	self.ctx.Stage.Band:RingOver("won")
	local me = self:_me()
	if me then
		me.fighter:Act("wave")
	end
	self:_tell()
end

function Show:_trots(dt: number)
	if not self.trots then
		return
	end
	self.trots += dt
	local it, t = self.it, self.trots - 0.5
	if t > 0 and not it.pop then
		local far = -it.home.Z
		local x = 0.9 * far * t * t / 1.2
		it.pose = {
			at = it.home + Vector3.new(x, 0.12 * it.tall * Track.arc(t * 3.2 % 1), 0),
			turn = it.turn + (90 - it.turn) * math.min(1, t / 0.25),
			run = 3 * it.tall,
		}
	end
end

function Show:_glow(dt: number)
	local on = self.row.foe.glows == true and self.phase == "wait"
	if on ~= (self.glowing ~= nil) then
		self.glowing = if on then 0 else nil
		if on then
			self.it:Act("proud", 0.8)
			self.stand.stage.Sound:Play("ring.pick", { body = self.its, at = self.it.home, pitch = 0.7 })
		elseif self.it.hint then
			self.it.hint = nil
		end
	end
	if self.glowing then
		self.glowing -= dt
		self.it.hint = 1.05
		if self.glowing <= 0 then
			self.glowing = 0.3
			local tall = self.it.tall
			self.stand.stage.Fx:Burst(
				"sparks",
				self.it.at + Vector3.new(0, tall * self.rng:Float(0.2, 0.9), 0),
				{ size = tall / 9, count = 8 }
			)
		end
	end
end

-- The friends beside me, in the same second.
function Show:_beside(dt: number)
	for uid, person in self.people do
		local c = person.beside
		if c then
			local fighter = person.fighter
			local before = c.t < 0
			c.t = if before then math.max(c.t, math.min(self.now - c.ends, c.t + dt * 2)) else c.t + dt
			local event = self.clashes[c.beat]
			if before and not event and self.noses[c.beat] then
				c.t = math.min(c.t, HOLD) -- a tie: everybody waits for it
			end
			local side = event and event.sides[uid]
			if before and c.t >= 0 then
				c.won = if side then side.won > 0 else self:_wins(person) ~= false
				self.stand.stage.Fx:Burst(
					"smack",
					fighter.at + Vector3.new(0, c.tall * 0.5, 0),
					{ size = c.tall / 9 }
				)
				self.stand.stage.Sound:Play("bounce", { at = fighter.at, pitch = 1.25, volume = 0.5 })
			end
			if c.t >= Clashes.BESIDE or fighter.pop then
				person.beside = nil
				fighter.pose = nil
			else
				fighter.pose = Clashes.beside(c, c.t, c.won ~= false)
			end
		end
	end
end

-- What powers and stuffs have done with this clash; once, as soon as it is seen and known.
function Show:_spell(event)
	if event.spelled then
		return
	end
	event.spelled = true
	local magic, me = self.magic, self:_me()
	for uid, side in event.sides do
		local person = self.people[uid]
		if person then
			if side.power then
				magic:Use(side.power, person.fighter, self.it, { won = side.won > 0, slid = side.slid })
				if side.with then -- a duet: the one of the bench plays along
					magic:Use(side.with, person.fighter, self.it, { won = side.won > 0, slid = side.slid })
				end
			end
			if side.shows then
				magic:Shows(side.shows, person.fighter, self.it)
			end
			if side.sprung then
				magic:Sprung(person.fighter, self.it)
				self.glass:Hit(person.fighter, self.it)
			end
		end
	end
	local two = {}
	for uid, side in event.sides do
		if side.power and self.people[uid] then
			table.insert(two, side.power)
			table.insert(two, side.with)
		end
	end
	if #two > 1 then
		magic:Duet(two[1], two[2], self.it)
	end
	local mine = me and event.sides[me.uid]
	if mine then
		if event.power then
			magic:Use(event.power, self.it, me.fighter, { won = mine.won < 0, slid = event.slid })
			if event.with then
				magic:Use(event.with, self.it, me.fighter, { won = mine.won < 0, slid = event.slid })
			end
		end
		if event.shows then
			magic:Shows(event.shows, self.it, me.fighter)
		end
		if event.sprung then
			magic:Sprung(self.it, me.fighter)
			self.glass:Hit(self.it, me.fighter)
		end
	end
end

function Show:_hit(m)
	local c = m.c
	self.ctx.Stage.Moment("clash", self.stand:World(c.m), {
		body = c.w.size,
		other = c.l.size,
		stuff = c.w.stuff,
		line = c.w.line,
		loser = c.l.line,
	})
	self.stand.field:Duck()
	self.stand.field:Look(c.m)
end

-- The stars of a beat go up when it has been seen.
function Show:_count(event)
	self.stars = math.min(self.stars + event.lost, self.row.foe.need)
	self.it:Stars(self.stars)
	for uid, side in event.sides do
		local person = self.people[uid]
		if person then
			person.stars = side.stars
			person.fighter:Stars(person.stars)
		end
	end
	self.stand.field:Cheer()
end

-- The foe had its last star: a body smaller, and the lights that body has cost fly over.
function Show:_shrink(event)
	self.shrunk = true
	self.magic:Gone(self.it) -- a new body: nothing holds it any more
	local before = self.lights
	self.max = math.max(0, self.max - event.shaken)
	self.lights = Big.cost(self.max)
	self.stars = math.min(event.foeStars or 0, self.row.foe.need - 1) -- what was too much counts for this one
	self.it:Stars(self.stars)
	if self.its > self.max then
		self:_popFoe(self.max)
	end
	local mine = event.sides[self.uid]
	if self.Loves then
		self.Loves(mine and mine.hearts)
	end
	local me = self:_me()
	local free = before - self.lights
	self.stand.stage.Fx:Burst(
		"stars",
		self.it.at + Vector3.new(0, self.it.tall * 0.5, 0),
		{ size = self.it.tall / 6 }
	)
	if free > 0 and me then
		local had = me.fighter.lightCount
		self.ribbon:Fly(self.it, me.fighter, free, function(left, arrived)
			self.it:Lights(self.lights + left)
			me.fighter:Lights(had + arrived)
			if arrived == free and self.Landed then
				self.Landed()
			end
		end)
	end
end

local NOBODY = {}

function Show:Friends(): { any }
	local side = self:Side()
	if not side or side.stands > 0 or self.over or self.row.over or self.row.kind ~= "wild" then
		return NOBODY
	end
	local list = {}
	for uid, person in self.people do
		local hers = self.row.sides[uid]
		if uid ~= self.uid and hers and hers.stands > 0 then
			table.insert(list, person)
		end
	end
	local owner = self.row.owner
	table.sort(list, function(a, b)
		if (a.uid == owner) ~= (b.uid == owner) then
			return a.uid == owner
		end
		return a.uid < b.uid
	end)
	return list
end

function Show:Lent(from: string, to: string, back: boolean?)
	local a, b = self.people[from], self.people[to]
	if not a or not b then
		return
	elseif back then
		a, b = b, a
	else
		a.fighter:Act("cheer", 0.7)
	end
	self.ribbon:Fly(a.fighter, b.fighter, 1, function(_, arrived)
		if arrived == 0 or back then
			return
		end
		b.fighter:Jolt()
		self:_tell()
		if to == self.uid and self.Landed then
			self.Landed(true)
		end
	end)
end

-- Three stars: it sits down, dizzy and content. The next one of the team stands there with the next beat.
function Show:_rest(event)
	self.rested = true
	for name in event.rests do
		local person = self.people[name]
		local fighter = if name == "foe" then self.it else person and person.fighter
		if fighter then
			local side = self.row.sides[name]
			-- With nobody left who could come after it, it keeps sitting there and watches.
			fighter:Act("sit", if side and side.stands == 0 then nil else REST + 0.4)
			fighter.hint = 0.86
			self.ctx.Stage.Moment(
				"ring.sit",
				self.stand:World(fighter.at),
				{ body = fighter.size, stuff = fighter.stuff, line = fighter.line }
			)
		end
	end
end

function Show:_dressFoe(index: number)
	local one = self.row.foe.team[index]
	self.foeAct = index
	self.magic:Gone(self.it)
	self.it:Wear(one)
	self.it:Want(self.max)
	self.stars = one.stars or 0
	self.it:Stars(self.stars)
	self.it.hint = nil
	self.ctx.Stage.Sound:Play("ring.swap", { body = 0, stuff = one.stuff, line = one.line })
end

-- Whoever stands there now by the word of the server: after a rest, a swap, a lasso.
function Show:_dress()
	local row = self.row
	self.dressed = row.beat
	if row.foe.act and row.foe.act ~= self.foeAct and row.foe.act > 0 then
		self:_dressFoe(row.foe.act)
		self:_popFoe(0) -- in it hops
	end
	for uid, person in self.people do
		local side = row.sides[uid]
		if side and side.act > 0 and side.act ~= person.act then
			self:_swap(person, side.act)
			person.stars = side.team[side.act].stars or 0
			person.fighter:Stars(person.stars)
			person.fighter.hint = nil
			self:_pop(person, 0)
		end
	end
	self:_purse()
end

-- Where lights are used up (Laws, purse) they circle both, and what a body has cost goes out.
function Show:_purse()
	local purse = self.law.purse
	if not purse then
		return
	end
	local function left(fighter, team, index: number)
		local one = team and team[math.max(1, index)]
		local n = one and one.lights or purse
		if n < fighter.lightCount then
			local up = Vector3.new(0, fighter.tall * 0.6, 0)
			self.stand.stage.Fx:Burst("stars", fighter.at + up, { size = fighter.tall / 9 })
		end
		fighter:Lights(n)
	end
	left(self.it, self.row.foe.team, self.row.foe.act or 1)
	for uid, person in self.people do
		local side = self.row.sides[uid]
		if side then
			left(person.fighter, side.team, if side.stands > 0 then side.stands else side.act)
		end
	end
end

-- how: Verdict. One of them stands high, somebody holds up an arrow, and whoever has the glass writes it on a label.
function Show:_verdict(how: string, winner: any?, loser: any?)
	self.how = how
	-- In each other's arms there is nobody to point at.
	local way = if self.hug then nil elseif how == "won" then -1 elseif how == "both" then 0 else 1
	self.podium = Podium.new(self.ctx, self.stand, self.folder, winner, way, loser)
	if self.Verdict then
		self.Verdict(how)
	end
end

function Show:_finish(event)
	self.phase, self.over = "over", event.over
	self.glass:End()
	self.stand.field:Cheer(2)

	if event.learnt and event.learnt[self.uid] and self.Learnt then
		self.Learnt()
	end

	local won = event.over == "us"
	local me = self:_me()
	local mine = me and me.fighter
	if event.over == "both" then -- nobody has won, and both find it funny
		for _, fighter in { self.it, mine } do
			fighter:Act("roll", 3)
			self.stand.stage.Sound:Voice(
				fighter.line,
				"giggle",
				{ body = fighter.size, stuff = fighter.stuff, at = fighter.home }
			)
		end
		self.ctx.Stage.Band:RingOver("won")
		self:_verdict("both")
		self:_tell()
		return
	end
	local hugs = won and event.hugs
	local lover = hugs and (hugs[self.uid] and me or self.people[next(hugs)])
	if lover then
		-- All its hearts: no bow and no dance, it jumps into her arms.
		if lover.size > 0 then
			self:_pop(lover, 0)
		end
		for _, person in self.people do
			if person ~= lover then
				person.fighter:Act("dance", 6)
			end
		end
		self.hug = Hug.new(self.stand, lover.fighter, self.it, not self.ctx.Prefs.Motion())
		self.ctx.Stage.Moment("ring.win", self.stand:World(self.it.at), {})
		self.ctx.Stage.Band:RingOver("won")
		self:_verdict("won")
		self:_tell()
		return
	end
	local up, down = if won then mine else self.it, if won then self.it else mine
	if down then
		down:Act("sit")
		self.ctx.Stage.Moment(
			"ring.sit",
			self.stand:World(down.at),
			{ body = down.size, stuff = down.stuff, line = down.line }
		)
	end
	if up then
		up:Act("dance", 6)
	end
	self.ctx.Stage.Moment(if won then "ring.win" else "ring.lose", self.stand:World(self.it.at), {})
	self.ctx.Stage.Band:RingOver(if won then "won" else "lost")
	self:_verdict(if won then "won" else "lost", up, down)
	self:_tell()
end

-- Under a prism what each of them has just been stays beside it, unless it was shaken or sat down, or an echo of its own hangs there
-- (as Rules has it).
function Show:_leave_glass(event)
	if not self.law.glass or not event then
		return
	end
	local function leave(fighter, who: string, size: number, other: number, gone: boolean, seat: number?)
		if gone or self.magic.traps[fighter] then
			self.glass:Gone(fighter)
		else
			self.glass:Leave(fighter, who, size, other, seat)
		end
	end
	leave(self.it, "it", event.foe, self.mine, (event.shaken or 0) > 0 or event.rests.foe ~= nil)
	for uid, person in self.people do
		local side = event.sides[uid]
		if side then
			leave(person.fighter, "me", side.body, event.foe, event.rests[uid] ~= nil, person.seat)
		end
	end
end

-- On to the next beat, as soon as this one has been seen.
function Show:_next()
	self.skipped = if self.beat > 0 and not self.clashes[self.beat] then self.beat else nil
	self.beat += 1
	self.agreed = nil
	self.phase, self.answer, self.power, self.named = "wait", nil, nil, nil
	self.shrunk, self.rested, self.counted, self.showing = false, false, false, nil
	self.plans[self.beat - 1] = nil
	self.clashes[self.beat - 2] = nil
	for _, person in self.people do
		person.done = nil
	end
	self.magic:Beat()
	self.nose:End()
	self.noses[self.beat - 1] = nil
	-- What the server has taken for my answer is what I am, also when my last tap has come too late.
	local event = self.clashes[self.beat - 1]
	self:_leave_glass(event)
	for uid, person in self.people do
		local side = event and event.sides[uid]
		if side and side.body ~= person.size and not event.rests[uid] then
			self:_pop(person, side.body)
		end
	end
	if self.row.beat == self.beat then
		self:_dress()
	end
	self:_tell()
end

-- The phone was away: everything it missed has happened. It is in the beat that runs.
function Show:_catch()
	local row = self.row
	self.beat = row.beat - 1
	self:_next()
	self.skipped, self.amiss = nil, nil
	self.meeting = nil
	self.magic:Clear()
	self.glass:Clear()

	self.max, self.lights, self.stars = row.foe.max, Big.cost(row.foe.max), row.foe.stars
	self.its = math.min(row.foe.body, self.max)
	for uid, person in self.people do
		local side = row.sides[uid]
		if side then
			person.size = math.max(0, side.body)
			person.stars = side.stars
			person.fighter:Stars(side.stars)
			if side.act > 0 and side.act ~= person.act then
				self:_swap(person, side.act)
			end
		end
	end
	self:_pair()
	for _, person in self.people do
		person.fighter:Set(person.size, self:_home(person))
	end
	local home, turn = Places.home("it", self.mine, self.its)
	self.it:Set(self.its, home, turn)
	self.it:Stars(self.stars)
	self.it:Lights(if row.kind == "wild" then self.lights else 0)
	self:_purse()
	self.lens:Go(self.mine, self.its, true)
end

-- ─── The clock ───────────────────────────────────────────────────────────────────────

function Show:Step(dt: number, now: number): any
	self.clock += dt
	self.now = now
	local plan = self.plans[self.beat]
	if
		self.phase == "wait"
		and self.row.beat > self.beat
		and (not plan or now - plan.ends - plan.held > PATIENCE)
	then
		self:_catch()
		plan = self.plans[self.beat]
	end
	local row = self.row
	local asked = plan and (plan.turned or plan.foe ~= nil and now >= plan.at or row.hidden)
	local holds = asked and (row.patient or row.hush)
	if self.phase == "wait" and holds and self:_waits(plan) then
		-- Somebody new: the music holds its breath until she has tapped, for a second at most. In a silent fight for good.
		local late = now - (plan.ends + plan.held) + Config.CLOSE + self.far + 0.04
		local most = if row.endless or row.hush then math.huge else row.patient
		if late > 0 and plan.held < most then
			plan.held = math.min(most, plan.held + late)
		end
		self:_hic(plan)
	end
	self:_lull()
	if row.away and self.phase ~= "over" then
		self:_trot()
	end
	if plan then
		self.t = now - plan.ends - plan.held
	elseif self.phase ~= "wait" then
		self.t += dt
	end
	if self.phase == "wait" and plan then
		if plan.yawns and not plan.turned then
			plan.yawns = false
			self.it:Act("yawn", 0.8)
			self.stand.stage.Sound:Voice(
				self.it.line,
				"yawn",
				{ body = self.its, stuff = self.it.stuff, at = self.it.home }
			)
		end
		if not plan.turned and plan.foe and now >= plan.at then
			plan.turned = true
			if plan.foeAct and plan.foeAct > 0 and plan.foeAct ~= self.foeAct then
				self:_dressFoe(plan.foeAct) -- its people have sent in another one
			end
			self.ctx.Critters.Foe(self.it.line, self.it.stuff, plan.foe + 1)
			self:_popFoe(plan.foe)
			if self.beat == 1 then
				self:_question()
			end
			if self.row.foe.use and self.row.beat == self.beat then
				local me = self:_me()
				self.magic:Ready(self.it, self.row.foe.use, me and me.fighter or self.it)
			end
			self.stand.stage.Sound:Voice(
				self.it.line,
				"growl",
				{ body = plan.foe, stuff = self.it.stuff, at = self.it.home }
			)
			self:_tell()
		end
		if plan.again and plan.turned and now >= plan.at then
			plan.again = false
			self:_popFoe(plan.foe)
			self.stand.stage.Sound:Voice(
				self.it.line,
				"giggle",
				{ body = plan.foe, stuff = self.it.stuff, at = self.it.home }
			)
			self:_tell()
		end
		-- the others, as soon as they have answered
		for uid, person in self.people do
			local side = plan.sides[uid]
			local event = self:_known()
			local body, act = side and side.body, side and side.act
			if event and event.sides[uid] then
				body, act = event.sides[uid].body, event.sides[uid].monster or act
			end
			-- My own hand is newer than what the server last heard of it.
			local theirs = uid ~= self.uid or not self.answer and (event or self.touched ~= self.beat)
			if body and person.done ~= body and theirs then
				person.done = body
				if act and act ~= person.act and act > 0 then
					self:_swap(person, act)
				end
				self:_pop(person, body)
				if uid == self.uid then
					self.answer = { beat = self.beat, body = body, was = person.size }
				end
			end
		end
		if self.t >= -Config.CLOSE - 0.02 and not self.answer and self.people[self.uid] then
			-- Nobody has said anything: she stays as she is, or smaller if a power wants that. The server does the same.
			local me = self.people[self.uid]
			local side = plan.sides[self.uid]
			local size = if self.named then 0 else side and side.stay or me.size
			self.answer = { beat = self.beat, body = size, was = me.size, itself = true }
			self.missed += 1
			if size ~= me.size then
				self:_pop(me, size)
			end
		end
		if self.t >= RUN and plan.turned and (not plan.late or now - plan.late >= LATE) then
			self:_run()
		elseif self.t >= 0 and self:_known() and plan.foe == nil then
			plan.foe = self:_known().foe
			plan.foeAct = self:_known().foeIndex
			plan.at, plan.late = now, now
		end
	elseif self.phase == "run" and self.t >= 0 then
		local event = self.clashes[self.beat]
		if event and not (self.meeting and (self.meeting.t < 0 or self.meeting.film)) then
			self:_spell(event)
		end
		if event and not self.counted and not (self.meeting and self.meeting.t < 0) then
			self.counted = true
			self:_count(event)
		end
		local rests = event and next(event.rests) ~= nil
		local stays = event and (event.shaken > 0 or event.over or rests)
		local seen = (self.counted or self.t >= 3) and not (stays and self.meeting)
		if seen and event and event.shaken > 0 and not self.shrunk then
			self:_shrink(event)
			self.showing = 0.9
		elseif seen and self.showing and self.showing > 0 then
			self.showing -= dt
		elseif seen and event and event.over then
			self:_finish(event)
		elseif seen and rests and not self.rested then
			self:_rest(event)
			self.showing = REST
		elseif seen then
			self:_next()
		end
	end
	self:_glow(dt)
	self:_enters(dt)
	self:_sniffs(dt)
	self:_nears(dt)
	self:_meeting(dt)
	self:_beside(dt)
	self:_trots(dt)
	if self.hug then
		self.hug:Step(dt)
	end

	-- Whoever is not popping and not fighting glides to where the new pair wants it.
	local soft = 1 - math.exp(-dt * 9)
	for _, person in self.people do
		local fighter = person.fighter
		if not fighter.pop then
			local home, turn = self:_home(person)
			fighter.home = fighter.home:Lerp(home, soft)
			fighter.turn += (turn - fighter.turn) * soft
		end
	end
	if not self.it.pop then
		local home, turn = Places.home("it", self.mine, self.its)
		self.it.home = self.it.home:Lerp(home, soft)
		self.it.turn += (turn - self.it.turn) * soft
	end
	local heads, crowns = nil, {}
	if not (self.meeting and self.meeting.row.flies) then
		heads = { self.it:Brow() } -- with everything a power has done to them in the last frame
		table.insert(crowns, self.it:Crown())
		for _, person in self.people do
			table.insert(heads, person.fighter:Brow())
			table.insert(crowns, person.fighter:Crown())
		end
		table.move(crowns, 1, #crowns, #heads + 1, heads)
	end
	self.lens:Step(dt, heads, #crowns > 0)
	if heads then -- the smaller one: whoever finds it in the picture finds both
		local me = self.people[self.uid]
		local small = if me and self.mine <= self.its then me.fighter else self.it
		self.lens:About(small:Brow(), small.tall * 0.4)
	end
	self.stand:Step(dt)
	self.stand.field:Rim(self.lens.at, dt)

	local eye = Vector3.new(0, self.lens.at.y, self.lens.at.z)
	self:_dances()
	if self.podium then
		self.podium:Step(dt)
	end
	for _, person in self.people do
		person.fighter.lens = self.lens.at
		person.fighter:Step(dt, eye)
	end
	self.it.lens = self.lens.at
	self.it:Step(dt, eye)
	self.ribbon:Step(dt)
	self.magic:Step(dt)
	self.glass:Step(dt)

	self.nose:Step(self.now, eye)
	if self.phase == "wait" and plan and plan.turned and self.t < 0 then
		local where, wide = self:_middle()
		self.spot:Show(where, wide, math.clamp(self.t / (plan.at - plan.ends), 0, 1))
	else
		self.spot:Hide()
	end
	self.spot:Step(dt)
end

-- Another one of her team stands here now.
function Show:_swap(person, act: number)
	local side = self.row.sides[person.uid]
	local monster = side and side.team[act]
	if monster then
		person.act = act
		self.magic:Gone(person.fighter)
		person.fighter:Wear(monster)
		person.fighter:Want(3)
		self.ctx.Stage.Sound:Play("ring.swap", { body = 0, stuff = monster.stuff, line = monster.line })
	end
end

-- Where it will happen: between the two, as far away as the smaller one likes it.
function Show:_middle(): (Vector3, number)
	local a = Places.home("me", self.mine, self.its)
	local b = Places.home("it", self.mine, self.its)
	local za, zb = -a.Z, -b.Z
	local z = math.min(za, zb) * 1.18
	return Vector3.new((a.X / za + b.X / zb) / 2 * z, 0, -z), z * 0.13
end

-- Do the bodies stand here that begin it? For two seconds it also waits for the other sizes of both: the first pop may be any.
local FOUR = 2

function Show:Ready(): boolean
	local it = self.it
	local four = self.ctx.Critters.Foe(it.line, it.stuff, it.size + 1)
	local me = self:_me()
	if me then
		local own = me.fighter
		four = self.ctx.Critters.Mine(own.line, own.stuff, own.size + 1) and four
	end
	local all = it:Ready() and (four or self.clock > FOUR)
	for _, person in self.people do
		all = person.fighter:Ready() and all
	end
	return all
end

function Show:Destroy(seconds: number?)
	self.lens:Destroy(seconds)
	self.ribbon:Destroy()
	self.spot:Destroy()
	self.magic:Clear()
	self.glass:Clear()
	if self.podium then
		self.podium:Destroy()
	end

	for _, person in self.people do
		person.fighter:Destroy()
	end
	self.it:Destroy()
	if seconds then
		self.stand:Back() -- whoever says how long goes on stepping it (Ring)
	else
		self.stand:Destroy()
	end
	self.folder:Destroy()
	if not self.over then
		self.ctx.Stage.Band:RingOver(nil)
	end
end

return Show
