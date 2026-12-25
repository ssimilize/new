--[[
	Nests, client: eggs one carries, warms, and opens where one likes the land. What the player sees: README.md.

	Hears     Net   Liked, Dewed, Dyed, Sat, Born        Store   profile.Nests, session.Nests { stray, place }, global.Nests.backs
	Cues      Hatched (born)                { id, line, stuff, coat }: it is out, in this frame
	Asks      Mount, Hero (Me.luau), Land (Height), Friends (Team, Get, Body), Hud (Offer, Quiet), Bag (state)

	API
	  Nests:Eggs() -> { [string]: any }      what the server says
	  Nests:Back() -> egg | nil              the one on my back (World/Egg)
	  Nests:Open(id)                         starts the show, if it is ready here
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Nests.Config)
local Rules = require(ReplicatedStorage.Systems.Nests.Rules)

local World = script.World
local Back = require(World.Back)
local Hatch = require(World.Hatch)
local Me = require(World.Me)
local Nest = require(World.Nest)
local Tail = require(World.Tail)

type Any = any

local Nests = { Name = "Nests" }

local ctx: Any
local save: Any = nil
local backs: { [string]: Any } = {} -- [u<id>] = Back, mine too
local nest: Any = nil
local tail: Any = nil -- the one that hops after me, or a stray that would like to
local hatch: Any = nil
local shows: { Any } = {}
local flights: { Any } = {} -- eggs on their way home
local offer: Any = nil -- "open it here", wherever I am
local knock = 2 -- seconds until the next one
local calls = 0 -- how often the warm egg on my back has called
local FLAT = Vector3.new(1, 0, 1)
local OTHERS = 6 -- so many eggs of others are drawn, the nearest

function Nests:Eggs(): { [string]: Any }
	return save and save.eggs or {}
end

function Nests:Back(): Any
	local back = backs["u" .. ctx.Player.UserId]
	return back and back.Egg
end

-- ─── What the server says ────────────────────────────────────────────────────────────

local function flyHome(egg: Any, from: CFrame, k: number)
	table.insert(flights, { egg = egg, from = from, k = k, time = 0 })
	ctx.Stage.Sound:Play("jump", { at = egg.Host, pitch = 1.4 })
end

local function show(user: string, row: Any)
	local back = backs[user]
	if back and (not row or back.Id ~= row.id or back.Line ~= row.line) then
		backs[user] = nil
		if user == "u" .. ctx.Player.UserId and not hatch then
			flyHome(back:Away())
		else
			back:Destroy()
		end
		back = nil
	end
	if row and not back then
		back = Back.new(ctx, row.user, row)
		back.Id = row.id
		backs[user] = back
	elseif row then
		back:Show(row)
	end
end

-- Mine comes from my own save: it knows more than others see.
local function mine()
	local id = save and save.carry
	local egg = id and save.eggs[id]
	if hatch and not hatch.Over and hatch.Id == id then
		return
	end
	local row
	if egg then
		local land, share = Rules.leading(egg)
		row = {
			id = id,
			user = ctx.Player.UserId,
			line = egg.line,
			coat = egg.coat,
			land = land or false,
			stage = Rules.stage(share),
			cap = egg.cap,
		}
	end
	show("u" .. ctx.Player.UserId, row)
	local back = backs["u" .. ctx.Player.UserId]
	if back and egg then
		back:Wish(
			if egg.wish
				then egg.wish.kind
				elseif egg.granted > 0 and egg.granted < Config.WISH.most then "ask"
				else false,
			egg.wish and egg.wish.coat
		)
	end
end

local function others()
	local feet = Me.feet(ctx)
	local here = if feet then feet.Position else Vector3.zero
	local list = {}
	for key, row in ctx.Store:Get("global.Nests.backs") or {} do
		if row.user ~= ctx.Player.UserId then
			local at = Me.feet(ctx, row.user)
			if at and (at.Position - here).Magnitude < (if row.sky then 500 else 150) then
				table.insert(list, { key = key, row = row, away = (at.Position - here).Magnitude })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.away < b.away
	end)
	local seen = { ["u" .. ctx.Player.UserId] = true }
	for index = 1, math.min(#list, OTHERS) do
		seen[list[index].key] = true
		show(list[index].key, list[index].row)
	end
	for key in table.clone(backs) do
		if not seen[key] then
			show(key, nil)
		end
	end
end

local function hopping()
	local id = save and save.tail
	local egg = id and save.eggs[id]
	local stray = not egg and ctx.Store:Get("session.Nests.stray")
	local key = if egg then id elseif stray then "stray" else nil
	if hatch and not hatch.Over and hatch.Id == key then
		return
	end
	if tail and tail.Id ~= key then
		if tail.Id == "stray" and egg then
			-- The same egg, it only has a name now.
			tail.Id = id
			tail:Stand(false)
			tail:Sat(true)
		else
			tail:Destroy()
			tail = nil
		end
	end
	if key and not tail then
		local at = stray and Vector3.new(stray.x, Me.floor(ctx, stray.x, stray.z), stray.z)
		tail = Tail.new(ctx, egg or stray, at or nil)
		tail.Id = key
		tail:Stand(stray ~= false and stray ~= nil)
	end
	if tail and egg then
		tail:Sits(egg.sits or 0)
		tail.Egg:Cap(egg.cap)
		tail:Wish(egg.wish)
	end
end

-- ─── What I do ───────────────────────────────────────────────────────────────────────

local function ask(action: string, args: Any): Any
	local ok, answer = ctx.Net:Request(action, args)
	if not ok and type(answer) == "string" then
		ctx.UI.Toast(answer)
	end
	return if ok then answer else nil
end

-- The best two for an egg: whom I ride first, she gives the family.
local function pair(): { string }?
	local Friends = ctx:Get("Friends")
	local team = Friends and Friends:Team() or {}
	local bigEnough = (ctx:Get("Big") and ctx:Get("Big"):Pool() or 0) >= Config.LIGHTS
	local place = ctx.Store:Get("session.Nests.place")
	if not bigEnough or not place or Rules.lying(save) >= place.count then
		return nil -- a full nest lays none
	end
	for index, a in team do
		for other = index + 1, #team do
			local one, two = Friends:Get(a), Friends:Get(team[other])
			local first, second = one, two
			if team[other] < a then
				first, second = two, one
			end
			if
				one
				and two
				and Rules.shared(one, two) >= Config.SHARED
				and Rules.news(first, second, save.lived[Rules.pair(a, team[other])])
			then
				return { a, team[other] }
			end
		end
	end
	return nil
end

local function body(id: string): Any
	local key = string.format("m_%d_%s", ctx.Player.UserId, string.sub(id, 2))
	local Mount, Friends = ctx:Get("Mount"), ctx:Get("Friends")
	if Mount and Mount:Lead() == key then
		return Mount:Body()
	end
	return Friends and Friends:Body(key)
end

local function lay(a: string, b: string, index: number)
	local answer = ask("Lay", { a = a, b = b })
	if not answer then
		return
	end
	for _, id in { a, b } do
		local critter = body(id)
		if critter and not critter.gone then
			critter:Do("cheer")
			ctx.Stage.Fx:Burst("hearts", critter:Anchor("head"), { size = 0.9 })
		end
	end
	nest:Laid(answer.egg)
	local site = nest:_site()
	if site then
		local x, z = Nest.place(site, index)
		local at = Vector3.new(x, Me.floor(ctx, x, z) + 4, z)
		ctx.Stage.Fx:Burst("feathers", at, { size = 1.8 })
		ctx.Stage.Fx:Burst("hearts", at, { size = 1 })
		ctx.Stage.Sound:Play("flap", { at = at })
	end
end

local function openAt(): Vector3
	local feet = Me.feet(ctx) or CFrame.new()
	local ahead = 6.5 + Me.studs(ctx) * 0.7
	return (feet * CFrame.new(0, 0, -ahead)).Position
end

function Nests:Open(id: string)
	local egg = save and save.eggs[id]
	local feet = Me.feet(ctx)
	if not egg or not feet or (hatch and not hatch.Over) then
		return
	end
	local stuff = Rules.ready(egg, Me.land(feet.Position), ctx:Now())
	if not stuff then
		return
	end
	local thing, from, k, at
	local own = "u" .. ctx.Player.UserId
	if id == save.carry and backs[own] then
		thing, from, k = backs[own]:Away()
		backs[own] = nil
		at = openAt()
	elseif id == save.tail and tail then
		thing, from, k = tail:Away()
		tail = nil
		at = from.Position
	else
		thing, from, k = nest:Egg(id)
		at = openAt()
	end
	if not thing then
		return
	end
	if offer then
		offer.stop()
		offer = nil
	end
	if hatch then
		hatch:Destroy()
	end
	hatch = Hatch.new(ctx, {
		egg = thing,
		from = from,
		k = k,
		stuff = stuff,
		line = egg.line,
		coat = egg.coat,
		at = at,
		open = function()
			return ask("Open", { egg = id })
		end,
		over = function()
			mine()
			hopping()
			nest:Show(save)
		end,
	})
	hatch.Id = id
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- It is ready where I stand: the one prompt, and a tap on the egg itself.
local function offers(feet: CFrame?)
	local want
	if save and feet and not (hatch and not hatch.Over) then
		local land = Me.land(feet.Position)
		for _, id in { save.carry, save.tail } do
			local egg = id and save.eggs[id]
			if egg and Rules.ready(egg, land, ctx:Now()) then
				want = {
					sign = id,
					icon = "heart",
					fn = function()
						Nests:Open(id)
					end,
				}
				break
			end
		end
		if not want and tail and tail.Id == "stray" and ((tail.At - feet.Position) * FLAT).Magnitude < 16 then
			want = {
				sign = "stray",
				icon = "hand",
				fn = function()
					ask("Adopt", nil)
				end,
			}
		end
	end
	if offer and (not want or want.sign ~= offer.sign) then
		offer.stop()
		offer = nil
	end
	if want and not offer then
		local Hud = ctx:Get("Hud")
		-- It comes along with me: the thread of the prompt ends at the egg itself.
		local stop = Hud
			and Hud:Offer("nests_here", {
				icon = want.icon,
				x = 0,
				z = 0,
				at = function()
					local egg = if want.sign == (save and save.carry) then Nests:Back() else tail and tail.Egg
					return egg and egg.Host.Position
				end,
				reach = 40,
				order = 29, -- below another player (31)
				fn = want.fn,
			})
		offer = { sign = want.sign, fn = want.fn, stop = stop or function() end }
	end
end

-- A tap on an egg that is with me: it opens when it is ready, else it is stroked.
local function tapped(egg: Any)
	local stray = tail ~= nil and tail.Id == "stray" and egg == tail.Egg
	if offer and (stray == (offer.sign == "stray")) and (stray or egg._ready) then
		offer.fn()
	else
		egg:Touch(workspace.CurrentCamera.CFrame.Position)
		local mineOne = save and save.carry and save.eggs[save.carry]
		if mineOne and egg == Nests:Back() and not egg._ready then
			if mineOne.wish then
				backs["u" .. ctx.Player.UserId]:Tell()
			else
				ask("Stroke", nil)
			end
		end
	end
end

local function touchable(name: string, get: () -> Any)
	ctx.UI.Touch({
		At = function()
			local egg = get()
			return egg and egg.Host.Position
		end,
		On = function()
			return get() ~= nil
		end,
		Size = 2,
		Far = 60,
		Near = 0,
		Name = name,
		Do = function()
			local egg = get()
			if egg then
				tapped(egg)
			end
		end,
	})
end

-- Hot and cold: the nearer the place it likes, the faster it knocks, and it leans to there.
local function hear(feet: CFrame, dt: number)
	local egg = save and save.carry and save.eggs[save.carry]
	local back = Nests:Back()
	if not egg or not back then
		return
	end
	local land = Me.land(feet.Position)
	local ready = Rules.ready(egg, land, ctx:Now()) ~= nil
	back:Ready(ready)
	if ready and calls == 0 then
		knock = math.min(knock, Config.CALLS.first) -- it has just become warm, or I have come into its land
		calls = 1
	elseif not ready then
		calls = 0
	end
	local like = egg.wish and egg.wish.land == land and egg.wish.at
	local way = like and not ready and Vector3.new(like.x - feet.X, 0, like.z - feet.Z)
	local every = way and Rules.knocks(way.Magnitude)
	back:Gaze(if every then feet.Position + way + Vector3.new(0, 4, 0) else nil)
	knock -= dt
	if every then
		knock = math.min(knock, every)
	end
	if knock > 0 then
		return
	end
	if every then
		knock = every
		back:Knock(way, 1 - every / 6.5)
	elseif ready then
		local often, pause = Rules.calls(calls)
		calls += 1
		knock = pause
		back:Call(often)
	else
		knock = 2
	end
end

local function home(dt: number)
	for index = #flights, 1, -1 do
		local one = flights[index]
		one.time += dt
		local u = one.time / 0.8
		local up = Vector3.new(0, 16 * u * u + 3 * math.sin(u * math.pi), 0)
		one.egg:Step(dt)
		one.egg:Place((one.from + up) * CFrame.Angles(0, u * 9, 0), one.k * (1 - 0.6 * u))
		if u >= 1 then
			ctx.Stage.Fx:Burst("poof", one.egg.Host.Position, { size = 0.5 })
			one.egg:Destroy()
			table.remove(flights, index)
		end
	end
end

local look = 0
local function step(dt: number)
	local feet = Me.feet(ctx)
	look -= dt
	if look <= 0 then
		look = 0.5
		others()
		offers(feet)
	end
	for _, back in backs do
		back:Step(dt)
	end
	if feet and not (hatch and not hatch.Over) then
		hear(feet, dt)
	end
	if tail then
		tail:Step(dt)
		local egg = save.tail and save.eggs[save.tail]
		tail.Egg:Ready(
			egg ~= nil
				and egg ~= false
				and feet ~= nil
				and Rules.ready(egg, Me.land(feet.Position), ctx:Now()) ~= nil
		)
	end
	nest:Step(dt)
	home(dt)
	if hatch and not hatch:Step(dt) then
		hatch:Destroy()
		hatch = nil
	end
	for index = #shows, 1, -1 do
		if not shows[index]:Step(dt) then
			shows[index]:Destroy()
			table.remove(shows, index)
		end
	end
end

-- ─── The kernel ──────────────────────────────────────────────────────────────────────

function Nests.Init(context)
	ctx = context
	nest = Nest.new(ctx, {
		hatching = function()
			return hatch and not hatch.Over and hatch.Id or nil
		end,
		open = function(id)
			Nests:Open(id)
		end,
		carry = function(id)
			if ask("Carry", { egg = id }) and id ~= "none" then
				ctx.Stage.Sound:Play("pick", {})
			end
		end,
		bed = function(id, stuff)
			if ask("Bed", { egg = id, stuff = stuff }) then
				ctx.Stage.Sound:Play("rustle", {})
			end
		end,
		lay = lay,
		pair = pair,
		pour = function(id, coat)
			if ask("Pour", { egg = id, coat = coat }) then
				ctx.Stage.Sound:Play("pour", {})
			end
		end,
	})
	ctx.Net:On("Dewed", function()
		local egg = Nests:Back()
		if egg then
			egg:Hop(0.7)
			ctx.Stage.Sound:Play("splash", { at = egg.Host, pitch = 1.4 })
			ctx.Stage.Fx:Burst("splash", egg.Host, { size = 0.7 })
		end
	end)
	ctx.Net:On("Liked", function(liked)
		local egg = Nests:Back()
		if egg then
			-- That was it.
			egg:Hop(1.2)
			ctx.Stage.Sound:Play("giggle", { at = egg.Host, pitch = 1.3 })
			ctx.Stage.Sound:Play("heart", { at = egg.Host })
			ctx.Stage.Fx:Burst("hearts", egg.Host, { size = 1 })
			ctx.Stage.Fx:Burst(
				"ring",
				Vector3.new(liked.x, Me.floor(ctx, liked.x, liked.z) + 0.5, liked.z),
				{ size = 2 }
			)
			ctx.Stage.Buzz("light")
		end
		knock = 3
	end)
	ctx.Net:On("Sat", function(sat)
		if tail and tail.Id == sat.egg then
			tail:Sat(sat.well)
		end
	end)
	ctx.Cue:Subscribe("Home.Tells", function(tell)
		if tell.name == "nests" then
			nest:Rock()
		end
	end)
	ctx.Net:On("Born", function(born)
		if born.user ~= ctx.Player.UserId then
			table.insert(shows, Hatch.show(ctx, born))
		end
	end)
end

function Nests.Start()
	ctx.Store:WhenReady(function()
		ctx.Store:Watch("profile.Nests", function(now)
			save = now
			if now then
				mine()
				hopping()
				nest:Show(now)
			end
		end)
		ctx.Store:Watch("session.Nests.stray", hopping)
		touchable("NestBack", function()
			return Nests:Back()
		end)
		touchable("NestTail", function()
			return tail and tail.Egg
		end)
		ctx:OnStep(step, { name = "Nests" })
	end)
end

return Nests
