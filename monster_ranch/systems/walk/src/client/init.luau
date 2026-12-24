--[[
	Walk, client: he is computed from his row (shared/Walk), so everybody sees him at the same place and nothing is sent.

	  Giant   his body        Pads    the cushions beside my gate that tell him where to go

	As long as the ranch is away from its hill it is ground of its own, named "h_<user>_0" (Mount:Frames), walking or lying.

	API
	  Walk:Frame(user, now?) -> CFrame | nil     where that ranch is when it is not at home, walking or lying in a bed. home draws it there
	  Walk:Up(user, now?) -> boolean             he is on his feet
	  Walk:Giant(user) -> giant | nil            for scenes
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Homes = require(ReplicatedStorage.Systems.Home.Config)
local Rules = require(ReplicatedStorage.Systems.Walk.Walk)
local Line = require(ReplicatedStorage.Systems.Walk.Line)
local HomeRules = require(ReplicatedStorage.Systems.Home.Rules)
local Giant = require(script.Giant)
local Pads = require(script.Pads)

local Walk = {
	Name = "Walk",
	Dependencies = { "Home", "Land", "Mount" },
	OptionalDependencies = { "Hud" },
}

local SEEN = 2600 -- studs; farther away he is behind the haze
local SOON = 1800 -- from here on his pieces are loaded

local ctx: any
local giants: { [number]: any } = {}
local decks: { [number]: boolean } = {}
local pads: any
local humming: any = nil -- the offer
local hums = false

local function ground(x: number, z: number): number
	return ctx:Get("Land"):Height(x, z)
end

local function rowOf(user: number): any
	return ctx.Store:Get("global.Walk.walks.u" .. user) or nil
end

function Walk:Frame(user: number, now: number?): CFrame?
	local row = rowOf(user)
	return row and Rules.deck(row, now or ctx:Now(), ground) or nil
end

local function name(user: number): string
	return "h_" .. user .. "_0"
end

-- What stands on a ranch away from home is solid in the numbers of this ground, so the ground has to be there first.
local function deck(user: number)
	if not decks[user] then
		decks[user] = true
		ctx:Get("Mount"):Frames(
			name(user),
			function(now)
				return Walk:Frame(user, now)
			end,
			Rules.room(function()
				return Walk:Frame(user)
			end, ground)
		)
	end
end

function Walk:Up(user: number, now: number?): boolean
	local row = rowOf(user)
	return row ~= nil and Rules.up(row, now or ctx:Now())
end

function Walk:Giant(user: number): any
	return giants[user]
end

-- Whoever is on deck may hum along, by his neck.
local function hum(now: number)
	local Hud, Mount = ctx:Get("Hud"), ctx:Get("Mount")
	local on = Mount and Mount.Deck and Mount:Deck()
	local user = on and tonumber(string.match(on, "^h_(%d+)_0$"))
	local frame = user and Walk:Up(user, now) and Walk:Frame(user, now)
	if (frame ~= nil and frame ~= false) == (humming ~= nil) then
		return
	end
	if humming then
		humming()
		humming, hums = nil, false
	elseif Hud and frame then
		humming = Hud:Offer("walk", {
			icon = "note",
			at = function()
				local at = Walk:Frame(user :: number)
				return at and at * Vector3.new(0, 4, 54)
			end,
			reach = 26,
			fn = function()
				hums = not hums
				ctx.Stage.Sound:Play("giant.breath", {})
				task.spawn(function()
					ctx.Net:Request("Hum", { on = hums })
				end)
			end,
		})
	end
end

-- Up to a giant who already walks: the end of his tail drags over the ground. Touch it, and it throws me onto his back.
local thrown: any = nil -- { user, at = when it throws, sure }
local free = 0 -- not again at once
local function tails(now: number)
	local Mount, Stage = ctx:Get("Mount"), ctx.Stage
	if thrown then
		local giant, row = giants[thrown.user], rowOf(thrown.user)
		if now < thrown.at then
			return
		elseif giant and row and thrown.sure and not Mount:Busy() and Mount:Size() <= 2 then
			local size, me = Mount:Size(), Mount:Place().Position
			-- Where he will be when I come down.
			local to = Walk:Frame(thrown.user, now + Rules.FLY) * Vector3.new(0, 0, Rules.LAND)
			local seen = Mount:Seen(ctx.Player.UserId)
			local v = seen and seen.velocity or Vector3.zero
			local vy, vx, vz = Rules.toss(size, to.X - me.X, to.Z - me.Z, to.Y - me.Y)
			Mount:Fling(vy, vx - v.X, vz - v.Z)
			Stage.Sound:Play("whoosh", { at = me })
			Stage.Sound:Play("bounce", { at = me, pitch = 0.8 })
			Stage.Fx:Burst("dust", me, { size = 3, ground = ground(me.X, me.Z) })
			Stage.Buzz("medium")
		end
		thrown = nil
		return
	elseif now < free or Mount:Busy() or Mount:Size() > 2 then
		return
	end
	local me = Mount:Place().Position
	for user, giant in giants do
		local tip = giant.tip
		if
			tip
			and (tip - me).Magnitude < Rules.TAIL + Mount:Size() * 2
			and Rules.when(rowOf(user), now).act == "walk"
		then
			free = now + 6
			local one = { user = user, at = now + Rules.CURL, sure = false }
			thrown = one
			giant:Flick(now)
			Stage.Sound:Play("giant.look", { at = tip })
			task.spawn(function()
				local answer = ctx.Net:Request("Tail", { user = user })
				one.sure = answer ~= nil and answer.up == true
			end)
			return
		end
	end
end

local function cushions(dt: number, now: number)
	local mine = ctx.Player.UserId
	local site = ctx:Get("Home"):Mine()
	local row = rowOf(mine)
	local ready = site
		and (ctx.Store:Get("profile.Home.giant.at") or 0) >= 3
		and not (row and Rules.when(row, now).act ~= "done")
	local lands, frame = {}, nil
	if ready then
		frame = Walk:Frame(mine, now)
		if not frame then
			local at = HomeRules.frame(site)
			frame = at + Vector3.new(0, ground(at.X, at.Z), 0)
		end
		local here = "toon"
		if row then
			local to = (Line.of(row.path) :: any).to.id
			for _, bed in Lands.BEDS do
				if bed.id == to then
					here = bed.land
				end
			end
		end
		for _, land in Lands.List do
			if Lands.open(land.id) and land.id ~= here then
				table.insert(lands, land.id)
			end
		end
	end
	local step = ctx.Store:Get("profile.Home.step") or 1
	pads:Step(dt, now, frame, Homes.STEPS[step].edge, lands, ctx.Store:Get("global.Walk.wait.u" .. mine))
end

local function step(dt: number)
	local now, eye = ctx:Now(), workspace.CurrentCamera.CFrame.Position
	local walks = ctx.Store:Get("global.Walk.walks") or {}
	local there: { [number]: boolean } = {}
	local Mount = ctx:Get("Mount")
	for id, row in walks do
		local user = row and tonumber(string.sub(id, 2))
		if not user then
			continue
		end
		there[user] = true
		deck(user)
		local far = if Rules.up(row, now)
			then (Rules.pose(row, now, ground).Position - eye).Magnitude
			else math.huge
		if far < SOON then
			ctx.World.Kit:Expect(Giant.Names())
		end
		if far < SEEN then
			if not giants[user] then
				giants[user] = Giant.new(ctx, ground)
			end
			giants[user]:Step(dt, now, row, far)
		elseif giants[user] then
			giants[user]:Destroy()
			giants[user] = nil
		end
	end
	for user in table.clone(decks) do
		if not there[user] then
			decks[user] = nil
			Mount:Frames(name(user), nil)
		end
	end
	for user, giant in table.clone(giants) do
		if not there[user] then
			giant:Destroy()
			giants[user] = nil
		end
	end
	hum(now)
	tails(now)
	cushions(dt, now)
end

function Walk.Init(context)
	ctx = context
end

function Walk.Start()
	ctx.Store:WhenReady(function()
		pads = Pads.new(ctx)
		ctx:Get("Home"):RegisterFrame("walk", function(user, now)
			local at = Walk:Frame(user, now)
			if at then
				deck(user)
			end
			return at
		end)
		ctx:OnStep(step, { name = "Walk" })
		ctx.Bin:Add(function()
			for user, giant in giants do
				giant:Destroy()
				giants[user] = nil
			end
			pads:Destroy()
		end)
	end)
end

return Walk
