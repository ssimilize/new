--[[
	Sneeze, as one sees it: a feather stands under the nose of a Hill that is asleep, and swings when it breathes in. Small ones who run about
	there make its head go up, a third with each breath. Then it holds its breath with one eye open: the time to choose a size. And then.
	Whoever flies sees a print far out in the land with light over it: there it is good to come down.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Sneeze)
local Fit = require(ReplicatedStorage.Systems.Tasks.Fit)
local Prints = require(script.Parent.Parent.Prints)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local LIFT = 5 -- degrees its nose is higher after each step
local HIGH = -19 -- and while it holds its breath
local BLOW = 0.16 -- seconds its head needs from up there down to the earth
local GUSTS = { 8, 34, 62, 92 } -- studs in front of the nose where one sees the wind
local ASIDE = 26 -- degrees it turns its nose away when it will not
local LIGHT = 46 -- studs of the column over the print

local Sneeze = {}
Sneeze.__index = Sneeze

function Sneeze.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self =
		setmetatable({ shelf = shelf, place = place, frame = frame, time = 0, nod = 0 }, Sneeze) :: any
	self.feather = shelf.Kit:Put("toon/task_feather", frame)
	self.print = Prints.new(shelf, 0)
	local Hills = shelf.ctx:Get("Hills")
	if Hills and Hills.Moods then
		self.hills = Hills
		Hills:Moods("sneeze_" .. place.id, function(key)
			return if key == place.hill then self.mood else nil
		end)
	end
	self:Show(state)
	return self
end

function Sneeze:_ground(right: number, ahead: number): Vector3
	local x, z = Fit.out(self.place, right, ahead)
	return V(x, self.shelf.Ground(x, z), z)
end

function Sneeze:_mark(on: boolean)
	if on == (self.goal ~= nil) then
		return
	elseif not on then
		self.goal:Destroy()
		self.beam:Destroy()
		self.goal, self.beam = nil, nil
		return
	end
	self.goal = Prints.new(self.shelf, 1)
	local beam = Instance.new("Part")
	beam.Name, beam.Shape, beam.Material = "TaskBeam", Enum.PartType.Cylinder, Enum.Material.Neon
	beam.Color, beam.Transparency, beam.CastShadow = Color3.fromRGB(255, 224, 130), 0.6, false
	beam.Anchored, beam.CanCollide, beam.CanQuery, beam.CanTouch = true, false, false, false
	beam.Size = V(LIGHT, 7, 7)
	beam.CFrame = CF(self.land + V(0, LIGHT / 2, 0)) * TURN(0, 0, math.pi / 2)
	beam.Parent = workspace
	self.beam = beam
end

function Sneeze:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	local fresh = self.seed ~= state.seed
	if fresh then
		self.seed, self.step = state.seed, now.step
		self.blown = now.ends and now.ends.at or nil
		self.held = now.at or nil
		self.shut = now.shut
		self.land = self:_ground(Plan.land(now.seed))
		self.down = false
		self:_mark(false)
	end
	self.now, self.done = now, state.till ~= false
	local nose = self.frame.Position + V(0, 12, 0)
	if now.step > self.step then
		self.step = now.step
		stage.Sound:Play("sniff", { at = nose, pitch = 0.5 + now.step * 0.12, volume = 1 })
		stage.Fx:Burst("feathers", nose, { size = 1.4 })
		stage.Buzz("light")
	end
	if now.shut and self.shut ~= now.shut then -- not now: it wrinkles its nose and turns it to the other side
		self.shut = now.shut
		stage.Sound:Play("sniff", { at = nose, pitch = 0.6 })
		stage.Sound:Play("nope", { at = nose, pitch = 0.6 })
		stage.Fx:Burst("feathers", nose, { size = 1 })
	end
	if now.at and self.held ~= now.at then
		self.held = now.at
		stage.Sound:Play("effort", { at = nose, pitch = 0.5 })
		stage.Sound:Play("charge", { at = nose, pitch = 0.7 })
	end
	local ends = now.ends
	if ends and self.blown ~= ends.at then
		self.blown = ends.at
		self.blew = self.time
		self:_blow(ends)
	end
	local mine = "u" .. self.shelf.Me
	if now.landed[mine] and not self.down and not fresh then
		self.down = true
		stage.Sound:Play("bullseye", { at = self.land })
		stage.Fx:Burst("stars", self.land + V(0, 3, 0), { size = 2 })
		stage.Buzz("medium")
	end
	self:_mark(ends ~= false and ends.who[mine] == "fly" and not self.done and not now.landed[mine])
end

function Sneeze:_blow(ends: any)
	local stage, mount = self.shelf.Stage, self.shelf.Mount
	local nose = self.frame.Position + V(0, 8, 0)
	stage.Sound:Play("sneeze", { at = nose, pitch = 0.45, volume = 1 })
	stage.Sound:Play("gust", { at = nose, pitch = 0.6, volume = 1 })
	self.gusts = if ends.back then 0 else 1
	if ends.back then
		-- somebody as large as the Hill itself stood there: all of it comes back into its own face
		stage.Sound:Play("bounce", { at = nose })
		stage.Fx:Burst("impact", nose, { size = 6 })
		stage.Fx:Burst("feathers", nose + V(0, 20, 0), { size = 6 })
	end
	local what = ends.who["u" .. self.shelf.Me]
	local body, at = mount:Body(), mount:Place().Position
	if what == "fly" or what == "roll" then
		local right, ahead = Fit.into(self.place, at.X, at.Z)
		local up, vr, va = Plan.throw(right, ahead, what)
		local way = self.frame:VectorToWorldSpace(V(vr, 0, va))
		mount:Fling(up, way.X, way.Z)
		stage.Sound:Play(if what == "fly" then "whoosh" else "slide", { at = at })
		stage.Buzz("heavy")
	elseif what == "stand" or what == "back" then
		if body then
			body:Squash(0.16)
		end
		stage.Fx:Burst("feathers", at + V(0, 24, 0), { size = 4 })
		stage.Fx:Burst("crumbs", at + V(0, 28, 0), { size = 3 })
		stage.Sound:Play("thud", { at = at, pitch = 0.8 })
		stage.Buzz("medium")
	elseif what == "safe" then
		stage.Sound:Play("giggle", { at = at })
	end
end

-- Where its head is: a mood for systems/hills, added to its sleep.
function Sneeze:_pose(dt: number)
	local now, time = self.now, self.shelf.Now()
	local phase, share = Plan.breath(now.step, time - now.since)
	local want, up, ear, face = 0, 0, 0, nil :: string?
	if self.blew and self.time - self.blew < 2.6 then
		local t = self.time - self.blew
		face = "awake"
		if t < BLOW then
			self.nod = HIGH + (12 - HIGH) * Ease.inQuad(t / BLOW)
		else
			self.nod = 12 * math.exp(-(t - BLOW) * 2) * math.cos((t - BLOW) * 7)
		end
		ear = -20 * math.exp(-t * 2)
	else
		local tickled = now.step > 0 or now.fill > 0
		if now.at and not now.ends then
			want, up, ear, face = HIGH, 4, 24, "peek"
			want += math.sin(self.time * 34) * 0.5 -- a… a…
		elseif not now.ends and not self.done then
			local breath = if phase == "in" then share else 1 - share
			want = -LIFT * (now.step * 0.8 + now.fill / 4) - (if tickled then 3 else 0.8) * breath
			up = (if tickled then 2.4 else 0.6) * breath
			ear = if tickled then 8 * breath else 0
		end
		self.nod += (want - self.nod) * math.min(1, dt * 5)
	end
	local aside = if now.shut and now.shut > time then ASIDE else 0
	self.look = (self.look or 0) + (aside - (self.look or 0)) * math.min(1, dt * 4)
	self.mood = { nod = self.nod, up = up, look = self.look, ear = { ear, ear }, face = face }
	return phase, share
end

function Sneeze:Step(dt: number)
	self.time += dt
	local now, stage = self.now, self.shelf.Stage
	local phase, share = self:_pose(dt)
	local asleep = not (self.hills and self.hills:Awake() and self.hills:Awake().key == self.place.hill)
	-- the feather: drawn to the nose with every breath, away with the next; when it has sneezed it is gone until it is itchy again
	local lean = if phase == "in" then -0.42 * Ease.inOutSine(share) else -0.42 + 0.7 * Ease.outBack(share)
	local gone = now.ends ~= false or self.done or now.shut ~= nil and now.shut > self.shelf.Now()
	local sway = math.sin(self.time * 13) * (if now.at then 0.12 else 0.03)
	self.feather:PivotTo(
		self.frame
			* CF(0, if gone or not asleep then -40 else 0, 0)
			* TURN(if now.at then -0.45 else lean, 0, sway)
	)
	local wants = not gone and not now.at and asleep
	local at = self:_ground(math.sin(self.time * 1.6) * 7, 5 + math.cos(self.time * 1.6) * 3)
	self.print:Right(false)
	self.print:Step(
		dt,
		CF(at + V(0, if wants then 0.06 else -30, 0))
			* self.frame.Rotation
			* TURN(0, math.cos(self.time * 1.6) * math.pi / 2, 0)
	)
	if phase ~= self.phase then
		self.phase = phase
		if wants then
			stage.Sound:Play(if phase == "in" then "breath" else "wind", {
				at = self.frame.Position,
				pitch = if phase == "in" then 0.6 + now.step * 0.1 else 0.7,
				volume = if now.step > 0 then 0.8 else 0.35,
			})
		end
	end
	if self.gusts and self.gusts > 0 and self.time - self.blew > (self.gusts - 1) * 0.07 then
		local far = GUSTS[self.gusts]
		stage.Fx:Burst("dust", self:_ground(0, far) + V(0, 6, 0), { size = 2.5 + self.gusts })
		stage.Fx:Burst("feathers", self:_ground(0, far) + V(0, 10, 0), { size = 2 + self.gusts * 0.8 })
		self.gusts = if self.gusts < #GUSTS then self.gusts + 1 else 0
	end
	if self.goal then
		self.goal:Step(dt, CF(self.land + V(0, 0.06, 0)) * self.frame.Rotation)
		self.beam.Transparency = 0.62 + math.sin(self.time * 5) * 0.1
	end
end

function Sneeze:Feast(stars: number)
	local at, stage = self.shelf.Mount:Place().Position, self.shelf.Stage
	stage.Sound:Play("cheer", { at = at, volume = 0.6 })
	stage.Buzz("medium")
	if stars > 0 then
		stage.Fx:Confetti()
	end
end

function Sneeze:Destroy()
	if self.hills then
		self.hills:Moods("sneeze_" .. self.place.id, nil)
	end
	self:_mark(false)
	self.print:Destroy()
	self.shelf.Kit:Drop(self.feather)
end

return Sneeze
