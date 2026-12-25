--[[
	Big, client: the size of everything as one sees it, the ladder, the lights, touch and slide.

	  Lights   the golden balls that circle, fly out and come home      Touch   the finger on a thing      Rim   the golden line
	  Fill     several hands in one thing, each with a glow of its own

	  Big:Size(key, natural?) -> size        Big:Free() -> lights      Big:Pool() -> lights
	  Big:Wish(key, size, natural?) -> boolean      shown at once; taken back when the server says no. false = no, at once
	  Big:Tap(size)                                 a silhouette of the ladder, a key, the wheel
	  Big:Step(by)                                  one up or down from what the ladder shows (pad, wheel)
	  Big:Lend(user, n) -> boolean                  lights of mine into a friend's hand
	  Big:Refuse(name, fn(key, size) -> boolean)    true = not here, not now: only this side knows (mount: no room to grow)
	  Big:Company(name, fn(key) -> boolean)         true = somebody stands there: what is too much for my lights we may fill together
	  Big:OnTap(name, fn(size) -> boolean)          who answers a tap on the ladder first, true = done (ring, while it fights)
	  Big:Fingers(name, fn(input | nil, by?) -> boolean)      true = this finger is mine: Touch leaves it alone (a finger that pulls
	                                                in the night). Of the keys comes nil and up or down (by); fn = nil forgets it
	  Big:LendLadder({ Line, Size, Free, State, Wants }) -> back()     the ladder shows somebody else's sizes until back() (ring):
	      Line, Size, Free, Wants = fn() -> value, State = fn(size) -> "now" | "can" | "no" | "chalk". All are read live.
	  Big:RegisterThings(name, { Near = fn(x, z, reach) -> { thing }, Under = fn(origin, direction) -> thing | nil, studs,
	                             Find = fn(key) -> thing | nil })
	      what can be touched. thing = { key, natural, at = Vector3, tall, root = instance | fn() -> instance, nod = fn(how)?,
	      purse = "home"?, rim = false? }: with a purse of its own only the server counts whether there are lights for it; rim =
	      false: scenery, a finger may change it, but no golden line asks for it.
	      Without this: an instance that a ray meets (CanQuery) with the attributes Body = key and Natural = size.
	  Big:Lights()                                  the balls: :Fly, :Try, for whoever lets lights fly for another reason;
	                                                :Lay(name, { at, count, size }) lights that lie there, in the grass or in a bag
	  Big:Glow(size) -> light | nil                 one golden light to move yourself: :Put(at, size?) every frame, :Tail(on), :Show(share),
	                                                :Stop(). nil when too many are out. Whoever shows a light of the game takes this one
	  Big:Giver(key, at) -> user id | nil           whose lights are in it: mine when I asked, else whoever stands nearest (hero: who reaches)
	  Big:Dizzy(key) -> seconds | nil               it has not lived enough for its size and holds it so much longer (content/Big, DIZZY)
	  Cues  Sized (key, size | nil, was | nil)      Tapped (size)      Refused (key, size, why, lights that are missing)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Live = require(ReplicatedStorage.Packages.Live)
local Rules = require(ReplicatedStorage.Content.Big)
local Fill = require(script.Fill)
local Glow = require(script.Glow)
local Lights = require(script.Lights)
local Rim = require(script.Rim)
local Touch = require(script.Touch)

local V3, max, clamp = Vector3.new, math.max, math.clamp

local SOON = 5 -- seconds before a loan ends in which the thing trembles

local Big = { Name = "Big" }

local ctx: any
local known: { [string]: number } = {} -- what the server says
local wished: { [string]: number } = {} -- what this player has just asked for
-- Natural sizes of things somebody has asked about. Not for ever: an evening among many homes would be thousands. When there are too
-- many, what nobody asks for any more goes with the older half.
local natures: { [string]: number }, older: { [string]: number }, count = {}, {}, 0
local MANY = 600
local sending: { [string]: boolean } = {}
local shown: { [string]: number } = {} -- what the last cue said
local taps: { [string]: (number) -> boolean } = {}
local fingers: { [string]: (any, number?) -> boolean } = {}
local refusals: { [string]: (string, number) -> boolean } = {}
local company: { [string]: (string) -> boolean } = {}
local sources: { [string]: any } = {}
local glow: any, lights: any, rim: any, touch: any, fill: any
local asked: { [string]: number } = {} -- the size he has asked for; with friends the thing may not be there yet (wished)
local mineOnce: { [string]: number } = {} -- things that have lights of mine, or had a moment ago
local ladder = {
	line = Live.Value("staticat"),
	size = Live.Value(0),
	dizzy = Live.Value(false :: any), -- how much of its time is left, 1 .. 0
	free = Live.Value(0),
	loans = Live.Value(0),
	lent = Live.Value(false), -- a fight shows its own there (LendLadder)
}

local function told(key: string): number?
	return ctx.Store:Get("session.Big.mine." .. key) or known[key]
end

local function nature(key: string): number?
	return natures[key] or older[key]
end

local function learn(key: string, natural: number)
	if natures[key] == nil then
		count += 1
		if count > MANY then
			natures, older, count = {}, natures, 1
		end
	end
	natures[key] = natural
end

function Big:Size(key: string, natural: number?): number
	if natural then
		learn(key, natural)
	end
	return wished[key] or told(key) or natural or nature(key) or 0
end

-- So many of my lights this takes just now, and whether a friend's are in it: then a wish may be larger than what I can pay.
local function takes(key: string, size: number, free: number): (number, boolean)
	local is = told(key) or nature(key) or 0
	local has, mine = fill:Has(key)
	-- a thing of the land that is larger than by nature, and not by me: somebody has filled it
	local shared = has ~= nil
		or string.sub(key, 1, 2) == "t_"
			and is > (nature(key) or 9)
			and not mineOnce[key]
			and not ctx.Store:Get("session.Big.mine." .. key)
	local need = Rules.cost(size) - (has or Rules.cost(is))
	if not shared and need > free and free > 0 and string.sub(key, 1, 2) == "t_" then
		for _, near in company do -- somebody stands there who may fill it with me; whether we are friends the server knows
			shared = shared or near(key)
		end
	end
	if shared and need > free then
		need = math.max(free, 0)
	elseif has and need < 0 then
		need = math.max(need, -mine)
	end
	return need, shared
end

function Big:Pool(): number
	return ctx.Store:Get("session.Big.pool") or 1
end

-- With what I have just asked for already taken off: the ladder and the lights must not wait for the server.
function Big:Free(): number
	local free = ctx.Store:Get("session.Big.free") or 0
	for key in wished do
		if string.sub(key, 1, 2) ~= "h_" then -- the home pays for its own toys
			free -= takes(key, asked[key], free)
		end
	end
	return free
end

function Big:Glow(size: number): any
	return glow:Light(size, 14)
end

function Big:Lights(): any
	return lights
end

local function tell(key: string)
	local size, was = wished[key] or told(key), shown[key]
	if size ~= was then
		shown[key] = size
		ctx.Cue:Publish("Sized", key, size, was)
	end
end

function Big:OnTap(name: string, fn: (number) -> boolean)
	taps[name] = fn
end

function Big:Fingers(name: string, fn: (any, number?) -> boolean)
	fingers[name] = fn :: any
end

function Big:_taken(input: any, by: number?): boolean
	for _, fn in fingers do
		if fn(input, by) then
			return true
		end
	end
	return false
end

function Big:Company(name: string, fn: (string) -> boolean)
	company[name] = fn
end

function Big:Refuse(name: string, fn: (string, number) -> boolean)
	refusals[name] = fn
end

-- ─── Things one can touch ────────────────────────────────────────────────────────────

function Big:RegisterThings(name: string, source: any)
	sources[name] = source
end

function Big:Near(x: number, z: number, reach: number): { any }
	local list = {}
	for _, source in sources do
		for _, thing in source.Near(x, z, reach) do
			table.insert(list, thing)
		end
	end
	return list
end

function Big:Find(key: string): any
	for _, source in sources do
		local thing = source.Find(key)
		if thing then
			return thing
		end
	end
	return nil
end

function Big:Root(thing: any): any
	local root = thing.root
	return if type(root) == "function" then root() else root
end

-- The thing under a ray, whoever made it.
function Big:Under(origin: Vector3, direction: Vector3): any
	local best, near = nil, 900
	for _, source in sources do
		local thing, far = source.Under(origin, direction)
		if thing and far < near then
			best, near = thing, far
		end
	end
	local hit = Workspace:Raycast(origin, direction * near)
	local instance: any = hit and hit.Instance
	while instance and instance ~= Workspace do
		local key = instance:GetAttribute("Body")
		if key then
			local at, size = instance:GetPivot().Position, hit.Instance.Size
			return {
				key = key,
				natural = instance:GetAttribute("Natural") or 0,
				at = at,
				tall = size.Y,
				root = instance,
			}
		end
		instance = instance.Parent
	end
	return best
end

-- It answers: "hold", "tap", "no" to a finger; "soon": the lights in it go home in a moment, it trembles.
function Big:Nod(thing: any, how: string)
	if thing.nod then
		thing.nod(how)
	end
	if how == "no" then
		ctx.Stage.Sound:Play("size.no", { body = Big:Size(thing.key, thing.natural) })
	end
end

-- ─── Changing ────────────────────────────────────────────────────────────────────────

local function refused(key: string, size: number, why: string?)
	local thing = Big:Find(key)
	local me = ctx.Player.UserId
	local missing = Rules.cost(size) - Rules.cost(Big:Size(key))
	local lacks = if thing and thing.purse then 0 else math.max(missing - Big:Free(), 0)
	ctx.Cue:Publish("Refused", key, size, why, lacks)
	if thing then
		Big:Nod(thing, "no")
		if missing > 0 and Big:Free() > 0 and not thing.purse then
			lights:Try(me, thing.at, Big:Free()) -- they would like to, but they are too few
		end
	end
end

local function send(key: string)
	sending[key] = true
	while wished[key] do
		local size = asked[key]
		local ok, why = ctx.Net:Request("Size", { key = key, size = size })
		if ok then
			if asked[key] == size then
				if not ctx.Store:Get("session.Big.mine." .. key) then
					known[key] = wished[key] -- the state that says so is on its way
				end
				wished[key], asked[key] = nil, nil
				tell(key)
			end
		else
			wished[key], asked[key] = nil, nil
			fill:Back(key)
			tell(key)
			refused(key, size, why)
		end
	end
	sending[key] = nil
end

function Big:Wish(key: string, size: number, natural: number?): boolean
	local now = Big:Size(key, natural)
	-- A thing nobody here has said the natural size of: only the server knows whether that is a change, and what it costs.
	local sure = nature(key) ~= nil or told(key) ~= nil or string.sub(key, 1, 2) == "m_"
	if sure and size == now and not wished[key] then
		return true
	end
	for _, no in refusals do
		if no(key, size) then
			refused(key, size, "There is no room here.")
			return false
		end
	end
	-- What drinks from another purse (a thing at home, a worker) only the server can count.
	local thing = Big:Find(key)
	local other = string.sub(key, 1, 2) == "h_" or thing and thing.purse
	local need, shared, will = 0, false, size
	if sure and not other then
		-- the finger may have gone on before the server has answered: only what is new flies
		local before = if wished[key]
			then (takes(key, asked[key], ctx.Store:Get("session.Big.free") or 0))
			else 0
		local free = Big:Free() + before
		need, shared = takes(key, size, free)
		if need > free or shared and need == 0 and size > now then
			refused(key, size, "You need more lights for that.")
			return false
		elseif shared then
			will = Rules.sizeOf((fill:Has(key) or Rules.cost(told(key) or nature(key) or 0)) + need)
			need -= before
		end
	end
	if shared and need ~= 0 then
		fill:Ahead(key, need)
	end
	wished[key], asked[key] = will, size
	tell(key)
	-- One question at a time: a fast finger goes through three sizes, the server hears the last one.
	if not sending[key] then
		task.spawn(send, key)
	end
	return true
end

function Big:Lend(user: number, n: number): boolean
	if Big:Free() < n then
		ctx.Stage.Sound:Play("size.no", { body = 0 })
		return false
	end
	local now = 0
	lights:Fly({
		from = ctx.Player.UserId,
		to = user,
		count = n,
		each = function(count)
			now += count
			ctx.Stage.Sound:Play("light", { count = now })
		end,
	})
	ctx.Stage.Sound:Play("light.fly", { count = n })
	task.spawn(function()
		if not ctx.Net:Request("Lend", { user = user, n = n }) then
			lights:Fly({ from = user, to = ctx.Player.UserId, count = n }) -- his hands are full
			ctx.Stage.Sound:Play("size.no", { body = 0 })
		end
	end)
	return true
end

function Big:Tap(size: number)
	ctx.Cue:Publish("Tapped", size)
	for _, fn in taps do
		if fn(size) then
			return
		end
	end
	local Mount = ctx:Get("Mount")
	local key = Mount and Mount:Lead()
	if key and not Mount:Busy() then
		Big:Wish(key, size) -- every friend can be every body: only the lights decide
	end
end

function Big:Dizzy(key: string): number?
	local till = ctx.Store:Get("global.Big.dizzy." .. key)
	return till and math.max(till - ctx:Now(), 0) or nil
end

-- One up or down (pad, wheel): from what the ladder shows, and twice is two, also while the answer to the first is on its way.
local step = { from = -1, to = 0, at = 0 }
function Big:Step(by: number)
	local lent = ladder.lent()
	local now = if lent and lent.Size then lent.Size() else ladder.size()
	local waits = step.from == now and step.lent == lent and (lent or os.clock() - step.at < 0.8)
	step.to = math.clamp((if waits then step.to else now) + by, 0, 3)
	step.from, step.lent, step.at = now, lent, os.clock()
	Big:Tap(step.to)
end

function Big:LendLadder(show: any): () -> ()
	ladder.lent(show)
	return function()
		if ladder.lent() == show then
			ladder.lent(false)
		end
	end
end

-- What the ladder shows: whoever has it, or the ride.
local function shows(name: string, own: any?): () -> any
	return function()
		local from = ladder.lent()
		if from and from[name] then
			return from[name]()
		end
		return own and own() or nil
	end
end

-- ─── The lights of what has changed ──────────────────────────────────────────────────

local function riderOf(key: string): number?
	return tonumber(string.match(key, "^m_(%-?%d+)_"))
end

-- Whose lights are in it? Mine when I have asked or lent; else whoever stands nearest.
local function giverOf(key: string, at: Vector3): number?
	if wished[key] or mineOnce[key] then
		return ctx.Player.UserId
	end
	local Mount = ctx:Get("Mount")
	local best, near = nil, 150
	for name in ctx.Store:Get("global.Big.hands") or {} do
		local user = tonumber(string.sub(name, 2))
		local seen = user and user ~= ctx.Player.UserId and Mount and Mount:Seen(user)
		if seen and (seen.at - at).Magnitude < near then
			best, near = user, (seen.at - at).Magnitude
		end
	end
	return best
end

function Big:Giver(key: string, at: Vector3): number?
	return fill:Last(key) or giverOf(key, at)
end

local function fly(key: string, size: number?, was: number?)
	local natural = nature(key) or 0
	local thing = Big:Find(key)
	natural = if thing then thing.natural else natural
	local n = Rules.cost(size or natural) - Rules.cost(was or natural)
	if n == 0 or fill:Owns(key) then
		return
	end
	local rider = riderOf(key)
	local me = ctx.Player.UserId
	local Sound = ctx.Stage.Sound
	if rider and not thing then
		-- into her chest, or out of it
		if n > 0 then
			lights:Fly({ from = rider, to = rider, count = n, inside = true })
		else
			lights:Fly({ from = rider, to = rider, count = -n, outside = true })
		end
		if rider == me then
			Sound:Play("lights", { count = Big:Free(), was = Big:Free() + n })
		end
	elseif thing then
		local user = giverOf(key, thing.at)
		if not user then
			return
		end
		local arrived = 0
		local pours = n > 1 and user == me -- several go in as one sound that climbs, one alone rings by itself
		local function each(count: number)
			arrived += count
			if user == me and not pours then
				Sound:Play("light", { count = math.clamp(arrived, 1, 12) })
			end
		end
		if n > 0 then
			local over = lights:Fly({ from = user, to = thing.at, count = n, tall = thing.tall, each = each })
			if pours then
				Sound:Play("light.pour", { count = n, over = over, at = thing.at })
			end
		else
			if user == me then
				Sound:Play("light.fly", { count = -n, at = thing.at })
			end
			lights:Fly({ from = thing.at, to = user, count = -n, tall = thing.tall, each = each })
		end
	end
end

-- What the sky lends (a comet, the train, a kite) comes down out of it with a tail and goes up into it again, and so does what a round
-- gives or takes, in which everybody has the same. A player had three lights, then two, then four, and never saw who gave or took them
-- (first long play, 25 December 2026). The others who lend show it themselves.
local SKY = { comet = true, train = true, kite = true }
local above: { [string]: number }? = nil -- nil: she has just come, what she has she has
local round: any, hers = false, 0 -- which round she is in, and all the lights that are hers in it
local function heaven(state: any)
	local was, now = above, {}
	above = now
	local all = state.pool or 0
	for _, loan in state.loans or {} do
		all += loan.n
		if loan.sky and loan.key and loan.n > 0 and SKY[string.match(loan.key, "^%a+")] then
			now[loan.key] = loan.n
		end
	end
	local begins, before = (state.play or false) ~= round, hers
	round, hers = state.play or false, all
	local Mount = ctx:Get("Mount")
	local seen = was and Mount and Mount.Seen and Mount:Seen(ctx.Player.UserId)
	if not was or not seen then
		return
	end
	local more, less = 0, 0
	if begins then -- it counts otherwise now: only what she has more or less than a moment ago
		more, less = max(all - before, 0), max(before - all, 0)
	else
		for key, n in now do
			more += max(n - (was[key] or 0), 0)
			less += max((was[key] or 0) - n, 0)
		end
		for key, n in was do
			less += if now[key] then 0 else n
		end
	end
	local me, Sound = ctx.Player.UserId, ctx.Stage.Sound
	local eye = workspace.CurrentCamera.CFrame
	-- before her and up, where the picture ends: so she sees them come
	local up = seen.at + eye.LookVector * V3(1, 0, 1) * (30 + seen.tall) + V3(0, 70 + seen.tall * 2, 0)
	if more > 0 then
		local arrived = 0
		lights:Fly({
			from = up,
			to = me,
			count = more,
			tall = seen.tall,
			each = function(count: number)
				arrived += count
				Sound:Play("light", { count = clamp(arrived, 1, 12) })
			end,
		})
	end
	if less > 0 then
		Sound:Play("light.fly", { count = less })
		lights:Fly({ from = me, to = up, count = less, tall = seen.tall })
	end
end

function Big.Init(context)
	ctx = context
	glow = Glow.new(ctx)
	lights = Lights.new(ctx, glow, function(user)
		local Mount = ctx:Get("Mount")
		return Mount and Mount.Seen and Mount:Seen(user) or nil
	end)
	rim = Rim.new(ctx)
	fill = Fill.new(ctx, Big, lights)
	ctx.Cue:Subscribe("Big.Sized", fly)
	-- Only what differs: with twenty homes there are a thousand sizes, and one bush has changed.
	local function differ(was: any, now: any)
		for key, size in now do
			if was[key] ~= size then
				tell(key)
			end
		end
		for key in was do
			if now[key] == nil then
				tell(key)
			end
		end
	end
	ctx.Store:Watch("global.Big.sizes", function(sizes)
		local was = known
		known = table.clone(sizes or {})
		differ(was, known)
	end)
	local faint: { [string]: number } = {}
	ctx.Store:Watch("global.Big.dizzy", function(now)
		local was = faint
		faint = table.clone(now or {})
		for key in faint do
			if was[key] ~= faint[key] then
				ctx.Cue:Publish("Dizzy", key, Big:Dizzy(key) or 0)
			end
		end
		for key in was do
			if not faint[key] then
				ctx.Cue:Publish("Dizzy", key, false)
			end
		end
	end)
	local own: { [string]: number } = {}
	ctx.Store:Watch("session.Big.mine", function(sizes)
		local was = own
		own = table.clone(sizes or {})
		differ(was, own)
	end)
	ctx.Store:Watch("session.Big", function(state)
		if state and state.pool then
			heaven(state)
		end
	end)
	ctx.Store:Watch("session.Big.loans", function(loans)
		local now = os.clock()
		for _, loan in loans or {} do
			if loan.key then
				mineOnce[loan.key] = now + 100
			end
		end
		for key, till in mineOnce do
			if till < now then
				mineOnce[key] = nil
			end
		end
	end)
	local others: { [string]: number } = {}
	ctx.Store:Watch("global.Big.hands", function(hands)
		for name in others do
			if not hands or hands[name] == nil then
				lights:Hand(tonumber(string.sub(name, 2)) :: any, nil)
			end
		end
		others = table.clone(hands or {})
		for name, count in others do
			local user = tonumber(string.sub(name, 2))
			if user and user ~= ctx.Player.UserId then
				lights:Hand(user, count)
			end
		end
	end)
end

function Big.Start()
	touch = Touch.new(ctx, Big, rim)
	ctx.Store:WhenReady(function()
		ctx:OnStep(function(dt)
			local Mount = ctx:Get("Mount")
			local free = Big:Free()
			lights:Hand(ctx.Player.UserId, math.max(free, 0))
			fill:Step(dt)
			lights:Step(dt)
			touch:Step(dt)
			rim:Step(dt)
			local key = Mount and Mount:Lead()
			local rider = key and ctx.Store:Get("global.Mount.riders.u" .. ctx.Player.UserId)
			ladder.free(math.max(free, 0))
			ladder.size(if key then Big:Size(key) else 0)
			local left = key and Big:Dizzy(key)
			ladder.dizzy(if left then math.ceil(left / Rules.DIZZY * 12) / 12 else false)
			if rider and rider.line then
				ladder.line(rider.line)
			end
		end, { name = "Lights" })
		-- The last seconds of a loan: one sees it coming, in the thing itself. No clock, no number.
		ctx:OnStep(function()
			for _, loan in ctx.Store:Get("session.Big.loans") or {} do
				local left = loan.back and loan.back - ctx:Now()
				local thing = left and left > 0 and left < SOON and loan.key and Big:Find(loan.key)
				if thing then
					if thing.nod then
						thing.nod("soon", 1 - left / SOON)
					end
					ctx.Stage.Sound:Play("light", { count = math.ceil(left), volume = 0.25, at = thing.at })
				end
			end
		end, { name = "Loans", hz = 2 })
	end)
	local Hud = ctx:Get("Hud")
	if Hud then
		Hud:Put("ladder", function(info)
			return Hud.Kit.Ladder({
				Line = shows("Line", ladder.line),
				Size = shows("Size", ladder.size),
				Dizzy = ladder.dizzy,
				Free = shows("Free", ladder.free),
				Wants = shows("Wants"),
				State = function(size)
					local from = ladder.lent()
					return from and from.State and from.State(size) or nil
				end,
				Centre = info and info.centre,
				Mirror = info and info.mirror,
				Tap = function(size)
					Big:Tap(size)
				end,
			})
		end)
	end
end

return Big
