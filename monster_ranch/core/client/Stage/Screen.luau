--[[
	Screen: the effects that are on the glass and not in the world. All of them are functions of Stage.Fx as well.

		screen:Fly({ from = where, to = where, count = 20, kind = "star", each = function(amount, index) end })
		                       things stream out of `from` into `to` along curves, one by one, faster and faster.
		                       from, to: a place in the world or a GuiObject; also colour, size in pixels, seconds, done.
		                       each: `amount` of them have arrived (they add up to count), index = 1, 2, 3 ...
		screen:Pop(text, where, { colour, size, life })   a comic word in the world; the text comes translated
		screen:Flash(colour, seconds, strength?)          never more than three a second
		screen:Lines(strength)                            speed lines, until 0
		screen:Edge(colour, strength)                     coloured rim of the picture, until 0
		screen:Confetti({ count, colours, seconds })
		screen:Vignette(strength)   screen:Grain(strength)      the old film; set by Light

	Reduced motion: no lines, no confetti, a weak flash, and what would fly has arrived at once.
]]

local Packages = game:GetService("ReplicatedStorage").Packages
local Ease = require(Packages.Ease)
local Rng = require(Packages.Rng)

local Where = require(script.Parent.Where)

local LABELS = { 20, 36, 48 } -- by quality, flying things and confetti together
local STREAKS = { 10, 16, 24 }
local POPS = 10
local IDLE = 8
local FONT = "rbxasset://fonts/families/LuckiestGuy.json"
local WHITE = Color3.new(1, 1, 1)

local Screen = {}
Screen.__index = Screen

local function make(class: string, parent: Instance?, props: { [string]: any }): any
	local instance = Instance.new(class :: any) :: any
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function layer(name: string, order: number, gui: Instance): any
	return make("ScreenGui", gui, {
		Name = name,
		DisplayOrder = order,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
end

-- A coloured rim: nothing in the middle, `from` of the way out it begins. It stays thin on purpose: a rim that reaches
-- into the picture lies on it like fog (yellow over a blue sky is a pale green).
local function rim(parent: Instance, name: string, from: number, order: number): any
	local frame = make("Frame", parent, {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		BackgroundColor3 = WHITE,
		Visible = false,
		ZIndex = order,
	})
	local ok = pcall(function()
		local gradient = make("UIGradient", nil, {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(from, 1),
				NumberSequenceKeypoint.new(from + (1 - from) * 0.6, 0.72),
				NumberSequenceKeypoint.new(1, 0),
			}),
		});
		(gradient :: any).Type = (Enum :: any).GradientType.Elliptical
		gradient.Parent = frame
	end)
	if not ok then
		frame.Size = UDim2.new() -- without a round gradient there is no rim
	end
	return frame
end

function Screen.new(steps: any, speed: () -> number, prefs: any, sprites: any, gui: Instance)
	local back, front = layer("StageBack", -10, gui), layer("StageFront", 60, gui)
	return setmetatable({
		_steps = steps,
		_speed = speed,
		_prefs = prefs,
		_sprites = sprites,
		_back = back,
		_front = front,
		_vignette = rim(back, "Vignette", 0.5, 1),
		_edge = rim(back, "Edge", 0.66, 3),
		_flash = make("Frame", front, {
			Name = "Flash",
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 9,
		}),
		_rng = Rng.new(),
		_labels = {}, -- idle ImageLabels
		_made = 0,
		_flying = {}, -- { label, step(entry, dt) -> done }
		_queue = {}, -- things that wait to take off
		_streaks = {},
		_pops = {},
		_lines = { now = 0, goal = 0 },
		_rim = { now = 0, goal = 0 },
		_level = 2,
		_quiet = 0,
		_flashed = -math.huge,
	}, Screen)
end

function Screen:Quality(level: number)
	self._level = level
	self:Grain(self._grainWanted or 0)
end

function Screen:_wake()
	self._quiet = 0
	if not self._job then
		self._job = self._steps:Add(function(dt)
			self:_step(dt)
		end, { name = "Stage.Screen" })
	end
end

function Screen:_label(sprite: string): any
	local label = table.remove(self._labels)
	if not label then
		if self._made >= LABELS[self._level] then
			return nil
		end
		self._made += 1
		label = make("ImageLabel", self._front, {
			Name = "Fly",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 5,
		})
	end
	self._sprites:Put(label, sprite)
	label.Visible = true
	return label
end

function Screen:_back2pool(label: any)
	label.Visible = false
	table.insert(self._labels, label)
end

-- Where a place is on the glass, in pixels of the whole picture; nil when it is behind the camera.
function Screen:_point(where: any): Vector2?
	if typeof(where) == "Vector2" then
		return where
	elseif typeof(where) == "Instance" and where:IsA("GuiObject") then
		return where.AbsolutePosition + where.AbsoluteSize / 2 - self._front.AbsolutePosition
	end
	local point = workspace.CurrentCamera:WorldToViewportPoint(Where.position(where))
	if point.Z <= 0 then
		return nil
	end
	return Vector2.new(point.X, point.Y)
end

-- ─── Fly ────────────────────────────────────────────────────────────────────────────

function Screen:Fly(options: any)
	local count = math.floor(options.count or 1)
	local each, done = options.each, options.done
	local function arrive(amount: number, index: number, last: boolean)
		if each then
			each(amount, index)
		end
		if last and done then
			done()
		end
	end
	if count < 1 then
		if done then
			done()
		end
		return
	end
	local start = self:_point(options.from)
	if not self._prefs.Motion() or not start then
		arrive(count, 1, true)
		return
	end
	local shown = math.min(count, LABELS[self._level] * 2)
	local span = options.seconds or math.clamp(shown * 0.055, 0, 1.6)
	local arrived = 0
	for index = 1, shown do
		local u = if shown > 1 then (index - 1) / (shown - 1) else 0
		-- One by one, and the pauses shrink. The rest of the division goes to the first ones.
		local amount = count // shown + (if index <= count % shown then 1 else 0)
		table.insert(self._queue, {
			wait = span * (1 - (1 - u) ^ 1.6),
			start = start,
			to = options.to,
			kind = options.kind or "star",
			colour = options.colour,
			size = options.size,
			arrive = function()
				arrived += 1
				arrive(amount, arrived, arrived == shown)
			end,
		})
	end
	self:_wake()
end

local KIND_COLOURS = {
	star = Color3.fromRGB(255, 212, 64),
	coin = Color3.fromRGB(255, 196, 46),
	heart = Color3.fromRGB(255, 92, 138),
	crumb = Color3.fromRGB(230, 170, 98),
}

function Screen:_launch(item: any): boolean
	local label = self:_label(item.kind)
	if not label then
		return false
	end
	local rng = self._rng
	local tall = self._front.AbsoluteSize.Y
	local size = item.size or math.clamp(tall * 0.055, 20, 46)
	local angle = rng:Float(0, 2 * math.pi)
	-- Out of the source in all directions first, then the pull of the target.
	local out = item.start
		+ Vector2.new(math.cos(angle), math.sin(angle) - 0.4) * tall * rng:Float(0.05, 0.13)
	local side = rng:Float(-1, 1)
	local last = item.start
	label.ImageColor3 = item.colour or KIND_COLOURS[item.kind] or WHITE
	label.ImageTransparency = 0
	table.insert(self._flying, {
		label = label,
		time = 0,
		length = rng:Float(0.5, 0.62),
		step = function(entry: any): boolean
			local to = self:_point(item.to) or last
			last = to
			local u = math.min(entry.time / entry.length, 1)
			local burst = Ease.outCubic(math.min(u / 0.4, 1))
			local pull = math.clamp((u - 0.22) / 0.78, 0, 1) ^ 2.6
			local from = item.start:Lerp(out, burst)
			local way = to - from
			local bend = Vector2.new(-way.Y, way.X) * side * 0.22 * math.sin(pull * math.pi)
			local at = from:Lerp(to, pull) + bend
			label.Position = UDim2.fromOffset(at.X, at.Y)
			label.Rotation = side * 40 + entry.time * side * 420
			local s = size * (if u < 0.15 then 0.4 + u * 5 else 1.15 - 0.45 * pull)
			label.Size = UDim2.fromOffset(s, s)
			if u >= 1 then
				item.arrive()
				return true
			end
			return false
		end,
	})
	return true
end

-- ─── Confetti ───────────────────────────────────────────────────────────────────────

function Screen:Confetti(options: any?)
	if not self._prefs.Motion() then
		return
	end
	local given = options or {}
	local rng = self._rng
	local size = self._front.AbsoluteSize
	local palette = given.colours
		or {
			Color3.fromRGB(255, 210, 63),
			Color3.fromRGB(255, 90, 125),
			Color3.fromRGB(63, 190, 255),
			Color3.fromRGB(126, 222, 86),
			Color3.fromRGB(178, 124, 255),
		}
	for index = 1, given.count or 40 do
		local label = self:_label(if index % 5 == 0 then "star" else "paper")
		if not label then
			break
		end
		label.ImageColor3 = palette[index % #palette + 1]
		label.ImageTransparency = 0
		-- Two guns, bottom left and bottom right, then it rains down.
		local left = index % 2 == 0
		local x, y = if left then -10 else size.X + 10, size.Y * rng:Float(0.75, 0.95)
		local vx, vy = (if left then 1 else -1) * size.X * rng:Float(0.25, 0.95), -size.Y * rng:Float(1.1, 2)
		local phase, pace, big = rng:Float(0, 6), rng:Float(5, 11), size.Y * rng:Float(0.03, 0.055)
		table.insert(self._flying, {
			label = label,
			time = -rng:Float(0, 0.18),
			length = given.seconds or 3.2,
			step = function(entry: any, dt: number): boolean
				if entry.time < 0 then
					label.Position = UDim2.fromOffset(-100, -100)
					return false
				end
				vx *= math.exp(-1.7 * dt)
				vy = vy * math.exp(-2.4 * dt) + size.Y * 0.95 * dt
				x += (vx + math.sin(entry.time * 3 + phase) * size.X * 0.04) * dt
				y += vy * dt
				label.Position = UDim2.fromOffset(x, y)
				label.Rotation = phase * 60 + entry.time * pace * 24
				label.Size =
					UDim2.fromOffset(big, big * (0.25 + 0.75 * math.abs(math.cos(entry.time * pace + phase))))
				local left_ = entry.length - entry.time
				if left_ < 0.4 then
					label.ImageTransparency = 1 - math.max(left_, 0) / 0.4
				end
				return left_ <= 0 or y > size.Y + 60
			end,
		})
	end
	self:_wake()
end

-- ─── Pop ────────────────────────────────────────────────────────────────────────────

function Screen:Pop(text: string, where: any, options: any?)
	local given = options or {}
	local entry
	for _, other in self._pops do
		if other.time >= other.length then
			entry = other
			break
		end
	end
	if not entry then
		if #self._pops >= POPS then
			entry = self._pops[1]
			for _, other in self._pops do
				if other.time / other.length > entry.time / entry.length then
					entry = other
				end
			end
		else
			local anchor = make("Part", workspace, {
				Name = "StagePop",
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Transparency = 1,
				Size = Vector3.one * 0.05,
			})
			local gui =
				make("BillboardGui", anchor, { Adornee = anchor, AlwaysOnTop = true, LightInfluence = 0 })
			local label = make("TextLabel", gui, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(FONT),
			})
			local stroke = make("UIStroke", label, { LineJoinMode = Enum.LineJoinMode.Round })
			entry = { anchor = anchor, gui = gui, label = label, stroke = stroke }
			table.insert(self._pops, entry)
		end
	end
	local colour = given.colour or WHITE
	local h, s, _ = colour:ToHSV()
	local tall = math.clamp(workspace.CurrentCamera.ViewportSize.Y * 0.085, 26, 72) * (given.size or 1)
	entry.time, entry.length = 0, given.life or 0.9
	entry.at = Where.position(where)
	entry.tall = tall
	entry.lean = self._rng:Float(-7, 7)
	entry.label.Text = text
	entry.label.TextColor3 = colour
	entry.stroke.Color = Color3.fromHSV(h, math.min(1, s + 0.2), 0.2)
	entry.stroke.Thickness = math.max(2, tall * 0.09)
	entry.gui.Enabled = true
	entry.gui.Size = UDim2.fromOffset(tall * (#text * 0.75 + 1.5), tall * 1.8)
	self:_drawPop(entry)
	self:_wake()
end

function Screen:_drawPop(entry: any)
	local u = entry.time / entry.length
	local calm = not self._prefs.Motion()
	-- In with a jump, a moment to read, away.
	local size = if calm then 1 else Ease.outBack(math.min(entry.time / 0.16, 1)) * 0.75 + 0.25
	local out = math.clamp((u - 0.75) / 0.25, 0, 1)
	entry.anchor.CFrame = CFrame.new(entry.at + Vector3.yAxis * (if calm then 0 else Ease.outCubic(u) * 2))
	entry.label.Size = UDim2.fromScale(1, 1)
	entry.label.TextSize = entry.tall * size * (1 - out * 0.4)
	entry.label.Rotation = if calm then 0 else entry.lean * (1 + 1.5 * (1 - math.min(entry.time / 0.2, 1)))
	entry.label.TextTransparency = out
	entry.stroke.Transparency = out
end

-- ─── The whole picture ──────────────────────────────────────────────────────────────

function Screen:Flash(colour: Color3, seconds: number?, strength: number?)
	local now = os.clock()
	if now - self._flashed < 0.34 then
		return
	end
	self._flashed = now
	local most = if self._prefs.Motion() then 0.85 else 0.2
	self._bright =
		{ time = 0, length = math.max(seconds or 0.25, 0.05), top = math.min(strength or 0.7, most) }
	self._flash.BackgroundColor3 = colour
	self._flash.BackgroundTransparency = 1 - self._bright.top
	self._flash.Visible = true
	self:_wake()
end

function Screen:Lines(strength: number)
	self._lines.goal = if self._prefs.Motion() then math.clamp(strength, 0, 1) else 0
	if self._lines.goal ~= self._lines.now then
		self:_wake()
	end
end

function Screen:Edge(colour: Color3, strength: number)
	self._edge.BackgroundColor3 = colour
	self._rim.goal = math.clamp(strength, 0, 1)
	self:_wake()
end

function Screen:Vignette(strength: number)
	self._vignette.BackgroundColor3 = Color3.new()
	self._vignette.BackgroundTransparency = 1 - strength
	self._vignette.Visible = strength > 0.01
end

function Screen:Grain(strength: number)
	self._grainWanted = strength
	local shown = if self._level > 1 then strength else 0
	if shown < 0.02 then
		if self._grain then
			self._grainJob:Disconnect()
			self._grain:Destroy()
			self._scratch:Destroy()
			self._grain = nil
		end
		return
	end
	if not self._grain then
		self._grain = make("ImageLabel", self._back, {
			Name = "Grain",
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/noise.dds",
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(32, 32),
			Size = UDim2.new(1, 200, 1, 200),
			ZIndex = 2,
		})
		self._scratch = make("Frame", self._back, {
			Name = "Scratch",
			BorderSizePixel = 0,
			BackgroundColor3 = WHITE,
			Size = UDim2.new(0, 1, 1, 0),
			ZIndex = 2,
		})
		-- Sixteen pictures a second, as the cameras of that time.
		self._grainJob = self._steps:Add(function()
			local rng = self._rng
			self._grain.Position = UDim2.fromOffset(-rng:Int(0, 95), -rng:Int(0, 95))
			local scratched = rng:Chance(0.12)
			self._scratch.Visible = scratched
			if scratched then
				self._scratch.Position = UDim2.fromScale(rng:Float(0.05, 0.95), 0)
				self._scratch.BackgroundTransparency = rng:Float(0.75, 0.92)
			end
		end, { name = "Stage.Grain", hz = 16 })
	end
	self._grain.ImageTransparency = 1 - 0.13 * shown
end

function Screen:_drawLines(dt: number): boolean
	local lines = self._lines
	lines.now += math.clamp(lines.goal - lines.now, -dt * 5, dt * 8)
	local count = if lines.now > 0.01 then STREAKS[self._level] else 0
	while #self._streaks < count do
		local label = make("ImageLabel", self._back, {
			Name = "Line",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageColor3 = WHITE,
			ZIndex = 4,
		})
		self._sprites:Put(label, "streak")
		table.insert(self._streaks, { label = label, left = 0 })
	end
	if count == 0 then
		for _, streak in self._streaks do
			streak.label:Destroy()
		end
		table.clear(self._streaks)
		return false
	end
	local size, rng = self._back.AbsoluteSize, self._rng
	for index, streak in self._streaks do
		streak.left -= dt
		if streak.left <= 0 then -- a new place, never two at the same one
			streak.length = rng:Float(0.07, 0.15)
			streak.left = streak.length
			streak.angle = (index + rng:Float(0, 1)) / #self._streaks * 2 * math.pi
			streak.far = rng:Float(0.86, 1.06)
			streak.tall = size.Y * rng:Float(0.3, 0.62)
			streak.wide = size.Y * rng:Float(0.012, 0.035)
		end
		local u = 1 - streak.left / streak.length
		local far = streak.far + u * 0.16
		local x, y = math.cos(streak.angle), math.sin(streak.angle)
		local label = streak.label
		label.Position = UDim2.fromScale(0.5 + x * 0.56 * far, 0.5 + y * 0.6 * far)
		-- The head of a streak is its top; it flies outwards.
		label.Rotation = math.deg(math.atan2(y * 0.6 * size.Y, x * 0.56 * size.X)) + 90
		label.Size = UDim2.fromOffset(streak.wide * 4, streak.tall * (0.6 + 0.4 * lines.now))
		label.ImageTransparency = 1 - lines.now * 0.75 * math.sin(math.pi * math.clamp(u, 0, 1))
	end
	return true
end

function Screen:_step(dt: number)
	local busy = false
	for index = #self._queue, 1, -1 do
		local item = self._queue[index]
		item.wait -= dt
		busy = true
		if item.wait <= 0 and self:_launch(item) then
			table.remove(self._queue, index)
		end
	end
	for index = #self._flying, 1, -1 do
		local entry = self._flying[index]
		busy = true
		entry.time += dt
		if entry.step(entry, dt) then
			table.remove(self._flying, index)
			self:_back2pool(entry.label)
		end
	end
	local world = dt * self._speed()
	for _, entry in self._pops do
		if entry.time < entry.length then
			busy = true
			entry.time = math.min(entry.time + world, entry.length)
			if entry.time >= entry.length then
				entry.gui.Enabled = false
			else
				self:_drawPop(entry)
			end
		end
	end
	local bright = self._bright
	if bright then
		busy = true
		bright.time += dt
		local u = math.min(bright.time / bright.length, 1)
		self._flash.BackgroundTransparency = 1 - bright.top * (1 - u) ^ 1.6
		if u >= 1 then
			self._flash.Visible = false
			self._bright = nil
		end
	end
	busy = self:_drawLines(dt) or busy
	local rim_ = self._rim
	if rim_.now ~= rim_.goal then
		busy = true
		rim_.now += math.clamp(rim_.goal - rim_.now, -dt * 3, dt * 5)
		self._edge.BackgroundTransparency = 1 - rim_.now
		self._edge.Visible = rim_.now > 0.01
	end

	self._quiet = if busy then 0 else self._quiet + dt
	if self._quiet > IDLE then
		for _, label in self._labels do
			label:Destroy()
		end
		for _, entry in self._pops do
			entry.anchor:Destroy()
		end
		table.clear(self._labels)
		table.clear(self._pops)
		self._made = 0
		self._job:Disconnect()
		self._job = nil
	end
end

return Screen
