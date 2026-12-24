--[[
	Washing: the biggest underpants of the world as one meets them (server/Toon, lands/toon.md 5). Four ropes lead from its corners
	to the four places where somebody is needed, so the eye finds them without a word: a mole asleep on one end, a snail with a peg
	for a hat, a loose end in the grass, a knot at the fountain. What is off, is off: the rope snaps up, the cloth lifts there.

		local washing = Washing.new(ctx, parent, mill, Story)       mill = Minute/Mill
		washing:Step(dt, film)      film = the first minute has mill and washing now
		washing:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Lines = require(ReplicatedStorage.Content.Lines)
local Chime = require(script.Parent.Chime)
local Hands = require(script.Parent.Hands)
local Thing = require(script.Parent.Minute.Thing)

local C, WASHING, MILL = Config.TOON, Config.WASHING, Config.MILL
local V = Vector3.new
local SEEN = 900 -- studs from the street in which its small things are there
local ORDER = { "mole", "snail", "rope", "wind" }
-- How much of the mill and the washing is there at each size: 2, 8, 26 and 96 studs of 122.
local MILLS, PANTS = { 0, 0.06, 0.25, 1 }, { 0, 0.2, 0.5, 1 }
local ICONS = { mole = "feather", snail = "note", rope = "hand", wind = "cloud" }
local ENDS = { mole = 1.4, snail = 13.6, rope = 1.2, wind = 11 } -- height of the end of each rope
local THROW = { up = 215, far = 100 } -- a sail lets go: three seconds in the air, 300 studs

local Washing = {}
Washing.__index = Washing

local function bar(parent: Instance, colour: Color3): Part
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.Material, part.Color = Enum.Material.SmoothPlastic, colour
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- What a ray of the finger meets (big reads the attributes).
local function finger(parent: Instance, key: string, natural: number): Part
	local part = bar(parent, Color3.new(1, 1, 1))
	part.Name, part.Transparency, part.CastShadow, part.CanQuery = key, 1, false, true
	part:SetAttribute("Body", key)
	part:SetAttribute("Natural", natural)
	return part
end

function Washing.new(ctx: any, parent: Instance, mill: any, Story: any): any
	local Land, Kit = ctx:Get("Land"), ctx.World.Kit
	local self = setmetatable({
		ctx = ctx,
		mill = mill,
		chime = Chime.new(ctx, mill),
		Story = Story,
		parent = parent,
		time = 0,
		ropes = {},
		hands = Hands.new(ctx),
		near = false,
	}, Washing) :: any
	for _, id in ORDER do
		local at = C.PLACES[id]
		self.ropes[id] = { ground = V(at.x, Land:Height(at.x, at.z), at.z), off = 0 }
	end
	self.posts = {}
	for i, side in { -1, 1 } do
		local x = WASHING.x + side * WASHING.posts
		self.posts[i] = Thing.new(Kit, "toon/wash_post", parent, { shadow = true })
		self.posts[i]:At(CFrame.new(x, Land:Height(x, WASHING.z), WASHING.z), 1)
	end
	self.hits = { mill = finger(parent, "s_mill", 0), pants = finger(parent, "s_pants", 3) }
	return self
end

function Washing:_state(): (number, any)
	local land = self.Story:Land("toon")
	return land.step, land.done or {}
end

-- ─── What one does ───────────────────────────────────────────────────────────────────

-- A wind as large as a house: with the power she has, or she calls the one who has it.
function Washing:_blow()
	local Big, Mount, Powers = self.ctx:Get("Big"), self.ctx:Get("Mount"), self.ctx:Get("Powers")
	local Hud = self.ctx:Get("Hud")
	if Mount and Big and Mount:Size() < 2 then
		Big:Tap(2)
		return
	end
	local lead = Hud and Hud:Lead()
	local line = lead and Lines.ById[lead.line]
	if Powers and line and C.WIND[line.trick] then
		Powers:Cast(WASHING.x, WASHING.z)
	elseif Hud then
		local team = Hud:Find("team")
		if team then
			self.ctx.Stage.Sound:Play("asks", { at = self.ropes.wind.ground })
		end
	end
end

function Washing:_throw()
	local Mount = self.ctx:Get("Mount")
	local hub = self.mill:Hub()
	-- Towards the dog, whatever way she looked: there is grass on him, and beyond him the lake.
	local way = (V(0, 0, 20) - V(hub.X, 0, hub.Z)).Unit
	if Mount then
		Mount:Fling(THROW.up, way.X * THROW.far, way.Z * THROW.far)
	end
	self.ctx.Stage.Sound:Play("whoosh", { at = hub })
	self.ctx.Stage.Sound:Play("launch", { at = hub })
	self.ctx.Stage.Fx:Burst("feathers", hub, { size = 6 })
end

function Washing:_prompts(step: number, done: any, size: number)
	local told = self.Story:Did("mama") and not self.film
	for _, id in ORDER do
		local at = C.PLACES[id]
		local open = told and step < 4 and not done[id] and not (id == "rope" and self.pulls)
		self.hands:Offer(id, open, function()
			return {
				icon = ICONS[id],
				x = at.x,
				z = at.z,
				up = ENDS[id] + 3,
				reach = at.r,
				order = 3,
				fn = function()
					if id == "wind" then
						self:_blow()
					else
						self.hands:Do(id, at.size, function(ok)
							if ok and id == "rope" then
								self.pulls = self.time
								self.ctx.Stage.Sound:Play("creak", { at = self.ropes.rope.ground })
							end
						end)
					end
				end,
			}
		end)
	end
	self.hands:Offer("pants", told and step == 4 and size == 3, function()
		return {
			icon = "hand",
			x = WASHING.x,
			z = WASHING.z,
			up = 12,
			reach = 60,
			order = 5,
			fn = function()
				self.hands:Do("pants")
			end,
		}
	end)
	self.hands:Offer("pour", told and step < 5, function()
		return {
			icon = "turn",
			x = MILL.x,
			z = MILL.z,
			up = 6,
			reach = C.POUR - 6,
			order = 4,
			fn = function()
				self.hands:Do("pour")
			end,
		}
	end)
	self.hands:Offer("sail", told and step >= 5, function()
		return {
			icon = "jump",
			x = MILL.x,
			z = MILL.z,
			up = 10,
			reach = 30,
			order = 2,
			fn = function()
				self:_throw()
			end,
		}
	end)
end

-- ─── Ninety seconds ──────────────────────────────────────────────────────────────────

-- While the eight lights are in her hand the mill has a pin, and it goes when they do.
function Washing:_run(step: number, size: number)
	local Hud = self.ctx:Get("Hud")
	local runs = step == 4 and size < 3 and not self.film
	if runs and not self.mark and Hud then
		local hub = self.mill:Hub()
		self.mark = Hud:Mark("story.mill", { icon = "turn", x = hub.X, z = hub.Z, y = hub.Y + 4, order = 9 })
	elseif not runs and self.mark then
		self.mark()
		self.mark = nil
	end
end

-- ─── The mill turns again, and the whole land feels it ───────────────────────────────

function Washing:_wind(dt: number, from: Vector3)
	local wave = self.wave
	if not wave then
		return
	end
	wave.r += dt * 170
	wave.next -= dt
	if wave.next <= 0 then
		wave.next = 0.12
		-- Only the piece of the ring that is near her: a wave of leaves that comes, passes and goes.
		local hub = self.mill:Hub()
		local flat = V(from.X - hub.X, 0, from.Z - hub.Z)
		local way = if flat.Magnitude > 1 then flat.Unit else V(0, 0, 1)
		local Land = self.ctx:Get("Land")
		for side = -2, 2 do
			local a = math.atan2(way.Z, way.X) + side * math.min(0.5, 26 / math.max(wave.r, 26))
			local x, z = hub.X + math.cos(a) * wave.r, hub.Z + math.sin(a) * wave.r
			if math.max(math.abs(x), math.abs(z)) < 640 then
				self.ctx.Stage.Fx:Burst(
					if side % 2 == 0 then "petals" else "dust",
					V(x, Land:Height(x, z) + 2, z),
					{ size = 4, stream = V(math.cos(a), 0.1, math.sin(a)) * 40 }
				)
			end
		end
		if not wave.felt and wave.r > flat.Magnitude then
			wave.felt = true
			self.ctx.Stage.Sound:Play("gust", {})
			self.ctx.Stage.Sound:Play("cheer", {})
		end
	end
	if wave.r > 1250 then
		self.wave = nil
	end
end

function Washing:_whole()
	local Stage, hub = self.ctx.Stage, self.mill:Hub()
	self.wave = { r = 20, next = 0 }
	Stage.Fx:Burst("evolve", hub, { size = 12 })
	Stage.Sound:Play("fanfare", {})
	Stage.Camera:Shake(0.4, hub)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Washing:_small(id: string, recipe: string): any
	local row = self.ropes[id]
	if not row.guest then
		row.guest = Thing.new(self.ctx.World.Kit, recipe, self.parent, { shadow = true })
	end
	return row.guest
end

-- Who is at the end of a rope. gone: seconds since it came off, or nil.
function Washing:_guest(id: string, gone: number?)
	local row, time = self.ropes[id], self.time
	local Fx, Sound = self.ctx.Stage.Fx, self.ctx.Stage.Sound
	if id == "mole" then
		local up = if gone then math.max(0, 1 - math.abs(gone - 0.9) / 0.9) else 0
		-- Asleep only his helmet and his nose look out; tickled, he shoots out, laughs, and is gone.
		local high = if gone and gone > 1.8 then -4 else -1.5 + 0.18 * math.sin(time * 1.6) + 3.6 * up
		self:_small(id, "toon/mole"):At(
			CFrame.new(row.ground)
				* CFrame.new(0, high, 0)
				* CFrame.Angles(0, if gone then gone * 9 else 0.5, 0),
			0.45
		)
		if not row.drain then
			row.drain = Thing.new(self.ctx.World.Kit, "toon/wash_drain", self.parent)
			row.drain:At(CFrame.new(row.ground) * CFrame.Angles(0, 2.4, 0), 0.8)
		end
		if not gone and time > (row.snores or 0) then
			row.snores = time + 2.6
			Fx:Burst("zzz", row.ground + V(0, 4, 0), { size = 0.8 })
			Sound:Play("snore", { at = row.ground, pitch = 1.5 })
		end
	elseif id == "snail" then
		local look = if gone then math.max(0, 1 - math.abs(gone - 1.2) / 1.2) else 0
		self:_small(id, "toon/snail"):At(
			CFrame.new(row.ground + V(0, 7.6 + 0.12 * math.sin(time * 1.1), 0))
				* CFrame.Angles(-0.3 * look, 2.2 + 0.12 * math.sin(time * 0.4), 0),
			0.95
		)
	end
end

function Washing:_rope(id: string, done: boolean, dt: number, tall: number, feet: Vector3?)
	local row = self.ropes[id]
	local corner = self.mill:Corner(id)
	local low = row.ground + V(0, ENDS[id], 0)
	if id == "rope" and self.pulls and feet then
		low = feet + V(0, math.max(1.5, tall * 0.55), 0)
	end
	if done and not row.gone then
		row.gone = 0
		if row.seen then -- not when one comes back to it later
			self.ctx.Stage.Fx:Burst("stars", low, { size = 2.5 })
			self.ctx.Stage.Sound:Play("launch", { at = low })
			self.ctx.Stage.Sound:Play(if id == "snail" then "surprised" else "giggle", { at = low })
			self.mill:Nudge(1)
		else
			row.gone = 9
		end
	elseif not done then
		row.gone, row.seen = nil, true
	end
	if row.gone then
		row.gone += dt
	end
	self:_guest(id, row.gone)
	local k = if row.gone then math.clamp(row.gone / 0.4, 0, 1) else 0
	if k >= 1 then
		if row.line then
			row.line:Destroy()
			row.peg:Destroy()
			row.line, row.peg = nil, nil
		end
		return
	end
	if not row.line then
		row.line = bar(self.parent, Color3.fromRGB(255, 243, 220))
		row.peg = Thing.new(self.ctx.World.Kit, "toon/wash_peg", self.parent, { shadow = true })
	end
	local till = low:Lerp(corner, k * k)
	local long = math.max(0.1, (corner - till).Magnitude)
	row.line.Size = V(0.55, 0.55, long)
	row.line.CFrame = CFrame.lookAt(till:Lerp(corner, 0.5), corner)
	local tremble = 0.05 * math.sin(self.time * 23) * (if self.pulls and id == "rope" then 3 else 1)
	row.peg:At(
		CFrame.new(till - V(0, 1, 0)) * CFrame.Angles(k * 9, 0.7, tremble),
		if id == "rope" then 0.7 else 0.8
	)
end

function Washing:_clear()
	for _, row in self.ropes do
		for _, name in { "line", "peg", "guest", "drain" } do
			if row[name] then
				row[name]:Destroy()
				row[name] = nil
			end
		end
	end
end

function Washing:Step(dt: number, film: boolean, from: Vector3?, tall: number)
	self.time += dt
	self.film = film
	local Big, mill = self.ctx:Get("Big"), self.mill
	local step, done = self:_state()
	local robbed = self.Story:Did("mama")
	local millSize = if Big then Big:Size("s_mill", 0) else 0
	local size = if Big then Big:Size("s_pants", 3) else 3
	if step >= 5 then
		millSize, size = 3, 0
	end
	if not film then
		if not robbed then
			millSize, size = 3, 0
		end
		-- Whatever has changed since the last look goes there with a jump; the first time it simply stands so.
		if self.millSize ~= millSize then
			if self.millSize == nil then
				mill:Set(MILLS[millSize + 1])
			else
				mill:Go(MILLS[millSize + 1], 0.5)
				local grew = millSize > self.millSize
				self.ctx.Stage.Sound:Play(if grew then "grow" else "deflate", { at = mill:Hub() })
				if step >= 5 and grew then
					self:_whole()
				end
			end
			self.millSize = millSize
		end
		if self.size ~= size then
			mill:Pants(PANTS[size + 1], if self.size == nil then 0.01 else 0.6)
			self.size = size
		end
		-- With three lights it turns, and a breath of it lifts one leg: something shines in there.
		mill:Pose(if millSize == 2 and step < 5 then 1 else 0, if step == 4 and size == 3 then 1 else 0)
	end

	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero
	local near = robbed and not film and (eye - V(WASHING.x, eye.Y, WASHING.z)).Magnitude < SEEN
	if near then
		if self.pulls and (done.rope or self.time - self.pulls > C.PULL.seconds) then
			self.pulls = nil
		end
		for _, id in ORDER do
			self:_rope(id, done[id] == true or step >= 4, dt, tall, from)
		end
	elseif self.near then
		self:_clear()
	end
	self.near = near

	local hub, scale = mill:Hub(), mill:Scale()
	self.hits.mill.Size = V(60, 150, 60) * math.max(scale, 0.04)
	self.hits.mill.CFrame = CFrame.new(hub.X, hub.Y - 18 * scale, hub.Z)
	self.hits.pants.Size = V(150, 62, 60) * math.max(mill:Wide(), 0.02)
	self.hits.pants.CFrame = CFrame.new(mill:Middle())
	-- A finger finds them only when they can be sized: else it would hold them and nothing would happen.
	self.hits.mill.CanQuery = robbed and step < 5
	self.hits.pants.CanQuery = step == 4

	local Land = self.ctx:Get("Land")
	if step >= 5 and Land.Hour then
		self.chime:Step(dt, Land:Hour(), eye)
	end
	self:_prompts(step, done, size)
	self:_run(step, size)
	if from then
		self:_wind(dt, from)
	end
end

function Washing:Destroy()
	self:_clear()
	self.hands:Clear()
	if self.mark then
		self.mark()
		self.mark = nil
	end
	for _, post in self.posts do
		post:Destroy()
	end
	for _, hit in self.hits do
		hit:Destroy()
	end
end

return Washing
