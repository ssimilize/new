--[[
	The dash, as one sees it: a fat sack on two boots that looks to the side. One comes near, it runs. In a small hole it has made itself
	thin, on a pole it trembles, in the open it pants. Whoever gets it shakes something out that is far too large to have been in there.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Dash)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local PERCH = 19 -- studs of the pole
local HOLE = 0.62 -- the hole of the mouse hole, so large that a kitten fits and nobody else
local LIES = 14 -- seconds a thing lies in the grass
local FELL = 13 -- studs of a thing that fell out
local HEARD = 220 -- studs in which it has a mark while it runs

local Dash = {}
Dash.__index = Dash

-- how large the sack is with so many things in it
local function fat(left: number): number
	return 0.62 + 0.19 * left
end

function Dash.new(shelf: any, place: any, state: any)
	local self = setmetatable(
		{ shelf = shelf, place = place, time = 0, fallen = {}, shaken = -9, laughs = -9, dust = 0 },
		Dash
	) :: any
	shelf.Kit:Expect({ "toon/task_perch", "toon/task_hole" })
	self:Show(state)
	return self
end

function Dash:_body(scale: number)
	if self.scale ~= scale then
		self:_strip()
		self.scale = scale
		local Kit, far = self.shelf.Kit, CF(self.place.x, -500, self.place.z)
		self.sack = Kit:Put("toon/task_sack", far, { scale = scale })
		self.feet = {}
		for side = 1, 2 do
			self.feet[side] = Kit:Put("toon/task_sackfoot", far, { scale = scale })
		end
	end
end

function Dash:_strip()
	if self.sack then
		self.shelf.Kit:Drop(self.sack)
		self.shelf.Kit:Drop(self.feet[1])
		self.shelf.Kit:Drop(self.feet[2])
		self.sack = nil
	end
end

-- What it hides in, at stop n: it comes out of the ground while it runs there.
function Dash:_hide(n: number)
	if self.prop then
		self.shelf.Kit:Drop(self.prop)
		self.prop = nil
	end
	local stop = self.plan.stops[n]
	if stop and stop.size ~= 1 then
		local back = math.atan2(self.now.x - stop.x, self.now.z - stop.z)
		self.propAt = CF(stop.x, self.shelf.Ground(stop.x, stop.z), stop.z) * TURN(0, back, 0)
		self.prop = self.shelf.Kit:Put(
			if stop.size == 0 then "toon/task_hole" else "toon/task_perch",
			self.propAt,
			{ scale = if stop.size == 0 then HOLE else 1 }
		)
		self.rose = self.time
	end
end

function Dash:Show(state: any)
	local now = state.now
	if self.seed ~= now.seed then
		self.seed, self.plan, self.left, self.n = now.seed, Plan.make(now.seed, self.place), now.left, nil
	end
	local was = self.done
	self.now, self.done = now, state.till ~= false
	if now.left < self.left then
		self:_falls(self.plan.things[Plan.THINGS - now.left])
	end
	self.left = now.left
	if self.n ~= now.n then
		self.n = now.n
		self:_hide(now.n)
		self:_mark()
		if now.n > 0 then
			self.shelf.Stage.Sound:Play("jump", { at = V(now.x, 4, now.z), pitch = 1.3 })
		end
	elseif was ~= self.done then
		self:_mark() -- the last thing may have been shaken out by somebody else
	end
end

function Dash:_falls(row: any)
	local stage, at = self.shelf.Stage, self.at and self.at.Position or V(self.now.x, 4, self.now.z)
	self.shaken = self.time
	stage.Sound:Play("pop", { at = at, pitch = 0.8 })
	stage.Sound:Play("pick", { at = at, pitch = 1.4 - self.now.left * 0.12 })
	stage.Fx:Burst("stars", at + V(0, 4, 0), { size = 1.6 })
	stage.Buzz("medium")
	local side = if self.now.left % 2 == 0 then 1 else -1
	table.insert(self.fallen, {
		model = self.shelf.Kit:Put(row[1], CF(at), { scale = FELL / row[2] }),
		from = at,
		to = at + V(side * 15, 0, 9),
		hangs = row[1] == "toon/task_sock",
		born = self.time,
	})
end

function Dash:_mark()
	if self.unmark then
		self.unmark()
		self.unmark = nil
	end
	local stop = self.plan.stops[self.now.n]
	local me = self.shelf.Mount:Place().Position
	if stop and not self.done and (V(stop.x, 0, stop.z) - me * V(1, 0, 1)).Magnitude < HEARD then
		self.unmark = self.shelf.ctx:Get("Hud"):Mark("task_dash", {
			icon = "bag",
			x = stop.x,
			z = stop.z,
			up = if stop.size == 2 then PERCH + 12 else 14,
			order = 60,
		})
	end
end

function Dash:_things(time: number)
	for index = #self.fallen, 1, -1 do
		local one = self.fallen[index]
		local age = time - one.born
		if age > LIES then
			self.shelf.Kit:Drop(one.model)
			table.remove(self.fallen, index)
			continue
		end
		-- up in a bow, one small bounce, and it lies there until it sinks away
		local t = math.min(1, age / 0.8)
		local spot = one.from:Lerp(one.to, t)
		local y = self.shelf.Ground(spot.X, spot.Z) + math.sin(t * math.pi) * 17
		if age > 0.8 and age < 1.15 then
			y += math.sin((age - 0.8) / 0.35 * math.pi) * 2.4
		end
		if t == 1 and not one.landed then
			one.landed = true
			self.shelf.Stage.Sound:Play("bounce", { at = one.to, pitch = 0.6 })
			self.shelf.Stage.Fx:Burst("poof", V(spot.X, y, spot.Z), { size = 1.6 })
		end
		y += (if one.hangs then FELL else 0) - math.clamp(age - LIES + 1, 0, 1) * FELL * 1.3
		one.model:PivotTo(CF(spot.X, y, spot.Z) * TURN(0, t * 5, (1 - t) * 1.4))
	end
end

function Dash:Step(dt: number)
	self.time += dt
	local time, shelf, now = self.time, self.shelf, self.now
	self:_things(time)
	local x, z, runs, turn = Plan.where(now, self.plan, shelf.Now())
	if self.done then
		x, z, runs = self.at and self.at.X or x, self.at and self.at.Z or z, false
	end
	local stop = self.plan.stops[now.n]
	local size = if stop and not runs and not self.done then stop.size else nil
	self:_body(if self.done then fat(0) elseif size == 0 then 0.42 else fat(now.left))
	local k, ground = self.scale, shelf.Ground(x, z)
	local me = shelf.Mount:Place().Position
	local look = math.atan2(me.X - x, me.Z - z) -- to me

	if self.prop then
		local rise = Ease.outBack(math.min(1, (time - self.rose) / 0.5))
		self.prop:PivotTo(self.propAt * CF(0, (rise - 1) * PERCH, 0))
	end

	local at: CFrame
	local lean, roll, swing, lift = 0, 0, 0, 0
	if runs then
		local step = time * 15
		at = CF(x, ground, z) * TURN(0, turn, 0)
		lift, lean, roll, swing =
			math.abs(math.sin(step)) * 1.1, 0.22, math.sin(step) * 0.2, math.sin(step) * 0.9
		self.dust -= dt
		if self.dust <= 0 then
			self.dust = 0.22
			shelf.Stage.Fx:Burst("poof", V(x, ground + 0.5, z), { size = 0.6 })
			shelf.Stage.Sound:Play("tap", { at = V(x, ground, z), pitch = 1.5, volume = 0.4 })
		end
	elseif size == 0 then
		-- thin, in the mouth of the hole, only its eyes and boots stand out
		at = self.propAt * CF(0, 0.1, 5.4 * HOLE)
		roll = math.sin(time * 14) * 0.03
	elseif size == 2 then
		at = CF(x, ground + PERCH, z) * TURN(0, look, 0)
		roll = math.sin(time * 26) * 0.05
	elseif self.done then
		-- empty: it sits there, and is glad that it is over
		at = CF(x, ground - 0.5 * k, z) * TURN(0, look, 0)
		lift, roll = math.abs(math.sin(time * 5)) * 0.9, math.sin(time * 2.5) * 0.16
	elseif size == 1 then
		at = CF(x, ground, z) * TURN(0, look, 0)
		lift, lean = math.abs(math.sin(time * 5.5)) * 0.35, math.sin(time * 5.5) * 0.1 -- it pants
	else
		-- it waits at its place, looks to the side and whistles
		at = CF(x, ground, z) * TURN(0, math.sin(time * 0.8) * 0.8, 0)
		lift = math.max(0, math.sin(time * 2.2)) * 0.3
		roll = math.sin(time * 1.1) * 0.06
	end
	local shook = time - self.shaken
	if shook < 0.5 then
		roll += math.sin(shook * 40) * 0.35 * (1 - shook / 0.5)
	end
	local laugh = time - self.laughs
	if laugh < 1.2 then
		lift += math.abs(math.sin(laugh * 14)) * 1.2
	end
	self.at = at
	self.sack:PivotTo(at * CF(0, lift * k + 0.6 * k, 0) * TURN(lean, 0, roll))
	for side = 1, 2 do
		local s = if side == 1 then -1 else 1
		local fore = swing * s
		self.feet[side]:PivotTo(
			at
				* CF(s * 1.4 * k, (1.35 + math.max(0, fore) * 0.9) * k, (0.3 + fore * 1.5) * k)
				* TURN(-fore * 0.6, 0, 0)
		)
	end
end

function Dash:Oops(_what: string)
	self.laughs = self.time
	self.shelf.Stage.Sound:Play("giggle", { at = self.at.Position, pitch = 1.3 })
end

function Dash:Feast(_stars: number)
	local at = self.at.Position + V(0, 6, 0)
	self:_mark()
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 3 })
	self.shelf.Stage.Buzz("medium")
end

function Dash:Destroy()
	if self.unmark then
		self.unmark()
	end
	self:_strip()
	if self.prop then
		self.shelf.Kit:Drop(self.prop)
	end
	for _, one in self.fallen do
		self.shelf.Kit:Drop(one.model)
	end
	self.fallen = {}
end

return Dash
