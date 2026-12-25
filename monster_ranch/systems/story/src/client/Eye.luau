--[[
	Eye: how the first evening ends (lands/toon.md 8, 43:00). Everybody sleeps, the hum goes on from below, and the hill under the
	ranch opens an eye beside the gate, as large as the door. It looks at you, and at your shoulder. Content; it shuts, and the hill
	takes one step to the west. The eye itself belongs to the ranch (home, World/Place); this is only the moment.

		local eye = Eye.new(ctx, place, glow, done)     place = { At = cframe of the eye, front +z; Look = fn(seconds) };
		                                                glow() lets the light on the shoulder flare; done() when it was seen
		eye:Step(dt) -> over: boolean
		eye:Destroy()
	The hands are taken for HOLDS seconds, not longer (BUILD.md: six at most). While the ground hums something else may have begun, a
	fight or a lap: then the lid stays shut until she is free, and after PATIENT seconds it does so for today. Whoever takes her out of
	the middle of it gets her. In both cases she has not seen it, and it comes another time.
]]

local HUM = 2.6 -- seconds in which one still walks about and wonders what that is
local HOLDS = 5.6
local PATIENT = 8
local OPENS, SEES, SHUTS = 0.9, 2.5, 4.3 -- within these

local Eye = {}
Eye.__index = Eye

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Eye.new(ctx: any, place: any, glow: () -> (), done: () -> ()): any
	local self =
		setmetatable({ ctx = ctx, place = place, glow = glow, done = done, time = 0, waits = 0 }, Eye) :: any
	ctx.Stage.Sound:Play("purr", { at = place.At.Position, pitch = 0.4 })
	return self
end

function Eye:_camera(): CFrame
	local at = self.place.At
	local k = (self.time - HUM) / HOLDS
	-- From where one stands before a large animal: a little below its eye, and closer with every breath.
	local from = at * CFrame.new(4.5 - 2 * k, 4.4 - 0.8 * k, 19 - 5 * k)
	return CFrame.lookAt(from.Position, (at * CFrame.new(0, 2.3, 0)).Position)
end

-- false: somebody else has her.
function Eye:_take(): boolean
	local Mount, Hud = self.ctx:Get("Mount"), self.ctx:Get("Hud")
	if Mount then
		local function lost()
			self.lost = true
		end
		if Mount:Busy() or Mount:Take("film", lost) == false then
			return false
		end
	end
	if Hud then
		Hud:Quiet("film", true)
	end
	self.camera = self.ctx.Stage.Camera:Take({
		name = "Eye",
		priority = 60,
		blend = 0.9,
		step = function()
			return self:_camera()
		end,
		fov = 46,
		subject = (self.place.At * CFrame.new(0, 2.3, 0)).Position,
		size = 5,
		film = true,
	})
	return true
end

function Eye:_give()
	local Mount, Hud = self.ctx:Get("Mount"), self.ctx:Get("Hud")
	if self.camera then
		self.camera:Release(0.9)
		self.camera = nil
		if Mount then
			Mount:Give("film")
		end
		if Hud then
			Hud:Quiet("film", false)
		end
	end
end

function Eye:Step(dt: number): boolean
	if self.lost then
		self:_give()
		return true
	end
	local was = self.time
	self.time += dt
	local Stage, at = self.ctx.Stage, self.place.At.Position
	local function on(moment: number): boolean
		return was < moment and self.time >= moment
	end
	if on(1.3) then
		Stage.Sound:Play("giant.breath", { at = at })
		Stage.Ground:Jolt(at, 0.3)
	elseif on(HUM) then
		if not self:_take() then
			self.time = was
			self.waits += dt
			return self.waits > PATIENT
		end
	elseif on(HUM + OPENS) then
		self.place.Look(SHUTS - OPENS)
		Stage.Sound:Play("giant.look", { at = at })
		Stage.Fx:Burst("dust", at + Vector3.new(0, 3, 0), { size = 3 })
	elseif on(HUM + SEES) then
		self.glow()
		Stage.Sound:Play("ready", {})
	elseif on(HUM + SHUTS) then
		Stage.Sound:Play("giant.breath", { at = at })
		Stage.Fx:Burst("hearts", at + Vector3.new(0, 5, 0), { size = 2 })
	elseif on(HUM + HOLDS) then
		self:_give()
		self.done()
	elseif on(HUM + HOLDS + 1.1) then
		-- One step. In all these years nobody has felt it.
		Stage.Ground:Jolt(at, 1)
		Stage.Camera:Shake(0.35, at)
		Stage.Sound:Play("giant.step", { at = at })
		for i = -3, 3 do
			local side = self.place.At * CFrame.new(i * 11, 0.5, -math.abs(i) * 3)
			Stage.Fx:Burst(if i % 2 == 0 then "dust" else "petals", side.Position, { size = 3 })
		end
	end
	return self.time > HUM + HOLDS + 2
end

-- For the pictures and whoever asks: how far the lid is up, 0 to 1.
function Eye:Open(): number
	local t = self.time - HUM
	return smooth((t - OPENS) / 0.5) * (1 - smooth((t - SHUTS) / 0.4))
end

function Eye:Destroy()
	self:_give()
end

return Eye
