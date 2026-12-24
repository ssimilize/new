--[[
	Lion: autumn is still a pencil drawing (server/Painted, lands/painted.md 6). A lion sleeps in it, as large as a hill, white on white. The
	orange pan glimmers; whoever comes out of it drips. Then lines lie on the ground before him, first one as wide as a house: ride it, and
	with every piece a tuft of his mane catches fire. Six lines for a horse are his whiskers, two dots for a kitten his eyes. He opens
	them, looks at her, has to sneeze, and what lies there then belongs to the fox, whose brush is as thin as a match.

		local lion = Lion.new(ctx, parent, Story, spark)
		lion:Paint({ wet, down })            event Paint
		lion:Step(dt, feet)
		lion:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Bits = require(script.Parent.Bits)
local Gust = require(script.Parent.Gust)
local Hands = require(script.Parent.Hands)

local C = Config.PAINTED
local V = Vector3.new
local LAND, SEEN = "painted", 760
local ORANGE, PENCIL = Color3.fromRGB(255, 138, 42), Color3.fromRGB(176, 186, 205)
local BRUSHES = { 0.045, 0.1, 0.3, 1 } -- of 100 studs, by size
local EYE = V(15, 6, 36) -- of his head; the other one is its mirror
local WHISKER = V(16, -13, 37)
-- Seconds of the sneeze: he opens his eyes; draws breath; there it is; the lights lie still.
local BREATH, SNEEZE, LIES = 1.2, 2.4, 3.2
local SWING, STROKE = 2.6, 0.7 -- the stroke of the brush over the whole east; at this share of it he has his colours

local Lion = {}
Lion.__index = Lion

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Lion.new(ctx: any, parent: Instance, Story: any, spark: any): any
	local Land = ctx:Get("Land")
	local function ground(at: any): Vector3
		return V(at.x, Land:Height(at.x, at.z), at.z)
	end
	return setmetatable({
		ctx = ctx,
		parent = parent,
		Story = Story,
		spark = spark,
		ground = ground,
		hands = Hands.new(ctx),
		head = CFrame.new(ground(C.LION) + V(0, C.LION.up, 0)) * CFrame.Angles(0, math.rad(C.LION.turn), 0),
		things = Bits.things(ctx.World.Kit, parent),
		born = {}, -- [name] = when it was painted, for the pop
		mane = {},
		wet = 0,
		time = 0,
		drip = 0,
	}, Lion)
end

function Lion:Paint(what: any)
	if what.wet > self.wet + 5 then
		self.ctx.Stage.Sound:Play("splash", { at = self.ground(C.PAN), pitch = 0.8 })
		self.ctx.Stage.Fx:Burst("paint", self.ground(C.PAN) + V(0, 4, 0), { colour = ORANGE, size = 4 })
	end
	self.wet = what.wet
	for cell in what.down do
		self.mane[tonumber(cell) :: number] = true
	end
end

-- ─── Him ─────────────────────────────────────────────────────────────────────────────

-- How large something that was just painted is: it comes with a jump. The first look finds it standing.
function Lion:_pop(name: string, at: Vector3, note: number): number
	local since = self.born[name]
	if not since then
		since = if self.looked then self.time else -9
		self.born[name] = since
		if self.looked then
			self.ctx.Stage.Fx:Burst("paint", at, { colour = ORANGE, size = 3 })
			self.ctx.Stage.Sound:Play("bell", { at = at, pitch = 0.7 * 2 ^ (note / 12) })
		end
	end
	local k = math.min(1, (self.time - since) / 0.35)
	return math.max(0.05, k * (1 + 0.5 * math.sin(k * math.pi)))
end

function Lion:_breathes(): CFrame
	local t, film = self.time, self.film
	local head = self.head
		* CFrame.new(0, 1.2 * math.sin(t * 1.1), 0)
		* CFrame.Angles(0, 0, math.rad(1.5) * math.sin(t * 0.55))
	if film then
		local back = smooth((film - BREATH) / (SNEEZE - BREATH)) * (1 - smooth((film - SNEEZE) / 0.12))
		local forth = smooth((film - SNEEZE) / 0.12) * (1 - smooth((film - SNEEZE - 0.25) / 0.8))
		head *= CFrame.Angles(math.rad(-16 * back + 22 * forth), 0, 0) * CFrame.new(
			0,
			0,
			12 * forth - 6 * back
		)
	end
	return head
end

function Lion:_draws(step: number, done: any)
	local head = self:_breathes()
	if step >= 2 and (self.swings or 1) >= STROKE then
		self.things:Only("mane")
		self.things:Only("whisker")
		self.things:Only("eye")
		self.things:Drop("sketch")
		self.things:Put("lion", "painted/lion"):At(head, 1.02)
		return
	end
	self.things:Drop("lion")
	self.things:Put("sketch", "painted/lion_sketch"):At(head, 1)
	for cell = 1, C.RING.cells do
		if done.mane or self.mane[cell] then
			local name = "mane" .. cell
			local turn = head * CFrame.Angles(0, 0, math.rad((cell - 1) / C.RING.cells * 360 - 180))
			self.things
				:Put(name, "painted/lion_tuft")
				:At(turn, self:_pop(name, (turn * CFrame.new(0, 50, 8)).Position, cell))
		end
	end
	for n = 1, #C.LINES do
		if done["line" .. n] then
			local name = "whisker" .. n
			local side = if n > 3 then 1 else -1
			local spread = math.rad((({ 0, 1, 2 })[(n - 1) % 3 + 1] - 1) * 15)
			local root = head
				* CFrame.new(WHISKER.X * side, WHISKER.Y, WHISKER.Z)
				* CFrame.Angles(0, if side < 0 then math.pi else 0, spread)
			self.things:Put(name, "painted/lion_whisker"):At(root, self:_pop(name, root.Position, n * 2))
		end
	end
	for id, side in { eye1 = -1, eye2 = 1 } do
		if done[id] then
			-- Now and then he blinks: he has slept for weeks.
			local blink = if (self.time + 1) % 4.6 < 0.14 then 0.1 else 1
			local at = head
				* CFrame.new(EYE.X * side, EYE.Y, EYE.Z)
				* CFrame.Angles(math.rad(-6), math.rad(20 * side), 0)
			self.things
				:Put(id, "painted/lion_eye")
				:At(at, 1.05 * self:_pop(id, at.Position, 12), V(1, blink, 1))
		end
	end
end

-- ─── What she rides ──────────────────────────────────────────────────────────────────

function Lion:_part(done: any): string
	if not done.mane then
		return "mane"
	end
	for n in C.LINES do
		if not done["line" .. n] then
			return "lines"
		end
	end
	return "eyes"
end

function Lion:_guides(step: number, done: any, size: number)
	local part = if step == 0 and self.wet > 0 then self:_part(done) else "none"
	if self.part ~= part then
		-- Another width: the old lines are taken up first, those of the next one partly have the same names.
		if self.part then
			self.things:Only("guide")
			if part == "lines" or part == "eyes" then
				self.ctx.Stage.Sound:Play("purr", { at = self.head.Position, pitch = 0.7 })
			end
		end
		self.part = part
	end
	local calm = 0.35 + 0.15 * math.sin(self.time * 2.4)
	local middle = self.ground(C.LION) + V(0, 0.35, 0)
	if part == "mane" then
		for cell = 1, C.RING.cells do
			local has = self.mane[cell] == true
			local arc = self.things:Put("guide" .. cell, "painted/guide_arc", if has then ORANGE else PENCIL)
			arc:At(CFrame.new(middle) * CFrame.Angles(0, (cell - 1) / C.RING.cells * 2 * math.pi, 0), 1)
			arc:Veil(if has then 0 else calm)
		end
	elseif part == "lines" then
		for n, line in C.LINES do
			local has = done["line" .. n] == true
			local from, to = line[1], line[2]
			local stroke = self.things:Put("guide" .. n, "painted/guide_line", if has then ORANGE else PENCIL)
			stroke:At(
				CFrame.new(from.x, middle.Y, from.z)
					* CFrame.Angles(0, math.atan2(-(to.z - from.z), to.x - from.x), 0),
				1
			)
			stroke:Veil(if has then 0 else calm)
		end
	elseif part == "eyes" then
		for id, at in C.EYES do
			local dot =
				self.things:Put("guide" .. id, "painted/guide_dot", if done[id] then ORANGE else PENCIL)
			dot:At(CFrame.new(at.x, middle.Y, at.z), 1)
			dot:Veil(if done[id] then 0 else calm)
		end
	end
	for id, at in C.EYES do
		self.hands:Offer(id, part == "eyes" and not done[id], function()
			return {
				icon = "paw",
				x = at.x,
				z = at.z,
				up = 4,
				reach = at.r - 2,
				order = 5,
				fn = function()
					self.hands:Do(id, 0)
				end,
			}
		end)
	end
	-- The body the line wants, for whoever stands on it in another one.
	local wants = if part == "mane" then 2 elseif part == "lines" then 1 else nil
	self.hands:Offer("width", wants ~= nil and size ~= wants, function()
		return {
			icon = "paw",
			x = C.CHIN.x,
			z = C.CHIN.z,
			up = 8,
			reach = C.CHIN.r,
			order = 4,
			fn = function()
				local Big, now = self.ctx:Get("Big"), self:_part(select(2, self:_state()))
				if Big then
					Big:Tap(if now == "mane" then 2 else 1)
				end
			end,
		}
	end)
end

-- She drips as long as she is wet; and the pan glimmers for whoever is not.
function Lion:_drips(dt: number, step: number, feet: Vector3?)
	self.wet = math.max(0, self.wet - dt)
	local pan = self.ground(C.PAN) + V(0, 0.3, 0)
	if step > 0 then
		self.things:Drop("pan")
		return
	end
	self.things:Put("pan", "painted/guide_dot", ORANGE):At(CFrame.new(pan), C.PAN.r / 5)
	self.drip -= dt
	if self.drip > 0 then
		return
	elseif self.wet > 0 and feet then
		self.drip = 0.16
		self.ctx.Stage.Fx:Burst("paint", feet + V(0, 1, 0), { colour = ORANGE, size = 0.8 + self.size * 0.7 })
	else
		self.drip = 1.6
		self.ctx.Stage.Fx:Wave(pan, { size = 6 })
	end
end

-- ─── The sneeze, the lights, the brush ───────────────────────────────────────────────

function Lion:_sneezes(dt: number, step: number)
	if step == 1 and not self.film then
		self.film = if self.stepped == 0 then 0 else LIES + 1
	elseif step ~= 1 then
		self.film = nil
	end
	local film = self.film
	if not film then
		return
	end
	self.film += dt
	local Stage = self.ctx.Stage
	local function at(moment: number): boolean
		return film < moment and self.film >= moment
	end
	if at(0.05) then
		Stage.Sound:Play("yawn", { at = self.head.Position, pitch = 0.6 })
	elseif at(BREATH) then
		Stage.Sound:Play("breath", { at = self.head.Position, pitch = 0.5 })
	elseif at(SNEEZE) then
		local nose = (self.head * CFrame.new(0, -10, 46)).Position
		Stage.Sound:Play("sneeze", { at = nose, pitch = 0.45 })
		Stage.Fx:Burst("petals", nose, { size = 14 })
		Stage.Fx:Burst("feathers", nose, { size = 8 })
		Stage.Camera:Shake(0.5, nose)
	end
end

function Lion:_lights(step: number, full: boolean)
	local lies = step == 1 and full and self.film ~= nil and self.film >= SNEEZE
	for i = 1, 8 do
		local name = "drop" .. i
		if lies then
			local a = i / 8 * 2 * math.pi
			local k = smooth((self.film - SNEEZE) / (LIES - SNEEZE))
			local chin = self.ground(C.CHIN)
			local rest = chin + V(math.cos(a) * 13, 3 + 0.8 * math.sin(self.time * 2 + i), math.sin(a) * 13)
			local from = (self.head * CFrame.new(0, -10, 44)).Position
			self.things
				:Put(name, "toon/most_drop")
				:At(CFrame.new(from:Lerp(rest, k)) * CFrame.Angles(0, self.time + i, 0), 1.6)
		else
			self.things:Drop(name)
		end
	end
	self.hands:Offer("snuff", lies and self.film > LIES, function()
		return {
			icon = "hand",
			x = C.CHIN.x,
			z = C.CHIN.z,
			up = 8,
			reach = C.CHIN.r - 6,
			order = 5,
			fn = function()
				self.hands:Do("snuff")
			end,
		}
	end)
end

function Lion:_brush(dt: number, step: number, size: number, full: boolean, feet: Vector3?)
	local foot = self.ground(C.BRUSH)
	local want = BRUSHES[(if step >= 2 then 3 else size) + 1]
	if not self.large then
		self.large = want
	elseif self.large ~= want then
		self.large += (want - self.large) * math.min(1, dt * 7)
		if math.abs(self.large - want) < 0.004 then
			self.large = want
		end
	end
	if step >= 2 and self.stepped == 1 then
		self.swings = 0
		self.ctx.Stage.Sound:Play("grow", { at = foot })
		self.ctx.Stage.Fx:Burst("evolve", foot + V(0, 60, 0), { size = 12 })
	end
	local lean = math.rad(6) * math.sin(self.time * 0.8)
	if self.swings then
		local was = self.swings
		self.swings += dt / SWING
		-- One stroke: back, over the whole east, and down to him.
		local k = self.swings
		lean =
			math.rad(-30 * smooth(k / 0.35) + 118 * smooth((k - 0.35) / 0.4) - 88 * smooth((k - 0.8) / 0.2))
		if was < 0.42 and k >= 0.42 then
			self.ctx.Stage.Sound:Play("whoosh", { at = foot })
		elseif was < STROKE and k >= STROKE then
			self.gust = Gust.new(self.ctx, foot, LAND)
			self.ctx.Stage.Sound:Play("fanfare", {})
			self.ctx.Stage.Fx:Burst("evolve", self.head.Position, { size = 16 })
			self.ctx.Stage.Camera:Shake(0.4, self.head.Position)
			self.spark:Glow()
		end
		if k >= 1 then
			self.swings = nil
		end
	end
	-- It leans over towards the west, where he is: +z of the recipe turns to -x.
	local stands = CFrame.new(foot) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(lean, 0, 0)
	self.things:Put("brush", "painted/fox_brush"):At(stands, self.large)
	if self.swings then
		self.ctx.Stage.Fx:Burst(
			"paint",
			(stands * CFrame.new(0, 98 * self.large, 0)).Position,
			{ colour = ORANGE, size = 7 }
		)
	end
	if self.gust and feet and not self.gust:Step(dt, feet) then
		self.gust = nil
	end

	local Hud = self.ctx:Get("Hud")
	local carries = step == 1 and not full and size < 3
	if carries and not self.mark and Hud then
		self.mark =
			Hud:Mark("story.brush", { icon = "hand", x = foot.X, z = foot.Z, y = foot.Y + 12, order = 9 })
	elseif not carries and self.mark then
		self.mark()
		self.mark = nil
	end
	self.hands:Offer("brush", carries, function()
		return {
			icon = "hand",
			x = foot.X,
			z = foot.Z,
			up = 8,
			reach = C.BRUSH.r - 6,
			order = 5,
			fn = function()
				self.hands:Do("brush")
			end,
		}
	end)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Lion:_state(): (number, any)
	local land = self.Story:Land(LAND)
	return land.step, land.done or {}
end

function Lion:Step(dt: number, feet: Vector3?)
	self.time += dt
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero
	local near = self.Story:Did("mama") and V(eye.X - C.LION.x, 0, eye.Z - C.LION.z).Magnitude < SEEN
	if not near then
		if self.near then
			self:_clear()
		end
		self.near = false
		return
	end
	self.near = true
	local step, done = self:_state()
	local Big, Mount = self.ctx:Get("Big"), self.ctx:Get("Mount")
	self.size = if Mount then Mount:Size() else 0
	if step > 0 or done.mane then
		table.clear(self.mane)
	end
	self:_drips(dt, step, feet)
	self:_guides(step, done, self.size)
	self:_sneezes(dt, step)
	local full = not Big or Big:Size("s_snuff", 3) == 3
	self:_brush(dt, step, if Big then Big:Size("s_brush", 0) else 0, full, feet)
	self:_draws(step, done)
	self:_lights(step, full)
	self.looked, self.stepped = true, step
end

function Lion:_clear()
	self.things:Clear()
	self.hands:Clear()
	if self.mark then
		self.mark()
		self.mark = nil
	end
	table.clear(self.born)
	self.looked, self.stepped, self.part, self.swings, self.gust, self.film, self.large =
		nil, nil, nil, nil, nil, nil, nil
end

function Lion:Destroy()
	self:_clear()
end

return Lion
