--[[
	Wake: she comes back and wakes at her own gate (design/wild/NUMBERS.md 20.11). Her friend stretches, the eye of the one underneath goes
	up, and ONE thing that has happened meanwhile says so itself: the camera looks there, a light goes up over it, it does something. The
	others, three at most, only get their light. Each light stays until she has been there. Nothing to press; a finger anywhere ends it.
	No list, no number. Was there work, its film is the whole morning: then there are only the lights. After three days or more
	(session.Home.missed) they have built her and dance round it; then everybody lets go of everything and runs to her.

		local wake = Wake.new(ctx, yard)      an Extra of my own yard; reads session.Home.morning = { { name, x, z, y?, act? } }
		wake.On                               it plays
	Cue Tells { name, act, at }: whoever owns the thing lets it do that now
]]

local Wake = {}
Wake.__index = Wake

local UP, YARD, EACH, LAST = 1.4, 3.2, 1.5, 0.5 -- seconds: her face, over the ranch, each thing, the way back
local NEAR = 12
local PATIENCE = 20 -- so long what was finished over night (system work, its own morning) may come first
local STAR = 0.0065 -- of its distance: to the eye the light never gets smaller
local V = Vector3.new
local FLAT = V(1, 0, 1)

function Wake.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, On = false, clock = 0, lights = {}, seen = nil }, Wake)
end

-- A visitor is where its body is; everything else where its owner said.
function Wake:_at(tell: any): Vector3
	local folk = self.yard.extras.folk
	if tell.name == "visitor" and folk then
		for _, one in folk.all do
			if one.row.gift and one.critter.place then
				return one.critter.place.Position + V(0, one.studs, 0)
			end
		end
	end
	local Land = self.ctx:Get("Land")
	return V(tell.x, tell.y or (if Land then Land:Height(tell.x, tell.z) else 0) + 4, tell.z)
end

function Wake:_begin(tells: { any })
	local ctx, Mount = self.ctx, self.ctx:Get("Mount")
	if Mount and Mount:Take("home", function()
		self:_end(true)
	end) == false then
		self.seen = nil
		return -- something holds her fast: once more in the next frame
	end
	self.On, self.clock, self.tells, self.told = true, 0, tells, false
	self.stop = YARD + (if tells[1] then EACH + LAST else 0)
	local own = Mount and Mount.Body and Mount:Body()
	if own then
		own:Do("stretch")
	end
	ctx.Stage.Sound:Play("morning", { at = self.yard.me() })
	ctx.UI.Hud:Only("wake", {})
	self.camera = ctx.Stage.Camera:Take({
		name = "Home.Wake",
		priority = 9,
		blend = 0,
		film = true,
		subject = function()
			local t, tall = self.clock, self.yard:_tall()
			local tell = self.tells[1]
			if t >= YARD and tell then
				return self:_at(tell), 4
			elseif t < UP then
				return (self.yard.me() or self.yard.plot.Position) + V(0, tall * 0.4, 0),
					tall,
					Mount and Mount.Body and Mount:Body()
			end
			return self.yard.plot.Position + V(0, 3, 0), 6
		end,
		step = function()
			return self:_eye()
		end,
	})
	self.glass = ctx.UI.Glass({
		Down = function()
			if self.clock > 0.6 then
				self:_end()
			end
		end,
	})
end

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

function Wake:_eye(): (CFrame, number)
	local yard = self.yard
	local me = yard.me() or yard.plot.Position
	local out = yard.plot:VectorToWorldSpace(V(0, 0, 1)) -- from the middle through the gate
	local side = V(out.Z, 0, -out.X)
	local tall = yard:_tall()
	local face = CFrame.lookAt(
		me - out * (7 + tall * 1.3) + side * (3 + tall * 0.4) + V(0, 1.5 + tall * 0.4, 0),
		me + V(0, tall * 0.35, 0)
	)
	local over =
		CFrame.lookAt(me + out * (12 + tall * 1.6) + V(0, 9 + tall, 0), yard.plot.Position + V(0, 3, 0))
	local t = self.clock
	if t < YARD then
		return face:Lerp(over, smooth((t - UP) / (YARD - UP))), 55
	end
	-- From over her shoulder toward the thing, a little nearer to it, and back.
	local tell = self.tells[1]
	if not tell then
		return over, 55
	end
	local at = self:_at(tell)
	local way = (at - over.Position) * FLAT
	local far = way.Magnitude
	local from = if far > 26 then over.Position + way.Unit * math.min(far - 22, 60) else over.Position
	local there = CFrame.lookAt(V(from.X, math.max(from.Y, at.Y + 5), from.Z), at)
	return over:Lerp(there, smooth((t - YARD) / 0.6) - smooth((t - YARD - EACH) / LAST)), 55
end

function Wake:_light(tell: any)
	local bead = Instance.new("Part")
	bead.Name = "HomeTells"
	bead.Shape = Enum.PartType.Ball
	bead.Material, bead.Color = Enum.Material.Neon, Color3.fromRGB(255, 226, 160)
	bead.Anchored, bead.CanCollide, bead.CanQuery, bead.CanTouch, bead.CastShadow =
		true, false, false, false, false
	bead.Parent = self.yard.folder
	table.insert(self.lights, { part = bead, tell = tell })
end

-- All that has something to say, also when a finger has cut it short.
function Wake:_lights()
	for index, tell in self.tells do
		if index > 1 or not self.told then
			self:_light(tell)
		end
	end
end

-- She was away for days: the ones who built her drop it, and all run.
function Wake:_run()
	local folk, pranks = self.yard.extras.folk, self.yard.extras.pranks
	if folk and (self.ctx.Store:Get("session.Home.missed") or 0) > 0 then
		if pranks then
			pranks:Let("doll")
		end
		folk:Called(true)
	end
end

-- She wants to do something else already.
function Wake:End()
	self:_end()
end

function Wake:_end(lost: boolean?)
	if not self.On then
		return
	end
	self.On = false
	self:_lights()
	self:_run()
	self.camera:Release(0.6)
	self.glass()
	self.camera, self.glass = nil, nil
	self.ctx.UI.Hud:Only("wake", nil)
	local Mount = self.ctx:Get("Mount")
	if Mount and not lost then
		Mount:Give("home")
	end
end

function Wake:_wait()
	local tells = self.ctx.Store:Get("session.Home.morning")
	if self.seen or type(tells) ~= "table" then
		return
	end
	local yard, Mount, Land = self.yard, self.ctx:Get("Mount"), self.ctx:Get("Land")
	local place, me = yard.extras.place, yard.me()
	if
		not me
		or not yard.settled
		or not yard:Has(me)
		or not (place and place.pieces.rim)
		or Mount and Mount:Busy()
		or Land and Land.Settled and not Land:Settled()
	then
		return -- all of it has to stand before she opens her eyes
	end
	local Work = self.ctx:Get("Work")
	if self.ctx.Store:Get("session.Work.morning") and Work then
		self.since = self.since or self.clock
		self.worked = self.clock - self.since < PATIENCE
		if self.worked then
			return -- its film is the morning
		end
	end
	self.seen = true
	if self.worked then -- one film, one voice: what else there is only shines
		self.tells, self.told = tells, false
		self:_lights()
		self:_run()
	else
		self:_begin(tells)
	end
end

function Wake:Step(dt: number)
	self.clock += dt
	if self.On then
		local place = self.yard.extras.place
		if self.clock > UP and not self.looked then
			self.looked = true
			if place then
				place:Peek(2)
			end
		end
		local tell = self.tells[1]
		if tell and not self.told and self.clock > YARD + 0.45 then
			self.told = true
			local at = self:_at(tell)
			self:_light(tell)
			self.ctx.Stage.Sound:Play("morning.tells", { count = 1, at = at })
			self.ctx.Stage.Fx:Burst("sparkle", at, { size = 2 })
			self.ctx.Cue:Publish("Tells", { name = tell.name, act = tell.act, at = at })
		end
		if self.clock > self.stop then
			self:_end()
		end
	else
		self:_wait()
	end
	local me = self.yard.me()
	local eye = if workspace.CurrentCamera then workspace.CurrentCamera.CFrame.Position else me
	for index = #self.lights, 1, -1 do
		local one = self.lights[index]
		local at = self:_at(one.tell) + V(0, 3 + 0.5 * math.sin(self.clock * 2 + index), 0)
		if not self.On and me and ((me - at) * FLAT).Magnitude < NEAR + self.yard:_tall() * 0.5 then
			self.ctx.Stage.Fx:Burst("sparkle", at, { size = 1.2 })
			one.part:Destroy()
			table.remove(self.lights, index)
		else
			local wide = math.max(0.9, if eye then (at - eye).Magnitude * STAR else 0)
			one.part.Size, one.part.CFrame = V(wide, wide, wide), CFrame.new(at)
		end
	end
end

function Wake:Destroy()
	self:_end()
	for _, one in self.lights do
		one.part:Destroy()
	end
	table.clear(self.lights)
end

return Wake
