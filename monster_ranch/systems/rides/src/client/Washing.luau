--[[
	Washing: a line between two polite posts on every ranch near by. It rises when a giant comes, but never quite enough:
	she ducks, whoever rides her lies back, and now and then something of it stays on her nose.

		local washing = Washing.new(world)      washing:Step(dt, mounts)      washing:Destroy()
]]

local replicated = game:GetService("ReplicatedStorage")
local Sky = require(replicated.Content.Sky)
local Spots = require(replicated.Systems.Rides.Spots)

local Washing = {}
Washing.__index = Washing

local NEAR, FAR = 170, 200
local THINGS = { { "sock", -9.5 }, { "pants", -4 }, { "shirt", 2.6 }, { "cap", 8.6 } }
local WORN, BACK = 2.8, 0.9 -- seconds on her nose, seconds in the air
local SAG = 1.6

function Washing.new(world: any)
	return setmetatable({ world = world, lines = {}, time = 0, look = 0 }, Washing)
end

function Washing:_put(name: string, scale: number?): any
	return self.world.ctx.World.Kit:Put(
		"toon/ride_" .. name,
		CFrame.identity,
		{ parent = self.world.folder, scale = scale, shadow = false }
	)
end

function Washing:_build(slot: number)
	local line: any = {
		frame = Sky.plot(slot) * CFrame.new(Spots.LINE),
		high = Spots.LINE_HIGH,
		speed = 0,
		posts = { self:_put("post"), self:_put("post") },
		rope = self:_put("rope"),
		things = {},
	}
	for index, row in THINGS do
		line.things[index] = { name = row[1], x = row[2], body = self:_put(row[1]), angle = 0, turn = 0 }
	end
	self.lines[slot] = line
end

function Washing:_drop(slot: number)
	local line, Kit = self.lines[slot], self.world.ctx.World.Kit
	self.lines[slot] = nil
	if line.ducks then
		line.ducks:Duck(false)
	end
	for _, thing in { line.posts[1], line.posts[2], line.rope } do
		Kit:Drop(thing)
	end
	for _, thing in line.things do
		if thing.letGo then
			thing.letGo()
		end
		if thing.worn then
			Kit:Drop(thing.worn)
		end
		if thing.body then
			Kit:Drop(thing.body)
		end
	end
end

local function peg(line: any, thing: any): CFrame
	local u = thing.x / Spots.LINE_HALF
	return line.frame * CFrame.new(thing.x, line.high - SAG * (1 - u * u), 0)
end

-- It stays on her nose, she walks on blind, shakes it off, and it flies back to its pegs.
function Washing:_catch(line: any, thing: any, mount: any)
	local ctx, body = self.world.ctx, mount.Body
	ctx.World.Kit:Drop(thing.body)
	thing.body = nil
	thing.worn = self:_put(thing.name, body.height / 6.5)
	thing.letGo = body:Attach(
		thing.worn,
		"eyes",
		CFrame.new(0, body.height * 0.09, -body.height * 0.05) * CFrame.Angles(0, math.pi, 0)
	)
	thing.on, thing.t = mount, 0
	line.last = mount
	ctx.Stage.Sound:Play("flap", { at = body.place.Position })
	ctx.Stage.Sound:Play("giggle", { at = body.place.Position, volume = 0.7 })
end

function Washing:_worn(line: any, thing: any, dt: number)
	local ctx = self.world.ctx
	thing.t += dt
	local body = thing.on and thing.on.Body
	if thing.letGo then
		if not body.gone and thing.t > WORN - 0.5 and not thing.shook then
			thing.shook = true
			if body:Doing() == nil then
				body:Do("shake")
			end
		end
		if body.gone or thing.t > WORN then
			thing.from = if body.gone then peg(line, thing) else thing.worn:GetPivot()
			thing.letGo()
			thing.letGo, thing.shook = nil, nil
			ctx.World.Kit:Drop(thing.worn)
			thing.worn = nil
			thing.body = self:_put(thing.name)
			thing.t = 0
			ctx.Stage.Sound:Play("whoosh", { at = thing.from.Position, pitch = 1.4, volume = 0.6 })
		end
		return
	end
	local share = thing.t / BACK
	if share >= 1 then
		thing.from, thing.on = nil, nil
		thing.turn = 6
		ctx.Stage.Sound:Play("plink", { at = peg(line, thing).Position })
		return
	end
	thing.body:PivotTo(
		thing.from:Lerp(peg(line, thing), share)
			* CFrame.Angles(0, 0, share * 4 * math.pi)
			* CFrame.new(0, 14 * share * (1 - share) * math.cos(share * 4 * math.pi), 0)
	)
end

function Washing:_step(line: any, dt: number, mounts: { any })
	local who, at, tall = nil, Vector3.zero, 0
	for _, mount in mounts do
		local place = line.frame:PointToObjectSpace(mount.Body.place.Position)
		if
			math.abs(place.X) < Spots.LINE_HALF - 0.5
			and math.abs(place.Z) < 0.9 * mount.Body.height + 9
			and mount.Body.height > tall
		then
			who, at, tall = mount, place, mount.Body.height
		end
	end
	-- Up it goes with a little too much good will.
	local want = if who then math.max(Spots.LINE_HIGH, 0.92 * tall + SAG) else Spots.LINE_HIGH
	line.speed += ((want - line.high) * 70 - line.speed * 9) * math.min(dt, 0.05)
	line.high += line.speed * math.min(dt, 0.05)
	local ducks = if who and math.abs(at.Z) < 0.4 * tall + 2 then who else nil
	if ducks ~= line.ducks then
		if line.ducks then
			line.ducks:Duck(false)
		end
		line.ducks = ducks
		if ducks then
			ducks:Duck(true)
			self.world.ctx.Stage.Sound:Play("creak", { at = ducks.Body.place.Position, volume = 0.5 })
		else
			line.last = nil
		end
	end
	local crossed = who and line.side and (at.Z > 0) ~= line.side and math.abs(at.Z) < tall
	line.side = if who then at.Z > 0 else nil
	if crossed then
		local best, near = nil, 4.5
		for _, thing in line.things do
			if thing.body and not thing.from then
				local far = math.abs(thing.x - at.X)
				if far < 0.3 * tall + 1.5 then
					thing.turn += if at.Z > 0 then 11 else -11
				end
				if far < near then
					best, near = thing, far
				end
			end
		end
		if best and line.last ~= who then
			self:_catch(line, best, who)
		end
	end
	for index, post in line.posts do
		local side = if index == 1 then -1 else 1
		post:PivotTo(
			line.frame
				* CFrame.new(side * Spots.LINE_HALF, line.high, 0)
				* CFrame.Angles(
					0,
					if who then math.clamp(at.X * side * -0.04, -0.5, 0.5) else 0,
					side * -0.03 * math.sin(self.time * 1.3)
				)
		)
	end
	line.rope:PivotTo(line.frame * CFrame.new(0, line.high, 0))
	for index, thing in line.things do
		if thing.letGo or thing.from then
			self:_worn(line, thing, dt)
		else
			local wind = 0.16 * math.sin(self.time * 1.7 + index * 1.4)
			thing.turn += ((wind - thing.angle) * 30 - thing.turn * 2.6) * math.min(dt, 0.05)
			thing.angle = math.clamp(thing.angle + thing.turn * math.min(dt, 0.05), -1.5, 1.5)
			thing.body:PivotTo(peg(line, thing) * CFrame.Angles(-thing.angle, 0, 0))
		end
	end
end

function Washing:Step(dt: number, mounts: { any })
	self.time += dt
	self.look -= dt
	if self.look <= 0 then
		self.look = 0.5
		local feet = self.world.feet()
		for slot = 1, Sky.PLOTS do
			local far = (Sky.plot(slot) * Spots.LINE - feet).Magnitude
			if self.lines[slot] then
				if far > FAR or not self.world.taken(slot) then
					self:_drop(slot)
				end
			elseif far < NEAR and self.world.taken(slot) then
				self:_build(slot)
				break -- one in a frame is enough
			end
		end
	end
	for _, line in self.lines do
		self:_step(line, dt, mounts)
	end
end

function Washing:Destroy()
	for slot in table.clone(self.lines) do
		self:_drop(slot)
	end
end

return Washing
