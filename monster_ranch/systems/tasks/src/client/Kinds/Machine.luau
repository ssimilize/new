--[[
	Machine doctor, as one sees it: a fat kettle with a trumpet on its head, asleep, a cobweb over its cog, two plates before it and a small
	hoop on either side. Each wears the print of who is wanted. Whoever is right sets his part going: the hoop runs, the belt rolls, the
	cushion sinks, the saucer turns, and a pipe swells to the kettle. All three: sparks jump between its horns and it holds its breath for
	a trick. It wakes, hops, coughs soot, one part runs backwards. Then it goes on all day: what comes out of its trumpet depends on the
	trick that woke it, and whoever steps on a plate is thrown up.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Machine)
local Fit = require(ReplicatedStorage.Systems.Tasks.Fit)
local Cord = require(script.Parent.Parent.Cord)
local Prints = require(script.Parent.Parent.Prints)
local Walls = require(script.Parent.Parent.Walls)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local KETTLE = CF(0, 0, -12)
local COGS = { CF(-13.4, 8.6, -11), CF(13.4, 8.6, -11) } -- beside its belly
local SLATS, TREAD = 5, 11 -- on the belt, and how long it is
local TOP = 0.55 -- studs of the plates over the ground: whoever stands there hardly sinks in
local THROW = 46
local HOP = 0.7
local HEARD = 110 -- studs from which it is heard and smokes
local OUT = { -- what comes out of its trumpet all day, and its voice when it is woken
	spark = { burst = "stars", every = 0.9, size = 1.6, sound = "thunder" },
	steam = { burst = "bubbles", every = 0.8, size = 2, sound = "sizzle" },
	wind = { burst = "petals", every = 0.9, size = 2, sound = "gust" },
	thump = { burst = "confetti", every = 1.3, size = 1.4, sound = "thud" },
}

local Machine = {}
Machine.__index = Machine

function Machine.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		hopped = -9,
		angle = 0,
		speed = 0,
		things = {},
		on = { 0, 0, 0 }, -- how much each of the three is going, 0 to 1
		runs = { 0, 0, 0 }, -- how far
	}, Machine) :: any
	self.pads = {}
	for n, spot in Plan.PADS do
		self.pads[n] = self:_ground(spot.x, spot.z)
	end
	self.hoops = {}
	for n, side in { -1, 1 } do
		local at = self:_ground(Plan.HOOP.x * side, Plan.HOOP.z)
		self.hoops[n] = {
			side = side,
			at = at,
			angle = 0,
			ring = self:_put("toon/task_machine_hoop", at * CF(0, 3.9, 0)),
			foot = self:_put("toon/task_machine_stand", at),
			strap = Cord.new(1, Color3.fromRGB(62, 76, 140)),
		}
	end
	self.cogs = {}
	for n, at in COGS do
		self.cogs[n] = self:_put("toon/task_machine_cog", frame * at)
	end
	self.walls = Walls.new(frame, { { -9, 9, 0, 18, -21, -4 } })
	self:Show(state)
	return self
end

function Machine:_put(name: string, at: CFrame): any
	local thing = self.shelf.Kit:Put(name, at)
	table.insert(self.things, thing)
	return thing
end

function Machine:_drop(thing: any)
	local n = thing and table.find(self.things, thing)
	if n then
		table.remove(self.things, n)
		self.shelf.Kit:Drop(thing)
	end
end

function Machine:_ground(right: number, ahead: number): CFrame
	local at = self.frame * V(right, 0, ahead)
	return CF(at.X, self.shelf.Ground(at.X, at.Z), at.Z) * self.frame.Rotation
end

function Machine:_face(awake: boolean)
	if self.awake ~= awake then
		self:_drop(self.kettle)
		self.awake = awake
		self.kettle =
			self:_put(if awake then "toon/task_machine_awake" else "toon/task_machine", self.frame * KETTLE)
	end
end

-- The two plates of this time.
function Machine:_parts()
	for _, part in self.parts or {} do
		self:_drop(part.foot)
		for _, thing in part.moves do
			self:_drop(thing)
		end
	end
	self.parts = {}
	for n, kind in self.plan.parts do
		local at, moves = self.pads[n], {}
		if kind == "belt" then
			for i = 1, SLATS do
				moves[i] = self:_put("toon/task_machine_slat", at)
			end
		else
			moves[1] = self:_put(
				if kind == "press" then "toon/task_machine_cushion" else "toon/task_machine_swirl",
				at
			)
		end
		self.parts[n] = { kind = kind, foot = self:_put("toon/task_machine_" .. kind, at), moves = moves }
	end
end

function Machine:_mouth(): Vector3
	return self.kettle:GetPivot() * V(0, 26, 0)
end

function Machine:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	local done, fresh = state.till ~= false, self.seed ~= state.seed
	if fresh then
		self.seed, self.plan, self.n = state.seed, Plan.make(now.seed), now.n
		self.was = nil
		self:_parts()
		self:_drop(self.web)
		self.web = if now.by
			then nil
			else self:_put("toon/task_machine_web", self.frame * COGS[1] * CF(0, 0, 1.9))
		self.torn = nil
	end
	if now.by and not self.torn and not fresh then
		-- the trick has struck: up it jumps, the cobweb flies
		self.torn = self.time
		self.hopped = self.time
		stage.Sound:Play(OUT[now.by].sound, { at = self.frame.Position, pitch = 1.1 })
		stage.Sound:Play("burp", { at = self.frame.Position, pitch = 0.8 })
		stage.Fx:Burst("smoke", self:_mouth(), { size = 3 })
		stage.Fx:Burst(OUT[now.by].burst, self:_mouth(), { size = 2.4 })
		stage.Buzz("heavy")
	end
	self:_face(now.by ~= false or done)
	self.done, self.now, self.n = done, now, now.n
	local step = self.plan.steps[now.n]
	local rights = { now.a, now.b, now.c }
	for i, right in rights do
		if (right or done) and not (self.was and self.was[i]) and not fresh and not done then
			local at = if i == 3 then self.hoops[if step.hoop < 0 then 1 else 2].at else self.pads[i]
			stage.Sound:Play(if i == 3 then "ratchet" else "clunk", { at = at.Position, pitch = 1 + i * 0.1 })
			stage.Fx:Burst("dust", at.Position, { size = if i == 3 then 0.8 else 1.6 })
			stage.Buzz("light")
		end
	end
	self.was = rights
	if now.ready and not self.ready then
		stage.Sound:Play("charge", { at = self.frame.Position })
	end
	self.ready = now.ready and not done
	self:_wants(step)
end

-- The prints: on each plate, and before the hoop that wants somebody.
function Machine:_wants(step: any)
	if self.done then
		for _, print in self.prints or {} do
			print:Destroy()
		end
		self.prints = nil
		return
	end
	self.prints = self.prints or {}
	local want = { step.a, step.b, 0 }
	for i = 1, 3 do
		local print = self.prints[i]
		if not print then
			print = Prints.new(self.shelf, want[i])
			self.prints[i] = print
		end
		print:Want(want[i])
		print:Right(self.was[i])
	end
	self.at3 = self:_ground(Plan.HOOP.x * step.hoop, Plan.HOOP.z + 4.4) * CF(0, 0.06, 0) * TURN(0, math.pi, 0)
end

function Machine:_turn(dt: number)
	local step, now = self.plan.steps[self.n], self.now
	local going = { now.a, now.b, now.c }
	-- after the cough one part goes the wrong way until it is right again
	local back = if self.n == 2 and not self.done then -1 else 1
	for i = 1, 3 do
		local want = if self.done or going[i] then 1 else 0
		self.on[i] += (want - self.on[i]) * math.min(1, dt * 4)
		self.runs[i] += dt * self.on[i]
	end
	for n, hoop in self.hoops do
		local mine = self.done or hoop.side == step.hoop
		hoop.angle += dt * 5 * (if mine then self.on[3] else 0) * hoop.side
		-- one that waits rocks a little: it is the one that wants somebody
		local rock = if mine and not self.done and not now.c then math.sin(self.time * 3) * 0.12 else 0
		hoop.ring:PivotTo(hoop.at * CF(0, 3.9, 0) * TURN(0, 0, hoop.angle + rock))
		hoop.strap:Hang(
			hoop.at * V(0, 7.6, 0),
			self.frame * COGS[n].Position + V(0, 3, 0),
			if mine and self.on[3] > 0.5 then 0.1 else 0.9,
			0.35
		)
	end
	for n, part in self.parts do
		local at, run, on = self.pads[n], self.runs[n], self.on[n]
		if part.kind == "belt" then
			for i, slat in part.moves do
				local z = (run * 7 * back + (i - 1) * TREAD / SLATS) % TREAD - TREAD / 2
				slat:PivotTo(at * CF(0, TOP, z))
			end
		elseif part.kind == "press" then
			local breath = if on > 0.5 then math.sin(run * 9) * 0.12 else math.sin(self.time * 2 + n) * 0.1
			part.moves[1]:PivotTo(at * CF(0, TOP + 0.9 * (1 - on) + breath, 0))
		else
			part.moves[1]:PivotTo(
				at * CF(0, TOP, 0) * TURN(0, run * 4 * back + math.sin(self.time * 1.5) * 0.1, 0)
			)
		end
	end
	local all = (self.on[1] + self.on[2] + self.on[3]) / 3
	self.angle += dt * (if self.now.by or self.done then 2.4 else 0.5) * all * back
	local strain = if self.ready then math.sin(self.time * 40) * 0.03 else 0
	for n, cog in self.cogs do
		cog:PivotTo(self.frame * COGS[n] * TURN(0, 0, (self.angle + strain) * (if n == 1 then 1 else -1)))
	end
end

function Machine:_kettle()
	local time, stage = self.time, self.shelf.Stage
	local eye = self.shelf.Mount:Place().Position
	local near = (eye - self.frame.Position).Magnitude < HEARD
	local t = math.clamp((time - self.hopped) / HOP, 0, 1)
	local up, lean = 4 * t * (1 - t) * 7, 0
	if self.done then
		lean = math.sin(time * 6) * 0.045
		up += math.abs(math.sin(time * 6)) * 0.5
	elseif self.ready then
		lean = math.sin(time * 36) * 0.012
	else
		lean = math.sin(time * 1.4) * 0.012
	end
	self.kettle:PivotTo(self.frame * KETTLE * CF(0, up, 0) * TURN(0, 0, lean))
	if self.web and self.torn then
		local gone = (time - self.torn) / 1.1
		if gone >= 1 then
			self:_drop(self.web)
			self.web = nil
		else
			self.web:PivotTo(
				self.frame
					* COGS[1]
					* CF(-gone * 9, 16 * gone * (1 - gone) - gone * 8, 1.9 + gone * 6)
					* TURN(gone * 5, 0, gone * 3)
			)
		end
	end
	if not near then
		return
	end
	if self.done then
		local out = OUT[self.now.by or "spark"]
		if time - (self.puffed or -9) > out.every then
			self.puffed = time
			stage.Fx:Burst(out.burst, self:_mouth(), { size = out.size })
			stage.Sound:Play("chuff", { at = self.frame.Position, pitch = 1.2, volume = 0.35 })
		end
	elseif self.ready then
		if time - (self.sparked or -9) > 0.35 then
			self.sparked = time
			local side = if math.floor(time * 3) % 2 == 0 then -1 else 1
			stage.Fx:Burst("sparks", self.kettle:GetPivot() * V(5.4 * side, 22, 0), { size = 1.2 })
			stage.Sound:Play("tick", { at = self.frame.Position, pitch = 1.6, volume = 0.5 })
		end
	elseif not self.now.by and time - (self.snored or -3) > 5 then
		self.snored = time
		stage.Fx:Burst("zzz", self:_mouth(), { size = 1.6 })
		stage.Sound:Play("snore", { at = self.frame.Position, pitch = 0.6, volume = 0.5 })
	elseif self.now.by and time - (self.coughed or time) > 2.2 then
		self.coughed, self.hopped = time, time - HOP * 0.5
		stage.Fx:Burst("smoke", self:_mouth(), { size = 1.8 })
		stage.Sound:Play("burp", { at = self.frame.Position, pitch = 1.3, volume = 0.6 })
	end
	self.coughed = if self.now.by then self.coughed or time else nil
end

-- While it goes, a plate throws up whoever steps onto it, and only then: who stays there is left alone.
function Machine:_throw()
	local mount = self.shelf.Mount
	local at = mount:Place().Position
	local right, ahead = Fit.into(self.place, at.X, at.Z)
	local on: number? = nil
	for n, spot in Plan.PADS do
		if (right - spot.x) ^ 2 + (ahead - spot.z) ^ 2 < 49 and at.Y - self.pads[n].Position.Y < 2.5 then
			on = n
		end
	end
	if self.done and on and on ~= self.stood and self.stood ~= nil and not mount:Busy() then
		mount:Fling(THROW)
		self.shelf.Stage.Sound:Play("bounce", { at = self.pads[on].Position })
		self.shelf.Stage.Fx:Burst("dust", self.pads[on].Position, { size = 1.4 })
	end
	self.stood = on or 0 -- also before it goes: who has solved it stands on a plate
end

function Machine:Step(dt: number)
	self.time += dt
	self:_turn(dt)
	self:_kettle()
	self:_throw()
	for i, print in self.prints or {} do
		print:Step(dt, if i == 3 then self.at3 else self.pads[i] * CF(0, TOP + 0.62, 0) * TURN(0, math.pi, 0))
	end
end

function Machine:Feast(stars: number)
	local at, stage = self:_mouth(), self.shelf.Stage
	self.hopped = self.time
	stage.Moment("bullseye", at)
	stage.Fx:Burst(OUT[self.now.by or "spark"].burst, at, { size = 5 })
	stage.Sound:Play("rocket", { at = at, pitch = 0.9 })
	stage.Sound:Play("cheer", { at = at })
	stage.Buzz("heavy")
	if stars > 0 then
		stage.Fx:Confetti()
	end
end

function Machine:Destroy()
	for _, print in self.prints or {} do
		print:Destroy()
	end
	for _, hoop in self.hoops do
		hoop.strap:Destroy()
	end
	for _, thing in self.things do
		self.shelf.Kit:Drop(thing)
	end
	self.walls:Destroy()
end

return Machine
