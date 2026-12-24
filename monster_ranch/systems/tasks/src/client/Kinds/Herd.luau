--[[
	Herd crossing, as one sees it: a crowd on a meadow, a pen with a heart on a pole. The server moves one point; here each of the crowd has
	a place around it, trots after that, hops, looks round, and runs a little apart when something frightens it.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Tasks
local Plan = require(Shared.Kinds.Herd)
local Turner = require(script.Parent.Parent.Turner)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles

local Herd = {}
Herd.__index = Herd

function Herd.new(shelf: any, place: any, state: any)
	local self = setmetatable({ shelf = shelf, place = place, time = 0, crowd = {}, glad = -99 }, Herd) :: any
	self:Show(state)
	return self
end

function Herd:_clear()
	for _, one in self.crowd do
		self.shelf.Kit:Drop(one.model)
	end
	if self.pen then
		self.shelf.Kit:Drop(self.pen)
		self.pen = nil
	end
	if self.turner then
		self.turner:Destroy()
		self.turner = nil
	end
	self.crowd = {}
end

function Herd:Show(state: any)
	local now, shelf = state.now, self.shelf
	if self.seed ~= state.seed then
		self:_clear()
		self.seed = state.seed
		local plan = Plan.make(now.seed, self.place)
		self.plan, self.x, self.z = plan, now.x, now.z
		local studs = Big.SIZES[plan.size + 1].studs * (if plan.size == 0 then 1.5 else 1)
		self.studs = studs
		for n = 1, plan.n do
			-- a sunflower's seeds: nobody on top of anybody
			local a, r = n * 2.4, math.sqrt(n - 0.6) * studs * 0.95
			local scale = studs / plan.high * (if n % 4 == 0 then 0.7 else 0.92 + 0.05 * (n % 4))
			local x, z = now.x + math.sin(a) * r, now.z + math.cos(a) * r
			self.crowd[n] = {
				model = shelf.Kit:Put(plan.recipe, CF(x, shelf.Ground(x, z), z), { scale = scale }),
				a = a,
				r = r,
				x = x,
				z = z,
				turn = n * 1.7,
				step = 0,
			}
		end
		self.turner = Turner.new(shelf, plan.size)
		local at = CF(plan.pen.x, shelf.Ground(plan.pen.x, plan.pen.z), plan.pen.z)
		self.pen = shelf.Kit:Put(
			"toon/task_pen",
			at * TURN(0, math.atan2(now.x - plan.pen.x, now.z - plan.pen.z), 0)
		)
	end
	if self.mood ~= now.mood then
		if now.mood == "flee" then
			shelf.Stage.Sound:Play("bounce", { at = V(now.x, 4, now.z), pitch = 1.5 })
		elseif now.mood == "follow" and self.mood then
			shelf.Stage.Sound:Play("pick", { at = V(now.x, 4, now.z), pitch = 1.4 })
			shelf.Stage.Fx:Burst(
				"hearts",
				V(now.x, shelf.Ground(now.x, now.z) + self.studs, now.z),
				{ size = 0.8 }
			)
		end
	end
	self.now, self.mood, self.done = now, now.mood, state.till ~= false
end

function Herd:Step(dt: number)
	self.time += dt
	local time, now, shelf, studs = self.time, self.now, self.shelf, self.studs
	-- the point runs on between two words of the server
	local share = 1 - math.exp(-dt * 5)
	self.x += (now.x - self.x) * share
	self.z += (now.z - self.z) * share
	local apart = if self.mood == "flee" then 1.7 else 1
	local me = shelf.Mount:Place().Position
	for n, one in self.crowd do
		local gx = self.x + math.sin(one.a + time * 0.05) * one.r * apart
		local gz = self.z + math.cos(one.a + time * 0.05) * one.r * apart
		local dx, dz = gx - one.x, gz - one.z
		local far = math.sqrt(dx * dx + dz * dz)
		local speed = math.min(far * 2.2, 60)
		if far > studs * 0.25 then
			one.x += dx / far * speed * dt
			one.z += dz / far * speed * dt
			local want = math.atan2(dx, dz)
			one.turn += ((want - one.turn + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 7)
			one.step += dt * (5 + speed * 0.35)
		elseif self.mood == "follow" or self.done then
			local want = math.atan2(me.X - one.x, me.Z - one.z)
			one.turn += ((want - one.turn + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 3)
			one.step += dt * (if self.done then 8 else 2)
		else
			one.step += dt * 1.2
		end
		local moving = far > studs * 0.25
		local high = (
			if self.plan.habit == "hop" and moving then 0.55 elseif moving or self.done then 0.22 else 0.03
		) * studs
		local hop = math.abs(math.sin(one.step + n * 1.9)) * high
		local lean = if self.mood == "dream"
				or self.mood == "graze" and (time * 0.3 + n * 0.37) % 1 < 0.5
			then 0.35
			else 0
		one.model:PivotTo(
			CF(one.x, shelf.Ground(one.x, one.z) + hop, one.z)
				* TURN(0, one.turn, 0)
				* TURN(lean, 0, if moving then math.sin(one.step) * 0.08 else 0)
		)
	end
	-- The one that is none of them walks last.
	local last = #self.crowd + 1
	local a, r = last * 2.4, math.sqrt(last - 0.6) * studs * 0.95 * apart
	local first = self.crowd[1]
	self.turner:Step(
		dt,
		self.x + math.sin(a + time * 0.05) * r,
		self.z + math.cos(a + time * 0.05) * r,
		first.turn,
		false
	)
	if self.mood == "dream" and time - (self.puffed or -9) > 1.6 then
		self.puffed = time
		shelf.Stage.Fx:Burst("petals", V(self.x, shelf.Ground(self.x, self.z) + 2, self.z), { size = 0.7 })
	end
	-- where to, as soon as it comes along with me
	local lead = self.mood == "follow"
		and not self.done
		and (me - V(self.x, me.Y, self.z)).Magnitude < Plan.SEE[self.plan.size + 1] + 10
	if lead and not self.unmark then
		self.unmark = shelf.ctx:Get("Hud"):Mark("task_pen", {
			icon = "heart",
			x = self.plan.pen.x,
			z = self.plan.pen.z,
			up = 18,
			order = 60,
		})
	elseif not lead and self.unmark and self.mood ~= "dream" and self.mood ~= "flee" then
		self.unmark()
		self.unmark = nil
	end
end

function Herd:Feast(_stars: number)
	local at = V(self.plan.pen.x, self.shelf.Ground(self.plan.pen.x, self.plan.pen.z) + 10, self.plan.pen.z)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("hearts", at, { size = 3 })
	self.shelf.Stage.Buzz("medium")
end

function Herd:Destroy()
	if self.unmark then
		self.unmark()
	end
	self:_clear()
end

return Herd
