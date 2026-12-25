--[[
	Pals: the sheep of the tower who shakes herself, the bear's arms and shut eyes, the big idea under the bed, and the sock that hangs off.

	  Pals.new(ctx) -> pals
	  pals:Step(dt, now, me)          me = { at, size, stuff, held = has a cord, busy }
	  pals:Hug(on)                    the bear holds somebody
	  pals:Knit(user)                 somebody sits on the needle: it goes up and down, and the chick tells everybody
	  pals:Destroy()
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Plush
local Config = require(Shared.Config)
local Rules = require(Shared.Pals)
local Swap = require(script.Parent.Swap)
local SHEEP = Config.SHEEP

local SEEN = 420
local sin = math.sin

local Pals = {}
Pals.__index = Pals

function Pals.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		sheep = Swap.new(ctx, "plush/sheep_nap", "plush/sheep_wake"),
		bear = Swap.new(ctx, "plush/bear", nil),
		lids = nil,
		rows = {}, -- [recipe] = row of the tower
		glad = -1e4, -- when the pig was glad last
		knits = nil, -- { t }: somebody sits on the needle
		-- One rabbit with a big idea, and more frightened than you.
		shadow = Swap.new(ctx, "plush/shadow", "plush/bunny", { scale = 1.4 }),
		hugs = 0,
		thrown = -9,
		squeeze = 0,
	}, Pals)
end

local function near(at: Vector3, x: number, z: number, far: number): boolean
	local wx, wz = Config.at(x, z)
	return (at.X - wx) ^ 2 + (at.Z - wz) ^ 2 < far * far
end

function Pals:_shake(now: number, me: any)
	local ctx = self.ctx
	local Land = ctx:Get("Land")
	local here = near(me.at, SHEEP.x, SHEEP.z, SEEN)
	local phase, share = Rules.sheep(now)
	self.sheep:Set(here and phase ~= "naps")
	if not here then
		self.phase = nil
		return
	end
	local wx, wz = Config.at(SHEEP.x, SHEEP.z)
	local base = Land:Floor(wx, wz)
	if phase ~= self.phase then
		self.phase = phase
		local at = Vector3.new(wx, base + 160, wz)
		if phase == "looks" then
			ctx.Stage.Sound:Play("pop", { at = at, pitch = 0.7 })
		elseif phase == "shakes" then
			ctx.Stage.Sound:Play("flap", { at = at, pitch = 0.6 })
			ctx.Stage.Fx:Burst("feathers", at, { size = 6 })
		end
	end
	if self.fleece == nil then
		self.fleece = false
		for _, row in Land:Rows("plush") do
			if row.recipe == "plush/pal_sheep" then
				self.fleece = row
			end
		end
	end
	local root = self.fleece and Land:RootOf(self.fleece)
	if root and (phase == "shakes" or self.wobbles) then
		self.wobbles = phase == "shakes"
		local much = if phase == "shakes" then sin(share * math.pi) else 0
		local turn = CFrame.Angles(
			sin(now * 19) * 0.025 * much,
			sin(now * 31) * 0.07 * much,
			sin(now * 23) * 0.03 * much
		)
		root:PivotTo(Land:Place(self.fleece) * turn)
		local eyes = self.sheep:Other()
		if eyes then
			eyes:PivotTo(Land:Place(self.fleece) * turn)
		end
	end
	if
		phase == "shakes"
		and not me.busy
		and Rules.on(me.at.X - Config.LAND.x, me.at.Y, me.at.Z - Config.LAND.z, base)
	then
		if me.stuff == "plush" then
			if now - self.thrown > 0.3 then
				self.thrown = now
				ctx.Stage.Buzz("light") -- she sticks: it only rattles
			end
		elseif now - self.thrown > 1.6 then
			self.thrown = now
			local away = (me.at - Vector3.new(wx, me.at.Y, wz)) * Vector3.new(1, 0, 1)
			away = if away.Magnitude > 1 then away.Unit else Vector3.xAxis
			ctx:Get("Mount"):Fling(SHEEP.throws[1], away.X * SHEEP.throws[2], away.Z * SHEEP.throws[2])
			ctx.Stage.Sound:Play("whoosh", { at = me.at })
		end
	end
end

-- A thing of the tower and its picture, as long as it stands there.
function Pals:_thing(recipe: string): (any, any)
	local Land = self.ctx:Get("Land")
	if self.rows[recipe] == nil then
		self.rows[recipe] = false
		local x, z = Config.at(SHEEP.x, SHEEP.z)
		for _, row in Land:Rows("plush") do
			local at = row.recipe == recipe and Land:Place(row).Position
			if at and (at.X - x) ^ 2 + (at.Z - z) ^ 2 < 60 ^ 2 then
				self.rows[recipe] = row
				break
			end
		end
	end
	local row = self.rows[recipe]
	return row, row and Land:RootOf(row)
end

function Pals:Knit(user: number)
	local ctx = self.ctx
	self.knits = { began = ctx:Now() } -- by the clock: whoever comes back later has missed it
	local x, z = Config.at(SHEEP.x, SHEEP.z)
	local at = Vector3.new(x, ctx:Get("Land"):Floor(x, z) + 300, z)
	ctx.Stage.Sound:Play("cheer", { at = at, pitch = 1.5 })
	ctx.Stage.Fx:Burst("notes", at, { size = 4 })
	local who = Players:GetPlayerByUserId(user)
	if who and who ~= ctx.Player then
		ctx.UI.Toast({ Text = { "%s is on top of the three friends!", who.DisplayName }, Icon = "star" })
	end
end

function Pals:_tower(now: number, me: any)
	local ctx = self.ctx
	local Land = ctx:Get("Land")
	local x, z = Config.at(SHEEP.x, SHEEP.z)
	-- The pig is glad of whoever climbs up her, and wobbles.
	local on = Rules.pig(me.at.X - Config.LAND.x, me.at.Y - Land:Floor(x, z), me.at.Z - Config.LAND.z)
	if on and now - self.glad > Config.PIG.every then
		self.glad = now
		ctx.Stage.Sound:Play("giggle", { at = me.at, pitch = 0.5 })
		ctx.Stage.Fx:Burst("hearts", me.at + Vector3.new(0, 6, 0), { size = 2 })
	end
	local much = math.max(0, 1 - (now - self.glad) / 2.4)
	if much > 0 or self.glads then
		self.glads = much > 0
		local row, root = self:_thing("plush/pal_pig")
		if root then
			root:PivotTo(
				Land:Place(row) * CFrame.Angles(sin(now * 9) * 0.012 * much, 0, sin(now * 7) * 0.02 * much)
			)
		end
	end
	local knits = self.knits
	if knits then
		local t = math.max(0, now - knits.began)
		local share = t / Config.NEEDLE.seconds
		local _, _, _, stitch = Rules.needle(math.min(share, 1))
		local row, root = self:_thing("plush/needle")
		if root then
			root:PivotTo(CFrame.new(0, stitch, 0) * Land:Place(row))
		end
		local chick, body = self:_thing("plush/pal_chick")
		if body then -- three hops of joy
			local hop = if t < 1.8 then math.abs(sin(t / 0.6 * math.pi)) * 5 else 0
			body:PivotTo(CFrame.new(0, hop, 0) * Land:Place(chick))
		end
		if share >= 1 then
			self.knits = nil
		end
	end
end

function Pals:Hug(on: boolean)
	self.hugs = math.max(0, self.hugs + (if on then 1 else -1))
end

function Pals:_bear(dt: number, now: number, me: any)
	local ctx = self.ctx
	local Land = ctx:Get("Land")
	local row = self.bear:Row()
	if not row or not near(me.at, Config.HUG.x, Config.HUG.z, SEEN) then
		if self.lids then
			ctx.World.Kit:Drop(self.lids)
			self.lids = nil
		end
		return
	end
	local goal = if self.hugs > 0 then 1 else 0
	self.squeeze += (goal - self.squeeze) * math.min(1, dt * 4)
	if goal == 1 and not self.lids then
		self.lids = ctx.World.Kit:Put("plush/bear_shut", Land:Place(row), { scale = row.scale })
	elseif goal == 0 and self.lids and self.squeeze < 0.3 then
		ctx.World.Kit:Drop(self.lids)
		self.lids = nil
	end
	if self.squeeze < 0.01 and not self.moved then
		return
	end
	self.moved = self.squeeze >= 0.01
	if not self.arms then
		self.arms = {}
		for _, one in Land:Rows("plush") do
			if one.recipe == "plush/bear_arm" then
				table.insert(self.arms, one)
			end
		end
	end
	local body = Land:Place(row)
	for _, one in self.arms do
		local root = Land:RootOf(one)
		if root then
			local at = Land:Place(one)
			-- Both close towards the middle, and breathe with his heart.
			local side = if body:PointToObjectSpace(at.Position).X > 0 then 1 else -1
			local turn = -side * (0.42 + 0.03 * sin(now * 5)) * self.squeeze
			local pivot = body.Rotation + at.Position
			root:PivotTo(pivot * CFrame.Angles(0, turn, 0) * pivot:Inverse() * at)
		end
	end
end

function Pals:_bed(now: number, me: any)
	local ctx = self.ctx
	local lit = (ctx.Store:Get("global.Plush.lit") or 0) > now
	local here = near(me.at, -562, -566, SEEN)
	self.shadow:Set(here and lit)
	if (here and lit) ~= (self.lamp ~= nil) then
		if self.lamp then
			self.lamp:Destroy()
			self.lamp = nil
		else
			local x, z = Config.at(-522, -526)
			local lamp = Instance.new("Part")
			lamp.Anchored, lamp.CanCollide, lamp.CanTouch, lamp.CanQuery = true, false, false, false
			lamp.Transparency, lamp.Size = 1, Vector3.one
			lamp.Position = Vector3.new(x, ctx:Get("Land"):Floor(x, z) + 20, z)
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows =
				Color3.fromRGB(255, 226, 150), 60, 3, false
			light.Parent = lamp
			lamp.Parent = workspace
			self.lamp = lamp
			ctx.Stage.Sound:Play("surprised", { at = lamp.Position })
			ctx.Stage.Fx:Burst("stars", lamp.Position, { size = 3 })
		end
	end
	local rabbit = self.shadow:Other()
	if rabbit then
		-- It trembles, and hops once when one comes near.
		local at = ctx:Get("Land"):Place(self.shadow:Row())
		local hop = math.max(0, sin(now * 5)) * (if near(me.at, -562, -566, 70) then 3 else 0.4)
		rabbit:PivotTo(at * CFrame.new(0, hop, 0) * CFrame.Angles(0, sin(now * 37) * 0.012, 0))
	end
end

function Pals:_sock(dt: number, now: number, me: any)
	local Land = self.ctx:Get("Land")
	local off = (self.ctx.Store:Get("global.Plush.sock") or 0) > now
	if self.toe == nil then
		self.toe = false
		for _, row in Land:Rows("plush") do
			if row.recipe == "plush/sock" and row.on and row.on.recipe == "plush/foot" then
				self.toe = row
			end
		end
		self.slid = 0
	end
	local goal = if off then 1 else 0
	if not self.toe or math.abs(goal - self.slid) < 0.004 or not near(me.at, 430, 62, SEEN + 200) then
		return
	end
	self.slid += (goal - self.slid) * math.min(1, dt * 1.5)
	local root = Land:RootOf(self.toe)
	if root then
		-- It slides off over the toes and lies there on the grass.
		local at = Land:Place(self.toe)
		local down = at.Position.Y - Land:Floor(at.Position.X + 52, at.Position.Z) - 14
		root:PivotTo(CFrame.new(52 * self.slid, -down * self.slid ^ 2, 0) * at)
	end
end

function Pals:Step(dt: number, now: number, me: any)
	self:_shake(now, me)
	self:_tower(now, me)
	self:_bear(dt, now, me)
	self:_bed(now, me)
	self:_sock(dt, now, me)
end

function Pals:Destroy()
	self.sheep:Destroy()
	self.shadow:Destroy()
	if self.lids then
		self.ctx.World.Kit:Drop(self.lids)
		self.lids = nil
	end
	if self.lamp then
		self.lamp:Destroy()
		self.lamp = nil
	end
	self.hugs, self.phase, self.knits = 0, nil, nil
end

return Pals
