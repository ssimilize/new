--[[
	The crumbs, the ants and their hill, on one's own phone (shared/Sugar): only a kitten can push, only from near by they are there at all.

		local sugar = Sugar.new(ctx)
		sugar:Step(at, beat, dt)        every frame near the lagoon          sugar:Clear()
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Place = require(Shared.Place)
local Rules = require(Shared.Sugar)

local Sugar = {}
Sugar.__index = Sugar

local SEE, GONE = 150, 190 -- studs
local X, Z = Place.X + Rules.X, Place.Z + Rules.Z
local PINK, GOLD = Color3.fromRGB(255, 190, 225), Color3.fromRGB(255, 220, 120)
-- The castle on the hill: four towers and one on top, in studs from its foot, and how large.
local TOWERS = {
	{ -1.7, 3.3, 0, 0.62 },
	{ 1.7, 3.3, 0, 0.62 },
	{ 0, 3.3, 1.6, 0.62 },
	{ 0, 3.6, -1.4, 0.66 },
	{ 0, 5.6, 0, 0.8 },
}

function Sugar.new(ctx: any): any
	return setmetatable({ ctx = ctx, run = nil, turns = {}, places = {}, rolled = 0, cheer = nil }, Sugar)
end

function Sugar:_ground(x: number, z: number): number
	return self.ctx:Get("Land"):Height(X + x, Z + z)
end

function Sugar:_build()
	local Kit = self.ctx.World.Kit
	self.run, self.crumbs, self.ants, self.turns, self.rolled = Rules.new(), {}, {}, {}, 0
	local hx = Rules.B + 2.5
	self.base = CFrame.new(X + hx, self:_ground(hx, 0), Z)
	self.hill = Kit:Put("jelly/anthill", self.base, {})
	for n, crumb in self.run.crumbs do
		self.crumbs[n] = Kit:Put(
			"jelly/sugar",
			CFrame.new(X + crumb.x, self:_ground(crumb.x, crumb.z) + Rules.R, Z + crumb.z),
			{}
		)
		self.turns[n] = CFrame.new()
	end
	for i = 1, Rules.ANTS do
		self.ants[i] = Kit:Put("jelly/ant", self.base, { shadow = false })
	end
end

function Sugar:_home(count: number, thing: any)
	local Stage = self.ctx.Stage
	local tower = TOWERS[count]
	local at = self.base * CFrame.new(tower[1], tower[2], tower[3])
	-- A smaller one of the same sugar takes its place in the castle.
	for n, one in self.crumbs do
		if one == thing then
			self.ctx.World.Kit:Drop(one)
			self.crumbs[n] = self.ctx.World.Kit:Put("jelly/sugar", at, { scale = tower[4], shadow = false })
		end
	end
	Stage.Sound:Note(count * 2)
	Stage.Sound:Play("pop", { at = at.Position, pitch = 1.3 })
	Stage.Fx:Burst("sparkle", at.Position, { size = 2, colour = PINK })
end

function Sugar:_did(what: string, n: number, beat: number)
	local Stage = self.ctx.Stage
	if what == "rolls" then
		self.rolled += 1
		Stage.Sound:Play(
			"tick",
			{ at = self.crumbs[n]:GetPivot().Position, pitch = 0.8 + 0.1 * (self.rolled % 5), volume = 0.4 }
		)
	elseif what == "road" then
		local at = self.crumbs[n]:GetPivot().Position
		Stage.Sound:Play("squeak", { at = at, pitch = 1.9 })
		Stage.Fx:Burst("ring", at - Vector3.new(0, 1.6, 0), { size = 2.4, colour = GOLD })
		Stage.Buzz("light")
	elseif what == "home" then
		for index, crumb in self.run.crumbs do
			if crumb.home == n then
				self:_home(n, self.crumbs[index])
			end
		end
	else
		self.cheer = beat
		local top = self.base.Position + Vector3.new(0, 7, 0)
		Stage.Sound:Play("cheer", { at = top, pitch = 1.6 })
		Stage.Fx:Burst("confetti", top, { size = 5 })
		task.spawn(function()
			self.ctx.Net:Request("Sugar")
		end)
	end
end

function Sugar:Step(at: Vector3, beat: number, dt: number)
	local x, z = at.X - X, at.Z - Z
	local far = math.sqrt(x * x + z * z)
	if not self.run then
		if far > SEE then
			return
		end
		self:_build()
	elseif far > GONE then
		self:Clear()
		return
	end
	local Mount = self.ctx:Get("Mount")
	local seen = Mount:Seen(self.ctx.Player.UserId)
	local me = nil
	if seen and Mount:Size() == 0 and not Mount:Busy() and at.Y - self:_ground(x, z) < 2 * Rules.R then
		me = { x = x, z = z, vx = seen.velocity.X, vz = seen.velocity.Z }
	end
	local before = {}
	for n, crumb in self.run.crumbs do
		before[n] = { crumb.x, crumb.z }
	end
	for _, did in Rules.step(self.run, dt, beat, me) do
		self:_did(did[1], did[2], beat)
	end
	-- the crumbs
	local bearers, load = 0, nil
	for n, crumb in self.run.crumbs do
		if crumb.home then
			continue
		end
		local cx, cz, up = crumb.x, crumb.z, 0
		if crumb.since then
			local px, pz, hop = Rules.carried(crumb, beat)
			cx, cz, up =
				px, crumb.z + (pz - crumb.z) * math.min(1, (beat - crumb.since) / 1.5), 0.9 + hop * 0.35
			crumb.z = if beat - crumb.since > 1.5 then 0 else crumb.z
			bearers += 1
			load = load or cx
		else
			local dx, dz = cx - before[n][1], cz - before[n][2]
			local went = math.sqrt(dx * dx + dz * dz)
			if went > 1e-4 then
				self.turns[n] = CFrame.fromAxisAngle(Vector3.new(dz / went, 0, -dx / went), went / Rules.R)
					* self.turns[n]
			end
		end
		self.crumbs[n]:PivotTo(
			CFrame.new(X + cx, self:_ground(cx, cz) + Rules.R * 0.9 + up, Z + cz) * self.turns[n]
		)
	end
	-- the ants: four under the first crumb that is on its way, the others go on looking
	local happy = self.cheer and beat - self.cheer < 8
	for i, ant in self.ants do
		local ax, az, way, hop = Rules.ant(i, beat)
		if load and i <= 4 then
			ax, az, way = load + (if i % 2 == 0 then 1 else -1), if i > 2 then 1 else -1, 1
		end
		local up = if happy then math.abs(math.sin((beat + i * 0.25) * math.pi)) * 1.6 else hop * 0.3
		ant:PivotTo(
			CFrame.new(X + ax, self:_ground(ax, az) + up, Z + az) * CFrame.Angles(0, way * math.pi / 2, 0)
		)
	end
	return bearers
end

function Sugar:Clear()
	if not self.run then
		return
	end
	local Kit = self.ctx.World.Kit
	for _, list in { self.crumbs, self.ants, { self.hill } } do
		for _, thing in list do
			Kit:Drop(thing)
		end
	end
	self.run, self.crumbs, self.ants, self.hill, self.cheer = nil, nil, nil, nil, nil
end

return Sugar
