--[[
	Cave: the Hollow as one sees it. Outside a door in the flank that glows as long as it is open; inside a room of roots, lost socks that
	throw one up and crackle, a picture that lights up when somebody lands hard, and two shy ones who come out for a kitten.

		Cave.new(ctx, row) -> cave
		cave:Door(open, now)                  the door outside
		cave:Go(inside)                       I am in it now, or out again
		cave:Step(now, shy, left)              while I am inside; shy = { [n] = true } who has met me, left = seconds until it shuts
		cave:Destroy()
	Walking through the door is enough: no button, no word.
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Hollow = require(Hills.Hollow)

local Cave = {}
Cave.__index = Cave

local WARM = Color3.fromRGB(255, 214, 140)
local SOCKS = { 0xFF9CC2, 0x9ED6FF, 0xFFE07A, 0xB9F29A, 0xD6B4FF }
local sin = math.sin

function Cave.new(ctx: any, row: any): any
	return setmetatable(
		{ ctx = ctx, row = row, frame = Hollow.frame(row), kit = {}, own = {}, shyOnes = {}, asked = 0 },
		Cave
	)
end

local function glow(size: Vector3, at: CFrame, light: number?): Part
	local part = Instance.new("Part")
	part.Name = "HollowLight"
	part.Size, part.CFrame = size, at
	part.Material, part.Color = Enum.Material.Neon, WARM
	part.Anchored, part.CastShadow = true, false
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	if light then
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness = WARM, light, 1.6
		lamp.Shadows = false
		lamp.Parent = part
	end
	part.Parent = workspace
	return part
end

function Cave:Door(open: boolean, now: number)
	if open ~= (self.door ~= nil) then
		if open then
			local x, z, turn = Hollow.door(self.row)
			local y = self.ctx:Get("Land"):Floor(x, z)
			local at = CFrame.new(x, y, z) * CFrame.Angles(0, turn, 0)
			self.door = self.ctx.World.Kit:Put("hollow/door", at)
			self.mouth = glow(Vector3.new(14, 11, 0.6), at * CFrame.new(0, 5.4, -1.4), 34)
			self.ctx.Stage.Sound:Play("hill.hollow", { at = at.Position })
			self.ctx.Stage.Fx:Burst("dust", at.Position, { size = 5, ground = y })
		else
			self.ctx.World.Kit:Drop(self.door)
			self.mouth:Destroy()
			self.door, self.mouth = nil, nil
		end
	end
	if self.mouth then
		self.mouth.Color = WARM:Lerp(Color3.new(1, 1, 1), 0.15 + 0.15 * sin(now * 2.2))
	end
end

function Cave:_put(name: string, at: CFrame, options: any?): any
	local thing = self.ctx.World.Kit:Put(name, self.frame * at, options)
	table.insert(self.kit, thing)
	return thing
end

function Cave:Go(inside: boolean)
	local ctx, Mount = self.ctx, self.ctx:Get("Mount")
	if inside == (self.inside == true) then
		return
	end
	self.inside = inside
	if Mount and Mount.World then
		Mount:World(if inside then Hollow.world(self.row) else nil)
	end
	if not inside then
		self:_empty()
		return
	end
	ctx.Stage.Sound:Play("hill.hollow", {})
	self:_put("hollow/room", CFrame.new())
	self.socks = {}
	for i, t in Hollow.things(self.row) do
		local at = CFrame.new(t.x, 0, t.z) * CFrame.Angles(0, math.rad(t.turn), 0)
		local tint = Color3.fromHex(string.format("%06x", SOCKS[i % #SOCKS + 1]))
		self.socks[i] = {
			thing = self:_put("hollow/sock", at, { scale = 1.25, colour = tint }),
			at = at,
			t = t,
			hit = -9,
		}
	end
	self.picture = self:_put("hollow/picture", CFrame.new(0, 17, -46) * CFrame.Angles(math.rad(8), 0, 0))
	self.halo = glow(Vector3.new(44, 30, 0.5), self.frame * CFrame.new(0, 17, -48.5), 60)
	self.halo.Transparency = 0.9
	table.insert(self.own, self.halo)
	-- The way out: daylight.
	table.insert(
		self.own,
		glow(
			Vector3.new(16, 15, 0.5),
			self.frame * CFrame.new(0, 7, Hollow.WIDE + 3) * CFrame.Angles(0, math.pi, 0),
			60
		)
	)
	table.insert(self.own, glow(Vector3.one * 3, self.frame * CFrame.new(-26, 30, 8), 60))
	table.insert(self.own, glow(Vector3.one * 2.4, self.frame * CFrame.new(28, 27, -8), 60))
	for n, p in Hollow.shy(self.row) do
		local pet = ctx.Critters.New({ line = self.row.line, form = 1, size = 2.2, still = true })
		pet:Place(self.frame * CFrame.new(p.x, 0, p.z) * CFrame.Angles(0, math.pi, 0))
		self.shyOnes[n] = { pet = pet, x = p.x, z = p.z }
	end
end

function Cave:_empty()
	for _, thing in self.kit do
		self.ctx.World.Kit:Drop(thing)
	end
	for _, part in self.own do
		part:Destroy()
	end
	for _, one in self.shyOnes do
		one.pet:Destroy()
	end
	self.kit, self.own, self.shyOnes, self.socks = {}, {}, {}, nil
end

-- Asks once a second at most: Enter, Shy.
function Cave:_ask(action: string, args: any?)
	local now = self.ctx:Now()
	if now - self.asked > 1.1 then
		self.asked = now
		task.spawn(function()
			self.ctx.Net:Request(action, args)
		end)
	end
end

-- Outside, close to the open door, small enough: in one goes.
function Cave:Near(at: Vector3, size: number)
	local x, z = Hollow.door(self.row)
	if self.door and size <= 1 and (at.X - x) ^ 2 + (at.Z - z) ^ 2 < 9 * 9 then
		self:_ask("Enter")
	end
end

function Cave:Step(now: number, shy: any, left: number)
	local ctx, Mount = self.ctx, self.ctx:Get("Mount")
	local place = Mount and Mount:Place()
	if not self.socks or not place then
		return
	end
	local at = self.frame:PointToObjectSpace(place.Position)
	for _, sock in self.socks do
		local t = sock.t
		if
			(at.X - t.x) ^ 2 + (at.Z - t.z) ^ 2 < t.r * t.r * 0.8
			and at.Y < t.high + 1
			and now - sock.hit > 0.5
		then
			sock.hit, self.lit = now, now
			Mount:Fling(t.throw)
			local up = (self.frame * CFrame.new(t.x, t.high, t.z)).Position
			ctx.Stage.Sound:Play("bounce", { at = up })
			ctx.Stage.Fx:Burst("sparkle", up, { size = 2.4 }) -- it crackles
		end
		local s = now - sock.hit
		local press = if s < 1 then math.cos(s * 22) * math.exp(-s * 5) * 1.4 else 0
		sock.thing:PivotTo(
			self.frame * sock.at * CFrame.new(0, -press, 0) * CFrame.Angles(press * 0.05, 0, press * 0.04)
		)
	end
	local bright = math.clamp(1 - (now - (self.lit or -9)) / 5, 0, 1)
	self.halo.Transparency = 0.9 - 0.75 * bright
	self.halo.PointLight.Brightness = 0.5 + 3 * bright
	for n, one in self.shyOnes do
		local dx, dz = at.X - one.x, at.Z - one.z
		local far = math.sqrt(dx * dx + dz * dz)
		if shy and shy[n] then
			if one.pet:Doing() == nil then
				one.pet:Do("cheer", { seconds = 1.5 })
			end
		elseif Mount:Size() > 0 then
			if far < 30 and one.pet:Doing() == nil then
				one.pet:Do("shy", { seconds = 2 })
			end
		else
			one.pet:LookAt(place.Position)
			if far < 9 then
				self:_ask("Shy", { n = n })
			end
		end
	end
	if at.Z > Hollow.WIDE - 5 and math.abs(at.X) < Hollow.EXIT then
		self:_ask("Enter")
	end
	-- Before it shuts, the ceiling yawns.
	if left < 9 and left > 0 and now > (self.yawn or 0) then
		self.yawn = now + 3
		ctx.Stage.Camera:Shake(0.25)
		ctx.Stage.Sound:Voice(self.row.line, "yawn", { kg = 4000 })
	end
end

function Cave:Destroy()
	self:Go(false)
	self:Door(false, 0)
end

return Cave
