--[[
	Suction Night, client: the bell, the finger that pulls light, and the nearest ranch over which it is night just now (World/Show).

	  Night:Show() -> show | nil          the night in sight                 Night:Mine() -> boolean      am I in it?
	  Night:Ring(bell) -> boolean         0 the last one once more, 1 the next, 2 five further on
	  Night:Knock(user) -> boolean        at the bell of somebody else who is at home: may I help?
	  Night:Draw(from, to, size)  Night:Shrink(id)       as the finger does it
	Hears     global.Night.open, session.Night, profile.Night, News, Crowd, Dawn, Knocks, Answered, Calls
	Asks      Home: Yard Mine RegisterSizes Act     Hud: Offer Put Quiet     Mount: Place Size Eye     Big: Lights Glow Refuse Fingers     content/Opening
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Opening = require(ReplicatedStorage.Content.Opening)
local Live = require(ReplicatedStorage.Packages.Live)
local HomeRules = require(ReplicatedStorage.Systems.Home.Rules)
local Rules = require(ReplicatedStorage.Systems.Night.Rules)
local Shared = ReplicatedStorage.Systems.Night
local Config = require(Shared.Config)
local Crowd = require(Shared.Crowd)
local Field = require(Shared.Field)
local Eve = require(Shared.Eve)
local Glass = require(script.Glass)
local Pull = require(script.Pull)
local Bell = require(script.World.Bell)
local Early = require(script.World.Early)
local Show = require(script.World.Show)

local Night = { Name = "Night", Dependencies = { "Big", "Home", "Hud", "Mount", "Folk" } }

local V = Vector3.new
local LOOK = 0.4 -- seconds between two looks around
local REST = 0.7 -- seconds she stands still, and the picture rises
local BUMP = 0.35 -- seconds between two bumps
local SEES = 220 -- studs from which on the bell of my own ranch hangs there by day
local CALM = 3 -- seconds at home before somebody comes a day too early
local AGAIN = 2 -- seconds until a ranch that did not answer is asked again

local ctx: any
local show: any = nil
local pull: any
local bell: any -- the one that hangs there by day
local early: any = nil -- who comes a day too early
local came = false -- he has been there this night: once is enough
local calm = 0 -- so long she has been at home with free hands
local asking, look, still, bump, rise = 0, 0, 0, 0, nil :: any
local last: Vector3? = nil
local glass: { () -> () }? = nil
local hint: (() -> ())? = nil -- the finger of light that shows how one pulls
local pulled = false
local offers: { [string]: () -> () } = {}
local knocking: number? = nil -- at whose bell the offer stands
local live = {
	hand = Live.Value(0),
	wave = Live.Value(0),
	of = Live.Value(5),
	asks = Live.Value(false),
	waits = Live.Value(0),
	line = Live.Value(false),
} :: any

local function open(): any
	return ctx.Store:Get("global.Night.open") or {}
end

local function me(): Vector3?
	local Mount = ctx:Get("Mount")
	return Mount and Mount:Place().Position
end

function Night:Show(): any
	return show
end

function Night:Mine(): boolean
	local whose = ctx.Store:Get("session.Night.night")
	return show ~= nil and whose == show.user
end

-- ─── Asked ───────────────────────────────────────────────────────────────────────────

function Night:Ring(bell: number): boolean
	local ok, why = ctx.Net:Request("Ring", { bell = bell })
	if not ok then
		ctx.UI.Toast({ Text = why, Icon = "moon" })
		return false
	end
	ctx.Stage.Sound:Play("bell", {})
	look = 0
	return true
end

function Night:Knock(user: number): boolean
	local ok, why = ctx.Net:Request("Knock", { user = user })
	if not ok then
		ctx.UI.Toast({ Text = why, Icon = "moon" })
		return false
	end
	ctx.Stage.Sound:Play("bell", {})
	return true
end

-- Somebody stands at my bell.
local function knocks(got: any)
	local other: any = Players:GetPlayerByUserId(got.user)
	if not other then
		return
	end
	local Hud = ctx:Get("Hud")
	local later = ctx:Get("Home"):Placing() or (Hud.Hidden and Hud:Hidden(other)) or show ~= nil
	local yes = false
	if not later then
		yes = ctx.UI.Ask({
			Title = "Tonight, here, together?",
			Text = { "%s would like to help you defend your home.", other.DisplayName },
			Icon = "moon",
			Choices = {
				{ id = "yes", text = "Ring the bell", icon = "moon" },
				{ id = "no", text = "Not now" },
			},
		}) == "yes"
	end
	local ok, why = ctx.Net:Request("Answer", { user = got.user, yes = yes, later = later and true or nil })
	if ok and yes then
		ctx.Stage.Sound:Play("bell", {})
		look = 0
	elseif yes then
		ctx.UI.Toast({ Text = why, Icon = "moon" })
	end
end

function Night:Draw(from: string, to: string, size: number)
	local on = show
	if not on then
		return
	end
	task.spawn(function()
		local ok, got = ctx.Net:Request("Draw", { user = on.user, from = from, to = to, size = size })
		if show ~= on then
			return
		elseif ok and got.ok then
			pulled = true
			local mine = ctx.Player.UserId
			local function place(id: string): any
				if id == "me" then
					return mine
				end
				local at, _, tall = on:Where(id)
				return at + V(0, tall * 0.6, 0)
			end
			local count = if to == "me" then 2 else ({ 1, 1, 3, 8 })[size + 1]
			ctx:Get("Big"):Lights():Fly({ from = place(from), to = place(to), count = count })
			ctx.Stage.Sound:Play("light.fly", { count = count })
		else
			ctx.Stage.Sound:Play("size.no", { body = 0 })
		end
	end)
end

function Night:Shrink(id: string)
	if show then
		task.spawn(function()
			ctx.Net:Request("Shrink", { user = show.user, id = id })
		end)
	end
end

-- ─── The bell of my own ranch ────────────────────────────────────────────────────────

local BELLS = {
	{ id = "next", bell = 1, icon = "moon", order = 5 },
	{ id = "again", bell = 0, icon = "turn", order = 4 },
	{ id = "ahead", bell = 2, icon = "star", order = 3 },
}

-- The nearest ranch of somebody else with a bell, for whoever has won enough at home.
local function neighbour(at: Vector3): any
	if (ctx.Store:Get("profile.Night.best") or 0) < Config.CALLED then
		return nil
	end
	local Home, best, far = ctx:Get("Home"), nil, SEES
	for _, row in ctx.Store:Get("global.Home.sites") or {} do
		local yard = row and row.user ~= ctx.Player.UserId and Home:Yard(row.user)
		if yard and yard.want and Opening.open("night", ctx:Now(), { step = row.step }) then
			local d = (V(yard.site.x, at.Y, yard.site.z) - at).Magnitude
			if d < far then
				best, far = yard, d
			end
		end
	end
	return best, far
end

local function visit(at: Vector3)
	local yard, far = neighbour(at)
	if yard then
		local x, z = Field.bell(yard.want)
		local frame = HomeRules.frame(yard.site)
		local stand = frame:PointToWorldSpace(V(x, 0, z))
		bell:Set(
			V(stand.X, ctx:Get("Land"):Floor(stand.X, stand.Z), stand.Z),
			select(2, frame:ToOrientation()),
			false
		)
		if far < 90 and knocking ~= yard.user then
			if offers.knock then
				offers.knock()
			end
			knocking = yard.user
			offers.knock = ctx:Get("Hud"):Offer("night_knock", {
				icon = "moon",
				x = stand.X,
				z = stand.Z,
				up = 7,
				reach = 8,
				order = 5,
				fn = function()
					Night:Knock(yard.user)
				end,
			})
		end
	end
	if offers.knock and (not yard or far >= 90) then
		offers.knock()
		offers.knock, knocking = nil, nil
	end
end

-- The evening before: at dusk, when she is at home and has her hands free, somebody comes for his hat, a day too early. `far` = from the middle
-- of her ranch.
local function visitor(at: Vector3?, far: number, yard: any)
	local late = Eve.comes(ctx:Get("Land"):Hour())
	came = came and late
	if early and far > SEES then
		early:Destroy()
		early = nil
	end
	local free = late
		and far < Config.IN
		and not show
		and not ctx:Get("Mount"):Busy()
		and not ctx:Get("Home"):Placing()
	calm = if free then calm + LOOK else 0
	if at and not came and not early and calm >= CALM then
		came = true
		early = Early.new(ctx, HomeRules.frame(yard.site), yard.want, bell)
	end
end

local function bells(at: Vector3?)
	local Home, Hud = ctx:Get("Home"), ctx:Get("Hud")
	local site = Home:Mine()
	local yard = site and Home:Yard()
	local far = if site
			and yard
			and at
			and not show
		then (at - V(site.x, at.Y, site.z)).Magnitude
		else math.huge
	local own = { step = ctx.Store:Get("profile.Home.step") or 1 }
	local rings = Opening.open("night", ctx:Now(), own)
	local eve = yard ~= nil and Eve.on(ctx:Now(), own.step, ctx.Store:Get("profile.Night.best") or 0)
	if far > SEES or not (rings or eve) then
		far = math.huge
		bell:Set(false)
	else
		local bx, bz = Field.bell(yard.want)
		local frame = HomeRules.frame(site)
		local stand = frame:PointToWorldSpace(V(bx, 0, bz))
		bell:Set(
			V(stand.X, ctx:Get("Land"):Floor(stand.X, stand.Z), stand.Z),
			select(2, frame:ToOrientation()),
			(ctx.Store:Get("profile.Night.count") or 0) == 0
		)
		bell:Hat(eve)
	end
	visitor(at, if eve then far else math.huge, yard)
	local near = far < 90 and rings and not Home:Placing()
	if not near then
		for _, row in BELLS do
			if offers[row.id] then
				offers[row.id]()
				offers[row.id] = nil
			end
		end
	end
	if at and far == math.huge and not show then
		visit(at)
	elseif offers.knock then
		offers.knock()
		offers.knock, knocking = nil, nil
	end
	if not near then
		return
	end
	local best = ctx.Store:Get("profile.Night.best") or 0
	local x, z = Field.bell(yard.want)
	local frame = HomeRules.frame(site)
	for index, row in BELLS do
		local on = row.bell == 1 or row.bell == 0 and best > 0 or row.bell == 2 and best >= Config.AHEAD
		if on and not offers[row.id] then
			-- Beside each other: the next night at the bell itself, the two others a step aside.
			local spot = frame:PointToWorldSpace(V(x + (index - 1) * (if index == 2 then 7 else -3.5), 0, z))
			offers[row.id] = Hud:Offer("night_" .. row.id, {
				icon = row.icon,
				x = spot.X,
				z = spot.Z,
				up = 7,
				reach = 8,
				order = row.order,
				fn = function()
					Night:Ring(row.bell)
				end,
			})
		elseif not on and offers[row.id] then
			offers[row.id]()
			offers[row.id] = nil
		end
	end
end

-- ─── Which night is in sight ─────────────────────────────────────────────────────────

local function away()
	if show then
		show:Destroy()
		show = nil
	end
end

local function nearest(at: Vector3): any
	local best, far = nil, Config.SEES
	for _, row in open() do
		local d = math.sqrt((row.x - at.X) ^ 2 + (row.z - at.Z) ^ 2)
		if d < far then
			best, far = row, d
		end
	end
	return best
end

local function choose(at: Vector3)
	local row = nearest(at)
	if show and (not row or row.user ~= show.user) then
		local now = open()["u" .. show.user]
		if
			not now
			or (V(now.x, at.Y, now.z) - at).Magnitude > Config.SEES + 30
			or row and row.user ~= show.user
		then
			away()
		end
	end
	if show or not row or asking > 0 or row.phase == "dawn" then
		return
	end
	asking = AGAIN
	task.spawn(function()
		local ok, seen = ctx.Net:Request("Look", { user = row.user })
		if ok and seen.night and not show and open()["u" .. row.user] then
			show = Show.new(ctx, row, seen)
		end
		asking = if ok and seen.night then 0 else 0.7
	end)
end

-- ─── The glass and the eye ───────────────────────────────────────────────────────────

-- Has she fallen into a dream? Dreams and the night use the same word of the screen.
local function dreams(): boolean
	for _, row in ctx.Store:Get("global.Dreams.open") or {} do
		if table.find(row.users, ctx.Player.UserId) then
			return true
		end
	end
	return false
end

local function put(on: boolean)
	local Hud = ctx:Get("Hud")
	if on and not glass then
		local mine = show.user == ctx.Player.UserId
		local list = {}
		Hud:Quiet("dream", true) -- the same rules: ladder, lights and toast stay, the rest steps aside
		table.insert(
			list,
			Hud:Put("dream", function()
				return Glass.sign(ctx, live)
			end)
		)
		if mine then
			table.insert(
				list,
				Hud:Put("wake", function()
					return Glass.stop(ctx, function()
						task.spawn(function()
							ctx.Net:Request("Stop")
						end)
					end)
				end)
			)
		end
		glass = list
	elseif not on and glass then
		for _, off in glass do
			off()
		end
		glass = nil
		if not dreams() then
			Hud:Quiet("dream", false) -- else the word is the dream's by now, and it lets go of it when she wakes
		end
	end
end

-- Until she has pulled a light for the first time, a finger of light does it: on something that glows, the one nearest to her.
local function teach(on: boolean, at: Vector3)
	on = on and not pulled and not show.done and (ctx.Store:Get("profile.Night.best") or 0) == 0
	if on and not hint then
		hint = ctx:Get("Hud"):Finger("drag", function()
			local camera = workspace.CurrentCamera
			if not show or not camera then
				return nil
			end
			local best, far = nil, math.huge
			local bar = GuiService:GetGuiInset()
			local eye = ctx:Get("Mount"):Eye()
			local thumb = UserInputService:GetLastInputType() == Enum.UserInputType.Touch
				and eye
				and eye.Walks
			for id, thing in show.things do
				if thing.lights > 0 then
					local place, _, tall = show:Where(id)
					local point, seen = camera:WorldToViewportPoint(place + V(0, tall * 0.4, 0))
					local d = (place - at).Magnitude
					local spot = Vector2.new(point.X, point.Y) - bar
					-- Where the thumb walks a finger takes no light: never point there.
					if seen and d < far and not (thumb and thumb(spot)) then
						best, far = spot, d
					end
				end
			end
			return best
		end, 2)
	elseif not on and hint then
		hint()
		hint = nil
	end
end

-- She stands still: the picture rises, so that the bell and the ways are in it. She walks, or looks around: it is hers again.
local function lens(dt: number, at: Vector3, mine: boolean)
	local moved = last and (at - last).Magnitude > 0.04
	last = at
	local Mount = ctx:Get("Mount")
	local eye = Mount:Eye()
	still = if moved
			or not mine
			or (eye and eye.idle and eye.idle < 0.3 and not pull:Busy())
		then 0
		else still + dt
	local up = still > REST and show ~= nil and not show.done
	if up and not rise then
		local on = show
		local middle = on:World(on.bell.x, on.bell.z)
		local way = (middle - at) * V(1, 0, 1)
		if way.Magnitude < 6 then
			way = on.frame.LookVector * V(-1, 0, -1) -- at the bell: down to the gate, where they come from
		end
		way = way.Unit
		local tall = ({ 0, 0, 10, 26 })[Mount:Size() + 1]
		-- On a phone two thirds of a tower must still be in it: higher and further back the larger the largest thing is.
		rise = ctx.Stage.Camera:Take({
			name = "Night",
			priority = 4,
			blend = 0.9,
			-- About the middle of the yard, where all ways lead.
			subject = function()
				return middle + way * 6 + V(0, 4, 0), 8
			end,
			step = function()
				local most = 0
				for id, thing in on.things do
					if thing.size >= 2 then
						local _, _, high = on:Where(id)
						most = math.max(most, high)
					end
				end
				on.high = (on.high or 0) + (most - (on.high or 0)) * 0.03
				local far = 60 + tall + math.max(0, on.high - 16) * 0.8
				local spot = middle + way * 6
				return ctx.Stage.Camera.look(
					spot - way * far + V(0, far * 0.78, 0),
					spot + V(0, 2 + on.high * 0.2, 0)
				),
					62
			end,
		})
	elseif not up and rise then
		rise:Release(0.5)
		rise = nil
	end
end

-- Riding into one of them is all it takes.
local function bumps(dt: number, at: Vector3)
	bump -= dt
	if bump > 0 then
		return
	end
	local size = ctx:Get("Mount"):Size()
	local who = show:Nearest(at.X, at.Z, 3 + ({ 1, 4, 13, 40 })[size + 1])
	-- The machine asks for a kitten, and she is one: under its belly with her.
	if not who and size == 0 and show.asks and #show.asks == 1 and show.asks[1] == 0 then
		local far = (show:Machine() - at) * V(1, 0, 1)
		who = if far.Magnitude < Rules.MACHINE.reach then 0 else nil
	end
	if who then
		bump = BUMP
		local on = show
		task.spawn(function()
			local ok, got = ctx.Net:Request("Bump", { user = on.user, who = who })
			if ok and got.what then
				ctx.Stage.Sound:Play(if got.what == "laugh" then "bounce" else "bump", { at = at })
				ctx.Stage.Buzz("light")
			end
		end)
	end
end

local function step(dt: number)
	local at = me()
	if not at then
		return
	end
	asking -= dt
	look -= dt
	if look <= 0 then
		look = LOOK
		choose(at)
		bells(at)
	end
	bell:Step(dt)
	if early and (show or not early:Step(dt, at, ctx:Get("Mount"):Size())) then
		early:Destroy()
		early = nil
	end
	local mine = Night:Mine()
	if show then
		local row = open()["u" .. show.user]
		if not row then
			away()
		else
			show.row = row
			show:Step(dt, at)
		end
	end
	mine = mine and show ~= nil
	put(mine)
	teach(mine, at)
	pull:Step(dt)
	if mine then
		local row = show.row
		live.hand(show.hands[ctx.Player.UserId] or 0)
		live.wave(row.wave)
		live.of(row.of)
		live.asks(show.asks or false)
		live.waits(if row.phase == "table" then math.max(0, math.ceil(row.till - ctx:Now())) else 0)
		local lead = ctx:Get("Hud"):Lead()
		live.line(lead and lead.line or false)
		if not show.done then
			bumps(dt, at)
		end
	end
	lens(dt, at, mine)
end

function Night.Init(context)
	ctx = context
	pulled, came, calm = false, false, 0
	bell = Bell.new(ctx)
	pull = Pull.new(ctx, {
		Show = function()
			return if Night:Mine() and not show.done then show else nil
		end,
		Draw = function(from, to, size)
			Night:Draw(from, to, size)
		end,
	})
	ctx.Bin:Add(function()
		pull:Destroy()
		if early then
			early:Destroy()
			early = nil
		end
		bell:Destroy()
		put(false)
		if hint then
			hint()
			hint = nil
		end
		if rise then
			rise:Release(0)
			rise = nil
		end
		away()
		for id, stop in offers do
			stop()
			offers[id] = nil
		end
	end)
	ctx.Net:On("News", function(news)
		if show and news.user == show.user then
			show:News(news)
		end
	end)
	ctx.Net:On("Crowd", function(data)
		local list = Crowd.read(data)
		if show and list[1] and list[1].user == show.user % 4294967296 then
			show:Crowd(list)
		end
	end)
	ctx.Net:On("Dawn", function(got)
		if show then
			show:Dawn(got.won)
		end
		Glass.dawn(ctx, got)
	end)
	ctx.Net:On("Knocks", function(got)
		task.spawn(knocks, got)
	end)
	ctx.Net:On("Answered", function(got)
		look = 0
		ctx.UI.Toast({
			Text = if got.yes then "The bell rings. Come in!" else "Not tonight.",
			Icon = "moon",
		})
	end)
	ctx.Net:On("Calls", function(got)
		local other: any = Players:GetPlayerByUserId(got.user)
		if other then
			ctx.UI.Toast({
				Text = { "%s rings the bell. Help is welcome!", other.DisplayName },
				Icon = "moon",
			})
		end
	end)
end

function Night.Start()
	local Big, Home = ctx:Get("Big"), ctx:Get("Home")
	ctx.Bin:Add(Home:RegisterSizes("night", function(user, slot)
		return if show and show.user == user and not show.done then show:Size(slot) else nil
	end))
	-- By day a finger slides a thing larger; tonight it pulls.
	Big:Refuse("night", function(key)
		local user = HomeRules.of(key)
		return show ~= nil and not show.done and user == show.user
	end)
	Big:Fingers("night", function(input)
		return show ~= nil and Night:Mine() and (input == nil or pull:Takes(input))
	end)
	ctx.Bin:Add(function()
		Big:Fingers("night", nil)
	end)
	ctx:OnStep(step, { name = "World" })
end

return Night
