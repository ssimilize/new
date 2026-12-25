--[[
	Pancake sumo, as one sees it: a pan as wide as a pond, a pancake in it, and somebody round who stamps in the middle and beckons. When
	he leans back a wet streak of butter runs ahead of him: there he will go. Whoever is hit flies out of the pan and lands on her
	bottom; he himself goes over the rim just as well, and climbs back in smaller company every time, for somebody eats at the pancake.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Sumo)
local Duel = require(script.Parent.Parent.Duel)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local MADE = 30 -- studs of the pancake as it is built, from the middle to its edge
local TOP = 0.8 -- how high one stands on it
local DESK = 1.1 -- where he stands while two others push: beside the pan, looking in
local BUTTER = Color3.fromRGB(255, 236, 120)

local Sumo = {}
Sumo.__index = Sumo

function Sumo.new(shelf: any, place: any, state: any)
	local base = CF(place.x, shelf.Ground(place.x, place.z), place.z)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		time = 0,
		base = base,
		wide = Plan.wide(1),
		berries = {},
		stamps = 0,
		steam = 0,
		phase = "wait",
	}, Sumo) :: any
	self.pan = shelf.Kit:Put("toon/task_pan", base * TURN(0, place.turn or 0, 0))
	self.spatula = shelf.Kit:Put(
		"toon/task_spatula",
		base * TURN(0, (place.turn or 0) + 2.2, 0) * CF(0, 0, Plan.PAN + 9) * TURN(0, math.pi, 0.09)
	)
	local streak = Instance.new("Part")
	streak.Name, streak.Anchored, streak.CanCollide, streak.CanQuery, streak.CanTouch =
		"Butter", true, false, false, false
	streak.Material, streak.Color, streak.CastShadow, streak.Transparency =
		Enum.Material.SmoothPlastic, BUTTER, false, 1
	streak.Reflectance = 0.1
	streak.Parent = workspace
	self.streak = streak
	self:Show(state)
	return self
end

function Sumo:_clear()
	for _, berry in self.berries do
		self.shelf.Kit:Drop(berry.model)
	end
	self.berries = {}
	if self.thing then
		self.thing:Destroy()
		self.thing = nil
	end
end

function Sumo:Show(state: any)
	local now, shelf = state.now, self.shelf
	if self.seed ~= now.seed then
		self:_clear()
		self.seed, self.plan = now.seed, Plan.make(now.seed)
		for n, berry in self.plan.berries do
			local at = self.base * CF(berry.x, TOP, berry.z)
			self.berries[n] = { at = at, hit = -9, model = shelf.Kit:Put("toon/task_berry", at) }
		end
		self.thing =
			Thing.new(shelf, { line = self.plan.line, form = 3, size = 8, own = false, still = true }, 1)
	end
	if now.duel and not self.duel then
		self.duel = Duel.new(shelf, self.place, self.base * CF(0, TOP, 0))
	elseif not now.duel and self.duel then
		self.duel:Destroy()
		self.duel = nil
	end
	if self.duel then
		self.duel:Show(now.duel)
	end
	if self.fell ~= now.fell and now.fell then
		self:_over(now)
	elseif self.n and self.n > 0 and now.n == 0 and state.till == false then
		-- he has won, or nobody is there any more
		self.proud = self.time
	end
	self.n, self.fell = now.n, now.fell
	self.now, self.done = now, state.till ~= false
end

function Sumo:_at(x: number, z: number): Vector3
	return (self.base * CF(x, TOP, z)).Position
end

-- He goes over the rim.
function Sumo:_over(now: any)
	local x, z = Plan.at(now, self.shelf.Now())
	local stage, at = self.shelf.Stage, self:_at(x, z)
	stage.Sound:Voice(self.plan.line, "surprised", { at = at, body = now.size })
	stage.Sound:Play("whoosh", { at = at })
	stage.Fx:Burst("smack", at + V(0, 4, 0), { size = 2 })
	stage.Buzz("medium")
	self.splat = false
end

function Sumo:_phase(phase: string, at: Vector3)
	local stage, size = self.shelf.Stage, self.now.size
	local body = self.thing.model
	if phase == "wind" then
		stage.Sound:Play("creak", { at = at, pitch = if size == 2 then 0.7 else 1.2 })
		body:Mood("excited")
		body:Squash(0.25)
	elseif phase == "slide" then
		stage.Sound:Play("whoosh", { at = at, pitch = if size == 2 then 0.7 else 1.1 })
		body:Squash(-0.25)
	elseif phase == "dizzy" then
		local _, berry = Plan.far(
			self.plan,
			self.now.x,
			self.now.z,
			self.now.dx,
			self.now.dz,
			Plan.wide(self.now.won + self.now.lost + 1)
		)
		local one = berry and self.berries[berry]
		if one and (one.at.Position - at).Magnitude < 14 then
			one.hit = self.time
			stage.Sound:Play("splat", { at = at })
			stage.Fx:Burst("splat", at + V(0, 5, 0), { size = 1.4 })
		else
			stage.Sound:Play("squeak", { at = at, pitch = 0.8 })
		end
		body:Mood("scared")
		stage.Fx:Burst("dizzy", at + V(0, self.thing.studs + 1, 0), { size = 0.6 + size * 0.5 })
	elseif phase == "wait" then
		body:Mood("happy")
	end
end

function Sumo:_bites(dt: number)
	-- the pancake is eaten smaller, with a munch
	local want = if self.duel
		then self.duel:Wide()
		else Plan.wide(if self.done then 1 else self.now.won + self.now.lost + 1)
	if want < self.wide - 0.1 and not self.eaten then
		self.eaten = true
		self.shelf.Stage.Sound:Play("rustle", { at = self.base.Position, pitch = 0.7 })
		self.shelf.Stage.Fx:Burst("crumbs", self.base.Position + V(0, 2, 0), { size = 4 })
	elseif math.abs(want - self.wide) < 0.1 then
		self.eaten = false
	end
	self.wide += (want - self.wide) * math.min(1, dt * 5)
	local scale = math.floor(self.wide / MADE * 25 + 0.5) / 25
	if scale ~= self.scale then
		self.scale = scale
		if self.cake then
			self.shelf.Kit:Drop(self.cake)
		end
		self.cake = self.shelf.Kit:Put("toon/task_pancake", self.base * CF(0, 0.2, 0), { scale = scale })
	end
end

function Sumo:Step(dt: number)
	self.time += dt
	local time, shelf, now = self.time, self.shelf, self.now
	self:_bites(dt)
	self.steam -= dt
	if self.steam <= 0 then
		self.steam = 0.9
		local a = time * 2.4
		shelf.Stage.Fx:Burst("smoke", self:_at(math.sin(a) * 34, math.cos(a) * 34), { size = 2.4 })
	end
	for _, berry in self.berries do
		local since = time - berry.hit
		local sway = if since < 1
			then math.sin(since * 26) * 0.3 * (1 - since)
			else math.sin(time * 1.3 + berry.at.X) * 0.02
		berry.model:PivotTo(berry.at * TURN(sway, 0, sway * 0.6))
	end

	self.streak.Transparency = 1
	if self.duel then
		self.duel:Step(dt)
		self.phase, self.pushed = "duel", nil
		-- he stands beside the pan and claps, or stamps them in
		local spot = self.base * CF(math.sin(DESK) * (Plan.PAN + 7), 0, math.cos(DESK) * (Plan.PAN + 7))
		local ground = shelf.Ground(spot.X, spot.Z)
		local hop = self.duel:Referee(self.thing)
		self.thing:Place(
			CF(spot.X, ground + hop, spot.Z) * TURN(0, DESK, math.sin(time * 5) * 0.06),
			self.thing:Grow(1)
		)
		return
	end
	local x, z, phase, share = Plan.at(now, shelf.Now())
	local at = self:_at(x, z)
	if phase ~= self.phase or now.n ~= self.pushed then
		self.phase, self.pushed = phase, now.n
		if self.thing.model then
			self:_phase(phase, at)
		end
	end

	local me = shelf.Mount:Place().Position
	local aim = math.atan2(-now.dx, -now.dz)
	local look = math.atan2(at.X - me.X, at.Z - me.Z)
	local studs = self.thing:Grow(if phase == "wait" then 1 else now.size)
	local place: CFrame
	if phase == "wind" then
		local pull = Ease.outCubic(share)
		place = CF(at)
			* TURN(0, aim, 0)
			* CF(0, 0, pull * studs * 0.35)
			* TURN(pull * 0.35, 0, math.sin(time * 40) * 0.03 * share)
		-- the butter runs ahead, as wide as he is
		local long = now.far * math.min(1, share * 1.8)
		local wide = Plan.BODY[now.size + 1] * 2
		self.streak.Size = V(wide, 0.12, math.max(0.1, long))
		self.streak.CFrame = CF(
			self:_at(now.x + now.dx * long / 2, now.z + now.dz * long / 2) + V(0, 0.12, 0)
		) * TURN(0, aim, 0)
		self.streak.Transparency = 0.25 + 0.15 * math.sin(time * 12)
	elseif phase == "slide" then
		place = CF(at) * TURN(0, aim, 0) * TURN(-0.3, 0, 0)
		self.stamps -= dt
		if self.stamps <= 0 then
			self.stamps = 0.08
			shelf.Stage.Fx:Burst("splash", at, { size = 0.5 + now.size * 0.4 })
		end
	elseif phase == "dizzy" then
		-- he rows with his arms: out over the rim and back again, faster and faster
		local tip = math.sin(time * (7 + share * 6))
		place = CF(at) * TURN(0, aim, 0) * TURN(-0.22 - tip * 0.16, 0, math.cos(time * 9) * 0.14)
		self.stamps -= dt
		if self.stamps <= 0 then
			self.stamps = 0.45
			shelf.Stage.Fx:Burst("dizzy", at + V(0, studs, 0), { size = 0.5 + now.size * 0.4 })
		end
	elseif phase == "fall" then
		local out = share * Plan.FALL
		local land = self:_at(now.dx * (Plan.PAN + 16), now.dz * (Plan.PAN + 16))
		land = V(land.X, shelf.Ground(land.X, land.Z), land.Z)
		local t = math.min(1, out / 0.8)
		if t < 1 then
			local spot = at:Lerp(land, t)
			place = CF(spot + V(0, math.sin(t * math.pi) * 18, 0))
				* TURN(0, aim, 0)
				* CF(0, studs / 2, 0)
				* TURN(-t * 2 * math.pi, 0, 0)
				* CF(0, -studs / 2, 0)
		else
			if not self.splat and self.thing.model then -- a view that is built just now has no model yet
				self.splat = true
				shelf.Stage.Fx:Burst("land", land, { size = 1 + now.size })
				shelf.Stage.Sound:Play("bounce", { at = land, pitch = 0.6 })
				self.thing.model:Squash(0.5)
				self.thing.model:Mood(if self.done then "happy" else "sad")
			end
			-- then he hops back in, or stays there and laughs with her
			local back = math.clamp((out - 1.6) / 0.8, 0, 1)
			if self.done or back == 0 then
				place = CF(land) * TURN(0, look, 0)
				if self.done and out >= Plan.FALL then
					place *= CF(0, math.abs(math.sin(time * 5)) * studs * 0.12, 0)
				end
			else
				local middle = self:_at(0, 0)
				place = CF(land:Lerp(middle, back) + V(0, math.sin(back * math.pi) * 16, 0))
					* TURN(0, aim + math.pi, 0)
			end
		end
	else
		-- he waits: stamps left and right, and looks at whoever comes near
		local proud = self.proud and time - self.proud < 2
		local step = math.sin(time * (if proud then 9 else 3.4))
		place = CF(at + V(0, math.max(0, math.abs(step) - 0.4) * (if proud then 5 else 1.6), 0))
			* TURN(0, look, step * (if proud then 0.3 else 0.16))
		if math.abs(step) < 0.25 then
			if not self.down then
				self.down = true
				shelf.Stage.Fx:Burst("dust", at, { size = 0.5 })
				shelf.Stage.Sound:Play("thud", { at = at, volume = 0.35, pitch = 1.2 })
			end
		else
			self.down = false
		end
	end
	self.thing:Place(place, studs)
end

function Sumo:Oops(what: string)
	local shelf, now = self.shelf, self.now
	local stage, me = shelf.Stage, shelf.Mount:Place().Position
	if what == "flies" then
		-- out of the pan, over its rim, sideways enough that he does not run after her
		shelf.Mount:Fling(58, now.dx * 58, now.dz * 58)
		stage.Fx:Burst("smack", me + V(0, 3, 0), { size = 1.6 })
		stage.Sound:Play("bounce", { at = me, pitch = 0.8 })
		stage.Sound:Play("giggle", { at = me, pitch = 0.8 })
		stage.Buzz("heavy")
	elseif what == "under" then
		stage.Sound:Play("whoosh", { at = me, pitch = 1.6 })
		stage.Fx:Burst("stars", me + V(0, 2, 0), { size = 0.6 })
		stage.Buzz("light")
	elseif what == "wall" then
		stage.Sound:Play("thud", { at = me, pitch = 0.6 })
		stage.Fx:Burst("impact", me, { size = 2 })
		stage.Buzz("medium")
	else
		shelf.Mount:Fling(20, now.dx * 14, now.dz * 14)
		stage.Sound:Play("bounce", { at = me })
		stage.Fx:Burst("smack", me + V(0, 4, 0), { size = 1 })
		stage.Buzz("light")
	end
end

function Sumo:Feast(_stars: number)
	local at = self.base.Position + V(0, 8, 0)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 3 })
	self.shelf.Stage.Sound:Play("cheer", { at = at })
	self.shelf.Stage.Buzz("heavy")
end

function Sumo:Destroy()
	self:_clear()
	if self.duel then
		self.duel:Destroy()
	end
	self.streak:Destroy()
	for _, one in { self.pan, self.spatula, self.cake } do
		self.shelf.Kit:Drop(one)
	end
end

return Sumo
