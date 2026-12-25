--[[
	Plush, client: the cords one sees and takes, the leash while one has one, and the flight when one turns small on it. What is true comes from the
	server (global.Plush, session.Plush, Fact); my own cord moves in the same frame by the same rules (shared/Pull).

	  Cord     one band with its pompom          Rides    kick and washing machine          Wave     the giggle as a roll of quilt
	  Seek     hide and seek: her eyes and her look      Lining   the room under the quilt, and the open zip
	  Pals     the sheep of the tower, the bear, under the bed, the sock      Slope     she sits up, and the quilt is a slope

	API   Plush:Grab(id) / Plush:Let()           Plush:Has() -> id | nil          Plush:Tap() -> boolean      on a sledge
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Systems.Plush
local Bin = require(ReplicatedStorage.Packages.Bin)
local Config = require(Shared.Config)
local Giggle = require(Shared.Giggle)
local Pull = require(Shared.Pull)
local Cord = require(script.Cord)
local Pals = require(script.Pals)
local Rides = require(script.Rides)
local Swap = require(script.Swap)
local Lining = require(script.Lining)
local Mother = require(script.Mother)
local Seek = require(script.Seek)
local Rules = require(Shared.Slope)
local Slider = require(script.Slider)
local Quilt = require(script.Quilt)
local Slope = require(script.Slope)
local Wash = require(Shared.Wash)
local Wave = require(script.Wave)

local Plush = { Name = "Plush", Dependencies = { "Big", "Land", "Mount", "Hud" } }

local NEAR = 720 -- from the middle of the land: here one is in it
local SEEN = 230 -- a cord further away is not drawn
local LOOKS = 0.25 -- seconds between two looks at what is near
local LOST = 0.6 -- so long the server may say otherwise before I believe that my cord is gone
local PRESS = {
	[Enum.KeyCode.Space] = true,
	[Enum.KeyCode.E] = true,
	[Enum.KeyCode.ButtonA] = true,
	[Enum.KeyCode.ButtonY] = true,
}

local ctx: any
local drawn: { [string]: any } = {} -- [id] = Cord
local places: { [string]: Vector3 } = {}
local mine: any = nil -- { id, state (Pull), full }
local offer: any = nil -- { id, stop }
local ride: any = nil
local lent = 0 -- until then somebody else has her, and no ride begins
local duck: any = nil -- { id, body, at, own = the swaps that hide the land's }
local lies: { [string]: any } = {} -- [cord] = swaps
local dark = false
local inland = false -- was I here in the last frame
local away = 0 -- seconds since the last look from far away
local wave: any = nil
local seek: any = nil
local lining: any = nil
local pals: any = nil
local mother: any = nil
local slider: any = nil
local quilt: any = nil
local slope: any = nil
local last = 0 -- when the wave was looked at last
local wait = 0
local walking: boolean? = nil
local TUG = {
	id = "tug",
	x = Config.TUG.x,
	z = Config.TUG.z,
	steps = { { 99, 1 } },
	need = 12,
	give = 0,
}

local function ground(x: number, z: number): number
	return ctx:Get("Land"):Height(x, z)
end

local function hook(row: any): Vector3
	local at = places[row.id]
	if not at then
		local x, z = Config.at(row.x, row.z)
		at = Vector3.new(x, Config.height(row, ctx:Get("Land"):Floor(x, z)), z)
		places[row.id] = at
	end
	return at
end

local function force(size: number): number
	return Config.FORCE[size + 1]
end

local function mouth(user: number): Vector3?
	local seen = ctx:Get("Mount"):Seen(user)
	if not seen then
		return nil
	end
	local body = ctx:Get("Mount"):Body(user)
	local at = body and body:Local("head")
	return if at then at.Position else seen.at + Vector3.new(0, seen.tall * 0.6, 0)
end

local function leash(x: number?, z: number?, far: number?)
	ctx:Get("Mount"):Leash(if x then { x = x, z = z, far = far } else nil)
end

-- It is out of my mouth: the server knows already.
local function drop()
	mine, walking = nil, nil
	leash()
end

function Plush:Has(): string?
	return mine and mine.id or nil
end

-- On a sledge: a finger, just before a seam or not. false = I am on none.
function Plush:Tap(): boolean
	if not ride or ride.why ~= "sledge" then
		return false
	end
	local pressed = ctx:Now()
	if ride:Tap(pressed) then
		ctx.Stage.Sound:Play("squeak", { at = ctx:Get("Mount"):Place().Position })
		task.spawn(function()
			ctx.Net:Request("Hold", { at = pressed })
		end)
	end
	return true
end

function Plush:Let()
	if not mine then
		return
	end
	local cord = drawn[mine.id]
	if cord then
		cord:Snap()
		ctx.Stage.Sound:Play("whoosh", { at = cord:End(), pitch = 1.4 })
	end
	drop()
	task.spawn(function()
		ctx.Net:Request("Let")
	end)
end

function Plush:Grab(id: string)
	local row = if id == "tug" then TUG else Config.ById[id]
	local Mount = ctx:Get("Mount")
	if not row or mine or ride or Mount:Busy() then
		return
	end
	local size, at = Mount:Size(), Mount:Place().Position
	local state = Pull.new(row)
	local known = (ctx.Store:Get("global.Plush.cords") or {})[id]
	state.out = known and known.out or 0
	local took =
		Pull.grab(state, "me", force(size), at.X - Config.LAND.x, at.Z - Config.LAND.z, Config.WIDE[size + 1])
	ctx.Stage.Sound:Play(if took then "rustle" else "nope", { at = hook(row) })
	if took then
		mine = { id = id, state = state }
		ctx.Stage.Buzz("light")
	elseif drawn[id] then
		drawn[id]:Snap()
	end
	task.spawn(function()
		local ok, answer = ctx.Net:Request("Grab", { cord = id })
		if mine and mine.state == state then
			mine.sure = true
			if not ok or answer.slips then
				drop()
			end
		end
	end)
end

-- ─── Every frame: my cord ────────────────────────────────────────────────────────────

local function moving(): boolean
	local character = ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	return human ~= nil and human.MoveDirection.Magnitude > 0.2
end

local function rope()
	local tug = ctx.Store:Get("global.Plush.tug")
	mine.state.row = {
		id = "tug",
		x = Config.TUG.x + (tug and tug.rope or 0) * Config.TUG.way,
		z = Config.TUG.z,
		steps = TUG.steps,
		need = TUG.need,
		give = 0,
	}
	local now = moving()
	if now ~= walking then
		walking = now
		task.spawn(function()
			if not ctx.Net:Request("Lean", { walk = now }) then
				walking = nil -- said too fast: say it again
			end
		end)
	end
end

local function pull(dt: number, at: Vector3, size: number)
	local state = mine.state
	if mine.id == "tug" then
		rope()
	else
		-- Others may pull with me, then the server's cord is further out than mine.
		local known = (ctx.Store:Get("global.Plush.cords") or {})[mine.id]
		if known and known.out > state.out then
			state.out += (known.out - state.out) * math.min(1, dt * 8)
		end
	end
	Pull.put(state, "me", force(size), at.X - Config.LAND.x, at.Z - Config.LAND.z, Config.WIDE[size + 1])
	local before = state.out
	for _, news in Pull.step(state, dt) do
		if news.what == "full" then
			ctx.Stage.Buzz("medium")
		end
	end
	if math.floor(state.out * 8) > math.floor(before * 8) then
		ctx.Stage.Sound:Play("creak", { at = hook(state.row), pitch = 0.9 + state.out * 0.5 })
	end
	local x, z, far = Pull.leash(state, Config.WIDE[size + 1])
	local wx, wz = Config.at(x, z)
	leash(wx, wz, far)
	if math.sqrt((at.X - wx) ^ 2 + (at.Z - wz) ^ 2) > far + 10 then
		Plush:Let()
	end
end

local function sized(key: string, to: number?, from: number?)
	local Mount = ctx:Get("Mount")
	if not mine or key ~= Mount:Lead() then
		return
	end
	local size, was = to or 0, from or 0 -- nil is its natural size: a monster one rides is a kitten by nature
	local state = mine.state
	local up, along = Pull.fling(state.row, state.out, force(was), force(size), size)
	if up and along then
		local at, x, z = Mount:Place().Position, Config.at(Pull.hook(state))
		local way = Vector3.new(x - at.X, 0, z - at.Z)
		way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
		Plush:Let()
		Mount:Fling(up, way.X * along, way.Z * along)
		ctx.Stage.Sound:Play("bounce", { at = at, pitch = 1.5 })
		ctx.Stage.Fx:Burst("stars", at, { size = 1.5 })
	end
end

-- ─── What is near ────────────────────────────────────────────────────────────────────

local function offers(at: Vector3, size: number)
	local best, most = nil, math.huge
	if not mine and not ride and not ctx:Get("Mount"):Busy() and ctx:Get("Mount"):Lead() then
		local reach = Config.REACH[size + 1] + Config.WIDE[size + 1]
		for id, cord in drawn do
			local far = (cord:End() - at) * Vector3.new(1, 0, 1)
			if far.Magnitude < math.min(most, reach) and math.abs(cord:End().Y - at.Y) < 20 + reach then
				best, most = id, far.Magnitude
			end
		end
	elseif mine then
		best = mine.id
	end
	local what = best and (if mine then "let_" else "grab_") .. best
	if (offer and offer.what) == what then
		return
	end
	if offer then
		offer.stop()
		offer = nil
	end
	if best then
		local place = drawn[best] and drawn[best]:End() or at
		local letting = mine ~= nil
		offer = {
			what = what,
			stop = ctx:Get("Hud"):Offer("plush", {
				icon = if letting then "cross" else "hand",
				x = place.X,
				z = place.Z,
				y = place.Y,
				-- It goes along: with the zip one walks 150 studs, and letting go must not stay behind.
				at = function()
					if letting then
						return ctx:Get("Mount"):Place().Position
					end
					return drawn[best] and drawn[best]:End() or place
				end,
				up = 2,
				reach = 80,
				fn = function()
					if letting then
						Plush:Let()
					else
						Plush:Grab(best)
					end
				end,
			}),
		}
	end
end

-- Land has the cords of the footprint lying there as things; while mine hangs in the same place, one does not see them.
local LIES = {
	["plush/cord_thread"] = true,
	["plush/cord_lace"] = true,
	["plush/cord_ring"] = true,
	["plush/rope"] = true,
	["plush/rope_end"] = true,
}
local function hide(row: any)
	if string.sub(row.id, 1, 6) ~= "print_" then
		return
	end
	local list = lies[row.id]
	if not drawn[row.id] then
		for _, swap in list or {} do
			swap:Destroy()
		end
		lies[row.id] = nil
		return
	end
	if not list then
		list = Swap.near(ctx, LIES, row.x, row.z, 12)
		lies[row.id] = list
	end
	for _, swap in list do
		swap:Set(true)
	end
end

local function look(at: Vector3, size: number)
	for _, row in Config.Cords do
		local near = (hook(row) - at).Magnitude < SEEN
		if near and not drawn[row.id] then
			drawn[row.id] = Cord.new(ctx, row, hook(row))
		elseif not near and drawn[row.id] and not (mine and mine.id == row.id) then
			drawn[row.id]:Destroy()
			drawn[row.id] = nil
		end
		hide(row)
	end
	local rope = hook(TUG)
	if (rope - at).Magnitude < SEEN then
		drawn.tug = drawn.tug or Cord.new(ctx, TUG, rope)
	elseif drawn.tug and not mine then
		drawn.tug:Destroy()
		drawn.tug = nil
	end
	offers(at, size)
end

local function cords(dt: number)
	local known = ctx.Store:Get("global.Plush.cords") or {}
	local tug = ctx.Store:Get("global.Plush.tug")
	for id, cord in drawn do
		local own = mine and mine.id == id
		local out = if own then mine.state.out else known[id] and known[id].out or 0
		local held, tight = nil, 0
		if own then
			held = mouth(ctx.Player.UserId)
			local holder = mine.state.holders.me
			tight = if holder then Pull.taut(mine.state, holder) else 0
		elseif known[id] then
			for name in known[id].by do
				held = mouth(tonumber(string.sub(name, 2)) :: number)
				tight = 1
				if held then
					break
				end
			end
		end
		if id == "tug" and tug then
			cord.hook = hook(TUG) + Vector3.new(tug.rope * Config.TUG.way, 0, 0)
		end
		cord:Step(dt, out, held, tight)
	end
end

-- It waddles behind me on its string for the rest of the day.
local DUCK = { ["plush/duck"] = true, ["plush/string"] = true }
local function home()
	ctx.World.Kit:Drop(duck.body)
	for _, swap in duck.own do
		swap:Destroy()
	end
	duck = nil
end

local function follow(dt: number, at: Vector3, size: number)
	local id = ctx.Store:Get("session.Plush.duck") or nil
	if duck and duck.id ~= id then
		home()
	end
	if not id then
		return
	elseif not duck then
		duck = { id = id, at = hook(Config.ById[id]), t = 0 }
		-- The one of the land has got up: its place is empty until it is sent home.
		local row = Config.ById[id]
		duck.own = Swap.near(ctx, DUCK, row.x, row.z, 8)
		duck.body = ctx.World.Kit:Put("plush/duck", CFrame.new(duck.at), { scale = 0.35 })
	end
	for _, swap in duck.own do
		swap:Set(true)
	end
	local away = (at - duck.at) * Vector3.new(1, 0, 1)
	local gap = 5 + Config.WIDE[size + 1]
	duck.t += dt
	if away.Magnitude > 160 then
		duck.at = at - away.Unit * gap
	elseif away.Magnitude > gap then
		duck.at += away.Unit * (away.Magnitude - gap) * math.min(1, dt * 6)
	end
	local y = ground(duck.at.X, duck.at.Z)
	duck.at = Vector3.new(duck.at.X, y, duck.at.Z)
	if away.Magnitude > 0.1 then
		-- The front of a recipe is +z.
		local walks = away.Magnitude > gap + 0.3
		duck.body:PivotTo(
			CFrame.lookAlong(duck.at, -away.Unit)
				* CFrame.Angles(0, 0, if walks then math.sin(duck.t * 12) * 0.14 else 0)
		)
	end
end

local function fact(it: any)
	local own = it.user == ctx.Player.UserId
	local Stage = ctx.Stage
	if it.cord and Config.ById[it.cord] then
		local row = Config.ById[it.cord]
		local at = hook(row)
		if it.what == "full" then
			Stage.Sound:Play(if row.does == "ring" then "bell" else "pop", { at = at })
			Stage.Fx:Burst("sparkle", at, { size = 1.5 })
		elseif it.what == "slip" then
			if drawn[it.cord] then
				drawn[it.cord]:Snap()
			end
			Stage.Sound:Play("nope", { at = at })
		end
		if own and it.what == "slip" and mine and mine.id == it.cord then
			drop()
		end
	elseif it.what == "curl" then
		local spot = if it.under then Config.TOE.under else Config.TOE
		local x, z = Config.at(spot.x, spot.z)
		local at = Vector3.new(x, ground(x, z) + (if it.under then 64 else 4), z)
		Stage.Sound:Play("giggle", { at = at, pitch = 0.6 })
		Stage.Fx:Burst("hearts", at, { size = if it.under then 3 else 1.5 })
	elseif it.what == "kick" and own then
		if mine then
			Plush:Let()
		end
		if ride then
			ride:Destroy()
		end
		ride = Rides.kick(ctx, it.size, Vector3.new(it.at.x, it.at.y, it.at.z), ground)
	elseif it.what == "lift" or it.what == "hug" or it.what == "needle" then
		if it.what == "hug" then
			pals:Hug(true)
			task.delay(Config.HUG.seconds * Config.HUG.lifts, function()
				pals:Hug(false)
			end)
		elseif it.what == "needle" then
			pals:Knit(it.user)
		end
		if own then
			if ride then
				ride:Destroy()
			end
			ride = Rides[it.what](ctx, it.size, function(x, z)
				return ctx:Get("Land"):Floor(x, z)
			end)
		end
	elseif it.what == "out" then
		local x, z = Config.at(Config.WASH.out.x, Config.WASH.out.z)
		local at = Vector3.new(x, ground(x, z), z)
		Stage.Fx:Burst("bubbles", at, { size = 2 + it.held * 0.4 })
		Stage.Sound:Play("pop", { at = at })
		if own and it.held >= 5 then
			Stage.Sound:Play("cheer", { at = at })
		end
	elseif it.what == "sledged" then
		local seen = ctx:Get("Mount"):Seen(it.user)
		if seen and it.hops >= 4 then
			Stage.Fx:Burst("stars", seen.at + Vector3.new(0, seen.tall, 0), { size = 1 + it.hops * 0.3 })
			Stage.Sound:Play("cheer", { at = seen.at })
		end
	elseif it.what == "won" or it.what == "lost" then
		local at = hook(TUG)
		Stage.Sound:Play(if it.what == "won" then "cheer" else "splash", { at = at })
		Stage.Fx:Burst(if it.what == "won" then "stars" else "poof", at, { size = 3 })
		if mine and mine.id == "tug" then
			drop()
		end
	elseif it.what == "giggle" or it.what == "found" or it.what == "sought" then
		local seen = it.user and ctx:Get("Mount"):Seen(it.user)
		seek:Fact(it, own, seen and seen.at)
	elseif it.what == "glad" or it.what == "puzzled" or it.what == "hers" then
		mother:Fact(it, own)
	elseif it.what == "pocket" or it.what == "knot" then
		lining:Fact(it)
	elseif it.what == "chin" or it.what == "burst" then
		-- Up again: lint flies, and she has to giggle.
		local seen = ctx:Get("Mount"):Seen(it.user)
		if seen then
			Stage.Fx:Burst("feathers", seen.at, { size = 3 })
			Stage.Sound:Play(if it.what == "chin" then "sneeze" else "rip", { at = seen.at })
		end
	end
end

local function clear()
	if mine then
		Plush:Let()
	end
	if offer then
		offer.stop()
		offer = nil
	end
	for id, cord in drawn do
		cord:Destroy()
		drawn[id] = nil
	end
	for id, list in lies do
		for _, swap in list do
			swap:Destroy()
		end
		lies[id] = nil
	end
	wave:Destroy()
	seek:Destroy()
	lining:Destroy()
	pals:Destroy()
	mother:Destroy()
	slider:Destroy()
	quilt:Destroy()
	if dark then
		dark = false
		ctx:Get("Land"):Ask()
	end
end

-- The wave goes through under me: a small one is thrown up and taken along.
local function laugh(at: Vector3, size: number, now: number)
	local Land, Mount = ctx:Get("Land"), ctx:Get("Mount")
	local began = ctx.Store:Get("global.Plush.giggle") or 0
	wave:Step(began, now, at, function(x, z)
		return Land:Floor(x, z)
	end)
	local x, z = at.X - Config.LAND.x, at.Z - Config.LAND.z
	local up, along = Giggle.throws(began, last, now, x, z, size)
	last = now
	if
		up
		and along
		and not mine
		and not ride
		and not Mount:Busy()
		and math.abs(at.Y - Land:Floor(at.X, at.Z)) < 9
	then
		Mount:Fling(up, -along, 0)
		ctx.Stage.Sound:Play("bounce", { at = at })
	end
end

local function step(dt: number)
	local Mount = ctx:Get("Mount")
	local at = Mount:Place().Position
	local here = math.max(math.abs(at.X - Config.LAND.x), math.abs(at.Z - Config.LAND.z)) < NEAR
	if not here and not inland and not ride and not mine and not duck then
		-- Far away, and nothing of this land with her: four looks a second are enough.
		away += dt
		if away < 0.25 then
			return
		end
		dt = away
	end
	away = 0
	local size, now = Mount:Size(), ctx:Now()
	local wash, has = ctx.Store:Get("global.Plush.wash"), ctx.Store:Get("session.Plush.cord")
	if ride then
		-- It ends with the word of the server, as soon as it is flown to its end.
		ride.known = ride.known or has == ride.why
		if ride.gone then
			lent = now + 2
		end
		if not ride:Step(dt, now) or (ride.known and has ~= ride.why and ride:Flown()) then
			ride:Destroy()
			ride = nil
		end
	elseif now < lent then
		ride = nil -- she is in somebody else's hands just now: no new ride over it
	elseif has == "wash" and wash and Wash.phase(wash, now) ~= "over" then
		ride = Rides.wash(ctx, wash, size, ground)
	elseif has == "sledge" and ctx.Store:Get("global.Plush.sledges.u" .. ctx.Player.UserId) then
		ride = Rides.sledge(ctx, ctx.Store:Get("global.Plush.sledges.u" .. ctx.Player.UserId))
	elseif has == "nest" and ctx.Store:Get("global.Plush.mother") then
		if mine then
			Plush:Let()
		end
		ride = Rides.nest(ctx, size, ctx.Store:Get("global.Plush.mother"), mother)
	end
	if mine and mine.sure then
		-- The server let go (a duck that got up, somebody took me): then I am on no leash either.
		mine.lost = if has == mine.id then 0 else (mine.lost or 0) + dt
		if mine.lost > LOST then
			drop()
		end
	end
	follow(dt, at, size)
	local round = ctx.Store:Get("global.Plush.seek") or nil
	-- From far one sees her sit up as well: it is the largest thing in the world. Her eyes go with her.
	local wide = math.max(math.abs(at.X - Config.LAND.x), math.abs(at.Z - Config.LAND.z)) < NEAR + 260
	seek:Step(dt, now, round, if here then { at = at, size = size, moving = moving() } else nil, wide)
	slope:Step(dt, now, round, ctx.Store:Get("global.Plush.sledges") or {}, wide)
	lining:Go(here and ctx.Store:Get("session.Plush.lining") == true)
	if not here then
		if inland then
			inland = false
			clear()
		end
		return
	end
	inland = true
	laugh(at, size, now)
	if mine then
		pull(dt, at, size)
	end
	wait -= dt
	if wait <= 0 then
		wait = LOOKS
		look(at, size)
		local night = (ctx.Store:Get("global.Plush.night") or 0) > now
		if night ~= dark then
			dark = night
			ctx:Get("Land"):Ask(if night then 0 else nil)
		end
	end
	cords(dt)
	mother:Step(now, at)
	local zip = ctx.Store:Get("global.Plush.cords.zip")
	local own = mine ~= nil and mine.id == "zip"
	local out = if own then mine.state.out elseif zip then zip.out else 0
	slider:Step(dt, out, own or (zip ~= nil and next(zip.by) ~= nil))
	quilt:Step(dt, out, own, size)
	lining:Slit(out, now)
	lining:Step(dt, now, at, drawn)
	local dip = ctx.Store:Get("session.Mount.dip")
	local rider = ctx.Store:Get("global.Mount.riders.u" .. ctx.Player.UserId)
	pals:Step(dt, now, {
		at = at,
		size = size,
		stuff = dip and dip.stuff or rider and rider.stuff,
		busy = Mount:Busy() ~= nil or mine ~= nil,
	})
end

function Plush.Init(context)
	ctx = context
	mine, offer, ride, duck, walking, dark, wait = nil, nil, nil, nil, nil, false, 0
	inland, away = false, 0
	lent = 0
	table.clear(drawn)
	table.clear(places)
	wave, last = Wave.new(ctx), 0
	lining, pals, mother = Lining.new(ctx), Pals.new(ctx), Mother.new(ctx)
	slider = Slider.new(ctx)
	quilt = Quilt.new(ctx)
	seek = Seek.new(ctx, function(x, z)
		return ctx:Get("Land"):Floor(x, z)
	end)
	ctx:Get("Land"):RegisterTop("giggle", function(x, z)
		local began, now = ctx.Store:Get("global.Plush.giggle") or 0, ctx:Now()
		if now - began > Config.GIGGLE.seconds then
			return nil
		end
		local up = Giggle.lift(began, now, x - Config.LAND.x, z - Config.LAND.z)
		return if up > 0.05 then ctx:Get("Land"):Floor(x, z) + up else nil
	end, Config.LAND.x + 25, Config.LAND.z, 760)
	slope = Slope.new(ctx, seek)
	ctx:Get("Land"):RegisterTop("slope", function(x, z)
		local up = Rules.up(ctx.Store:Get("global.Plush.seek") or nil, ctx:Now())
		return Rules.over(up, x, z, ctx:Get("Land"))
	end, Config.LAND.x + 176, Config.LAND.z, 640)
	ctx.Net:On("Fact", fact)
	ctx.Cue:Subscribe("Big.Sized", sized)
	local bin = Bin.new()
	bin:Add(UserInputService.InputBegan:Connect(function(input, taken)
		local press = input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or PRESS[input.KeyCode]
		if not taken and press and Plush:Tap() then
			return
		elseif not taken and press and ride and ride.why == "wash" then
			local pressed = ctx:Now()
			task.spawn(function()
				local ok, answer = ctx.Net:Request("Hold", { at = pressed })
				if ok then
					local at = ctx:Get("Mount"):Place().Position
					ctx.Stage.Sound:Play(if answer.good then "squeak" else "wobble", { at = at })
					if answer.good then
						ctx.Stage.Fx:Burst("hearts", at, { size = 1 })
					end
				end
			end)
		end
	end))
	ctx.Bin:Add(function()
		bin:Destroy()
		if ride then
			ride:Destroy()
			ride = nil
		end
		if duck then
			home()
		end
		clear()
		slope:Destroy()
	end)
end

function Plush.Start()
	ctx.Store:WhenReady(function()
		ctx:OnStep(step, { name = "Plush" })
	end)
end

return Plush
