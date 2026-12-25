--[[
	Dynamo, client: what one does and sees with what comes out of the dynamo (server/Dynamo.luau).

	  glowworm  at the washing line: tapped, and whenever she is deep under the ground a lamp goes with her
	  lamps     at the washing line: tapped, twelve lamps hang round the yard, on every screen
	  thunder   at the great one in her yard: tapped, everybody at work hurries
	  wheel     at any great wheel in sight: tapped, one ride round in a cabin

		local dynamo = Dynamo.new(ctx, ranches, line = fn() -> my Line | nil)
		dynamo:Look(at)      four times a second      dynamo:Step(dt)      every frame      dynamo:Destroy()
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local HomeThings = require(replicated.Systems.Home.Things)
local Big = require(replicated.Content.Big)
local Config = require(replicated.Systems.Work.Config)
local Places = require(replicated.Systems.Work.Places)
local Rules = require(replicated.Systems.Work.Dynamo)
local Near = require(script.Parent.Near)

local Dynamo = {}
Dynamo.__index = Dynamo

function Dynamo.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	return setmetatable({ ctx = ctx, ranches = ranches, line = line, strings = {}, clock = 0 }, Dynamo)
end

function Dynamo:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

-- ─── The glow-worm ───────────────────────────────────────────────────────────────────

function Dynamo:_worm(me: CFrame?)
	local deep = me ~= nil
		and me.Position.Y < Config.DYNAMO.worm.deep
		and self.ctx.Store:Get("session.Work.worm") == true
	if not deep then
		if self.lamp then
			self.lamp:Destroy()
			self.lamp = nil
		end
		return
	end
	if not self.lamp then
		local part = Instance.new("Part")
		part.Name = "WorkGlowworm"
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
		part.Transparency, part.Size = 1, Vector3.new(0.2, 0.2, 0.2)
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color = 40, 2, Color3.fromRGB(255, 214, 110)
		light.Parent = part
		part.Parent = workspace
		self.lamp = part
	end
end

-- ─── The lamps round a yard ──────────────────────────────────────────────────────────

function Dynamo:_dark(name: number)
	for _, thing in self.strings[name] do
		self.ctx.World.Kit:Drop(thing)
	end
	self.strings[name] = nil
end

function Dynamo:_strings()
	local ctx = self.ctx
	local all = ctx.Store:Get("global.Work.lamps") or {}
	local Kit, Land = ctx.World.Kit, ctx:Get("Land")
	local recipe = Places.recipe("lamps")
	local seen = {}
	for _, one in self.ranches() do
		local plot = one.yard.plot
		if plot and all["u" .. one.user] and Kit:Has(recipe) then
			seen[one.user] = true
			if not self.strings[one.user] then
				local things = {}
				local y = if Land then Land:Height(plot.Position.X, plot.Position.Z) else 0
				for n, at in Rules.string(Config.DYNAMO.lamps.half) do
					local flat = plot * CFrame.new(at.x, 0, at.z) * CFrame.Angles(0, at.turn, 0)
					local high = flat.Rotation
						+ Vector3.new(flat.Position.X, y + Config.DYNAMO.lamps.high, flat.Position.Z)
					things[n] = Kit:Put(recipe, high, { parent = one.yard.folder, shadow = false })
				end
				self.strings[one.user] = things
			end
		end
	end
	for name in table.clone(self.strings) do
		if not seen[name] then
			self:_dark(name)
		end
	end
end

-- ─── The big wheel ───────────────────────────────────────────────────────────────────

-- A great wheel beside her, in any yard: the one who made it, or a friend's.
function Dynamo:_wheel(at: Vector3): any
	for _, one in Near.yards(self, "made_wheel", 3) do
		if Near.flat(one.at, at) < HomeConfig.ROUND[one.drawn + 1] + Config.DYNAMO.wheel.beyond then
			return one
		end
	end
	return nil
end

function Dynamo:_stop()
	local ride = self.ride
	self.ride = nil
	if ride then
		local Mount = self.ctx:Get("Mount")
		Mount:Carry(nil)
		Mount:Give("work.wheel")
	end
end

function Dynamo:_ride(wheel: any)
	local Mount = self.ctx:Get("Mount")
	if self.ride or not Mount:Take("work.wheel", function()
		self.ride = nil
		Mount:Carry(nil)
	end) then
		return
	end
	local frame = wheel.yard:Frame(wheel.spot)
	local thing = HomeThings.get("made_wheel")
	local scale = if thing then HomeThings.scale(thing :: any, wheel.drawn) else 1
	self.ride = {
		t = 0,
		-- the lowest cabin, in front of the wheel
		from = frame * CFrame.new(0, 0.5 * scale, 1.2 * scale + 2),
		radius = 3.6 * scale,
		carry = { pose = "ride", studs = Big.SIZES[Mount:Size() + 1].studs },
	}
	self.ctx.Stage.Sound:Play("whoosh", { at = frame.Position })
end

function Dynamo:_turn(dt: number)
	local ride = self.ride
	ride.t += dt
	local share = ride.t / Config.DYNAMO.wheel.seconds
	if share >= 1 then
		self:_stop()
		return
	end
	local x, y = Rules.cabin(share, ride.radius)
	local Mount = self.ctx:Get("Mount")
	local body = ride.from * CFrame.new(x, y, 0)
	local pet = Mount:Body()
	ride.carry.body = body
	ride.carry.hero = pet and pet:Local("back") or body
	Mount:Carry(ride.carry)
end

-- ─── What could be done here ─────────────────────────────────────────────────────────

function Dynamo:_find(me: CFrame): (string?, (() -> Vector3)?, any)
	local Store, at = self.ctx.Store, me.Position
	local have = Store:Get("profile.Work.line") or {}
	local there = Store:Get("profile.Work.thunder") == "fresh"
		and Near.mine(self, "made_thunder", 2, at, Config.DYNAMO.thunder.beyond)
	if there then
		return "thunder", function()
			return there + Vector3.new(0, 11, 0)
		end, nil
	end
	local line = self.line()
	if line and Near.flat(line:Middle(), at) < Config.LINE.near then
		local hung = Store:Get("global.Work.lamps.u" .. self.ctx.Player.UserId)
		if (have.glowworm or 0) > 0 and not Store:Get("session.Work.worm") then
			return "glowworm", Near.above(self, me), nil
		elseif (have.lamps or 0) > 0 and not hung then
			return "lamps", Near.above(self, me), nil
		end
	end
	local wheel = self:_wheel(at)
	if wheel then
		return "wheel", function()
			return wheel.at + Vector3.new(0, 11, 0)
		end, wheel
	end
	return nil, nil, nil
end

local ICON = { glowworm = "flame", lamps = "flame", thunder = "gear", wheel = "turn" }

function Dynamo:_offers(me: CFrame?)
	local Mount = self.ctx:Get("Mount")
	local what, over, wheel = nil, nil, nil
	if me and Mount and not self.busy and not self.ride and not Mount:Busy() then
		what, over, wheel = self:_find(me)
	end
	Near.offer(self, "work.dynamo", what, what and {
		icon = ICON[what],
		at = over,
		reach = HomeConfig.ROUND[4] + Config.DYNAMO.wheel.beyond,
		order = 1.4,
		fn = function()
			if what == "wheel" then
				self:_ride(wheel)
			else
				Near.use(self, what :: string, nil, nil, ICON[what])
			end
		end,
	})
end

function Dynamo:Look(at: Vector3?)
	local me = self:_me()
	self:_strings()
	self:_offers(at and me)
end

function Dynamo:Step(dt: number)
	self.clock += dt
	local me = self:_me()
	self:_worm(me)
	if self.lamp and me then
		self.lamp.CFrame = me * CFrame.new(0, 5, 0)
	end
	if self.ride then
		self:_turn(dt)
	end
end

function Dynamo:Destroy()
	Near.offer(self, "work.dynamo", nil, nil)
	self:_stop()
	self:_worm(nil)
	for name in table.clone(self.strings) do
		self:_dark(name)
	end
end

return Dynamo
