--[[
	Ways: what one Hill does on its way and no other does. A row says it (`ways`), the rules know nothing of it: all of this is a picture of
	`leg` and `mood`, the same for everybody.

	  house = "hop"       from one end of a leg to the other in jumps; her shadow lies where she comes down, and there a bed of flowers shoots
	                      up that throws whoever is small
	  kitten = "tulip"    a tulip stands on each of its hiding places, and one of them has to sneeze

		Ways.new(ctx, row, height) -> way
		way:Step(place: CFrame, now, see) -> CFrame     where it is drawn       way:Destroy()
]]

local Event = require(game:GetService("ReplicatedStorage").Systems.Hills.Event)

local Ways = {}
Ways.__index = Ways

local JUMP, HIGH = 46, 24 -- studs of one jump, and how high
local THROW = 24 -- so near one is thrown
local SNEEZE = 2.6
local floor, max, sin, sqrt = math.floor, math.max, math.sin, math.sqrt

function Ways.new(ctx: any, row: any, height: (number, number) -> number): any
	return setmetatable(
		{ ctx = ctx, row = row, height = height, ways = row.ways or {}, tulips = {}, beds = {} },
		Ways
	)
end

function Ways:_kit(name: string, at: CFrame, scale: number?): any
	return self.ctx.World.Kit:Put(name, at, { scale = scale })
end

-- ─── hop ─────────────────────────────────────────────────────────────────────────────

function Ways:_shadow(at: Vector3?, wide: number)
	if not self.shade then
		local part = Instance.new("Part")
		part.Name = "HillShadow"
		part.Shape = Enum.PartType.Cylinder
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.fromRGB(26, 52, 40)
		part.Anchored, part.CastShadow = true, false
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Parent = workspace
		self.shade = part
	end
	self.shade.Transparency = if at then 0.55 else 1
	if at then
		self.shade.Size = Vector3.new(0.3, wide, wide)
		self.shade.CFrame = CFrame.new(at + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	end
end

function Ways:_land(at: Vector3, now: number)
	local Stage = self.ctx.Stage
	Stage.Fx:Burst("petals", at + Vector3.new(0, 4, 0), { size = 5, ground = at.Y })
	Stage.Fx:Burst("dust", at, { size = 5, ground = at.Y })
	Stage.Sound:Play("step.giant", { at = at })
	table.insert(self.beds, { thing = self:_kit("toon/flowers", CFrame.new(at), 1.6), at = at, since = now })
	local Mount = self.ctx:Get("Mount")
	local mine = Mount and Mount:Place()
	if mine and Mount:Size() <= 1 and (mine.Position - at).Magnitude < THROW then
		local out = (mine.Position - at) * Vector3.new(1, 0, 1)
		out = if out.Magnitude > 1 then out.Unit else Vector3.xAxis
		Mount:Fling(62, out.X * 26, out.Z * 26)
	end
end

function Ways:_hop(place: CFrame, now: number, see: any): CFrame
	local leg = see.leg
	local long = sqrt((leg.x1 - leg.x0) ^ 2 + (leg.z1 - leg.z0) ^ 2)
	local many = max(1, math.round(long / JUMP))
	local share = math.clamp((now - leg.at) / max(leg.till - leg.at, 0.01), 0, 1)
	local n = math.min(many - 1, floor(share * many))
	local going = see.mood == "run" and long > 6 and share < 1
	local key = leg.at .. "/" .. (if going then n else many)
	if key ~= self.jump then
		if self.jump and self.up then
			self:_land(Vector3.new(place.X, self.height(place.X, place.Z), place.Z), now)
		end
		self.jump, self.up = key, going
	end
	if not going then
		self:_shadow(nil, 0)
		return place
	end
	local t = share * many - n
	local x, z = Event.at(leg, leg.at + (leg.till - leg.at) * (n + 1) / many)
	self:_shadow(Vector3.new(x, self.height(x, z), z), 14 + 14 * t)
	return place + Vector3.new(0, sin(t * math.pi) * HIGH, 0)
end

-- ─── tulip ───────────────────────────────────────────────────────────────────────────

function Ways:_garden(now: number, see: any)
	local on = see.size == 0 and see.mood == "hide"
	if on and #self.tulips == 0 then
		for i, p in self.row.hides do
			local at = CFrame.new(p[1], self.height(p[1], p[2]), p[2]) * CFrame.Angles(0, i * 1.9, 0)
			table.insert(self.tulips, { thing = self:_kit("toon/posy_tulip", at), at = at })
		end
	elseif not on then
		self:_mow()
	end
	local x, z = Event.at(see.leg, now)
	local sits = now >= see.leg.till
	for i, one in self.tulips do
		local lean, up = 0.05 * sin(now * 1.4 + i), 0
		if sits and (one.at.X - x) ^ 2 + (one.at.Z - z) ^ 2 < 9 then
			-- It tickles, it tickles more, atchoo.
			local t = (now - see.leg.till) % SNEEZE / SNEEZE
			lean = sin(now * 34) * 0.12 * t * t
			up = if t < 0.12 then 1 - t / 0.12 else 0
			local count = floor((now - see.leg.till) / SNEEZE)
			if count > 0 and count ~= self.sneezed then
				self.sneezed = count
				local at = one.at.Position + Vector3.new(0, 9, 0)
				self.ctx.Stage.Fx:Burst("petals", at, { size = 1.4 })
				self.ctx.Stage.Sound:Play("poof", { at = at })
				self.ctx.Stage.Sound:Voice(self.row.line, "surprised", { kg = 1, at = at })
			end
		end
		one.thing:PivotTo(one.at * CFrame.new(0, up * 1.6, 0) * CFrame.Angles(lean - up * 0.3, 0, lean))
	end
end

function Ways:_mow()
	for _, one in self.tulips do
		self.ctx.World.Kit:Drop(one.thing)
	end
	table.clear(self.tulips)
	self.sneezed = nil
end

-- ─────────────────────────────────────────────────────────────────────────────────────

function Ways:Step(place: CFrame, now: number, see: any): CFrame
	if self.ways.kitten == "tulip" then
		self:_garden(now, see)
	end
	for i = #self.beds, 1, -1 do -- a bed shoots up and is gone after six seconds
		local bed = self.beds[i]
		local t = now - bed.since
		if t > 6 then
			self.ctx.World.Kit:Drop(bed.thing)
			table.remove(self.beds, i)
		else
			local up = math.min(1, t / 0.18) - max(0, t - 5)
			bed.thing:PivotTo(CFrame.new(bed.at - Vector3.new(0, 9 * (1 - up), 0)))
		end
	end
	if self.ways.house == "hop" then
		if see.size == 2 then
			return self:_hop(place, now, see)
		end
		self:_shadow(nil, 0)
	end
	return place
end

function Ways:Destroy()
	self:_mow()
	for _, bed in self.beds do
		self.ctx.World.Kit:Drop(bed.thing)
	end
	if self.shade then
		self.shade:Destroy()
	end
end

return Ways
