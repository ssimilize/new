--[[
	The rope, as one sees it: a cart full of cushions in the middle, three moles in their holes at one end, a loop in the grass at the other.
	What the moles do next one sees at them: out of breath they bob and the rope hangs; then they duck, the rope goes taut and creaks;
	then they heave, all three lean back.
]]
local Workspace = game:GetService("Workspace")
local Plan = require(game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Rope)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local PIECES = 6 -- of a rope, for each side
local MOLES = { { 0, -22, 0.62 }, { -7, -26, 0.5 }, { 7, -26, 0.5 } }

local Rope = {}
Rope.__index = Rope

local function cord(): any
	local list = {}
	for n = 1, PIECES do
		local part = Instance.new("Part")
		part.Name, part.Shape, part.Material = "TaskRope", Enum.PartType.Cylinder, Enum.Material.SmoothPlastic
		part.Color, part.Anchored, part.CastShadow = Color3.fromRGB(240, 196, 120), true, false
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Parent = Workspace
		list[n] = part
	end
	return list
end

-- A rope from a to b that hangs down by sag studs.
local function hang(list: any, a: Vector3, b: Vector3, sag: number, thick: number)
	local last = a
	for n, part in list do
		local t = n / PIECES
		local at = a:Lerp(b, t) - V(0, 4 * sag * t * (1 - t), 0)
		local long = (at - last).Magnitude
		part.Size = V(long + thick * 0.5, thick, thick)
		part.CFrame = CFrame.lookAt((at + last) / 2, at) * TURN(0, math.pi / 2, 0)
		last = at
	end
end

function Rope.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, 0, place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		moles = {},
		shown = 0,
		strain = 0,
		jolt = 0,
		tries = 0,
		phase = "pant",
	}, Rope) :: any
	for n, row in MOLES do
		local at = self:_on(row[1], row[2])
		self.moles[n] = {
			at = at,
			hill = shelf.Kit:Put("toon/molehill", at, { scale = row[3] }),
			model = shelf.Kit:Put("toon/mole", at, { scale = row[3] }),
			big = row[3],
		}
	end
	self.cart = shelf.Kit:Put("toon/task_cart", self:_on(0, 0))
	self.theirs, self.mine = cord(), cord()
	self:Show(state)
	return self
end

-- A place on the ground, x to the side and z along the rope.
function Rope:_on(x: number, z: number): CFrame
	local at = self.frame * V(x, 0, z)
	return CF(at.X, self.shelf.Ground(at.X, at.Z), at.Z) * self.frame.Rotation
end

function Rope:Show(state: any)
	local now = state.now
	if self.seed ~= now.seed then
		self.seed, self.plan = now.seed, Plan.make(now.seed)
	end
	self.now, self.done = now, state.till ~= false
end

function Rope:_phase(): string
	local now = self.now
	if self.done then
		return "over"
	elseif not now.since then
		return "wait"
	end
	return (Plan.at(self.plan, self.shelf.Now() - now.since))
end

-- What she can see in this moment, she hears as well.
function Rope:_changes(phase: string)
	if phase == self.phase then
		return
	end
	local stage, at = self.shelf.Stage, self.moles[1].at.Position + V(0, 4, 0)
	if phase == "heels" then
		stage.Sound:Play("creak", { at = at, pitch = 1.2 })
		stage.Fx:Burst("dust", at - V(0, 3, 0), { size = 1 })
	elseif phase == "heave" then
		self.jolt = 1
		stage.Sound:Play("effort", { at = at, pitch = 0.8 })
		stage.Fx:Burst("dust", self.cart:GetPivot().Position, { size = 1.2 })
		if self:_holds() then
			stage.Buzz("medium")
			local size = self.shelf.Size()
			if size == 0 and not self.shelf.Mount:Busy() then
				-- a kitten on this rope is a flag
				local way = self.frame:VectorToWorldSpace(V(0, 0, -1))
				self.shelf.Mount:Fling(40, way.X * 8, way.Z * 8)
				stage.Sound:Play("whoosh", { at = at, pitch = 1.5 })
			elseif size >= 2 then
				stage.Sound:Play("thud", { at = self:_end(), pitch = 0.7 })
			end
		end
	elseif phase == "pant" then
		stage.Sound:Play("breath", { at = at, pitch = 1.3 })
		stage.Fx:Burst("splash", at + V(0, 2, 0), { size = 0.5 })
	end
	self.phase = phase
end

function Rope:_loop(): Vector3
	return self:_on(0, Plan.GRIP).Position
end

function Rope:_holds(): boolean
	local me = self.shelf.Mount:Place().Position
	return not self.done and ((me - self:_loop()) * V(1, 0, 1)).Magnitude < Plan.REACH
end

-- Where my end of the rope is: in my mouth, or in the grass.
function Rope:_end(): Vector3
	if self:_holds() then
		local high = ({ 1, 3.4, 7, 14 })[self.shelf.Size() + 1]
		return self.shelf.Mount:Place().Position + V(0, high, 0)
	end
	return self:_loop() + V(0, 0.5, 0)
end

function Rope:_hand(phase: string)
	local want: number? = nil
	if self.tries < 8 and self.now.since and self:_holds() then
		local size = self.shelf.Size()
		if (phase == "heels" or phase == "heave") and size < 2 then
			want = 2
		elseif phase == "pant" and size ~= 1 and size < 3 then
			want = 1
		end
	end
	if want ~= self.wants then
		self.wants = want
		if self.points then
			self.points()
			self.points = nil
		end
		local Hud = want and self.shelf.ctx:Get("Hud")
		if Hud then
			self.tries += 1
			self.points = Hud:Finger("tap", want, 0)
		end
	end
end

function Rope:Step(dt: number)
	self.time += dt
	local time, now, phase = self.time, self.now, self:_phase()
	self:_changes(phase)
	self:_hand(phase)
	local p = math.clamp(now.p + now.rate * math.max(0, self.shelf.Now() - now.at), -1, 1)
	self.shown += (p - self.shown) * math.min(1, dt * 8)
	self.jolt = math.max(0, self.jolt - dt * 2.5)
	local pulls = phase == "heave"
	self.strain += ((if pulls then 1 elseif phase == "heels" then 0.6 else 0) - self.strain) * math.min(
		1,
		dt * 9
	)

	local shake = self.jolt * math.sin(time * 50) * 0.12 + self.strain * math.sin(time * 31) * 0.03
	local cart = self:_on(0, self.shown * Plan.WAY) * TURN(shake, shake * 0.6, 0)
	self.cart:PivotTo(cart)
	for n, mole in self.moles do
		local lean, up, turn = 0, 0, 0
		if self.done then
			up = -2.4 * mole.big -- they peep after it
		elseif phase == "heels" then
			lean, up = 0.18, -1.6 * mole.big
		elseif pulls then
			lean = -0.42 - 0.08 * math.sin(time * 22 + n)
		elseif phase == "wait" then
			-- they look over: is there somebody for the other end?
			up = math.abs(math.sin(time * 2.2 + n)) * 1.6
			turn = math.sin(time * 0.9 + n) * 0.3
		else
			up = math.abs(math.sin(time * 6 + n * 0.8)) * 0.9
			lean = 0.14
		end
		mole.now = (mole.now or CF()):Lerp(CF(0, up, 0) * TURN(lean, turn, 0), math.min(1, dt * 11))
		mole.model:PivotTo(mole.at * mole.now)
	end
	local sag = 1.6 * (1 - self.strain)
	local paws = (self.moles[1].at * self.moles[1].now * CF(0, 3.2, 3)).Position
	if self.done then
		paws = (self.moles[1].at * CF(0, 1, 5)).Position
	end
	hang(self.theirs, paws, cart * V(0, 1.9, -4.3), sag * 0.6, 0.55)
	hang(self.mine, cart * V(0, 1.9, 4.3), self:_end(), sag, 0.55)
	if phase == "pant" and now.rate > 0.1 and time - (self.rolled or -9) > 0.35 then
		self.rolled = time
		self.shelf.Stage.Sound:Play(
			"ratchet",
			{ at = cart.Position, pitch = 0.9 + self.shown * 0.3, volume = 0.5 }
		)
	end
end

function Rope:Oops(what: string)
	if what == "lost" then
		local at = self.moles[1].at.Position + V(0, 5, 0)
		self.shelf.Stage.Sound:Play("giggle", { at = at, pitch = 0.7 })
		self.shelf.Stage.Fx:Burst("smack", at, { size = 1 })
	end
end

function Rope:Feast(stars: number)
	local at = self.cart:GetPivot().Position + V(0, 6, 0)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Sound:Play("cheer", { at = at })
	self.shelf.Stage.Buzz("medium")
end

function Rope:Destroy()
	if self.points then
		self.points()
	end
	self.shelf.Kit:Drop(self.cart)
	for _, mole in self.moles do
		self.shelf.Kit:Drop(mole.model)
		self.shelf.Kit:Drop(mole.hill)
	end
	for _, list in { self.theirs, self.mine } do
		for _, part in list do
			part:Destroy()
		end
	end
end

return Rope
