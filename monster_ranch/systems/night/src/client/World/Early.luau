--[[
	Early: the one Muchling who comes a day too early (shared/Eve), on her screen alone. He climbs through the hedge, hops for his hat on the
	bell, sucks at her oven till it trembles, steps on her mushroom and laughs until he rolls down the hill. Whoever rides into him is the joke
	herself. Then many small feet run somewhere far below, and stop.

		local early = Early.new(ctx, frame, pieces, bell)      bell = World/Bell
		early:Step(dt, me, size) -> alive                      me = where I am, size = mine
		early:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Eve = require(ReplicatedStorage.Systems.Night.Eve)
local Verbs = require(ReplicatedStorage.Systems.Chain.Verbs)
local Head = require(script.Parent.Head)

local V = Vector3.new
local HILL = 120 -- studs: so far he rolls
local FEET, EVERY = 26, 0.09 -- the many: so many steps, and so far apart
local QUIET = 1.6 -- seconds between the end of him and the first of them

local Early = {}
Early.__index = Early

function Early.new(ctx: any, frame: CFrame, pieces: any, bell: any): any
	local folder = Instance.new("Folder")
	folder.Name = "NightEarly"
	folder.Parent = workspace
	local self: any = setmetatable({
		ctx = ctx,
		frame = frame,
		bell = bell,
		folder = folder,
		t = 0,
		feet = 0,
		wait = QUIET,
		-- Three ways through her yard are too much for one frame of a phone.
		making = coroutine.create(function()
			return Eve.plan(table.clone(pieces), function(recipe)
				return Verbs.of(recipe).act
			end, coroutine.yield)
		end),
	}, Early)
	return self
end

function Early:_world(x: number, z: number): Vector3
	local at = self.frame:PointToWorldSpace(V(x, 0, z))
	return V(at.X, self.ctx:Get("Land"):Floor(at.X, at.Z), at.Z)
end

function Early:_ready(): boolean
	if self.plan then
		return true
	end
	local ok, plan = coroutine.resume(self.making)
	if not ok then
		error(plan)
	elseif coroutine.status(self.making) ~= "dead" then
		return false
	end
	self.plan = plan
	local gate = plan.gate
	local at = self:_world(gate.x, gate.z)
	self.head = Head.new(self.ctx, self.ctx:Get("Folk"), self.folder, "nib", {
		size = 1, -- as tall as a horse: she has to see him
		bare = true, -- his hat hangs on the bell
		ground = function(x, z)
			return self.ctx:Get("Land"):Floor(x, z)
		end,
	})
	self.head:Goal(at.X, at.Z, { size = 1, sack = 0 })
	self.ctx.Stage.Fx:Burst("dust", at + V(0, 2, 0), { size = 1 })
	self.ctx.Stage.Sound:Play("bump", { at = at, volume = 0.5, pitch = 1.4 })
	return true
end

-- What he does on arriving; `slot` = the thing.
function Early:_does(what: string, slot: string?)
	local ctx, head = self.ctx, self.head
	local at = head:At()
	if what == "hop" then
		head:Do("cheer", 2.6)
		self.bell:Tug()
	elseif what == "suck" then
		head:Do("suck", 3.2)
		ctx.Stage.Sound:Play("gulp", { at = at, pitch = 1.3 })
		ctx:Get("Home"):Act(ctx.Player.UserId, slot)
	else
		if slot then
			ctx:Get("Home"):Act(ctx.Player.UserId, slot)
		else
			self.bell:Tug()
		end
		self:_laugh()
	end
end

function Early:_laugh()
	local head = self.head
	local at, tall = head:At()
	self.over = 1.3 -- so long he only laughs
	head:Do("laugh", 1.3)
	self.ctx.Stage.Sound:Play("giggle", { at = at, pitch = 1.8 })
	self.ctx.Stage.Fx:Burst("stars", at + V(0, tall, 0), { size = 1 })
end

function Early:Step(dt: number, me: Vector3, size: number): boolean
	if not self:_ready() then
		return true
	end
	local head = self.head
	if head then
		if self.over then
			self.over -= dt
			if self.over <= 0 and not head.rolls then
				local at = head:At()
				local out = (at - self.frame.Position) * V(1, 0, 1)
				out = if out.Magnitude < 2 then self.frame.LookVector * -1 else out.Unit
				self.ctx.Stage.Fx:Burst("poof", at + V(0, 1, 0), { size = 0.8 })
				head:Roll(self.frame.Position + out * HILL)
			end
		else
			self.t += dt
			local x, z, what, leg = Eve.at(self.plan, self.t)
			local at = self:_world(x, z)
			head:Goal(at.X, at.Z, { size = 1, sack = 0 })
			if what and self.did ~= leg then
				self.did = leg
				self:_does(what, leg.slot)
			end
			if
				not self.over
				and ((head:At() - me) * V(1, 0, 1)).Magnitude < 2 + ({ 1, 4, 13, 40 })[size + 1]
			then
				self:_laugh() -- she was the joke
				self.ctx.Stage.Buzz("light")
			end
		end
		if not head:Step(dt) then
			head:Destroy()
			self.head = nil
		end
		return true
	end
	self.wait -= dt
	if self.wait <= 0 then
		self.wait, self.feet = EVERY, self.feet + 1
		-- From below, outside the gate, nearer and nearer. Then nothing.
		local gate = self.plan.gate
		local far = 2.4 - self.feet / FEET
		local side = math.sin(self.feet * 2.4) * 14
		self.ctx.Stage.Sound:Play("tap", {
			at = self:_world(gate.x * far + side, gate.z * far),
			volume = 0.25 + 0.5 * self.feet / FEET,
			pitch = 1.5 + math.sin(self.feet * 1.7) * 0.3,
		})
	end
	return self.feet < FEET
end

function Early:Destroy()
	if self.head then
		self.head:Destroy()
		self.head = nil
	end
	self.folder:Destroy()
end

return Early
