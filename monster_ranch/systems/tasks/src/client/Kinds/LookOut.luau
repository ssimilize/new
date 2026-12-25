--[[
	Look-out, as one sees it: two painted footprints and a mouse with a telescope. Whoever stands in them as a hill looks out of the
	monster's eyes: drag turns the view, what glitters is somebody or something, what comes near the middle shows what it is, a tap finds it.
	Three finds stay marked on the screen for ten minutes.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Big = require(ReplicatedStorage.Content.Big)
local Pick = require(ReplicatedStorage.Systems.Tasks.Kinds.LookOut)
local Count = require(script.Parent.Parent.Count)
local Ghost = require(script.Parent.Parent.Ghost)

local V, CF = Vector3.new, CFrame.new
local WIDE, CLOSE = 64, 40 -- the lens, and when something is in the middle
local MIDDLE = math.rad(13) -- so near to the middle one sees what it is
local TAP = 46 -- thumb pixels around a glitter that count
local TELL = 2.6 -- seconds between two finds that go to the server: a quick finger loses none of them
local RISE = 0.6 -- seconds until the picture is in her head
local LOW, HIGH = math.rad(-38), math.rad(4)

local LookOut = {}
LookOut.__index = LookOut

function LookOut.new(shelf: any, place: any, _state: any)
	local self =
		setmetatable({ shelf = shelf, place = place, things = {}, time = 0, sights = {} }, LookOut) :: any
	local y = shelf.Ground(place.x, place.z)
	self.frame = CF(place.x, y, place.z) * CFrame.Angles(0, place.turn or 0, 0)
	local function put(name: string, at: any, scale: number?): any
		local spot = self.frame * at
		local floor = shelf.Ground(spot.X, spot.Z)
		local thing = shelf.Kit:Put(name, spot + V(0, floor - spot.Y, 0), { scale = scale })
		table.insert(self.things, thing)
		return thing
	end
	put("toon/task_print", CF(-15, 0, 0) * CFrame.Angles(0, 0.12, 0))
	put("toon/task_print", CF(15, 0, 3) * CFrame.Angles(0, -0.12, 0))
	put("toon/task_scope", CF(34, 0, 6), 1.3)
	self.mouse = put("toon/task_guest", CF(34, 0, -2) * CFrame.Angles(0, 0.2, 0), 1.6)
	self.stand = self.mouse:GetPivot()
	return self
end

function LookOut:Show(_state: any) end

function LookOut:_mine(): any
	local this = self.shelf.ctx.Store:Get("session.Tasks.now")
	return if this and this.task == self.place.id and this.sights then this else nil
end

-- ─── Up there ────────────────────────────────────────────────────────────────────────

function LookOut:_open(this: any)
	local shelf, ctx = self.shelf, self.shelf.ctx
	shelf.Mount:Take("task")
	self.up, self.turn, self.tilt, self.lens = true, self.place.turn or 0, math.rad(-12), WIDE
	self.found, self.sights, self.rise = 0, {}, 0
	self.tells, self.told = {}, self.time
	self.count = Count.new(ctx, "camera", Pick.FINDS)
	for n, sight in this.sights do
		local at = V(sight.x, shelf.Ground(sight.x, sight.z) + sight.up, sight.z)
		local far = (at - self.frame.Position).Magnitude
		local spot = Instance.new("Part")
		spot.Name, spot.Anchored, spot.CanCollide, spot.CanQuery = "Sight", true, false, false
		spot.Transparency, spot.Size, spot.Position = 1, V(1, 1, 1), at
		spot.Parent = Workspace
		self.sights[n] = {
			sight = sight,
			part = spot,
			loop = shelf.Stage.Fx:Loop("sparkle", spot, { size = math.max(4, far / 42), count = 1.4 }),
			found = false,
		}
	end
	local from
	self.stop = ctx.UI.Glass({
		Down = function()
			from = Vector2.new(self.turn, self.tilt)
			self.dragged = false
		end,
		Move = function(finger)
			if from and finger.Moved.Magnitude > 10 then
				self.dragged, self.used = true, true
				local k = math.rad(self.lens) / 320 * 1.15
				self.turn = from.X + finger.Moved.X * k
				self.tilt = math.clamp(from.Y + finger.Moved.Y * k, LOW, HIGH)
			end
		end,
		Up = function(finger)
			if not self.dragged then
				self:_tap(finger.At, finger.Key ~= nil)
			end
			from = nil
		end,
		Keys = { "Space", "ButtonA" },
	})
	self.ghost = self.ghost or Ghost.new(ctx)
	self.film = shelf.Stage.Camera:Take({
		name = "Tasks.LookOut",
		priority = 18,
		blend = 1,
		step = function(dt)
			local best = self:_nearest()
			local lens = if best then CLOSE else WIDE
			self.lens += (lens - self.lens) * math.min(1, dt * 3.5)
			local sway = math.sin(self.time * 0.8) * 0.006 -- she breathes
			local eye = self.frame.Position + V(0, Big.SIZES[4].studs * 1.04, 0)
			local look = CFrame.Angles(0, self.turn + math.pi, 0) * CFrame.Angles(self.tilt + sway, 0, 0)
			return CF(eye) * look * CF(0, 0, -26), self.lens
		end,
	})
end

-- One looks out of her eyes, so she and who rides on her are not in the picture: only here, everybody else sees them stand.
function LookOut:_gone(on: boolean)
	local ctx = self.shelf.ctx
	local body = self.shelf.Mount:Body()
	if body then
		for _, part in body.model:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = if on then 1 else 0
			end
		end
	end
	local Hero = ctx:Get("Hero")
	local walker = Hero and Hero:Of(ctx.Player.UserId)
	if walker then
		walker.Hero:Show(if on then 0 else 1)
	end
end

-- What is in the middle of the picture: its row, or nil.
function LookOut:_nearest(): any
	local camera = Workspace.CurrentCamera
	local best, least = nil, MIDDLE
	for _, one in self.sights do
		if not one.found then
			local angle = math.acos(
				math.clamp(
					camera.CFrame.LookVector:Dot((one.part.Position - camera.CFrame.Position).Unit),
					-1,
					1
				)
			)
			if angle < least then
				best, least = one, angle
			end
		end
	end
	return best
end

function LookOut:_tap(at: Vector2, key: boolean)
	local camera = Workspace.CurrentCamera
	local best, least = nil, TAP * camera.ViewportSize.Y / 320
	for n, one in self.sights do
		if not one.found then
			local point, seen = camera:WorldToViewportPoint(one.part.Position)
			local far = (Vector2.new(point.X, point.Y) - at).Magnitude
			if seen and not key and far < least then
				best, least = n, far
			end
		end
	end
	if key then
		local middle = self:_nearest()
		best = middle and table.find(self.sights, middle)
	end
	if best and self.found < Pick.FINDS then
		self:_find(best)
	else
		self.shelf.Stage.Sound:Play("pick", { pitch = 0.7, volume = 0.5 })
	end
end

function LookOut:_find(n: number)
	local one, stage = self.sights[n], self.shelf.Stage
	one.found = true
	one.loop:Stop()
	self:_name(nil)
	self.found += 1
	self.count:Set(self.found)
	local size = math.max(4, (one.part.Position - self.frame.Position).Magnitude / 30)
	stage.Fx:Burst("stars", one.part.Position, { size = size })
	stage.Sound:Play("pick", { pitch = 1 + self.found * 0.18 })
	stage.Buzz("light")
	self.shelf.ctx:Get("Hud"):Mark("look_" .. one.sight.id, {
		icon = one.sight.icon,
		x = one.sight.x,
		z = one.sight.z,
		till = self.shelf.Now() + Pick.STAY,
		order = 10 + self.found,
	})
	table.insert(self.tells, n)
end

-- A find goes to the server and stays in the list until it is counted there: one that came too early is sent again.
function LookOut:_tell(this: any, n: number)
	local tells = self.tells
	if this.found["s" .. n] then
		table.remove(tells, 1)
		return
	end
	task.spawn(function()
		if self.shelf.Act(self.place.id, "find", n) and tells[1] == n then
			table.remove(tells, 1)
		end
	end)
end

-- The bubble that says what it is.
function LookOut:_name(one: any)
	if self.named == one then
		return
	end
	self.named = one
	if self.bubble then
		self.bubble()
		self.bubble = nil
	end
	if one then
		local UI = self.shelf.ctx.UI
		self.bubble = UI.Mount(one.part, function()
			return UI.Bubble({
				At = one.part,
				Up = 6,
				Far = 3000,
				Size = Vector2.new(60, 56),
				Children = UI.Icon(one.sight.icon, { Size = 38 }),
			})
		end)
		self.shelf.Stage.Sound:Play("toggle", { pitch = 1.4, volume = 0.5 })
	end
end

function LookOut:_close()
	self.up = false
	self:_name(nil)
	self.stop()
	self:_gone(false)
	self.film:Release(1.1)
	self.count:Destroy()
	self.ghost:Hide()
	for _, one in self.sights do
		one.loop:Stop()
		one.part:Destroy()
	end
	self.sights = {}
	self.shelf.Mount:Give("task")
end

function LookOut:Step(dt: number)
	self.time += dt
	local time = self.time
	local this = self:_mine()
	if this and not self.up then
		self:_open(this)
	elseif self.up and not this then
		self:_close()
	end
	-- The mouse looks through the telescope, and up at whoever comes.
	local near = (self.shelf.Mount:Place().Position - self.stand.Position).Magnitude < 60
	local lean = if near
		then -0.35 + math.sin(self.time * 6) * 0.06
		else 0.1 + math.sin(self.time * 0.7) * 0.06
	local hop = if near then math.abs(math.sin(self.time * 5)) * 0.8 else 0
	self.mouse:PivotTo(self.stand * CF(0, hop, 0) * CFrame.Angles(lean, 0, 0))
	if self.up then
		-- when the picture has arrived up there; again and again, for her coat may just have come from the server
		self.rise = (self.rise or 0) + dt
		if self.rise > RISE and time - (self.gone or -9) > 0.3 then
			self.gone = time
			self:_gone(true)
		end
		if self.tells[1] and time - self.told > TELL then
			self.told = time
			self:_tell(this, self.tells[1])
		end
		self:_name(self:_nearest())
		local view = Workspace.CurrentCamera.ViewportSize
		if not self.used then
			self.ghost:Show("drag", function()
				return Vector2.new(view.X * (0.5 + 0.17 * math.sin(self.time * 1.7)), view.Y * 0.66)
			end)
		elseif self.named and self.found == 0 then
			self.ghost:Show(
				"tap",
				Ghost.world(function()
					return self.named and self.named.part.Position
				end)
			)
		else
			self.ghost:Hide()
		end
		self.ghost:Step(dt)
	end
end

function LookOut:Prompt(): string?
	return if self.up then nil else "paw"
end

function LookOut:Ask()
	if self.shelf.Size() < 3 then
		self:Oops("low")
	end
	self.shelf.Begin(self.place.id)
end

-- Far too small for these feet: she stretches, hops once, and the mouse laughs.
function LookOut:Oops(what: string)
	if what ~= "low" or (self.last and self.time - self.last < 2) then
		return
	end
	self.last = self.time
	local body = self.shelf.Mount:Body()
	if body then
		body:Squash(-0.3)
		body:Do("hop", {})
	end
	self.shelf.Stage.Sound:Play("giggle", { at = self.stand.Position, pitch = 1.5 })
end

function LookOut:Feast(_stars: number)
	local at = self.frame.Position + V(0, Big.SIZES[4].studs, 0)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Buzz("medium")
end

function LookOut:Destroy()
	if self.up then
		self:_close()
	end
	for _, thing in self.things do
		self.shelf.Kit:Drop(thing)
	end
	table.clear(self.things)
	if self.ghost then
		self.ghost:Destroy()
	end
end

return LookOut
