--[[
	Sky: what is behind everything. Every world has a sky of its own, painted by the client while the game runs
	(Painters/<world>.luau on a Canvas; in the Deep Sky Signs.luau adds its rule) and shown as the skybox, and a sun with a face (Suns, Sun) that stands where the
	light comes from.

		local sky = Sky.new(steps, beat)
		sky:Show(look, seconds)     the sky of a look (Looks.luau). A wash of its colours covers the change
		sky:Ahead(look)             paints it in the background, so that it is there when the player arrives
		sky:Sketch(look)            only a draft of it: small, a tenth of the work, kept for good
		sky:Over(look | nil)        this painted sky instead of the one of the place, for as long as it is asked for (the night)
		sky:Draw(now)               whenever the look on the screen moves: the wash, the glow and size of the sun
		sky:Cheer(seconds?)         the sun laughs
		sky:Quality(level)

		Sky.Card(look, az, done) -> stop     a small piece of it for the interface (Card.luau)
		Sky.Paint(look, side, pause?) -> canvas        Sky.Sun(look, share?, pause?) -> sun         for tools and specs

	A sky costs about a second of work: 3 ms of a frame while it is waited for, 2 ms while only its draft is seen, 1 ms when
	it is for later, 8 ms behind the cover of the start. So a draft is always painted first, and shown until the fine picture
	takes its place: faces first, then the sun, who costs as much again. The order: a draft for whoever waits, the fine
	picture of what one sees, the drafts of the others, what is for later. Until there is a draft the wash stays in front.
	Where pictures may not be made it always does: a plain gradient, as good as any.
]]

local Lighting = game:GetService("Lighting")
local Packages = game:GetService("ReplicatedStorage").Packages

local Release = require(game:GetService("ReplicatedStorage").Content.Release)
local Ease = require(Packages.Ease)
local Rng = require(Packages.Rng)
local Shelf = require(Packages.Shelf)

local Cover = require(script.Parent.Parent.Cover)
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

-- By quality: pixels along the edge of a face, and how many finished skies stay in memory (0.9 MB each at 256, 3.6 at
-- 512). Whoever comes back to one that had to go sees its draft until it is painted again.
Sky.SIDES = { 256, 512, 512 }
Sky.KEEP = { 10, 5, 10 }
-- The drafts: 0.25 MB each, so all worlds and some zones of the Deep Sky.
Sky.DRAFT = 128
Sky.DRAFTS = 16

local WANTED, SOON, LATER = 0.003, 0.002, 0.001 -- seconds of a frame
local COVERED = 0.008 -- and behind the cover of the start, so that the first sky is sharp when she opens her eyes
local FACES = { "Front", "Back", "Left", "Right", "Up", "Down" }
local FAR = 1500 -- studs to the wash
local HIGH = FAR * math.pi -- its gradient: from straight down to straight up, one stud an arc
local WIDE = FAR * 5

-- It may lie on a shelf until its sky is wanted (packages/Shelf); if it never comes, the sky is a plain gradient.
local function painterOf(look: any): any
	return Shelf.load(script.Painters, string.match(look.id, "^%a+") or "")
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
	for _, layer in plan.Layers do
		-- Over a land whose sky is brighter than its wedges they come out as dark beams (bus 2), and they make the sun's sheet four times
		-- as wide: the open world has the sun without them.
		if layer.Name == "Burst" and Release.Set == "wild" then
			continue
		end
		local made = table.clone(layer)
		made.Content = draw(layer, layer.Draw)
		made.Laugh = if layer.Open then draw(layer, layer.Open) else nil
		table.insert(layers, made)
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
		_rough = {}, -- looks that need a draft, the next one first
		_queue = {}, -- { look, ahead } to paint finely
		_drafts = {}, -- [id] = { faces?, sun?, turn, used }
		_done = {}, -- the same, fine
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
	table.clear(self._rough)
	table.clear(self._queue)
end

function Sky:Quality(level: number)
	self._level = level
	self:_trim(self._done, Sky.KEEP[level])
end

function Sky:Show(look: any, seconds: number)
	self._wanted = look
	if self._shown == look.id then
		return
	end
	self:_order(look, self._over == nil, self._over ~= nil)
	if self._over and self._shown == self._over.id then
		return -- the night is the same in every land
	end
	if seconds > 0 then
		self._rise, self._fall = seconds * 0.4, seconds * 0.6
	elseif self:_best(look.id) then
		self:_put(look.id)
		self._cover = 0
	else
		self._cover, self._fall = 1, 0.5
	end
end

function Sky:Over(look: any)
	if self._over == look then
		return
	end
	self._over = look
	if look then
		self:_order(look, true, false)
	end
	if self._shown then -- a slow change: it is dusk
		self._rise, self._fall = 3, 5
	end
end

-- The sky one wants to see now.
function Sky:_wish(): any
	return self._over or self._wanted
end

function Sky:Ahead(look: any)
	self:_order(look, false, true)
end

function Sky:Sketch(look: any)
	self:_order(look, false, false)
end

function Sky:Cheer(seconds: number?)
	self._sun:Cheer(seconds or 1.2)
end

-- ─── Painting ───────────────────────────────────────────────────────────────────────

local function enlist(list: { any }, entry: any, first: boolean)
	for index, other in list do
		if other.look.id == entry.look.id then
			entry.ahead = entry.ahead or other.ahead
			table.remove(list, index)
			break
		end
	end
	table.insert(list, if first then 1 else #list + 1, entry)
end

function Sky:_best(id: string): any
	return self._done[id] or self._drafts[id]
end

-- first: somebody waits for it; ahead: finely too, although nobody sees it yet.
function Sky:_order(look: any, first: boolean, ahead: boolean)
	if not self:_best(look.id) and self._drafting ~= look.id then
		enlist(self._rough, { look = look }, first)
	end
	if (first or ahead) and not self._done[look.id] and self._doing ~= look.id then
		enlist(self._queue, { look = look, ahead = ahead }, first)
	end
	if not self._busy and (#self._rough > 0 or #self._queue > 0) then
		self._busy = true
		task.spawn(self._paint, self)
	end
end

local function try(look: any, what: string, make: () -> any): any
	local ok, made = pcall(make)
	if not ok then
		warn("[Stage] the " .. what .. " of " .. look.id .. ": " .. tostring(made))
		return nil
	end
	return made
end

function Sky:_paint()
	local started = os.clock()
	local pause
	-- The one somebody waits for first. The others only when the sky one sees is as sharp as it gets (or when nothing else is
	-- left): with three neighbours before it the clouds over the first land had steps for half a minute (bus 4).
	local function drafts(all: boolean?)
		while #self._rough > 0 do
			local wish, at = self:_wish(), 1
			if wish and not self._done[wish.id] then
				local waits
				for index, entry in self._rough do
					waits = if entry.look.id == wish.id then index else waits
				end
				if not waits and not all and self:_best(wish.id) then
					return
				end
				at = waits or 1
			end
			local look = table.remove(self._rough, at).look
			self._drafting = look.id
			local made = self:_draft(look, pause)
			self._drafts[look.id] = made
			if not made.faces then
				self._done[look.id] = made -- there will be no better one
			end
			self:_trim(self._drafts, Sky.DRAFTS)
			self._drafting = nil
		end
	end
	function pause()
		local wanted = self:_wish()
		local slice = if not wanted or self._done[wanted.id]
			then LATER
			elseif self:_best(wanted.id) then SOON
			else WANTED
		if os.clock() - started > Cover.Share(slice, COVERED) then
			task.wait()
			started = os.clock()
			if not self._drafting then
				drafts() -- whatever is being painted finely can wait
			end
		end
	end
	while true do
		drafts()
		local job = table.remove(self._queue, 1)
		if not job then
			if #self._rough == 0 then
				break
			end
			drafts(true)
			continue
		end
		-- Somebody flew through it so fast that the draft was enough?
		local id, wish = job.look.id, self:_wish()
		local seen = job.ahead or (wish and wish.id == id)
		if seen and not self._done[id] then
			self._doing = id
			self:_fine(job.look, pause)
			self._doing = nil
			self:_trim(self._done, Sky.KEEP[self._level])
		end
	end
	self._busy = false
end

-- The six faces; nil where pictures may not be made: then the gradient has to do.
function Sky:_faces(look: any, side: number, pause: () -> ()): any
	return try(look, "sky", function()
		local canvas = Sky.Paint(look, side, pause)
		local pixels = canvas:Faces(side)
		canvas:Destroy()
		local faces = {}
		for _, name in FACES do
			local content =
				Picture.from(pixels[name], if name == "Up" or name == "Down" then side // 2 else side)
			if not content then
				return nil
			end
			faces[name] = content
			pause()
		end
		return faces
	end)
end

local function sunOf(look: any, share: number, pause: () -> ()): any
	return try(look, "sun", function()
		return Sky.Sun(look, share, pause)
	end)
end

local function turnOf(look: any): number
	return (painterOf(look) or {}).Turn or 0
end

function Sky:_draft(look: any, pause: () -> ()): any
	local side = math.min(Sky.DRAFT, Sky.SIDES[self._level])
	local sun = sunOf(look, if side < 64 then 0.1 else 0.3, pause)
	local faces = self:_faces(look, side, pause)
	return { faces = faces, sun = sun, turn = turnOf(look), used = os.clock() }
end

-- Shown as soon as its faces are there. It keeps the sun of its draft until his fine face is ready.
function Sky:_fine(look: any, pause: () -> ())
	local id, side = look.id, Sky.SIDES[self._level]
	local faces = self:_faces(look, side, pause)
	local made = { faces = faces, sun = (self._drafts[id] or {}).sun, turn = turnOf(look), used = os.clock() }
	self._done[id] = made
	local sun = sunOf(look, if side < 64 then 0.1 elseif self._level == 1 then 0.5 else 1, pause)
	if sun then
		made.sun = sun
		if self._shown == id and self._sharp then
			self._sun:Wear(sun)
		end
	end
end

function Sky:_trim(skies: { [string]: any }, most: number)
	local count = 0
	for _ in skies do
		count += 1
	end
	while count > most do
		local oldest
		for id, sky in skies do
			if
				id ~= self._shown
				and not (self._wanted and id == self._wanted.id)
				and not (self._over and id == self._over.id)
			then
				if not oldest or sky.used < skies[oldest].used then
					oldest = id
				end
			end
		end
		if not oldest then
			return
		end
		skies[oldest] = nil
		count -= 1
	end
end

-- ─── On the screen ──────────────────────────────────────────────────────────────────

function Sky:_put(id: string)
	local sky = self:_best(id)
	self._shown, self._sharp = id, self._done[id] ~= nil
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
	local now, wanted = self._now, self:_wish()
	if not now or not wanted then
		return
	end
	if self._shown ~= wanted.id then
		self._cover = math.min(1, self._cover + dt / self._rise)
		if self._cover >= 1 and self:_best(wanted.id) then
			self:_put(wanted.id)
		end
	else
		if not self._sharp and self._done[wanted.id] then
			self:_put(wanted.id) -- the same picture, only sharper
		end
		if self._cover > 0 and not self._plain then
			self._cover = math.max(0, self._cover - dt / self._fall)
		end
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
