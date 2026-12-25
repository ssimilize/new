--[[
	Folk, client: people with teams. They walk their roads, see me coming, and want to play; a sack I have won waits to be opened.

	Also here: Baron Most beside what he has done (World/Baron), a Muchling's den, the camp fires, the lanterns of the cups on each square, the one prompt over another player
	(World/Beside), and the blanket on which two friends swap.

	Hears     Net   Met, Swapped, Patch      Store   profile.Folk, session.Folk { swap, asked, fire }, global.Folk { out, cups, camps, belts }
	Asks      Ring (Fight, Show), Hud (Offer, Quiet), Land (Height, Spots), Mount, Hero

	API
	  Folk:Near() -> who | nil            the one I could talk to now
	  Folk:Where(who) -> x, z | nil       where one of them is now, also far away (map, marks)
	  Folk:Belt(user) -> n                patches one sees on her belt now (World/Belt)
	  Folk:Body(parent, look) -> body     a body of the folk for somebody else's play (World/Body); look = id of shared/Looks, or a
	                                       row of that shape with recipes of its own (the tailors of hero_studio)
	  Folk:Thing(name, parent, options?) -> thing      something of the Kit that moves every frame (World/Thing)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cast = require(ReplicatedStorage.Systems.Folk.Cast)
local Config = require(ReplicatedStorage.Systems.Folk.Config)
local Looks = require(ReplicatedStorage.Systems.Folk.Looks)
local Rules = require(ReplicatedStorage.Systems.Folk.Rules)
local Turns = require(ReplicatedStorage.Systems.Folk.Turns)
local Spots = require(ReplicatedStorage.Systems.Land.Spots)
local BigRules = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)

local Banner = require(script.World.Banner)
local Baron = require(script.World.Baron)
local Belt = require(script.World.Belt)
local Beside = require(script.World.Beside)
local Blanket = require(script.World.Blanket)
local Body = require(script.World.Body)
local Den = require(script.World.Den)
local Fire = require(script.World.Fire)
local Lanterns = require(script.World.Lanterns)
local Me = require(script.World.Me)
local Person = require(script.World.Person)
local Sack = require(script.World.Sack)
local Thing = require(script.World.Thing)

type Any = any

local Folk = { Name = "Folk" }

local ctx: Any
local people: { [string]: Any } = {}
local spots: { [string]: any } = {}
local save: Any = nil
local sack: Any = nil
local marked: string?, unmark: (() -> ())? = nil, nil -- where the glass says the sack waits
local near: string? = nil
local look = 0
local ring: Any = nil -- the lanterns near me
local dens: { [string]: Any } = {}
local fires: { [string]: Any } = {} -- [land]
local barons: { [string]: Any } = {} -- [land]
local blanket: Any = nil
local beside: Any = nil -- another player near me, and what we can do together
local belts: Any = nil
local banners: { [string]: Any } = {} -- [champion]
local said: { [string]: { [string]: boolean } } = {} -- [champion] = words he has said to me this visit
local kissed: { [string]: number } = {} -- [land] = the game day on which the first at its fire has touched my nose
local rises: Any = nil -- { key, till }: the light that was missing is on its way to this one of mine
local offers: { [string]: Any } = {} -- { icon, stop }
local jars: { Any } = {} -- on their way from somebody to me

local FLAT = Vector3.new(1, 0, 1)
local COME, GO = 300, 360 -- studs: so near they are there
local TALK = 24

local function campOf(who: string): string?
	return string.match(who, "^camp_(.+)$")
end

local function row(who: string): Any
	return Cast.Muchlings[who] or Cast.Champions[who]
end

function Folk:Belt(user: number): number
	return belts:Of(user)
end

function Folk:Near(): string?
	return near
end

function Folk:Body(parent: Instance, look: any): Any
	return Body.new(ctx, parent, if type(look) == "table" then look else Looks[look])
end

function Folk:Thing(name: string, parent: Instance, options: Any?): Any
	return Thing.new(ctx.World.Kit, name, parent, options)
end

function Folk:Where(who: string): (number?, number?, number?, number?)
	local held = ctx.Store:Get("global.Folk.out." .. who)
	if held then
		return held.x, held.z, 0, 0
	end
	local land = campOf(who)
	if land then
		local camp = ctx.Store:Get("global.Folk.camps." .. land)
		if camp then
			return camp.x, camp.z, 0, 0
		end
		return nil, nil, nil, nil
	end
	local one = Cast.Muchlings[who]
	if one then
		local x, z, dx, dz = Rules.walk(Rules.road(one.land, who), ctx:Now())
		return x, z, dx, dz
	end
	local at = spots[who]
	if at then
		return at.x, at.z, 0, 0
	end
	return nil, nil, nil, nil
end

local function ask(action: string, args: Any): Any
	local ok, answer = ctx.Net:Request(action, args)
	if not ok and type(answer) == "string" then
		ctx.UI.Toast(answer)
	end
	return if ok then answer else nil
end

-- ─── What I can do ───────────────────────────────────────────────────────────────────

local function offer(id: string, what: Any?)
	local was = offers[id]
	if was and (not what or what.icon ~= was.icon) then -- another picture is another thing one can do: the button is made anew
		was.stop()
		offers[id], was = nil, nil
	end
	if what and not was then
		local Hud = ctx:Get("Hud")
		local stops = {
			ctx.UI.Touch({ At = what.at, Size = what.size, Far = 90, Near = 0, Name = id, Do = what.fn }),
		}
		if Hud then
			table.insert(
				stops,
				Hud:Offer(id, {
					icon = what.icon,
					art = what.art,
					x = 0,
					z = 0,
					at = what.at,
					reach = TALK,
					order = what.order,
					fn = what.fn,
				})
			)
		end
		offers[id] = {
			icon = what.icon,
			stop = function()
				for _, stop in stops do
					stop()
				end
			end,
		}
	end
end

local function greet(who: string)
	local person = people[who]
	if person then
		person:Greeted()
	end
	ask("Greet", { who = who })
end

-- A champion sees me come again. Each of his words once a visit, the most surprising first; when all are said he only waves.
local function remembers(who: string): string?
	local one = Cast.Champions[who]
	if not one or not save then
		return nil
	end
	local Mount, Hud = ctx:Get("Mount"), ctx:Get("Hud")
	local lead = Hud and Hud:Lead()
	local met = save.met[who]
	local words = Rules.back(one, {
		size = if Mount and Mount:Lead() then Mount:Size() else 0,
		line = lead and lead.line,
		wins = save.beaten[who],
		losses = met and met.losses,
	})
	said[who] = said[who] or {}
	for _, word in words do
		if not said[who][word] then
			said[who][word] = true
			return one.back[word]
		end
	end
	return nil
end

-- Has he a sack for me today?
local function loaded(who: string): boolean
	if not Cast.Muchlings[who] or not save then
		return false
	end
	local met = save.met[who]
	return not save.sack and not (met and met.day == Rules.day(ctx:Now()))
end

-- The square of this land, and who plays there.
local function cupAt(land: string): any
	for _, row in ctx.Store:Get("global.Folk.cups") or {} do
		if row.land == land then
			return row
		end
	end
	return nil
end

-- Before the day of the cups there are lanterns on the square, and no bowl one could touch.
local function dated(lights: number): boolean
	return save ~= nil and Rules.cup(lights, ctx:Now(), save, 0) ~= "date"
end

local function places(feet: Vector3)
	local land = Me.land(feet)
	local spot = land and Rules.square(land, Spots.of(land, "square"))
	local far = if spot then math.sqrt((spot.x - feet.X) ^ 2 + (spot.z - feet.Z) ^ 2) else math.huge
	if ring and (ring.Land ~= land or far > GO) then
		ring:Destroy()
		ring = nil
	elseif spot and not ring and far < COME then
		ring = Lanterns.new(ctx, land :: string, spot.x, spot.z)
	end
	local row = ring and cupAt(ring.Land)
	local turn = Turns.now(ctx:Now())
	if ring then
		ring:Turn(if row then row.law or nil else turn, far < 40)
		ring:Row(row)
	end
	for _, person in people do
		person:Turn(turn)
	end
	local mine = row and row.who["u" .. ctx.Player.UserId]
	for _, lights in { 3, 8 } do
		local can = ring
			and far < 40
			and dated(lights)
			and (not row or row.phase == "gather" and row.cup == lights)
		offer("cup_" .. lights, can and {
			icon = if mine then "cross" else "trophy",
			size = 5,
			order = 24,
			at = function()
				return ring and ring:Bowl(lights)
			end,
			fn = function()
				if ring then
					ring:Press(lights)
					ask("Cup", { cup = lights })
				end
			end,
		} or nil)
	end

	for who, one in Cast.Muchlings do
		local x, z = Den.at(one)
		local away = math.sqrt((x - feet.X) ^ 2 + (z - feet.Z) ^ 2)
		if dens[who] and away > GO then
			dens[who]:Destroy()
			dens[who] = nil
		elseif not dens[who] and away < COME then
			dens[who] = Den.new(ctx, one)
		end
		if dens[who] and save then
			dens[who]:Opened(save.opened)
		end
	end
end

-- Baron Most beside what he has done, after she has met him on the first ride. What is put right is put right for me alone.
local function thieves(feet: Vector3)
	local Story = ctx:Get("Story")
	if not Story then
		return
	end
	for land in Cast.Barons do
		local x, z = Baron.at(land)
		local far = math.sqrt((x - feet.X) ^ 2 + (z - feet.Z) ^ 2)
		local baron = barons[land]
		if baron and far > GO then
			baron:Destroy()
			barons[land], baron = nil, nil
		elseif not baron and far < COME and Lands.open(land) and Story:Did("mama") then
			baron = Baron.new(ctx, land)
			barons[land] = baron
		end
		if baron then
			baron:Small(Story:Sewn(land, "baron"))
		end
	end
end

-- Has he something for her: the hearts he asks for are there, and he has not paid yet this week.
local function worth(who: string): boolean
	local one, Story = Cast.Champions[who], ctx:Get("Story")
	local met = save and save.met[who]
	return (not Story or Story:Hearts(one.land) >= one.hearts)
		and not (met and met.week == Calendar.week(ctx:Now()))
end

local function flags()
	for who in Cast.Champions do
		local person, banner = people[who], banners[who]
		if banner and not person then
			banner:Destroy()
			banners[who] = nil
		elseif person then
			if not banner then
				local at = spots[who]
				banner = Banner.new(ctx, at.x, at.z, Looks[who].flag)
				banners[who] = banner
			end
			banner:Up(worth(who))
			banner:Turn(Turns.now(ctx:Now()))
			banner:Hide(person._fight ~= nil)
		end
	end
end

-- One single light too few for the hill (NUMBERS 22.8): what I ride, else nil.
local function lacking(): string?
	local Big, Mount = ctx:Get("Big"), ctx:Get("Mount")
	local lead = Big and Big.Free and Mount and Mount.Lead and Mount:Lead()
	if not lead then
		return nil
	end
	local lack = BigRules.cost(3) - BigRules.cost(Big:Size(lead)) - Big:Free()
	return if lack == 1 then lead else nil
end

-- The nose has given it: up she goes, as soon as the light is in her hand.
local function rise()
	if not rises then
		return
	elseif rises.till < ctx:Now() then
		rises = nil
		return
	end
	local Big = ctx:Get("Big")
	if Big:Free() >= BigRules.cost(3) - BigRules.cost(Big:Size(rises.key)) then
		Big:Wish(rises.key, 3)
		rises = nil
	end
end

local function head(): Vector3?
	local feet = Me.feet(ctx)
	return feet and feet.Position + Vector3.new(0, Me.studs(ctx) * 0.7, 0)
end

-- The fires of today near me, and who sits there.
local function camping(feet: Vector3, busy: boolean)
	local Ring = ctx:Get("Ring")
	local fight = busy and Ring:Fight()
	local rows = ctx.Store:Get("global.Folk.camps") or {}
	for land, camp in rows do
		local far = math.sqrt((camp.x - feet.X) ^ 2 + (camp.z - feet.Z) ^ 2)
		local fire = fires[land]
		if fire and (far > GO or fire.Day ~= camp.day) then
			fire:Destroy()
			fires[land], fire = nil, nil
		end
		if not fire and far < COME then
			fire = Fire.new(ctx, camp)
			fires[land] = fire
		end
		if fire then
			local met = save and save.met["camp_" .. land]
			-- After a win the next ones sit there, for me alone.
			local mine = ctx.Store:Get("session.Folk.fire")
			local hers = mine and mine.land == land and mine or nil
			fire:Row(if hers then { coat = camp.coat, team = hers.team } else camp)
			fire:Count(if hers then hers.n else 0)
			fire:Jar(save ~= nil and not (met and met.day == camp.day))
			fire:Away(
				fight ~= false and fight ~= nil and fight.foe ~= nil and fight.foe.key == "f_camp_" .. land
			)
			local waits = not busy
				and far < Config.CAMP.REACH
				and kissed[land] ~= Rules.day(ctx:Now())
				and lacking() ~= nil
			fire:Reach(if waits then head else nil)
		end
		offer("camp_" .. land, fire and far < TALK and not busy and {
			icon = "paw",
			size = 7,
			order = 27,
			at = function()
				return fires[land] and fires[land]:At()
			end,
			fn = function()
				ask("Greet", { who = "camp_" .. land })
			end,
		} or nil)
	end
end

local function around(feet: Vector3)
	local best, away = nil, TALK
	local Ring = ctx:Get("Ring")
	local busy = Ring and Ring:Fight() ~= nil
	for _, list in { Cast.Muchlings, Cast.Champions } do
		for who in list do
			local x, z = Folk:Where(who)
			local person = people[who]
			local far = if x then math.sqrt((x - feet.X) ^ 2 + (z - feet.Z) ^ 2) else math.huge
			if not person and far < COME then
				person = Person.new(ctx, who, row(who))
				people[who] = person
				person:Knows(function()
					return remembers(who)
				end)
			elseif person and far > GO then
				person:Destroy()
				people[who] = nil
				person = nil
			end
			if person then
				person:Load(loaded(who))
				if far < away then
					best, away = who, far
				end
			end
		end
	end
	near = best
	for who in people do
		local can = not busy and who == best and not (sack and Cast.Muchlings[who])
		offer("folk_" .. who, can and {
			icon = "paw",
			size = 6,
			order = 28,
			at = function()
				local one = people[who]
				return one and one.Host.Position
			end,
			fn = function()
				greet(who)
			end,
		} or nil)
	end
	for id in table.clone(offers) do
		local who = string.match(id, "^folk_(.+)$")
		if who and not people[who] then
			offer(id, nil)
		end
	end
	places(feet)
	camping(feet, busy)
	rise()
	thieves(feet)
	flags()
	beside:Step(feet, busy or blanket:Open())
	local open = sack and not sack._freed and not busy and ((sack:At() - feet) * FLAT).Magnitude < TALK
	offer("sack", open and {
		icon = "bag",
		size = 6,
		order = 45,
		at = function()
			return sack and sack.Host.Position
		end,
		fn = function()
			if sack then
				sack:Pull()
			end
		end,
	} or nil)
end

-- ─── The sack ────────────────────────────────────────────────────────────────────────

local function show()
	local now = save and save.sack
	if now and not sack then
		sack = Sack.new(ctx, now, function()
			return ask("Untie", nil)
		end)
		look = 0 -- the paw is over it in this frame, not at the next look
	elseif now and not sack._freed then
		sack:Row(now)
	end
	-- At home it waits for ever, so the glass says where. Beside it the paw is enough.
	local Hud = ctx:Get("Hud")
	local place = if now and now.home and Hud then math.round(now.x) .. " " .. math.round(now.z) else nil
	if place ~= marked then
		if unmark then
			unmark()
		end
		marked = place
		unmark = if place then Hud:Mark("sack", { icon = "bag", x = now.x, z = now.z, order = 1 }) else nil
	end
	-- An empty one goes by itself, when its show is over.
end

-- A jar of weather, thrown to me: up, a turn, and into my arms.
local function toss(coat: string, from: Vector3)
	local thing = Thing.new(ctx.World.Kit, "nest/jar_" .. coat, workspace, {})
	table.insert(jars, { thing = thing, from = from + Vector3.new(0, 4, 0), time = 0 })
	ctx.Stage.Sound:Play("whoosh", { at = from })
end

local function flying(dt: number, feet: CFrame)
	for index = #jars, 1, -1 do
		local jar = jars[index]
		jar.time += dt
		local u = math.min(1, jar.time / 1.1)
		local at = jar.from:Lerp(feet.Position + Vector3.new(0, 2.4, 0), u)
			+ Vector3.new(0, 9 * math.sin(u * math.pi), 0)
		jar.thing:At(CFrame.new(at) * CFrame.Angles(u * 5, u * 7, 0), 1.3)
		if u >= 1 then
			ctx.Stage.Sound:Play("jar", { at = at })
			ctx.Stage.Fx:Burst("hearts", at, { size = 0.8 })
			ctx.Stage.Buzz("light")
			jar.thing:Destroy()
			table.remove(jars, index)
		end
	end
end

local function step(dt: number)
	local feet = Me.feet(ctx)
	if not feet then
		return
	end
	look -= dt
	if look <= 0 then
		look = 0.3
		around(feet.Position)
	end
	local Ring = ctx:Get("Ring")
	local fight = Ring and Ring:Fight()
	local whose = fight and fight.foe and string.match(fight.foe.key or "", "^f_(.+)$")
	for who, person in people do
		local x, z, dx, dz = Folk:Where(who)
		if x then
			person:Goal(x, z, dx, dz)
		end
		local mine = whose == who
		local show_ = mine and Ring:Show()
		person:Fight(if mine then fight else nil, show_ and show_.stand)
		person:Step(dt, feet.Position)
	end
	if ring then
		ring:Step(dt)
	end
	for _, den in dens do
		den:Step(dt)
	end
	for _, banner in banners do
		banner:Step(dt, feet.Position)
	end
	for _, fire in fires do
		fire:Step(dt, feet.Position)
	end
	for _, baron in barons do
		baron:Step(dt, feet.Position)
	end
	blanket:Step(dt)
	belts:Step(dt)
	flying(dt, feet)
	if sack and not sack:Step(dt) then
		sack:Destroy()
		sack = nil
		show()
	end
end

-- ─── The kernel ──────────────────────────────────────────────────────────────────────

function Folk.Init(context)
	ctx = context
	ctx.Net:On("Met", function(met)
		local person = people[met.who]
		if person then
			person:Won(met.won, met.draw, met.again)
			if said[met.who] then -- how it went is news again when she comes back
				said[met.who].beaten, said[met.who].lost = nil, nil
			end
		end
		if met.prize or met.owed then
			ctx.UI.Toast(row(met.who).title)
		end
		if met.owed then
			ctx.UI.Toast({ Text = "Your ranch is full. The prize waits for you.", Icon = "gift" })
		end
		local fire = fires[campOf(met.who) or ""]
		if fire then
			fire:Won(met.won)
		end
		if met.jar and (person or fire) then
			toss(met.jar, (person or fire):At())
		end
	end)
end

function Folk.Start()
	blanket = Blanket.new(ctx, ask)
	belts = Belt.new(ctx)
	beside = Beside.new(ctx, { offer = offer, ask = ask })
	ctx.Cue:Subscribe("Mount.Nosed", function(user, other, at)
		local land = type(other) == "string" and string.match(other, "^camp_(.+)$")
		local fire = land and fires[land]
		if fire then
			if user == ctx.Player.UserId then
				local key = kissed[land] ~= Rules.day(ctx:Now()) and lacking()
				rises = if key then { key = key, till = ctx:Now() + 3 } else rises
				kissed[land] = Rules.day(ctx:Now()) -- a pair is paid once a day of the land
				fire:Reach(nil)
			end
			fire:Nose(at)
		end
	end)
	ctx.Cue:Subscribe("Home.Tells", function(tell)
		if tell.name == "sack" and sack then
			sack:Hop()
		end
	end)
	ctx.Net:On("Patch", function(told)
		local feet = Me.feet(ctx)
		if feet then
			ctx.Stage.Sound:Play("fanfare", { at = feet.Position })
			ctx.Stage.Fx:Burst("confetti", feet.Position + Vector3.new(0, 4, 0), { size = 1.4 })
		end
		ctx.UI.Toast({ Text = "A new patch for your belt!", Icon = Turns.List[told.law].icon })
	end)
	ctx.Net:On("Owed", function()
		ctx.UI.Toast({ Text = "The prize has come after you!", Icon = "gift" })
	end)
	ctx.Net:On("Swapped", function(event)
		blanket:Swapped(event)
	end)
	for who, one in Cast.Champions do
		for _, spot in Spots.of(one.land, "champion") do
			if spot.id == who then
				spots[who] = { x = spot.x, z = spot.z }
			end
		end
	end
	ctx.Store:WhenReady(function()
		ctx.Store:Watch("profile.Folk", function(now)
			save = now
			if now then
				show()
			end
		end)
		ctx.Store:Watch("session.Folk.swap", function(row)
			blanket:Row(row)
		end)
		ctx.Store:Watch("session.Folk.asked", function(row)
			beside:Asked(row)
		end)
		ctx:OnStep(step, { name = "Folk" })
	end)
end

return Folk
