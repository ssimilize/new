--[[
	Rounder: the friend Hill of a land on its walk at sunset, as one sees it (shared/Round says where). One for each land.

		local one = Rounder.new(ctx, row, bed, ground)        row of Round.List; its Bed is hidden meanwhile
		one:On(now) -> boolean                                it is not in its bed
		one:Step(now)
		one:Destroy()

	- It gets up in a cloud of dust and there is the cushion on its head already, lanterns lit; it yawns, and goes.
	- At each stop it lets down the basket past its nose and squints after it: a bell when it touches the ground, a bell when it is up.
	- Home again it goes three times round its own yawn and lies down; what was on its head is gone in a cloud of sparkles.
]]

local Round = require(game:GetService("ReplicatedStorage").Systems.Hills.Round)

local Rounder = {}
Rounder.__index = Rounder

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local SEEN = 1100 -- studs
local HOOK, HANDLE = V(0, 15.6, Round.OUT), V(0, 15.4, 0) -- of the crane, of the basket
local LIGHT = Color3.fromRGB(255, 214, 150)

function Rounder.new(ctx: any, row: any, bed: any, ground: (number, number) -> number): any
	local self =
		setmetatable({ ctx = ctx, row = row, bed = bed, ground = ground, there = false, bells = 1 }, Rounder)
	local Mount = ctx:Get("Mount")
	if Mount and Mount.Frames then
		for name, room in { Head = Round.HEAD, Basket = Round.BASKET } do
			local where = if name == "Head" then Round.head else Round.basket
			Mount:Frames("round_" .. string.lower(name) .. "_" .. row.land, function(now)
				local at = self:_at()
				return if at then where(row, at, now, ground) else nil
			end, room)
		end
	end
	return self
end

function Rounder:_at(): number?
	local all = self.ctx.Store:Get("global.Hills.rounds") -- no string for each of these questions
	return all and all[self.row.land] or nil
end

function Rounder:On(now: number): boolean
	local at = self:_at()
	return at ~= nil and now < Round.till(self.row, at)
end

function Rounder:Names(): { string }
	return { "round/head_" .. self.row.land, "round/basket_" .. self.row.land }
end

function Rounder:_dust(at: Vector3)
	for i = 1, 9 do
		local a = i / 9 * 6.283
		self.ctx.Stage.Fx:Burst(
			"smoke",
			at + V(math.cos(a) * 66, 8, math.sin(a) * 66),
			{ size = 26, ground = at.Y }
		)
	end
end

function Rounder:_make()
	local ctx, Kit = self.ctx, self.ctx.World.Kit
	self.there = true
	self.pet =
		ctx.Critters.New({ line = self.row.hill.line, form = 4, size = 150, still = true, detail = "full" })
	self.head = Kit:Put("round/head_" .. self.row.land, C(0, -500, 0))
	self.basket = Kit:Put("round/basket_" .. self.row.land, C(0, -500, 0))
	local rope = Instance.new("Part")
	rope.Name, rope.Shape = "HillRope", Enum.PartType.Cylinder
	rope.Color, rope.Material = Color3.fromRGB(255, 241, 217), Enum.Material.SmoothPlastic
	rope.Anchored, rope.CastShadow = true, false
	rope.CanCollide, rope.CanQuery, rope.CanTouch = false, false, false
	local lamp = Instance.new("PointLight") -- it hangs in the basket, where the rope ends
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = LIGHT, 34, 1.4, false
	lamp.Parent = rope
	rope.Parent = workspace
	self.rope = rope
end

function Rounder:_drop()
	if not self.there then
		return
	end
	self.there = false
	local Kit = self.ctx.World.Kit
	self.pet:Destroy()
	Kit:Drop(self.head)
	Kit:Drop(self.basket)
	self.rope:Destroy()
	self.pet, self.head, self.basket, self.rope, self.act = nil, nil, nil, nil, nil
end

function Rounder:_moment(act: string, feet: Vector3, head: CFrame)
	local Stage = self.ctx.Stage
	local was = self.act
	self.act = act
	if act == "up" then
		self:_dust(feet)
		Stage.Sound:Play("hill.rise", { at = feet })
		Stage.Camera:Shake(0.5, feet)
	elseif act == "walk" and was == "up" then
		Stage.Sound:Voice(self.row.hill.line, "yawn", { kg = 4000, at = feet })
		self.pet:Mood("happy")
	elseif act == "stop" then
		Stage.Sound:Voice(self.row.hill.line, "happy", { kg = 4000, at = head.Position })
	elseif act == "down" then
		Stage.Fx:Burst("stars", head.Position + V(0, 8, 0), { size = 8 })
	end
end

function Rounder:Step(now: number)
	local ctx, row, bed = self.ctx, self.row, self.bed
	local at = self:_at()
	local eye = workspace.CurrentCamera.CFrame.Position
	if not at or not self:On(now) then
		if self.there then
			self:_dust(bed.root.Position)
			ctx.Stage.Sound:Play("hill.sleep", { at = bed.root.Position })
			self:_drop()
		end
		if self.hid then
			self.hid = false
			bed:Hole(false)
		end
		return
	end
	bed:Show(false)
	bed:Hole(true)
	self.hid = true
	local x, y, z, turn, when = Round.body(row, at, now, self.ground)
	local feet = V(x, y, z)
	if ((feet - eye) * V(1, 0, 1)).Magnitude > SEEN then
		return self:_drop()
	elseif not self.there then
		if not ctx.World.Kit:Expect(self:Names()) then
			return
		end
		self:_make()
	end
	local head = Round.head(row, at, now, self.ground) :: CFrame
	local basket = Round.basket(row, at, now, self.ground) :: CFrame
	if when.act ~= self.act then
		self:_moment(when.act, feet, head)
	end
	-- Lying down and getting up it is as deep in the meadow as its cushion is low.
	local sinks = math.min(0, head.Y - y - row.head.y)
	self.pet:Place(C(x, y + sinks, z) * A(0, turn + math.pi, 0))
	self.pet:Drive(when.pace)
	self.head:PivotTo(head)
	-- In the air the basket swings a little, never where one gets in.
	local down = Round.down(when)
	local free = 4 * down * (1 - down)
	self.basket:PivotTo(basket * A(0.05 * free * math.sin(now * 2.3), 0, 0.06 * free * math.sin(now * 1.7)))
	local a, b = head * HOOK, basket * HANDLE
	local long = (a - b).Magnitude
	self.rope.Size = V(math.max(long, 0.4), 0.7, 0.7)
	self.rope.CFrame = if long > 0.5
		then CFrame.lookAt((a + b) / 2, b, V(1, 0, 0)) * A(0, math.pi / 2, 0)
		else C(b)
	if when.act == "stop" then
		self.pet:LookAt(basket.Position)
		local bell = if down > 0.995 then 1 elseif down < 0.005 then 0 else self.bells
		if bell ~= self.bells then
			self.bells = bell
			ctx.Stage.Sound:Play("bell", { at = basket.Position, pitch = if bell == 1 then 1 else 1.5 })
			ctx.Stage.Fx:Burst(if bell == 1 then "dust" else "sparkle", basket.Position, { size = 3 })
		end
	elseif self.looked then
		self.pet:LookAt(nil)
	end
	self.looked = when.act == "stop"
	if when.pace > 4 and now > (self.puff or 0) then
		self.puff = now + 0.9
		ctx.Stage.Fx:Burst("dust", feet, { size = 7, ground = y })
	end
end

function Rounder:Destroy()
	self:_drop()
	local Mount = self.ctx:Get("Mount")
	if Mount and Mount.Frames then
		Mount:Frames("round_head_" .. self.row.land, nil)
		Mount:Frames("round_basket_" .. self.row.land, nil)
	end
end

return Rounder
