--[[
	Clods: what flies when somebody comes down hard is a piece of this ground: clods with their grass, petals and pebbles in the
	meadow, drops in the jelly, stuffing and buttons in the cloth (shared/Kit/Field). MOST at once. They fly, hop, roll and lie
	there for a moment, the grass up, before the ground takes them back. In the coordinates of the land; a land without a row here keeps the plain debris of the stage.

		local clods = Clods.new(ctx, land, folder, floor)      floor = fn(x, z) -> height
		clods:Throw(place, element) -> boolean                 the stage asks instead of throwing blocks (Fx.Throw)
		clods:Step(dt) -> busy      clods:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)

local MOST = 8
local LIE, GONE = 1.5, 0.3 -- seconds that it lies there, and that it takes to vanish
local PULL = 60
local HIGH = 0.085 -- of the picture, at most
local NEAR = 9 -- times its size from the lens: nearer it would cover the picture
local AWAY = CFrame.new(0, -5000, 0)
local WEDGE = 2 * math.tan(math.rad(55 / 2))

-- { name, size, light = it sails and does not hop }
local KINDS = {
	toon = {
		{ "toon/ring_clod", 1.3 },
		{ "toon/ring_petal", 0.55, true },
		{ "toon/ring_clod", 0.9 },
		{ "toon/ring_blade", 0.9, true },
		{ "toon/ring_pebble", 0.6 },
		{ "toon/ring_clod_daisy", 1.15 },
		{ "toon/ring_blade", 0.7, true },
		{ "toon/ring_petal", 0.45, true },
	},
	jelly = {
		{ "jelly/ring_drop", 0.9 },
		{ "jelly/ring_gum", 0.8 },
		{ "jelly/ring_drop", 0.6 },
		{ "jelly/stuff_bit", 0.75 },
	},
	plush = {
		{ "plush/ring_fluff", 1.2, true },
		{ "plush/ring_button", 0.85 },
		{ "plush/ring_fluff", 0.8, true },
		{ "plush/stuff_bit", 0.75 },
	},
}

local Clods = {}
Clods.__index = Clods

function Clods.names(land: string): { string }
	local names = {}
	for _, kind in KINDS[land] or {} do
		table.insert(names, kind[1])
	end
	return names
end

function Clods.new(ctx, land: string, folder: Instance, floor: (number, number) -> number): any
	local kinds = KINDS[land]
	return setmetatable({
		kit = ctx.World.Kit,
		folder = folder,
		floor = floor,
		kinds = kinds,
		names = Clods.names(land),
		list = {},
		turn = 0,
		rng = Rng.new(7),
	}, Clods)
end

function Clods:Throw(place: any, element: any): boolean
	if not self.kinds then
		return false
	end
	local camera = workspace.CurrentCamera
	local rng, s = self.rng, place.size
	local from = place.cframe.Position
	local away = if camera then (camera.CFrame.Position - from).Magnitude else 50
	local most = HIGH * away * WEDGE
	local n = math.clamp(math.round((element.n or 6) * 0.5 * place.count), 1, 6)
	for _ = 1, n do
		if #self.list >= MOST then
			break
		end
		self.turn = self.turn % #self.kinds + 1
		local kind = self.kinds[self.turn]
		local size = math.min((element.size or 0.5) * 1.7 * s, most) * kind[2] * rng:Float(0.85, 1.15)
		local angle, steep = rng:Float(0, 2 * math.pi), rng:Float(0.75, 1.2)
		local pace = rng:Float(element.speed[1], element.speed[2])
			* s ^ 0.6
			* (if kind[3] then 0.75 else 0.95)
		local thing =
			self.kit:Put(kind[1], CFrame.new(from), { scale = size, parent = self.folder, shadow = false })
		table.insert(self.list, {
			thing = thing,
			size = size,
			light = kind[3] == true,
			at = from
				+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * s * 0.7
				+ Vector3.new(0, size * 0.6, 0),
			go = Vector3.new(
				math.cos(angle) * math.cos(steep),
				math.sin(steep),
				math.sin(angle) * math.cos(steep)
			) * pace,
			turn = CFrame.Angles(0, angle, 0),
			spin = Vector3.new(rng:Float(-1, 1), rng:Float(-0.4, 0.4), rng:Float(-1, 1))
				* 9
				/ math.max(s, 0.3) ^ 0.4,
			pull = PULL * math.max(s, 0.1) ^ 0.3 * (if kind[3] then 0.45 else 1),
			hops = 0,
			t = 0,
			lies = nil,
			yaw = angle,
		})
	end
	return true
end

function Clods:Step(dt: number): boolean
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else nil
	for i = #self.list, 1, -1 do
		local one = self.list[i]
		one.t += dt
		local low = self.floor(one.at.X, one.at.Z) + one.size * (if one.light then 0.12 else 0.36)
		if not one.lies then
			one.go -= Vector3.new(0, one.pull * dt, 0)
			if one.light and one.go.Y < 0 then -- it sails: slowly, from side to side
				local slow = math.exp(-dt * 3)
				one.go = Vector3.new(one.go.X * slow, math.max(one.go.Y, -one.pull * 0.16), one.go.Z * slow)
				one.at += Vector3.new(math.sin(one.t * 5 + one.yaw) * one.size * 1.4 * dt, 0, 0)
			end
			one.at += one.go * dt
			one.turn *= CFrame.Angles(one.spin.X * dt, one.spin.Y * dt, one.spin.Z * dt)
			if one.at.Y <= low and one.go.Y < 0 then
				one.at = Vector3.new(one.at.X, low, one.at.Z)
				one.hops += 1
				if one.light then
					one.lies, one.go = 0, Vector3.zero
				elseif one.hops <= 2 and one.go.Y < -one.size * 2 then
					one.go = Vector3.new(one.go.X * 0.62, -one.go.Y * 0.4, one.go.Z * 0.62)
				else
					one.lies, one.go = 0, Vector3.new(one.go.X, 0, one.go.Z)
				end
			end
		else
			one.lies += dt
			local pace = one.go.Magnitude
			if pace > 0.05 * one.size then -- it rolls out: as far round as it goes
				one.go *= math.exp(-dt * 4.5)
				one.at += one.go * dt
				one.at = Vector3.new(one.at.X, low, one.at.Z)
				local way = one.go.Unit
				local axis = Vector3.new(way.Z, 0, -way.X)
				one.turn = CFrame.fromAxisAngle(axis, pace * dt / (one.size * 0.42)) * one.turn
			end
			-- and comes to rest the right way up, as things do that want to go on growing
			local up = CFrame.Angles(0, one.yaw, 0) * CFrame.Angles(0.14, 0, -0.1)
			one.turn = one.turn:Lerp(up, 1 - math.exp(-dt * (if one.lies > 0.25 then 11 else 3)))
		end
		local left = LIE + GONE - (one.lies or 0)
		if left <= 0 or one.t > 7 or eye and (one.at - eye).Magnitude < NEAR * one.size then
			table.remove(self.list, i)
			self:_drop(one)
		else
			if left < GONE then
				one.at -= Vector3.new(0, one.size * 1.3 / GONE * dt, 0) -- the ground takes it back
			end
			one.thing:PivotTo(CFrame.new(one.at) * one.turn.Rotation)
		end
	end
	return #self.list > 0
end

function Clods:_drop(one: any)
	one.thing:PivotTo(AWAY)
	self.kit:Drop(one.thing)
end

function Clods:Destroy()
	for _, one in self.list do
		self:_drop(one)
	end
	table.clear(self.list)
end

return Clods
