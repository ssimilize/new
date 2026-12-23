--[[
	Sky: what is behind everything. Every world has a sky of its own, painted by the client while the game runs
	(Painters/<world>.luau on a Canvas; in the Deep Sky Signs.luau adds its rule) and shown as the skybox, and a sun with a face (Suns, Sun) that stands where the
	light comes from.

		local sky = Sky.new(steps, beat)
		sky:Show(look, seconds)     the sky of a look (Looks.luau). A wash of its colours covers the change
		sky:Ahead(look)             paints it in the background, so that it is there when the player arrives
		sky:Draw(now)               whenever the look on the screen moves: the wash, the glow and size of the sun
		sky:Cheer(seconds?)         the sun laughs
		sky:Quality(level)

		Sky.Card(look, az, done) -> stop     a small piece of it for the interface (Card.luau)
		Sky.Paint(look, side, pause?) -> canvas        Sky.Sun(look, share?, pause?) -> sun         for tools and specs

	A sky costs about a second of work: 3 ms of a frame while it is waited for, 1 ms when it is for later. Until it is there
	the wash stays in front of it. Where pictures may not be made it always does: a plain gradient, as good as any.
]]

local Lighting = game:GetService("Lighting")
local Packages = game:GetService("ReplicatedStorage").Packages

local Ease = require(Packages.Ease)
local Rng = require(Packages.Rng)

local Picture = require(script.Parent.Picture)
local Brushes = require(script.Brushes)
local Canvas = require(script.Canvas)
local Card = require(script.Card)
local Pen = require(script.Pen)
local Signs = require(script.Signs)
local Sun = require(script.Sun)
local Suns = require(script.Suns)

local Sky = {}
Sky.__index = Sky

-- By quality: pixels along the edge of a face, and how many finished skies stay in memory (3.6 MB each at 512). All
-- nine worlds and one zone: a flight passes them on the way up and again on the way down.
Sky.SIDES = { 256, 512, 512 }
Sky.KEEP = { 10, 10, 10 }

local WANTED, LATER = 0.003, 0.001 -- seconds of a frame
local FACES = { "Front", "Back", "Left", "Right", "Up", "Down" }
local FAR = 1500 -- studs to the wash
local HIGH = FAR * math.pi -- its gradient: from straight down to straight up, one stud an arc
local WIDE = FAR * 5

local function painterOf(look: any): any
	local module = script.Painters:FindFirstChild(string.match(look.id, "^%a+") or "")
	return if module then require(module) else nil
end

function Sky.Paint(look: any, side: number, pause: (() -> ())?): any
	local canvas = Canvas.new(side * 4, pause)
	local painter = painterOf(look)
	local rng = Rng.new(Rng.hash("sky " .. look.id))
	if painter then
		painter.Paint(canvas, look, rng)
	else
		Brushes.air(canvas, look, rng)
	end
	if look.rule then -- a zone of the Deep Sky
		Signs[look.rule].Paint(canvas, look, rng)
	end
	return canvas
end

function Sky.Card(look: any, az: number, done: (any) -> ()): () -> ()
	return Card.Get(Sky.Paint, look, az, done)
end

-- share: of the pixels it is meant to have.
function Sky.Sun(look: any, share: number?, pause: (() -> ())?): any
	local plan = Suns[string.match(look.id, "^%a+")] or Suns.toon
	local layers = {}
	local function draw(layer: any, how: any): any
		local pen = Pen.new(math.max(16, layer.Pixels * (share or 1) // 1), pause)
		how(pen, look)
		return pen:Done()
	end
	for index, layer in plan.Layers do
		local made = table.clone(layer)
		made.Content = draw(layer, layer.Draw)
		made.Laugh = if layer.Open then draw(layer, layer.Open) else nil
		layers[index] = made
	end
	return { Size = plan.Size, Layers = layers }
end

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local instance = Instance.new(class :: any) :: any
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

function Sky.new(steps: any, beat: any)
	local anchor = make("Part", {
		Name = "StageSky",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		Size = Vector3.one,
	}, workspace)
	local gui = make("BillboardGui", {
		Name = "Wash",
		Adornee = anchor,
		LightInfluence = 0,
		MaxDistance = math.huge,
		ClipsDescendants = false,
		Enabled = false,
		Size = UDim2.fromScale(WIDE, WIDE),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, anchor)
	local air = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.5, 1.5),
	}, gui)
	local box = Lighting:FindFirstChildOfClass("Sky") or make("Sky", {}, Lighting)
	box.CelestialBodiesShown = false
	box.StarCount = 0
	local self = setmetatable({
		_anchor = anchor,
		_gui = gui,
		_air = air,
		_gradient = make("UIGradient", { Rotation = 90 }, air),
		_box = box,
		_sun = Sun.new(beat),
		_level = 2,
		_queue = {}, -- looks to paint
		_done = {}, -- [id] = { faces, sun, used }
		_wanted = nil :: any, -- the look whose sky shall be seen
		_shown = nil :: string?, -- the id of the one that is
		_cover = 1, -- 0 to 1: how far the wash hides the change
		_rise = 1,
		_fall = 0.5,
		_turn = 0,
		_now = nil :: any,
	}, Sky)
	self._job = steps:Add(function(dt)
		self:_step(dt)
	end, { name = "Stage.Sky" })
	return self
end

function Sky:Destroy()
	self._job:Disconnect()
	self._anchor:Destroy()
	self._sun:Destroy()
	table.clear(self._queue)
end

function Sky:Quality(level: number)
	self._level = level
	self:_trim()
end

function Sky:Show(look: any, seconds: number)
	self._wanted = look
	if self._shown == look.id then
		return
	end
	self:_order(look, true)
	if seconds > 0 then
		self._rise, self._fall = seconds * 0.4, seconds * 0.6
	elseif self._done[look.id] then
		self:_put(look.id)
		self._cover = 0
	else
		self._cover, self._fall = 1, 0.5
	end
end

function Sky:Ahead(look: any)
	self:_order(look, false)
end

function Sky:Cheer(seconds: number?)
	self._sun:Cheer(seconds or 1.2)
end

-- ─── Painting ───────────────────────────────────────────────────────────────────────

function Sky:_order(look: any, first: boolean)
	if self._done[look.id] or self._doing == look.id then
		return
	end
	for index, other in self._queue do
		if other.id == look.id then
			table.remove(self._queue, index)
			break
		end
	end
	table.insert(self._queue, if first then 1 else #self._queue + 1, look)
	if self._doing then
		return
	end
	self._doing = look.id
	task.spawn(function()
		local started = os.clock()
		local function pause()
			-- Whatever is being painted: when somebody waits, it has to get done.
			local waiting = self._wanted and not self._done[self._wanted.id]
			if os.clock() - started > (if waiting then WANTED else LATER) then
				task.wait()
				started = os.clock()
			end
		end
		while #self._queue > 0 do
			local next_ = table.remove(self._queue, 1)
			self._doing = next_.id
			local ok, made = pcall(self._make, self, next_, pause)
			if not ok then
				warn("[Stage] the sky of " .. next_.id .. ": " .. tostring(made))
				made = {}
			end
			made.used = os.clock()
			made.turn = (painterOf(next_) or {}).Turn or 0
			self._done[next_.id] = made
			self:_trim()
		end
		self._doing = nil
	end)
end

-- { faces?, sun }: without faces the gradient has to do.
function Sky:_make(look: any, pause: () -> ()): any
	local side = Sky.SIDES[self._level]
	local sun = Sky.Sun(look, if side < 64 then 0.1 elseif self._level == 1 then 0.5 else 1, pause)
	local canvas = Sky.Paint(look, side, pause)
	local pixels = canvas:Faces(side)
	canvas:Destroy()
	local faces = {}
	for _, name in FACES do
		local content = Picture.from(pixels[name], if name == "Up" or name == "Down" then side // 2 else side)
		if not content then
			return { sun = sun }
		end
		faces[name] = content
		pause()
	end
	return { faces = faces, sun = sun }
end

function Sky:_trim()
	local count = 0
	for _ in self._done do
		count += 1
	end
	while count > Sky.KEEP[self._level] do
		local oldest
		for id, sky in self._done do
			if id ~= self._shown and not (self._wanted and id == self._wanted.id) then
				if not oldest or sky.used < self._done[oldest].used then
					oldest = id
				end
			end
		end
		if not oldest then
			return
		end
		self._done[oldest] = nil
		count -= 1
	end
end

-- ─── On the screen ──────────────────────────────────────────────────────────────────

function Sky:_put(id: string)
	local sky = self._done[id]
	self._shown = id
	sky.used = os.clock()
	self._plain = sky.faces == nil
	for name, content in sky.faces or {} do
		self._box["Skybox" .. name .. "Content"] = content
	end
	self._sun:Wear(sky.sun)
	self._turning = if self._plain then 0 else sky.turn
end

function Sky:Draw(now: any)
	self._now = now
	local last = self._painted
	if
		last
		and last[1] == now.top
		and last[2] == now.high
		and last[3] == now.low
		and last[4] == now.ground
	then
		return
	end
	self._painted = { now.top, now.high, now.low, now.ground }
	-- Along the panel, from straight up (0) over the horizon (0.5) to straight down (1), in its middle two thirds.
	local function at(degrees: number): number
		return 0.5 - degrees / 180 / (1.5 * WIDE / HIGH)
	end
	self._gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, now.top),
		ColorSequenceKeypoint.new(at(68), now.top),
		ColorSequenceKeypoint.new(at(26), now.high),
		ColorSequenceKeypoint.new(at(3), now.low),
		ColorSequenceKeypoint.new(at(-10), now.ground),
		ColorSequenceKeypoint.new(1, now.ground),
	})
end

function Sky:_step(dt: number)
	local now, wanted = self._now, self._wanted
	if not now or not wanted then
		return
	end
	if self._shown ~= wanted.id then
		self._cover = math.min(1, self._cover + dt / self._rise)
		if self._cover >= 1 and self._done[wanted.id] then
			self:_put(wanted.id)
		end
	elseif self._cover > 0 and not self._plain then
		self._cover = math.max(0, self._cover - dt / self._fall)
	end

	local cframe = workspace.CurrentCamera.CFrame
	local wash = math.max(now.wash, Ease.inOutSine(self._cover))
	local on = wash > 0.01
	if on ~= self._on then
		self._on = on
		self._gui.Enabled = on
		self._seen = nil
	end
	if on then
		if wash ~= self._wash then
			self._wash = wash
			self._air.BackgroundTransparency = 1 - wash
		end
		if self._seen ~= cframe then
			self._seen = cframe
			self._anchor.CFrame = CFrame.new(cframe.Position + cframe.LookVector * FAR)
			-- The panel stands upright on the screen; lean and tilt move the paint on it.
			local pitch, _, roll = cframe:ToOrientation()
			local shift = pitch * FAR / WIDE
			self._air.Rotation = math.deg(roll)
			self._air.Position = UDim2.fromScale(0.5 + shift * math.sin(-roll), 0.5 + shift * math.cos(roll))
		end
	end

	-- The painted sky turns very slowly, so its clouds drift.
	if self._turning and self._turning ~= 0 and self._level > 1 then
		self._turn = (self._turn + self._turning * dt) % 360
		self._box.SkyboxOrientation = Vector3.new(0, self._turn, 0)
	end
	-- The sun goes down behind the wash and comes up as somebody else.
	local size = now.sunSize * (if self._plain then 1 else Ease.outBack(1 - self._cover))
	self._sun:Step(dt, cframe, size, now, self._level)
end

return Sky
