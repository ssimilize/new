--[[
	Home, client: the ranches one sees, building with one thumb, and pocketing things out in the lands.

	Hears     profile.Home, global.Home.sites, session.Home, Big.Sized
	Asks      Big: Size Wish    Land: Height Things    Mount: Busy Take Give Size, Solid if it is there    Hud: Offer
	Cues      Placing(on), Tells { name, act, at }: she wakes at home and this one says what has happened (World/Wake)
	API
	  Home:Root(key) -> piece | nil      a thing at a home: .At .Size .Scale (decor/shared/World/Piece)
	  Home:Placing() -> boolean          the player builds
	  Home:Build(recipe?)                looks down on the ranch she stands on; with this one in the hand
	  Home:Yard(user?) -> Yard | nil     a ranch in sight; without user my own
	  Home:Mine() -> { id, x, z } | nil  my site
	  Home:Sign() -> Vector3 | nil       where the sign of my next step stands
	  Home:Here() -> boolean             I stand on my own ground
	  Home:First()                       hammer out, and the first toy, a present, stands before me at once (story, client/Path)
	  Home:Where() -> Vector3 | nil      the middle of my ranch, also when he has carried it to another land
	  Home:Go() -> ok, why               takes me to my gate
	  Home:Errand() -> { x, z } | nil    where the next bit of what she would like to build lies (Errand)
	  Home:Fetch(id, stars, stuff?, n?)  she would like this and has not enough: a pin shows where the rest is
	  Home:Glass(id, { thing, at, radius, height } | nil)        your own thing at my home: seen through when it covers her
	  Home:Act(user?, slot, guest?) -> seconds       it does its act now
	  Home:RegisterSizes(name, fn(user, slot) -> size | nil)     drawn in this size for now, whatever is saved
	  Home:RegisterFrame(name, fn(user, now) -> CFrame | nil)    where the whole ranch is just now
	  Home:Rows(fn)                      see World/Rows: other systems' things
	  Home:Makes(name, { list, make })   what else can be made on the shelf: list() -> { { id, can, price } }, Live-aware;
	                                     make(id) -> ok, { slot }: it stands at once
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local replicated = game:GetService("ReplicatedStorage")
local Env = require(Players.LocalPlayer.PlayerScripts:WaitForChild("Core").UI.Env) :: any
local Decor = require(replicated.Content.Decor)
local Lands = require(replicated.Content.Lands)
local Live = require(replicated.Packages.Live)
local Providers = require(replicated.Packages.Providers)
local Rig = require(replicated.Systems.Decor.Rig)
local Config = require(replicated.Systems.Home.Config)
local Rules = require(replicated.Systems.Home.Rules)
local Things = require(replicated.Systems.Home.Things)

local Bar = require(script.Bar)
local Invite = require(script.Invite)
local Beacons = require(script.World.Beacons)
local Brings = require(script.Brings)
local Errand = require(script.Errand)
local Box = require(script.World.Box)
local Build = require(script.World.Build)
local Folk = require(script.World.Folk)
local Gains = require(script.World.Gains)
local Gift = require(script.World.Gift)
local Glass = require(script.World.Glass)
local Inside = require(script.World.Inside)
local Moods = require(script.World.Moods)
local Near = require(script.World.Near)
local Pad = require(script.World.Pad)
local Place = require(script.World.Place)
local Pranks = require(script.World.Pranks)
local Pocket = require(script.Pocket)
local Rows = require(script.World.Rows)
local Ropes = require(script.World.Ropes)
local Lawn = require(script.World.Lawn)
local Left = require(script.World.Left)
local Line = require(script.World.Line)
local Seams = require(script.World.Seams)
local Sign = require(script.World.Sign)
local Tiny = require(script.World.Tiny)
local Tuck = require(script.World.Tuck)
local Wake = require(script.World.Wake)
local Yard = require(script.World.Yard)

local Home = { Name = "Home", Dependencies = { "Big" } } -- Land and Mount are asked while it runs

local ctx: any
local places: { [string]: any } = {}
local mine: any = nil -- my yard
local others: { [number]: any } = {} -- user id -> yard
local build: any, pocket: any, invite: any, beacons: any, errand: any
local here = Live.Value(false) :: any -- the user id of the ranch I stand on, where I may build
local makers = Live.Value({}) :: any -- [name] = { list, make }
local look, asking = 0, false
local sizes, frames = Providers.new("Home.Sizes"), Providers.new("Home.Frames")
local AGAIN = 12 -- seconds until a far ranch is asked again

-- What a Live value is just now, without hearing of its changes.
local function peek(live: any): any
	return Live.Untrack(function()
		return live()
	end)
end

-- ─── Ranches ─────────────────────────────────────────────────────────────────────────

local function body(): Vector3?
	local character = ctx.Player.Character
	local root = character and character.PrimaryPart
	return root and root.Position
end

-- What every ranch has besides its pieces.
local function furnish(yard: any)
	yard.sizes = function(user: number, slot: string): number?
		return sizes:List(user, slot)[1]
	end
	yard.room = Inside.new(ctx, yard)
	yard:Extra("room", yard.room)
	yard:Extra("seams", Seams.new(ctx, yard))
	yard:Extra("ropes", Ropes.new(ctx, yard))
	yard:Extra("place", Place.new(ctx, yard))
	yard:Extra("folk", Folk.new(ctx, yard))
	yard:Extra("box", Box.new(ctx, yard))
	yard:Extra("gains", Gains.new(ctx, yard))
	yard:Extra("near", Near.new(ctx, yard))
	yard:Extra("glass", Glass.new(ctx, yard))
	yard:Extra("lawn", Lawn.new(ctx, yard))
	yard:Extra("left", Left.new(ctx, yard))
	yard:Extra("tuck", Tuck.new(ctx, yard))
	if yard.own then
		yard:Extra("moods", Moods.new(ctx, yard))
		yard:Extra("gift", Gift.new(ctx, yard))
		yard:Extra("sign", Sign.new(ctx, yard))
		yard:Extra("line", Line.new(ctx, yard))
		yard:Extra("tiny", Tiny.new(ctx, yard))
		yard:Extra("wake", Wake.new(ctx, yard))
		yard:Extra("pranks", Pranks.new(ctx, yard))
	end
end

-- My friends who neither walk with me nor work nor stand out there somewhere.
local function pals()
	local Friends, Big, Work = ctx:Get("Friends"), ctx:Get("Big"), ctx:Get("Work")
	if not mine or not Friends or not Friends.List then
		return
	end
	local gone, list = {}, {}
	for _, id in Friends:Team() do
		gone[id] = true
	end
	for _, row in if Work then Work:Places() else {} do
		gone[row.id] = true
	end
	local out = ctx.Store:Get("global.Friends.out") or {}
	for _, id in Friends:List() do
		local key, row = Friends:Key(id), Friends:Get(id)
		if row and not gone[id] and not out[key] then
			list[id] = {
				line = row.line,
				stuff = row.stuff,
				coat = row.coat,
				hat = row.hat,
				size = Big:Size(key, 0),
			}
		end
	end
	mine.pals = list
end

local function own()
	local id = ctx.Store:Get("session.Home.site")
	if mine and (not id or mine.site.id ~= id) then
		if build.yard == mine then
			build:Close()
		end
		mine:Destroy()
		mine = nil
	end
	if id and not mine then
		mine = Yard.new(ctx, places[id], { own = true })
		mine.user = ctx.Player.UserId
		mine.may = true
		furnish(mine)
	end
	if mine then
		mine:Sync(ctx.Store:Get("profile.Home.pieces"))
		mine.guests = ctx.Store:Get("profile.Home.guests")
	end
end

-- One question at a time, the nearest ranch first; a far one waits a little.
local function ask(at: Vector3)
	if asking then
		return
	end
	local now, best, found, number = os.clock(), math.huge, nil, 0
	for _, row in ctx.Store:Get("global.Home.sites") or {} do
		local yard = row and others[row.user]
		if yard and yard.rev ~= row.rev then
			local away = yard:Far(at)
			if (away < 300 or now - (yard.asked or -99) > AGAIN) and away < best then
				best, found, number = away, yard, row.rev
			end
		end
	end
	if not found then
		return
	end
	asking = true
	found.asked = now
	task.spawn(function()
		local ok, news = ctx.Net:Request("Look", { site = found.site.id, rev = found.rev or 0 })
		asking = false
		if ok and others[found.user] == found then
			found.rev, found.may = if news.rev > 0 then news.rev else number, news.may
			if news.pieces then
				local pieces = if news.gone and found.told then found.told else {}
				for _, slot in news.gone or {} do
					pieces[slot] = nil
				end
				for _, one in news.pieces do
					pieces[one[1]] = {
						recipe = one[2],
						x = one[3],
						z = one[4],
						turn = one[5],
						on = one[6],
						at = one[7],
						n = one[8],
					}
				end
				found.told = pieces -- the next answer has only what is new
				found:Sync(pieces)
				found.guests, found.pals = news.guests, news.pals
			end
		end
	end)
end

local quiet = false

local function neighbours(at: Vector3)
	local sites = ctx.Store:Get("global.Home.sites") or {}
	local there = {}
	for id, row in sites do
		if row and row.user ~= ctx.Player.UserId then
			there[row.user] = true
			local yard = others[row.user]
			if yard and yard.site.id ~= id then
				yard:Destroy()
				yard = nil
			end
			if not yard then
				yard = Yard.new(ctx, places[id])
				yard.user = row.user
				furnish(yard)
				others[row.user] = yard
			end
			yard.rests = row.rests == true
		end
	end
	for user, yard in others do
		if not there[user] then
			if build.yard == yard then
				build:Close()
			end
			others[user] = nil
			yard:Destroy()
		end
	end
	ask(at)
	local on: any = false
	if mine and mine:Has(at) then
		on = ctx.Player.UserId
	else
		for user, yard in others do
			if yard.may and yard:Has(at) then
				on = user
			end
		end
	end
	if peek(here) ~= on then
		here(on)
		if (on ~= false) ~= quiet then
			quiet = on ~= false
			ctx.Stage.AtHome(quiet) -- the quiet pages of the song, without a drum
		end
	end
end

-- ─── For a finger ────────────────────────────────────────────────────────────────────

-- What stands on the ranches is touched like what stands in the lands (big).
local function everyone(fn: (any) -> ())
	if not build or peek(build.On) then
		return -- the hammer has its own fingers
	end
	if mine then
		fn(mine)
	end
	for _, yard in others do
		fn(yard)
	end
end

local FINGER = { -- for big
	Near = function(x: number, z: number, reach: number): { any }
		local list, at = {}, Vector3.new(x, 0, z)
		everyone(function(yard)
			if yard:Far(at) < Config.FENCE + reach + 40 then
				for slot, piece in yard.pieces do
					local way = (piece.At.Position - at) * Vector3.new(1, 0, 1)
					if way.Magnitude < reach + piece.Size * piece.Scale then
						table.insert(list, (yard:Touchable(slot)))
					end
				end
			end
		end)
		return list
	end,
	-- An egg around it is good enough for a finger.
	Under = function(from: Vector3, way: Vector3): (any, number?)
		local best, near = nil, 700
		everyone(function(yard)
			for slot, piece in yard.pieces do
				if (piece.At.Position - from).Magnitude > near + 200 then
					continue
				end
				local thing = yard:Touchable(slot)
				local far = thing and Rules.hit(from, way, thing.at, thing.wide, thing.tall / 2)
				if far and far < near then
					best, near = thing, far
				end
			end
		end)
		return best, near
	end,
	Find = function(key: string): any
		local user, slot = Rules.of(key)
		local yard = user and slot and Home:Yard(user)
		return yard and yard:Touchable(slot)
	end,
}

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

local function step(real: number)
	local dt = real * ctx.Stage.Time()
	local beat = ctx.Stage.Beat()
	build:Step(dt)
	local at = build:Focus() or body()
	local now = ctx:Now()
	if mine then
		mine:Place(frames:List(mine.user, now)[1])
		mine:Step(dt, beat, at)
	end
	for _, yard in others do
		yard:Place(frames:List(yard.user, now)[1])
		yard:Step(dt, beat, at)
	end
	beacons:Step(real)
	errand:Step(real, at)
	look -= real
	if look <= 0 and at then
		look = 0.25
		neighbours(at)
		pals()
		pocket:Look(if build.On() then nil else at)
		invite:Look(if not build.On() and here() == ctx.Player.UserId then at else nil)
	end
end

-- ─── The bar ─────────────────────────────────────────────────────────────────────────

local function things(
	bag: { [string]: number },
	dreams: { [string]: number },
	cases: { [string]: any }
): { any }
	local list = {}
	for id, case in cases do
		if case and case[1] and Rows.get(case[1].recipe) then
			-- "!" sorts first: a furnished house is what one looks for.
			table.insert(list, { id = "!" .. id, case = id, recipe = case[1].recipe, count = #case })
		end
	end
	for lead, lies in { [""] = bag, dream_ = dreams } do
		for id, count in lies do
			if count > 0 and Rows.get(lead .. id) then
				table.insert(list, { id = lead .. id, count = count })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	return list
end

-- What can be made of the stuffs one has (and of the ink that lies round every ranch): the possible ones first, then what is nearest. first: the very
-- first one is a present.
local NEXT = 8 -- so many she cannot make yet are enough to dream of
-- more = what the others make here (Home:Makes): it stands in the same row, and says in the same way what is missing.
local function toys(
	stuffs: { [string]: number },
	stars: number,
	first: boolean,
	wish: any,
	more: { any }
): { any }
	local list = {}
	for _, row in more do
		local can = row.can or not row.price or stars >= row.price
		table.insert(list, {
			id = row.id,
			share = if can then (if row.id == wish then 3 else 1) else stars / row.price,
			can = can,
			price = row.price or 0,
			lack = not can and { kind = "star", id = "all", have = stars, need = row.price } or nil,
		})
	end
	for _, row in Decor.List do
		local price, stuff, n = Rules.price(row.id)
		if price and stuff and n and ((stuffs[stuff] or 0) > 0 or stuff == "ink") then
			local gift = first and row.id == Config.FIRST_TOY
			local have = stuffs[stuff] or 0
			local share = if gift then 2 else math.min(1, stars / price, have / n)
			table.insert(list, {
				id = row.id,
				share = if row.id == wish and share >= 1 then 3 else share,
				can = share >= 1,
				price = price,
				gift = gift,
				lack = if gift
					then nil
					elseif have < n then { kind = "stuff", id = stuff, have = have, need = n }
					elseif stars < price then { kind = "star", id = "all", have = stars, need = price }
					else nil,
			})
		end
	end
	table.sort(list, function(a, b)
		if a.share ~= b.share then
			return a.share > b.share
		end
		return if a.price ~= b.price then a.price < b.price else a.id < b.id
	end)
	local can = 0
	while list[can + 1] and list[can + 1].can do
		can += 1
	end
	return table.move(list, 1, math.min(#list, can + NEXT, 40), 1, {})
end

local function elsewhere(): { any }
	local list = {}
	for _, maker in makers() do
		local more = maker.list()
		table.move(more, 1, #more, #list + 1, list)
	end
	return list
end

local function fetch(id: string)
	local stars, stuff, n = Rules.price(id)
	for _, row in if stars then {} else elsewhere() do
		if row.id == id then
			stars = row.price
		end
	end
	if stars then
		build:Close()
		errand:For(id, stars, stuff, n)
	end
end

local function make(id: string)
	for _, maker in peek(makers) do
		for _, row in peek(maker.list) do
			if row.id == id then
				task.spawn(function()
					local ok, news = maker.make(id)
					if ok then
						ctx.Stage.Sound:Play("unlock", {})
						for _ = 1, 40 do -- the answer may be quicker than the save
							if build.yard and build.yard.pieces[news.slot] then
								build:Choose(news.slot)
								break
							end
							task.wait(0.05)
						end
					else
						ctx.UI.Toast({ Text = tostring(news), Icon = "hammer", Kind = "bad" })
					end
				end)
				return
			end
		end
	end
	task.spawn(function()
		local have = ctx.Store:Get("profile.Bag.thing." .. id) or 0
		local ok, why = ctx.Net:Request("Make", { id = id, have = have })
		if ok then
			ctx.Stage.Sound:Play("unlock", {})
			errand:Done()
			build:Take(id)
		else
			ctx.UI.Toast({ Text = tostring(why), Icon = "hammer", Kind = "bad" })
		end
	end)
end

-- The button that opens the hammer, only where I may build; and the tray, only while I do. Their places belong to several (Hud:Put): so
-- mine is there only as long as it says something.
local function controls()
	local UI, Hud = ctx.UI, ctx:Get("Hud")
	local function can(): boolean
		return here() ~= false and not build.On()
	end
	local function hammer(visible: any): any
		local props: any = {
			Name = "HomeBuild",
			Icon = "home",
			Visible = visible,
			Do = function()
				Home:Build()
			end,
		}
		if Hud then
			props.Size = 52
			local button = Hud.Kit.Button(props)
			UI.Make.adopt(button, {
				function() -- how it begins without a finger: the cross to the right, held, or the key B
					local pad = Env.Pad()
					if
						not pad
						and not (UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled)
					then
						return nil
					end
					return Hud.Kit.Label({
						Name = "Key",
						Text = if pad then ">" else "B",
						Raw = true,
						Tall = 11,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.86, 0.82),
						ZIndex = 4,
					})
				end,
			})
			return button
		end
		return UI.Round(props)
	end
	-- The first cards are packed while she walks up to it: no empty ones when the hammer is out.
	local ready = Live.Effect(function()
		if can() then
			Live.Untrack(function()
				local names = { Errand.crumb("ink") }
				for index, one in
					toys(
						ctx.Store:Get("profile.Bag.stuff") or {},
						(ctx.Store:Get("profile.Bag.star") or {}).all or 0,
						ctx.Store:Get("profile.Home.toy") == false,
						nil,
						elsewhere()
					)
				do
					local row = if index <= 5 then Rows.get(one.id) else nil
					for _, part in row and row.parts or {} do
						table.insert(names, part.recipe or Rig.Recipe(row, part))
					end
				end
				ctx.World.Kit:Expect(names, 60)
				return nil
			end)
		end
	end)
	ctx.Bin:Add(function()
		if type(ready) == "function" then
			ready()
		end
	end)
	local function bar(): any
		local bag, stuffs = ctx:Use("profile.Bag.thing"), ctx:Use("profile.Bag.stuff")
		local dreams, cases = ctx:Use("profile.Bag.dream"), ctx:Use("profile.Home.cases")
		local stars, free, toy =
			ctx:Use("profile.Bag.star"), ctx:Use("session.Home.free"), ctx:Use("profile.Home.toy")
		return Bar(ctx, build, {
			things = Live.Map(function()
				return things(bag() or {}, dreams() or {}, cases() or {})
			end),
			toys = Live.Map(function()
				return toys(
					stuffs() or {},
					(stars() or {}).all or 0,
					toy() == false,
					errand.Wish(),
					elsewhere()
				)
			end),
			lights = function()
				local hand = ctx:Use("session.Big.free")() -- counts for it as well, for a while
				return (free() or 0) + (hand or 0)
			end,
			make = make,
			fetch = fetch,
			wish = errand.Wish,
			crumb = Errand.crumb,
		})
	end
	local letgo: any = nil
	local function release()
		if letgo then
			letgo()
			letgo = nil
		end
	end
	local keys = Live.Effect(function()
		local on = can()
		Live.Untrack(function()
			release()
			if on then
				letgo = Pad.begin(function()
					local Mount = ctx:Get("Mount")
					return ctx.Router:Current() == nil
						and not (Mount and Mount.Busy and Mount:Busy())
						and not ctx.Store:Get("session.Tasks.now")
				end, function()
					Home:Build()
				end, function()
					if Hud then
						ctx.Router:Open("Hud.Map")
					end
				end)
			end
			return nil
		end)
	end)
	ctx.Bin:Add(function()
		if type(keys) == "function" then
			keys()
		end
		release()
	end)
	if not Hud then
		ctx.Bin:Add(UI.Hud:Add({
			id = "home_build",
			slot = "right",
			order = 6,
			build = function()
				return hammer(can)
			end,
		}))
		ctx.Bin:Add(UI.Hud:Add({ id = "home_bar", slot = "bottom", order = 1, build = bar }))
		return
	end
	local function put(place: string, on: () -> boolean, make_: () -> any): () -> ()
		local remove: any = nil
		local stop = Live.Effect(function()
			local want = on()
			Live.Untrack(function()
				if want and not remove then
					remove = Hud:Put(place, make_)
				elseif not want and remove then
					remove()
					remove = nil
				end
				return nil
			end)
		end)
		return function()
			if type(stop) == "function" then
				stop()
			end
			if remove then
				remove()
				remove = nil
			end
		end
	end
	ctx.Bin:Add(put("tool", can, function()
		return hammer(nil)
	end))
	ctx.Bin:Add(put("tray", build.On, bar))
	-- Nobody rides while she builds: ladder, team and map step aside.
	local quiet = Live.Effect(function()
		local on = build.On()
		Live.Untrack(function()
			Hud:Quiet("build", on)
			return nil
		end)
	end)
	ctx.Bin:Add(function()
		if type(quiet) == "function" then
			quiet()
		end
		Hud:Quiet("build", false)
	end)
end

-- ─── For others ──────────────────────────────────────────────────────────────────────

function Home:Yard(user: number?): any
	return if user == nil or user == ctx.Player.UserId then mine else others[user]
end

function Home:Root(key: string): any
	local user, slot = Rules.of(key)
	local yard = user and slot and Home:Yard(user)
	return yard and yard.pieces[slot]
end

function Home:Placing(): boolean
	return build ~= nil and peek(build.On)
end

function Home:Mine(): any
	return mine and mine.site
end

function Home:Where(): Vector3?
	return mine and mine.plot.Position
end

-- A guest of mine is walked out of the gate.
function Home:Out(user: number): (boolean, any)
	return ctx.Net:Request("Out", { user = user })
end

-- She is after something she would like to build: where the next bit of it is. { x, z }
function Home:Errand(): any
	return errand and errand.Place
end

-- The next home step: what is missing of it.
function Home:Fetch(id: string, stars: number, stuff: string?, n: number?)
	errand:For(id, stars, stuff, n)
end

-- Something of another system stands at my home and may stand before the eye; nil before it goes back to the Kit.
function Home:Glass(id: string, other: any?)
	Glass.Other(id, other)
end

-- She stands on her own ground.
function Home:Here(): boolean
	return mine ~= nil and peek(here) == ctx.Player.UserId
end

-- The very first thing: the hammer is out, and the present stands before her at once.
function Home:First()
	Home:Build()
	if Home:Placing() and ctx.Store:Get("profile.Home.toy") == false then
		make(Config.FIRST_TOY)
	end
end

function Home:Go(): (boolean, any)
	if not mine then
		return false, "You have no ranch here."
	end
	return ctx.Net:Request("Visit", { site = mine.site.id })
end

function Home:Build(recipe: string?)
	local user = peek(here)
	local yard = user and Home:Yard(user)
	if yard then
		local wake = yard.extras.wake
		if wake and wake.On then
			wake:End() -- the film of the morning is over when she takes the hammer
		end
		build:Open(yard, function()
			local row = ctx.Store:Get("global.Home.sites." .. yard.site.id)
			return if yard.own then ctx.Store:Get("profile.Home.step") or 1 else row and row.step or 1
		end)
		if recipe and Things.get(recipe) then
			build:Take(recipe)
		end
	end
end

-- For whoever plays with what stands here for a while (chain, night, walk). Each answers nil when it has nothing to say.
function Home:RegisterSizes(name: string, fn: (number, string) -> number?): () -> ()
	return sizes:Register(name, fn)
end

function Home:RegisterFrame(name: string, fn: (number, number) -> CFrame?): () -> ()
	return frames:Register(name, fn)
end

function Home:Sign(): Vector3?
	return mine and mine.extras.place and mine.extras.place:Sign()
end

function Home:Act(user: number?, slot: string, guest: any?): number
	local yard = Home:Yard(user)
	return if yard then yard:Act(slot, guest) else 0
end

function Home:Rows(fn: (string) -> any)
	Rows.add(fn)
end

function Home:Makes(name: string, maker: any)
	local all = table.clone(peek(makers))
	all[name] = maker
	makers(all)
end

-- For scenes and specs.
function Home:_parts(): any
	return { build = build, pocket = pocket, mine = mine, others = others, here = here }
end

-- What a thumb does while building, for scenes in Studio that cannot touch the glass: Home:_hand("Size", 2).
function Home:_hand(name: string, ...: any): boolean
	if not build or not peek(build.On) then
		return false
	end
	build[name](build, ...)
	return true
end

function Home.Init(context)
	ctx = context
	for _, site in Lands.SITES do
		places[site.id] = site
	end
end

function Home.Start()
	ctx.Store:WhenReady(function()
		build, pocket, invite =
			Build.new(ctx), Pocket.new(ctx), Invite.new(ctx, function()
				local gate = Config.GATE
				return mine and mine:Frame({ x = gate.x, z = gate.z, turn = 0 }).Position
			end)
		errand = Errand.new(ctx, Home.Where)
		beacons = Beacons.new(ctx, function()
			return workspace
		end)
		controls()
		own()
		ctx.Store:Watch("profile.Home.pieces", own)
		ctx.Store:Watch("profile.Home.guests", own)
		ctx.Store:Watch("session.Home.site", own)
		ctx.Cue:Subscribe("Big.Sized", function(key)
			local user, slot = Rules.of(key)
			local yard = user and slot and Home:Yard(user)
			local spot = yard and yard.want[slot]
			if spot then
				yard:Size(slot, yard:_sizeOf(slot, spot.recipe))
				if build.yard == yard then
					build:Sized(slot)
				end
			end
		end)
		ctx.Cue:Subscribe("Home.Placing", function(on)
			task.spawn(function()
				ctx.Net:Request("Hammer", { on = on == true })
			end)
		end)
		ctx.Net:On("Rises", function(news)
			local yard = Home:Yard(news.user)
			if yard and yard.extras.place then
				yard.extras.place:Rise()
			end
		end)
		Brings(ctx)
		-- One of us is a hill for the first time, by the light of the other: click, and it hangs at home.
		ctx.Net:On("Picture", function(news)
			local friend, character = Players:GetPlayerByUserId(news.user), ctx.Player.Character
			local root = character and character.PrimaryPart
			if root then
				ctx.Stage.Fx:Burst("sparkle", root.Position + Vector3.new(0, 3, 0), { size = 3 })
			end
			ctx.Stage.Sound:Play("click", {})
			ctx.Stage.Buzz("medium")
			ctx.UI.Toast({
				Text = if friend
					then { "You and %s: the picture hangs at home.", friend.DisplayName }
					else "The picture hangs at home.",
				Icon = "camera",
				Kind = "good",
			})
		end)
		-- A new kind of thing has found its place: out of it hops a small purse, to her, or into the lens while she builds.
		ctx.Net:On("First", function(news)
			local yard = Home:Yard(news.user)
			local tries = 0
			local function fly()
				local piece, me = yard and yard.pieces[news.slot], yard and yard.me()
				tries += 1
				if yard and not piece and tries < 10 then
					yard.later(0.15, fly) -- it is only just hopping onto the lawn
				elseif piece then
					local builds = build.yard == yard
						and Live.Untrack(function()
							return build.On()
						end)
					local to = if builds then workspace.CurrentCamera.CFrame * Vector3.new(0, -4, -9) else me
					local from = piece.At.Position + Vector3.new(0, 2 + piece.Size * piece.Scale, 0)
					ctx.Stage.Fx:Burst("stars", from, { size = 1 })
					ctx.Stage.Sound:Play("star", { at = from })
					if to then
						ctx.Stage.Fx:Fly({ from = from, to = to, count = 6, kind = "star", seconds = 0.8 })
					end
				end
			end
			fly()
		end)
		-- A friend has found the light I left at the gate.
		ctx.Net:On("Found", function(news)
			local friend, character = Players:GetPlayerByUserId(news.user), ctx.Player.Character
			local root = character and character.PrimaryPart
			if root then
				ctx.Stage.Fx:Burst("hearts", root.Position + Vector3.new(0, 3, 0), { size = 1.4 })
				ctx.Stage.Sound:Play("heart", {})
			end
			if friend then
				ctx.UI.Toast({ Text = { "From %s", friend.DisplayName }, Icon = "heart", Kind = "good" })
			end
		end)
		ctx.Net:On("Lights", function(news)
			if mine and mine.extras.place then
				mine.extras.place:Lights(news.families)
			end
		end)
		ctx:Get("Big"):RegisterThings("home", FINGER)
		ctx:OnStep(step, { name = "World" })
		ctx.Bin:Add(function()
			build:Close()
			pocket:Look(nil)
			invite:Destroy()
			beacons:Destroy()
			errand:Done()
			for user, yard in others do
				others[user] = nil
				yard:Destroy()
			end
			if mine then
				mine:Destroy()
				mine = nil
			end
		end)
	end)
end

return Home
