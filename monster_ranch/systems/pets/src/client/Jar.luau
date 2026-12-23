--[[
	Jar: the glass jar that is the player's money. It fills and empties for real, glows when it is worth feeding, and is
	where stars fly in (Expect) and out (Throw).

		local jar = Jar.new(ctx, plot, { jar = fn -> stars, wants = fn -> boolean, usual = fn -> stars })
		jar.Shown                        Live: the number the player sees
		jar:Top()                        where stars go in
		jar:Expect() -> pay(from, amount?)     design/CLIENTS.md section 3
		jar:Poured(stars)                that many went into a pet; only matters while something is expected
		jar:Throw(from, to, seconds, size, arrive)   one star flies in an arc to `to()`
		jar:Shake(strength)              somebody knocked on it
		jar:Most()                       what may be poured: what the player sees
		jar:Step(dt)                     every frame
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Ranch = require(replicated.Content.Ranch)

local Jar = {}
Jar.__index = Jar

local LOW, HIGH = 1.3, 6.3 -- the floor of the glass, and how high the stars can stand
local FOOT = -0.6 -- in here nobody sees a star any more
local WIDE = 7.7
local PATIENCE = 10 -- seconds an expected payment may take
local ARCS = { 6, 10, 14 } -- stars in the air, by quality
local GLOW = Color3.fromRGB(242, 156, 24)
local DEEP, GLAD = Color3.fromRGB(240, 166, 46), Color3.fromRGB(255, 208, 96) -- between the stars; when it is worth feeding
local ROUNDS, APART = 4, 1.45 -- stars that press against the glass, so it is stars in there and not honey

function Jar.new(ctx: any, plot: CFrame, model: any)
	local at = plot * CFrame.new(Ranch.JAR) * CFrame.Angles(0, math.rad(-62), 0)
	local kit = ctx.World.Kit
	local folder = Instance.new("Folder")
	folder.Name = "Jar"
	folder.Parent = workspace
	local fill = Instance.new("Part")
	fill.Name = "Stars"
	fill.Shape = Enum.PartType.Cylinder
	fill.Anchored = true
	fill.CanCollide, fill.CanQuery, fill.CanTouch = false, false, false
	fill.CastShadow = false
	fill.Material = Enum.Material.SmoothPlastic -- never see-through behind glass, and as light it was one burning block
	fill.Color = DEEP
	fill.Parent = folder
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 226, 120)
	light.Range = 26
	light.Brightness = 0
	light.Shadows = false
	light.Parent = fill
	local seen = {}
	for index = 1, ROUNDS do
		seen[index] = {
			stars = kit:Put("toon/jar_round", at, { parent = folder, shadow = false }),
			turn = CFrame.Angles(0, index * 0.83, 0),
			deep = 0.75 + (index - 1) * APART, -- below the top
		}
	end
	local self = setmetatable({
		_seen = seen,
		_ctx = ctx,
		_model = model,
		_kit = kit,
		_at = at,
		_folder = folder,
		_glass = kit:Put("toon/jar", at, { parent = folder }),
		_heap = kit:Put("toon/jar_heap", at, { parent = folder, shadow = false }),
		_fill = fill,
		_light = light,
		_level = 0,
		_speed = 0,
		_drawn = -1,
		_most = 0, -- the jar is full with this much
		_knock = 0,
		_knocked = 0,
		_time = 0,
		_hold = nil :: any,
		_arcs = {} :: { any },
		_note = 0,
		Shown = Live.Value(0),
		Middle = (at * CFrame.new(0, 4.5, 0)).Position,
	}, Jar)
	ctx.Bin:Add(function()
		for _, arc in self._arcs do
			kit:Drop(arc.star)
		end
		for _, thing in seen do
			kit:Drop(thing.stars)
		end
		kit:Drop(self._glass)
		kit:Drop(self._heap)
		folder:Destroy()
	end)
	return self
end

function Jar:Top(): Vector3
	return (self._at * CFrame.new(0, 9.9, 0)).Position
end

function Jar:Shake(strength: number)
	self._knock = math.max(self._knock, strength)
	self._knocked = 0
end

-- ─── Stars on their way ──────────────────────────────────────────────────────────────

function Jar:Expect(): (any, number?) -> ()
	local hold = self._hold
	if not hold then
		hold = { shown = self.Shown(), open = 0, till = 0, promised = 0 }
		self._hold = hold
	end
	hold.open += 1
	hold.till = self._time + PATIENCE
	local paid = false
	return function(from: any, amount: number?)
		if paid then
			return
		end
		paid = true
		if self._hold ~= hold then -- it took too long, the number has long rolled to the truth
			return
		end
		local stars = math.floor(amount or math.max(0, self._model.jar() - hold.shown - hold.promised))
		hold.promised += stars
		hold.till = self._time + PATIENCE
		self:_stream(hold, from, stars)
	end
end

function Jar:_stream(hold: any, from: any, stars: number)
	local ctx = self._ctx
	local Stage = ctx.Stage
	local top = self:Top()
	local point, seen = workspace.CurrentCamera:WorldToViewportPoint(top)
	local target: any = if seen and point.Z > 0 then top else ctx.UI.Hud:Find("Pets.Stars") or top
	local count = math.min(stars, 60)
	local left = stars
	local function done()
		hold.shown += left
		hold.promised -= left
		left = 0
		hold.open -= 1
		if stars > 0 then
			Stage.Sound:Play("jar", { at = top })
			Stage.Fx:Burst("stars", top, { size = 1.6, colour = GLOW })
			self:Shake(0.5)
		end
	end
	Stage.Fx:Fly({
		from = from,
		to = target,
		count = count,
		kind = "star",
		each = function(amount, index)
			local share = math.min(left, math.floor(stars * amount / count))
			left -= share
			hold.shown += share
			hold.promised -= share
			self._level += 0.004
			if index % 2 == 1 then
				Stage.Sound:Note(index // 2)
			end
		end,
		done = done,
	})
end

function Jar:Poured(stars: number)
	local hold = self._hold
	if hold then
		hold.shown = math.max(0, hold.shown - stars)
	end
end

-- What may be poured now: what is seen, and not more than there is.
function Jar:Most(): number
	return if self._hold then self._hold.shown else math.huge
end

-- ─── One star into a mouth ───────────────────────────────────────────────────────────

function Jar:Throw(from: Vector3, to: () -> Vector3, seconds: number, size: number, arrive: () -> ())
	local arc
	local count = 0
	for _, other in self._arcs do
		if other.free then
			arc = other
		else
			count += 1
		end
	end
	if count >= ARCS[self._ctx.Prefs.Quality()] then
		arrive()
		return
	end
	if not arc then
		arc = {}
		table.insert(self._arcs, arc)
	end
	self._note += 1
	arc.free, arc.time, arc.length = false, 0, seconds
	arc.from, arc.to, arc.arrive = from, to, arrive
	arc.side = ((self._note * 0.618) % 1 - 0.5) * 2
	-- A star is as big as she can swallow, so another size each time.
	if arc.star then
		self._kit:Drop(arc.star)
	end
	arc.star = self._kit:Put(
		"toon/jar_star",
		CFrame.new(from),
		{ parent = self._folder, shadow = false, scale = size }
	)
end

function Jar:_fly(dt: number)
	for index = #self._arcs, 1, -1 do
		local arc = self._arcs[index]
		if arc.free then
			arc.idle += dt
			if arc.idle > 3 then
				self._kit:Drop(arc.star)
				table.remove(self._arcs, index)
			end
			continue
		end
		arc.time += dt
		local u = math.min(1, arc.time / arc.length)
		local to = arc.to()
		local way = to - arc.from
		local flat = Vector3.new(-way.Z, 0, way.X)
		flat = if flat.Magnitude > 0.1 then flat.Unit else Vector3.xAxis
		local high = math.clamp(way.Magnitude * 0.24, 0.3, 18)
		local bow = 4 * u * (1 - u)
		local at = arc.from:Lerp(to, u)
			+ Vector3.new(0, bow * high, 0)
			+ flat * (arc.side * bow * high * 0.45)
		if u >= 1 then
			arc.free, arc.idle = true, 0
			arc.star:PivotTo(CFrame.new(0, -500, 0))
			arc.arrive()
		else
			-- Its face to the camera, rolling.
			arc.star:PivotTo(
				CFrame.new(at)
					* workspace.CurrentCamera.CFrame.Rotation
					* CFrame.Angles(0.3, 0.5 * math.sin(arc.time * 11 + arc.side), arc.side * (2 + u * 7))
			)
		end
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Jar:Step(dt: number)
	self._time += dt
	local hold = self._hold
	local truth = self._model.jar()
	if hold and (self._time > hold.till or (hold.open <= 0 and truth >= hold.shown - 0.5)) then
		self._hold = nil
		hold = nil
	end
	local shown = math.floor((if hold then hold.shown else truth) + 0.5)
	if self.Shown() ~= shown then
		self.Shown(shown)
	end
	self:_fly(dt)

	-- Full is the most that was in it lately, or a good flight.
	self._most = math.max(self._most, shown, self._model.usual() * 1.5, 20)
	local goal = if shown < 1 then 0 else math.clamp((shown / self._most) ^ 0.6, 0.06, 1)
	self._speed += ((goal - self._level) * 90 - self._speed * 13) * math.min(dt, 1 / 30)
	self._level = math.clamp(self._level + self._speed * math.min(dt, 1 / 30), 0, 1.05)
	local wants = self._model.wants()
	local pulse = if wants then 0.8 + 0.5 * math.sin(self._ctx.Stage.Beat() * math.pi) else 0
	self._light.Brightness = pulse
	self._fill.Color = DEEP:Lerp(GLAD, math.max(0, pulse) / 1.3)
	self._knock *= math.exp(-dt * 5)
	self._knocked += dt
	if self._knock < 0.01 then
		self._knock = 0
	end
	local pose = self._level + self._knock * 7 * math.sin(self._knocked * 26)
	if math.abs(pose - self._drawn) < 0.0004 then
		return
	end
	self._drawn = pose
	local tilt = CFrame.Angles(0, 0, 0.12 * self._knock * math.sin(self._knocked * 26))
	local at = self._at * tilt
	local high = (HIGH - LOW) * self._level
	local full = self._level > 0.012
	self._glass:PivotTo(at)
	self._fill.Transparency = if full then 0 else 1
	self._fill.Size = Vector3.new(math.max(0.05, high), WIDE, WIDE)
	self._fill.CFrame = at * CFrame.new(0, LOW + high / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
	for _, thing in self._seen do
		-- They sink with the filling, and at the end into the wooden foot.
		thing.stars:PivotTo(at * CFrame.new(0, math.max(FOOT, LOW + high - thing.deep), 0) * thing.turn)
	end
	self._heap:PivotTo(at * CFrame.new(0, if full then LOW + high - 0.25 else -40, 0))
end

return Jar
