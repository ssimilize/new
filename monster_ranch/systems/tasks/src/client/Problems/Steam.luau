--[[
	Steam: a jet out of the ground juggles somebody's washing, thirty studs up; a goose jumps after it. Whoever is too light flies too.
	A house on the hole: it hisses out at the sides, grows quiet, and the washing sails down onto the line.
]]
local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local PUFFS, HIGH = 9, 34
local HOT = 7 -- studs from the middle in which the jet takes somebody along
local WASH = { { "toon/task_shirt", 0 }, { "toon/task_sock", -7 }, { "toon/task_sock", 6.5 } }

local Steam = {}
Steam.__index = Steam

function Steam.new(shelf: any, place: any, frame: CFrame)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		jet = 1, -- how strong it blows
		wash = {},
		puffs = {},
		flung = -9,
	}, Steam) :: any
	self.vent = shelf.Kit:Put("toon/task_vent", frame)
	self.line = shelf.Kit:Put("toon/task_line", frame * CF(0, 0, 24))
	self.goose = shelf.Kit:Put("toon/task_goose", frame * CF(9, 0, 9))
	for n, row in WASH do
		self.wash[n] = { model = shelf.Kit:Put(row[1], frame), x = row[2], down = 0 }
	end
	for n = 1, PUFFS do
		local puff = Instance.new("Part")
		puff.Name, puff.Shape, puff.Material = "TaskSteam", Enum.PartType.Ball, Enum.Material.SmoothPlastic
		puff.Color, puff.Anchored, puff.CastShadow = Color3.fromRGB(255, 252, 244), true, false
		puff.CanCollide, puff.CanQuery, puff.CanTouch = false, false, false
		puff.Parent = workspace
		self.puffs[n] = puff
	end
	return self
end

function Steam:Step(dt: number, shares: { number }, till: boolean)
	self.time += dt
	local time, shelf, frame = self.time, self.shelf, self.frame
	local stage = shelf.Stage
	local plugged = shares[1] >= 1 or till
	self.jet += ((if plugged then 0 else 1) - self.jet) * math.min(1, dt * 3)

	-- The jet: round white puffs, one after the other. Under a belly they come out flat, at the sides.
	for n, puff in self.puffs do
		local t = (time * (0.55 + 0.35 * self.jet) + n / PUFFS) % 1
		local at, size
		if plugged and not till then
			local a = n * 2.4
			at = frame * V(math.sin(a) * (10 + 14 * t), 1 + 2 * t, math.cos(a) * (10 + 14 * t))
			size = 3.5 * math.sin(t * math.pi)
		else
			at = frame
				* V(
					math.sin(time * 2 + n) * 1.4 * t,
					1 + HIGH * t * self.jet,
					math.cos(time * 1.7 + n * 2) * 1.4 * t
				)
			size = (2 + 6 * t) * math.min(1, (1 - t) * 4) * self.jet
		end
		puff.Size = V(1, 1, 1) * math.max(0.05, size)
		puff.Position = at
		puff.Transparency = if size < 0.1 then 1 else 0.15 + 0.5 * t
	end

	-- The washing: up on the jet, or on its line.
	for n, piece in self.wash do
		piece.down = math.clamp(piece.down + (if till then dt / (1.6 + 0.4 * n) else -dt * 1.5), 0, 1)
		local a = time * 1.3 + n * 2.1
		local up = frame
			* CF(
				math.sin(a) * 6,
				HIGH * 0.8 * (0.5 + 0.5 * self.jet) + 3 * math.sin(time * 2.2 + n * 1.7),
				math.cos(a) * 6
			)
			* TURN(math.sin(time * 1.9 + n) * 0.6, a, math.sin(time * 2.7 + n * 2) * 0.7)
		local home = frame * CF(piece.x, 8.2, 24) * TURN(math.sin(time * 1.4 + n) * 0.12, 0, 0)
		local t = Ease.outCubic(piece.down)
		piece.model:PivotTo(up:Lerp(home, t) * CF(math.sin(t * 9) * 3 * (1 - t) * t * 4, 0, 0))
	end

	-- The goose jumps for it, or dances.
	local hop = math.abs(math.sin(time * (if till then 7 else 4.4))) * (if till then 1.6 else 3)
	local to = if till then CF(0, hop, 16) * TURN(0, time * 5, 0) else CF(8, hop, 8) * TURN(-0.35, 0.8, 0)
	self.goose:PivotTo(frame * to)

	-- Too light: away with you.
	local me = shelf.Mount:Place().Position
	local off = me - frame.Position
	local size = shelf.Size()
	if
		not plugged
		and size < 2
		and off.X ^ 2 + off.Z ^ 2 < HOT ^ 2
		and off.Y < 6
		and time - self.flung > 1.2
	then
		if not shelf.Mount:Busy() then
			self.flung = time
			shelf.Mount:Fling(if size == 0 then 92 else 64, off.X * 1.5, off.Z * 1.5)
			stage.Sound:Play("bounce", { at = me, pitch = if size == 0 then 1.6 else 1 })
			stage.Fx:Burst("poof", me, { size = 2 })
			stage.Buzz("light")
		end
	end
	if plugged and not self.was then
		stage.Sound:Play("toggle", { at = frame.Position, pitch = 0.6 })
		stage.Fx:Burst("poof", frame.Position + V(0, 3, 0), { size = 4 })
	end
	self.was = plugged
end

function Steam:Feast(_stars: number)
	local at = (self.frame * CF(0, 12, 24)).Position
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 2 })
	self.shelf.Stage.Buzz("medium")
end

function Steam:Destroy()
	for _, model in { self.vent, self.line, self.goose } do
		self.shelf.Kit:Drop(model)
	end
	for _, piece in self.wash do
		self.shelf.Kit:Drop(piece.model)
	end
	for _, puff in self.puffs do
		puff:Destroy()
	end
end

return Steam
