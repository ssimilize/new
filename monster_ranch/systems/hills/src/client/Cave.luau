--[[
	Cave: the Hollow as one sees it. Outside a door in the flank that glows as long as it is open; inside a room of
	its own (shared/Rooms), soft things that throw one up, things that wake when somebody is near, and two shy ones who come out for a kitten.

		Cave.new(ctx, row) -> cave
		cave:Door(open, now)                  the door outside
		cave:Go(inside)                       I am in it now, or out again
		cave:Step(now, shy, left)              while I am inside; shy = { [n] = true } who has met me, left = seconds until it shuts
		cave:Near(at, size), cave:Leaves(at) -> boolean      at = in the world: she stands at the door, she stands at the way out
		cave:Destroy()
	Walking through the door is enough: no button, no word.
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Config = require(Hills.Config)
local Hollow = require(Hills.Hollow)
local Rooms = require(Hills.Rooms)

-- The finished ones, each with a life of its own.
local DENS = {
	g_toon_1 = require(script.Parent.Bolster),
	g_toon_2 = require(script.Parent.Posy),
	g_toon_3 = require(script.Parent.Blot),
	g_plush_1 = require(script.Parent.Mizzle),
	g_plush_2 = require(script.Parent.Granny),
	g_plush_3 = require(script.Parent.Floe),
	g_jelly_1 = require(script.Parent.Burble),
	g_jelly_2 = require(script.Parent.Pancake),
	g_jelly_3 = require(script.Parent.Lamplight),
}

local Cave = {}
Cave.__index = Cave

local WARM = Color3.fromRGB(255, 214, 140)
local AWAY = CFrame.new(0, -90, 0) -- under the floor, until it is its turn
local sin = math.sin

function Cave.new(ctx: any, row: any): any
	return setmetatable({
		ctx = ctx,
		row = row,
		room = Rooms[row.key],
		frame = Hollow.frame(row),
		kit = {},
		own = {},
		shyOnes = {},
		asked = 0,
	}, Cave)
end

local function colour(hex: number): Color3
	return Color3.fromHex(string.format("%06x", hex))
end

local function glow(size: Vector3, at: CFrame, light: number?, tint: Color3?): Part
	local part = Instance.new("Part")
	part.Name = "HollowLight"
	part.Size, part.CFrame = size, at
	part.Material, part.Color = Enum.Material.Neon, tint or WARM
	part.Anchored, part.CastShadow = true, false
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	if light then
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness = tint or WARM, light, 1.6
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
	-- Nothing falls from the sky down here.
	local Land = ctx:Get("Land")
	if Land.Roof then
		Land:Roof("hollow", if inside then Hollow.roof(self.row) else nil)
	end
	if not inside then
		self:_empty()
		return
	end
	ctx.Stage.Sound:Play("hill.hollow", {})
	local light = colour(self.room.light)
	local room = self.room
	local den = Hollow.DENS[self.row.key]
	if den then
		self.den = DENS[self.row.key].new(self)
	else
		self:_put(room.room, CFrame.new())
		-- Turned a little further in each of them, so that no two have the same spots.
		self:_put("hollow/shell", CFrame.Angles(0, self.row.x, 0), { colour = colour(room.wall) })
		self:_put("hollow/path", CFrame.new(), { colour = colour(room.path) })
	end
	self:_put(
		"hollow/door",
		CFrame.new(0, 0, Hollow.WIDE + 1) * CFrame.Angles(0, math.pi, 0),
		{ scale = 1.4 }
	)
	self.socks = {}
	local soft = room.soft
	for i, t in Hollow.things(self.row) do
		local at = CFrame.new(t.x, if den then den.height(t.x, t.z) * 0.5 else 0, t.z)
			* CFrame.Angles(0, math.rad(t.turn), 0)
		local tint = if soft[3] then colour(soft[3][i % #soft[3] + 1]) else nil
		self.socks[i] = {
			thing = self:_put(
				t.thing or if i % 2 == 0 and soft.other then soft.other else soft[1],
				at,
				{ scale = if t.thing then 1 else soft[2], colour = tint }
			),
			at = at,
			t = t,
			hit = -9,
		}
	end
	self.things = {}
	for i, row in room.things do
		local at = CFrame.new(row[2], row[3], row[4]) * CFrame.Angles(0, math.rad(row[5]), 0)
		local one = { row = row, at = at, i = i, share = 0, kind = row[7] }
		local options = { scale = row[6], colour = if row.tint then colour(row.tint) else nil }
		one.thing = self:_put(row[1], if one.kind == "grow" then at * AWAY else at, options)
		if one.kind == "lamp" then
			one.lit = self:_put(row[8], at * AWAY, options)
		end
		table.insert(self.things, one)
	end
	if room.picture then
		self.picture = self:_put(
			"hollow/picture",
			CFrame.new(0, if den then 20 else 17, if den then -49.5 else -46)
				* CFrame.Angles(math.rad(8), 0, 0)
		)
	end
	self.halo = glow(
		Vector3.new(0.5, 40, 40),
		self.frame
			* CFrame.new(0, if den then 20 else 17, if den then -51.5 else -48.5)
			* CFrame.Angles(0, math.pi / 2, 0),
		60,
		light
	)
	self.halo.Shape = Enum.PartType.Cylinder
	self.halo.Transparency = if room.picture then 0.9 else 1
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
	for _, at in if den then {} else { Vector3.new(-26, 30, 8), Vector3.new(28, 27, -8) } do
		local lamp = glow(Vector3.one, self.frame * CFrame.new(at), 60, light)
		lamp.Transparency = 1 -- only its light: the stars hang there already
		table.insert(self.own, lamp)
	end
	for n, p in Hollow.shy(self.row) do
		local pet = ctx.Critters.New({ line = self.row.line, form = 1, size = 2.2, still = true })
		pet:Place(
			self.frame
				* CFrame.new(p.x, if den then den.height(p.x, p.z) else 0, p.z)
				* CFrame.Angles(0, math.pi, 0)
		)
		self.shyOnes[n] = { pet = pet, x = p.x, z = p.z }
	end
end

function Cave:_empty()
	if self.den then
		self.den:Destroy()
		self.den = nil
	end
	for _, thing in self.kit do
		self.ctx.World.Kit:Drop(thing)
	end
	for _, part in self.own do
		part:Destroy()
	end
	for _, one in self.shyOnes do
		one.pet:Destroy()
	end
	self.kit, self.own, self.shyOnes, self.socks, self.things, self.pal = {}, {}, {}, nil, nil, nil
end

-- Asks once a second at most.
function Cave:_ask(action: string, args: any?)
	local now = self.ctx:Now()
	if now - self.asked > 1.1 then
		self.asked = now
		task.spawn(function()
			self.ctx.Net:Request(action, args)
		end)
	end
end

-- Outside, close to the open door, small enough: in one goes (client/Gulp).
function Cave:Near(at: Vector3, size: number): boolean
	local x, z = Hollow.door(self.row)
	return self.door ~= nil and size <= 1 and (at.X - x) ^ 2 + (at.Z - z) ^ 2 < 9 * 9
end

-- And from the inside: where it is light.
function Cave:Leaves(at: Vector3): boolean
	local p = self.frame:PointToObjectSpace(at)
	return p.Z > Hollow.WIDE - 5 and math.abs(p.X) < Hollow.EXIT
end

-- Everything in here that is not only a thing. at = where I am, in the frame of the cave.
function Cave:_live(now: number, at: Vector3)
	local Stage = self.ctx.Stage
	local dt = math.clamp(now - (self.was or now), 0, 0.1)
	self.was = now
	for _, one in self.things do
		local kind, home = one.kind, one.at
		local far = (Vector3.new(at.X, 0, at.Z) - Vector3.new(home.X, 0, home.Z)).Magnitude
		local place
		if kind == "grow" then
			-- Up out of the ground, a little too far, and back when one is gone.
			one.share = math.clamp(one.share + dt * (if far < 19 then 0.9 else -0.25), 0, 1)
			local u = one.share
			local up = u + 0.16 * sin(u * math.pi) * u
			place = home
				* CFrame.new(0, -26 * one.row[6] * (1 - up), 0)
				* CFrame.Angles(0.05 * sin(now * 2 + one.i), 0, 0.04 * sin(now * 1.6))
		elseif kind == "hop" then
			one.share = if far < 15 then math.min(1, one.share + dt * 3) else math.max(0, one.share - dt)
			if one.share > 0 or not one.still then
				local beat = math.abs(sin(now * 6 + one.i))
				place = home
					* CFrame.new(0, 2.4 * beat * one.share, 0)
					* CFrame.Angles(0, 0, 0.16 * sin(now * 9 + one.i) * one.share)
				one.still = one.share == 0
			end
		elseif kind == "lamp" then
			if far < 13 and not one.on then
				one.on = true
				one.thing:PivotTo(self.frame * home * AWAY)
				one.lit:PivotTo(self.frame * home)
				Stage.Sound:Play("light", { at = (self.frame * home).Position })
			end
		elseif kind == "walk" then
			local a = now / one.row[8] * 2 * math.pi + math.rad(one.row[5])
			place = CFrame.new(math.cos(a) * 45, 0.8 * math.abs(sin(now * 5 + one.i)), sin(a) * 45)
				* CFrame.Angles(0, -a, 0.06 * sin(now * 5))
		elseif kind == "swing" then
			place = home
				* CFrame.new(0, sin(now * 0.8 + one.i), 0)
				* CFrame.Angles(0, now * 0.3 + one.i, 0.12 * sin(now * 1.3 + one.i))
		elseif kind == "rain" then
			place = home * CFrame.new(2 * sin(now * 0.5 + one.i), 0.8 * sin(now + one.i), 0)
			if now > (one.next or 0) then
				one.next = now + 0.9 + one.i % 3 * 0.3
				local under = self.frame * Vector3.new(home.X, home.Y - 4, home.Z)
				Stage.Fx:Burst(one.row[8], under, { size = 1.2, ground = self.frame.Y })
			end
		elseif kind == "pal" then
			if not self.pal and far < 6 then
				self.pal = one
				Stage.Sound:Play("star", { at = (self.frame * home).Position })
			end
			local high = one.row[8] + (if one.row[8] > 0 then 0.8 * sin(now * 2.2 + one.i) else 0)
			local want = if self.pal == one and at.Z < Hollow.WIDE - 14
				then Vector3.new(at.X + 5 * sin(now * 0.7), high, at.Z + 5 * math.cos(now * 0.7))
				else Vector3.new(home.X, high, home.Z)
			one.now = (one.now or want):Lerp(want, math.min(1, dt * 3))
			local look = Vector3.new(at.X - one.now.X, 0, at.Z - one.now.Z)
			place = if look.Magnitude > 0.5
				then CFrame.lookAt(one.now, one.now - look) -- a face is on +z
				else CFrame.new(one.now)
		end
		if place then
			one.thing:PivotTo(self.frame * place)
		end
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
	self:_live(now, at)
	if self.den then
		self.den:Step(now, at)
	end
	local bright = math.clamp(1 - (now - (self.lit or -9)) / 5, 0, 1)
	self.halo.Transparency = if self.room.picture then 0.9 - 0.75 * bright else 1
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
	-- Twenty seconds before it shuts it snores, louder and louder; then the ceiling yawns.
	if left < Config.SNORE and left >= 9 and now > (self.snore or 0) then
		self.snore = now + 2.6
		local loud = 1 - (left - 9) / (Config.SNORE - 9)
		ctx.Stage.Sound:Voice(self.row.line, "snore", { kg = 4000, volume = 0.6 + 0.8 * loud })
		ctx.Stage.Camera:Shake(0.05 + 0.12 * loud)
	end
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
