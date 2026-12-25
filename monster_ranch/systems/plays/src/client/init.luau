--[[
	Plays, client: what one sees from afar of the lawns, and nothing more; everything else (Lawn and what it needs) is loaded when she comes
	near one, and taken down a minute after she has gone.

	Store     global.Plays.lawns, .ribbons        Hears   Go, Paid

	API
	  Plays:In() -> land | nil           I play there just now            Plays:View(land) -> what stands there (scenes) | nil
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Plays.Config)
local Rules = require(ReplicatedStorage.Systems.Plays.Rules)

local Plays = { Name = "Plays", Dependencies = { "Mount", "Land", "Big" }, OptionalDependencies = { "Hud" } }

-- what stands there for whom is far away, and how large
local SIGN: { [string]: any } = {
	hot = { name = "plays/ball", scale = 9 },
	sock = { name = "plays/shoe_a", scale = 0.8 },
	soup = { name = "plays/spoon", scale = 1 },
	relay = { name = "plays/mast", scale = 1 },
}

local ctx: any
local views: { [string]: any } = {}
local signs: { [string]: any } = {}
local away: { [string]: number } = {}
local ribbons: any = nil

function Plays:In(): string?
	local key = "u" .. ctx.Player.UserId
	for land, row in ctx.Store:Get("global.Plays.lawns") or {} do
		if row.who and row.who[key] then
			return land
		end
	end
	return nil
end

function Plays:View(land: string): any
	return views[land]
end

local function row(land: string): any
	local all = ctx.Store:Get("global.Plays.lawns")
	return all and all[land]
end

local function unsign(land: string)
	if signs[land] then
		ctx.World.Kit:Drop(signs[land].thing)
		signs[land] = nil
	end
end

local function sign(at: any, now: number)
	local state = row(at.land)
	local look = state and SIGN[state.game]
	if not look then
		return unsign(at.land)
	end
	local one = signs[at.land]
	if one and one.game ~= state.game then
		unsign(at.land)
		one = nil
	end
	if not one then
		one = { game = state.game }
		one.thing = ctx.World.Kit:Put(look.name, CFrame.new(at.x, at.y, at.z), { scale = look.scale })
		signs[at.land] = one
	end
	local up = if state.phase == "call" then math.abs(math.sin(now * 3.4)) * 9 else 0
	one.thing:PivotTo(CFrame.new(at.x, at.y + up, at.z) * CFrame.Angles(0, at.turn, 0))
end

local function look(dt: number)
	local eye, now = workspace.CurrentCamera.CFrame.Position, ctx:Now()
	for _, at in Rules.lawns() do
		local land = at.land
		local d = (Vector3.new(at.x, at.y, at.z) - eye).Magnitude
		local view = views[land]
		if not view and d < Config.SEE and row(land) then
			unsign(land)
			view = require(script.Lawn).new(ctx, at, Plays)
			views[land] = view
		elseif view then
			away[land] = if d > Config.GONE then (away[land] or 0) + dt else 0
			if away[land] > Config.KEEP then
				view:Destroy()
				views[land] = nil
			end
		elseif d < Config.SIGN then
			sign(at, now)
		else
			unsign(land)
		end
	end
	local worn = ctx.Store:Get("global.Plays.ribbons")
	if not ribbons and worn and next(worn) then
		ribbons = require(script.Ribbons).new(ctx)
	end
	if ribbons then
		ribbons:Step(worn or {}, now)
	end
end

function Plays.Init(context)
	ctx = context
	views, signs, away, ribbons = {}, {}, {}, nil
	ctx.Net:On("Go", function(told)
		local view = views[told.land]
		if view then
			view.cast:Told(told.all, ctx:Now())
			if told.more then
				view:Told(told.more)
			end
		end
	end)
	ctx.Net:On("Paid", function(told)
		local view = views[told.land]
		if view then
			view:Paid(told)
		end
	end)
	ctx.Bin:Add(function()
		for _, view in views do
			view:Destroy()
		end
		for land in table.clone(signs) do
			unsign(land)
		end
		if ribbons then
			ribbons:Destroy()
		end
	end)
end

function Plays.Start()
	ctx.Store:WhenReady(function()
		ctx:OnStep(function(dt)
			for land, view in views do
				view:Step(dt, row(land), ctx:Now())
			end
		end, { name = "Plays" })
		ctx:OnStep(look, { name = "PlaysFar", hz = 15 })
	end)
end

return Plays
