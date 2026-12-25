--[[
	Rain, client: what one does and sees with what comes out of the rain cloud (server/Rain.luau).

	  dew        at the washing line: a drop over her, tapped, and a lens wobbles over every hidden way near her for a game day
	  cans       at the washing line with somebody in the garden: a drop over her, tapped, the cans pour
	  bathcloud  at the great one in her yard: tapped, it showers everybody
	  weather    out in the land, standing still: a rainbow over her, tapped, it rains there

		local rain = Rain.new(ctx, ranches, line = fn() -> my Line | nil)
		rain:Look(at)      four times a second      rain:Step(dt)      every frame      rain:Destroy()
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(replicated.Systems.Work.Config)
local Places = require(replicated.Systems.Work.Places)
local Rules = require(replicated.Systems.Work.Rain)
local Near = require(script.Parent.Near)

local Rain = {}
Rain.__index = Rain

local STILL = 2 -- seconds she stands before the weather is offered

function Rain.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	return setmetatable(
		{ ctx = ctx, ranches = ranches, line = line, lenses = {}, still = 0, clock = 0 },
		Rain
	)
end

function Rain:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

-- A lens over every hidden way near her.
function Rain:_lenses(me: CFrame?)
	local ctx = self.ctx
	local Kit, Land = ctx.World.Kit, ctx:Get("Land")
	local recipe = Places.recipe("dew")
	local seen = {}
	if me and ctx.Store:Get("session.Work.dew") and Kit:Has(recipe) then
		local open = ctx.Store:Get("global.Tasks.open") or {}
		for _, way in Rules.ways(open, me.Position.X, me.Position.Z, Config.RAIN.dew.reach) do
			seen[way.id] = true
			if not self.lenses[way.id] then
				local y = if Land then Land:Height(way.x, way.z) else 0
				local at = CFrame.new(way.x, y + 7, way.z)
				self.lenses[way.id] =
					{ at = at, thing = Kit:Put(recipe, at, { scale = 1.6, shadow = false }) }
			end
		end
	end
	for id, one in table.clone(self.lenses) do
		if not seen[id] then
			Kit:Drop(one.thing)
			self.lenses[id] = nil
		end
	end
end

-- what, where the picture floats
function Rain:_find(me: CFrame): (string?, (() -> Vector3)?)
	local Store, at = self.ctx.Store, me.Position
	local have = Store:Get("profile.Work.line") or {}
	local there = Near.mine(self, "made_bathcloud", 2, at, Config.RAIN.bath.beyond)
	if there and Store:Get("profile.Work.bathcloud") == "fresh" then
		return "bathcloud", function()
			return there + Vector3.new(0, 11, 0)
		end
	end
	local line = self.line()
	if line and Near.flat(line:Middle(), at) < Config.LINE.near then
		local garden = Store:Get("profile.Work.places.garden")
		if (have.dew or 0) > 0 and not Store:Get("session.Work.dew") then
			return "dew", Near.above(self, me)
		elseif (have.cans or 0) > 0 and garden and not garden.away and not Store:Get("session.Work.cans") then
			return "cans", Near.above(self, me)
		end
	end
	if (have.cans or 0) > 0 and Store:Get("session.Work.ponds") then
		local open = Store:Get("global.Tasks.open") or {}
		for _, way in Rules.ways(open, at.X, at.Z, Config.RAIN.cans.reach) do
			if way.kind == "pond" then
				return "cans", Near.above(self, me)
			end
		end
	end
	if Store:Get("profile.Work.weather") == "fresh" and self.still >= STILL and Near.out(self, at) then
		return "weather", Near.above(self, me)
	end
	return nil, nil
end

local ICON = { dew = "drop", cans = "drop", bathcloud = "drop", weather = "rainbow" }

function Rain:_offers(me: CFrame?)
	local Mount = self.ctx:Get("Mount")
	local what, over = nil, nil
	if me and Mount and not self.busy and not Mount:Busy() then
		what, over = self:_find(me)
	end
	Near.offer(self, "work.rain", what, what and {
		icon = ICON[what],
		at = over,
		reach = HomeConfig.ROUND[4] + Config.RAIN.bath.beyond,
		order = 1.5,
		fn = function()
			Near.use(self, what :: string, nil, nil, ICON[what])
		end,
	})
end

function Rain:Look(at: Vector3?)
	local me = self:_me()
	local moved = me and self.was and (me.Position - self.was).Magnitude > 1.5
	self.was = me and me.Position
	self.still = if moved or not me then 0 else self.still + 0.25
	self:_lenses(me)
	self:_offers(at and me)
end

-- The lenses wobble: that is what tells that something is not what it seems.
function Rain:Step(dt: number)
	self.clock += dt
	for _, one in self.lenses do
		one.thing:PivotTo(
			one.at
				* CFrame.new(0, 0.7 * math.sin(self.clock * 2.3), 0)
				* CFrame.Angles(
					0.35 * math.sin(self.clock * 5),
					self.clock * 0.8,
					0.25 * math.cos(self.clock * 4)
				)
		)
	end
end

function Rain:Destroy()
	Near.offer(self, "work.rain", nil, nil)
	for id, one in table.clone(self.lenses) do
		self.ctx.World.Kit:Drop(one.thing)
		self.lenses[id] = nil
	end
end

return Rain
