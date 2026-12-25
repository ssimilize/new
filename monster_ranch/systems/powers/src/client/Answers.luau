--!native
--[[
	Answers: what a thing of the land does when a power has woken it. It moves the thing itself around the place where it stands, and puts light,
	rings or its double beside it. Each power has one gesture, each nature (lamp, bell, mill ...) its own way to do it.

		local answers = Answers.new({ hand, stage, kit, thing = fn(key) -> { recipe }, root = fn(key) -> instance | nil })
		answers:Wake(key, power, { after, awake, mine, theirs, colour, to })     after = seconds until the wave is there; to = her place
		answers:Step(dt, eye)
		answers:Count()         answers:Clear()

	At most MOST at a time move, and LAMPS shine: the nearest to the eye. A thing always ends exactly where it stood.
]]

local Natures = require(game:GetService("ReplicatedStorage").Systems.Powers.Natures)
local Rules = require(game:GetService("ReplicatedStorage").Systems.Powers.Rules)

local Answers = {}
Answers.__index = Answers

local MOST, LAMPS, FAR = 26, 6, 700
local sin, cos, min, max, clamp, pi = math.sin, math.cos, math.min, math.max, math.clamp, math.pi
local UP = Vector3.yAxis
local FLAT = CFrame.Angles(pi / 2, 0, 0)
local LIGHT = Color3.fromRGB(255, 236, 190)

-- Seconds each gesture takes; what is `true` in STAYS goes on until the thing sleeps again.
local SECONDS = {
	bolt = 1.6,
	updraft = 2.8,
	copy = 20,
	comet = 14,
	bubble = 7,
	float = 9,
	blackhole = 2.2,
	slam = 1.1,
	lasso = 3,
	cloud = 6,
	bloom = 30,
	echo = 2.4,
}
local HALOS = 2
local STAYS = {
	lamp = { bolt = true, comet = true },
	mill = { bolt = true, updraft = true },
	machine = { bolt = true },
}

function Answers.new(options: any): any
	return setmetatable({
		hand = options.hand,
		stage = options.stage,
		kit = options.kit,
		thing = options.thing,
		root = options.root,
		_all = {},
		_lamps = {},
		_out = 0,
	}, Answers)
end

function Answers:Wake(key: string, power: string, options: any)
	local old = self._all[key]
	local row = self.thing(key)
	if not row then
		return
	end
	local nature = Natures.of(row.recipe)
	local stays = STAYS[nature] and (STAYS[nature] :: any)[power]
	local one = {
		key = key,
		recipe = row.recipe,
		power = power,
		nature = nature,
		t = -(options.after or 0),
		last = if stays then 60 * (options.awake or 1) else SECONDS[power] * (options.awake or 1),
		-- Something larger than she is only stretches its neck; much larger, it does not care.
		much = ({ it = 1, neck = 0.35, me = 0.08 })[Rules.moves(options.mine or 0, options.theirs or 0)],
		colour = options.colour,
		to = options.to,
		-- It is awake already: all that was measured where it really stands goes on, and that it is away from there just now.
		base = old and old.base,
		root = old and old.root,
		high = old and old.high,
		low = old and old.low,
		feet = old and old.feet,
		moved = old and old.moved,
		seed = (#key * 1.7 + (string.byte(key, #key) :: number)) % 7,
	}
	if
		power == "slam"
		or power == "bolt"
		or power == "echo"
		or power == "cloud"
		or power == "bloom"
		or power == "copy"
		or power == "comet"
	then
		one.much = 1 -- these ask nothing of its weight
	end
	self._all[key] = one
end

-- Its height, and how far under its origin its foot is: a mill's origin is its hub.
local function measure(root: any): (number, number)
	local middle, size
	if root:IsA("Model") then
		middle, size = root:GetBoundingBox()
	else
		middle, size = root.CFrame, root.Size
	end
	return size.Y, middle.Y - size.Y / 2 - root:GetPivot().Y
end

function Answers:_hold(one: any): boolean
	local root = self.root(one.key)
	if not root then
		return false
	end
	if one.root ~= root then -- the land has put it anew, in another size
		one.root, one.base = root, root:GetPivot()
		one.high, one.low = measure(root)
		one.feet = one.base.Position + UP * one.low
	end
	return true
end

function Answers:_burst(one: any, name: string, at: Vector3, size: number)
	self.stage.Fx:Burst(name, at, { size = size, colour = one.colour })
end

-- A lamp that shines: a ball of light in it, and a real light for the nearest few.
function Answers:_shine(one: any, at: Vector3, share: number)
	local size = clamp(one.high * 0.14, 0.35, 3)
	self.hand:Ball("lit" .. one.key, at, size * share, LIGHT, { material = "Neon" })
	if self._out < LAMPS then
		self._out += 1
		local lamp = self._lamps[self._out]
		if not lamp then
			local part = Instance.new("Part")
			part.Name = "Shine"
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Transparency =
				true, false, false, false, 1
			part.Size = Vector3.one * 0.2
			local light = Instance.new("PointLight")
			light.Color, light.Shadows = LIGHT, false
			light.Parent = part
			part.Parent = self.hand.folder
			lamp = { part = part, light = light }
			self._lamps[self._out] = lamp
		end
		lamp.part.Position = at
		lamp.light.Range, lamp.light.Brightness = clamp(one.high * 3.5, 14, 60), 1.6 * share
		lamp.light.Enabled = true
	end
end

-- t seconds since the wave was here -> where it is now, seen from where it stands
local gestures: { [string]: (any, any, number, number) -> CFrame } = {}

function gestures.bolt(self, one, t, high)
	local base, buzz = one.feet, max(0, 1 - t / 0.5)
	if one.first then
		self:_burst(one, "sparkle", base + UP * high * 0.8, clamp(high / 6, 0.6, 5))
	end
	if one.nature == "lamp" then
		local on = if t < 0.5 then (if t < 0.15 or sin(t * 60) > 0 then 1 else 0.45) else 1 -- it flickers, then it is on
		self:_shine(one, base + UP * high * 0.78, on * clamp((one.last - t) / 0.6, 0, 1))
	elseif t < 1.5 then
		for i = 1, 2 do -- sparks climb up it, a new way each time
			local a = i * pi + math.floor(t * 9) * 1.9
			local out = Vector3.new(cos(a), 0, sin(a)) * high * 0.3
			self.hand:Bolt(
				"hair" .. i .. one.key,
				base + out + UP * high * 0.05,
				base + out * 0.4 + UP * high * 1.05,
				high * 0.14,
				clamp(high * 0.02, 0.08, 1.2),
				one.colour,
				5
			)
		end
	end
	local hop = if one.nature == "machine" or one.nature == "mill"
		then math.abs(sin(t * 6.3)) * high * 0.03 * clamp((one.last - t) / 1, 0, 1)
		else 0
	return CFrame.new(sin(t * 90) * high * 0.02 * buzz, hop, 0)
		* CFrame.Angles(0, 0, sin(t * 70) * 0.06 * buzz)
end

function gestures.updraft(_, one, t, high)
	if one.nature == "mill" then
		return CFrame.Angles(0, 0, sin(t * 3) * 0.02) -- its sails turn by themselves (Land), it only trembles in the wind
	end
	local u = clamp(t / one.last, 0, 1)
	local up = sin(u * pi) ^ 0.7 * min(high * 0.9, 26) * one.much
	return CFrame.new(0, up, 0)
		* CFrame.Angles(sin(t * 4) * 0.25 * sin(u * pi) * one.much, u * u * pi * 2 * one.much, 0)
end

function gestures.copy(self, one, t, high)
	-- Its double slides out of it, stands beside it and does the same, the other way round.
	local out = clamp((t - 0.15) / 0.4, 0, 1)
	local going = clamp((one.last - t) / 0.5, 0, 1)
	local hop = math.abs(sin(t * 3.1)) * high * 0.06 * (if t < 4 then 1 else 0)
	local lean = sin(t * 3.1) * 0.08 * (if t < 4 then 1 else 0)
	if out > 0 then
		local scale = one.root:IsA("Model") and one.root:GetScale() or 1
		local side = min(high * 0.95, 34) * out * (2 - out)
		self.hand:Toy(
			"twin" .. one.key,
			one.recipe,
			one.base * CFrame.new(side, hop, 0) * CFrame.Angles(0, 0, -lean),
			(one.scale or scale) * max(0.05, going),
			Color3.fromRGB(255, 190, 235)
		)
	end
	return CFrame.new(0, hop, 0) * CFrame.Angles(0, 0, lean)
end

function gestures.comet(self, one, t, high)
	local share = clamp(t / 0.4, 0, 1) * clamp((one.last - t) / 1, 0, 1)
	if one.nature == "lamp" then
		self:_shine(one, one.feet + UP * high * 0.78, share)
	elseif t < 5 then
		-- Warm air over it: three soft waves.
		for i = 1, 3 do
			local u = (t * 0.5 + i / 3) % 1
			local points = {}
			for j = 0, 5 do
				points[j + 1] = one.feet
					+ Vector3.new(
						(i - 2) * high * 0.22 + sin(j * 1.3 + t * 5) * high * 0.05,
						high * (1 + u * 0.4 + j * 0.05),
						0
					)
			end
			self.hand:Rope(
				"warm" .. i .. one.key,
				points,
				clamp(high * 0.02, 0.08, 1),
				one.colour,
				0.35 + u * 0.6
			)
		end
	end
	return CFrame.Angles(0, 0, sin(t * 2.4) * 0.035 * share) -- it stretches in the sun
end

function gestures.bubble(self, one, t, high)
	local u = clamp(t / one.last, 0, 1)
	local up = min(high * 0.8, 22) * one.much * clamp(t / 1.6, 0, 1) * clamp((one.last - t) / 0.25, 0, 1)
	if u < 0.965 then
		local r = high * 0.72 * clamp(t / 0.25, 0, 1)
		self.hand:Ball(
			"soap" .. one.key,
			one.feet + UP * (up + high * 0.5),
			r,
			one.colour,
			{ material = "Glass", see = 0.55 }
		)
	elseif not one.popped then
		one.popped = true
		self:_burst(one, "bubbles", one.feet + UP * (up + high * 0.5), clamp(high / 5, 0.6, 5))
	end
	return CFrame.new(0, up + sin(t * 2) * high * 0.03, 0)
		* CFrame.Angles(
			sin(t * 1.3) * 0.12 * one.much,
			t * 0.4 * one.much * clamp((one.last - t) / 0.25, 0, 1),
			0
		)
end

function gestures.float(self, one, t, high)
	local soft = clamp(t / 1.8, 0, 1)
	soft = soft * soft * (3 - 2 * soft) * clamp((one.last - t) / 1.4, 0, 1)
	local up = min(high * 0.4, 14) * soft * one.much
	-- A halo costs eleven streaks: the first few have one, the rest leave the light to the rings of the show.
	self._halos = if self._halosAt == self.hand.time then self._halos + 1 else 1
	self._halosAt = self.hand.time
	if self._halos > HALOS then
		return CFrame.new(0, up + sin(t * 1.3 + one.seed) * high * 0.02 * soft, 0)
			* CFrame.Angles(sin(t * 0.8 + one.seed) * 0.1 * soft, 0, cos(t * 0.7) * 0.1 * soft)
	end
	self.hand:Hoop(
		"halo" .. one.key,
		CFrame.new(one.feet + UP * max(0.15, up * 0.6)) * FLAT,
		high * 0.5 * (0.6 + soft * 0.4),
		clamp(high * 0.03, 0.1, 1.6),
		one.colour,
		11,
		1 - soft * 0.9
	)
	return CFrame.new(0, up + sin(t * 1.3 + one.seed) * high * 0.02 * soft, 0)
		* CFrame.Angles(sin(t * 0.8 + one.seed) * 0.1 * soft, 0, cos(t * 0.7) * 0.1 * soft)
end

local function toward(one: any): Vector3
	local flat = (one.to or one.feet) - one.feet
	flat = Vector3.new(flat.X, 0, flat.Z)
	return if flat.Magnitude > 1 then flat.Unit else Vector3.zAxis
end

function gestures.blackhole(self, one, t, high)
	local u = clamp(t / one.last, 0, 1)
	local pull = sin(min(1, u * 1.6) * pi) * one.much
	local dir = one.base:VectorToObjectSpace(toward(one))
	if not one.found and t > 0.7 then
		one.found = true
		self:_burst(
			one,
			if one.nature == "tree" then "petals" else "sparkle",
			one.feet + UP * high,
			clamp(high / 8, 0.6, 4)
		)
	end
	return CFrame.new(dir * pull * high * 0.12) * CFrame.Angles(dir.Z * pull * 0.3, 0, -dir.X * pull * 0.3)
end

function gestures.slam(self, one, t, high)
	if one.nature == "bell" then
		if one.first then
			self.stage.Sound:Play("chain", { at = one.root, pitch = clamp(6 / high, 0.4, 1.4), volume = 1 })
		end
		return CFrame.Angles(0, 0, sin(t * 11) * 0.22 * max(0, 1 - t / one.last))
	end
	local hop = max(0, sin(min(1, t / 0.42) * pi)) * min(2 + high * 0.22, 12)
	local rattle = max(0, 1 - max(0, t - 0.42) / 0.6) * (if t > 0.42 then 1 else 0)
	return CFrame.new(0, hop, 0)
		* CFrame.Angles(sin(t * 34) * 0.05 * rattle, 0, sin(t * 29 + one.seed) * 0.06 * rattle)
end

function gestures.lasso(_, one, t, high)
	local pull = clamp((t - 0.35) / 0.8, 0, 1) * clamp((one.last - t) / 0.9, 0, 1)
	pull = pull * pull * (3 - 2 * pull) * one.much
	local dir = one.base:VectorToObjectSpace(toward(one))
	return CFrame.new(dir * pull * min(high * 1.1, 24))
		* CFrame.Angles(dir.Z * -0.16 * pull, 0, dir.X * 0.16 * pull)
		* CFrame.new(0, math.abs(sin(t * 9)) * high * 0.03 * pull, 0)
end

function gestures.cloud(_, one, t)
	-- Half as fast as anything else in the world, and it drinks.
	local share = clamp(t / 0.6, 0, 1) * clamp((one.last - t) / 0.8, 0, 1)
	return CFrame.Angles(sin(t * 0.9 + one.seed) * 0.09 * share, 0, sin(t * 0.7) * 0.07 * share)
end

local BUDS = { "toon/daisies", "toon/flowers", "toon/daisies_pink", "toon/daisies_blue" }
function gestures.bloom(self, one, t, high)
	local fade = clamp((one.last - t) / 0.6, 0, 1)
	for i = 1, 3 do -- flowers round its foot
		local u = clamp((t - i * 0.12) / 0.5, 0, 1)
		if u > 0 then
			local a = i * 2.1 + one.seed
			local scale = clamp(high * 0.11, 0.35, 3) * (1 - (1 - u) ^ 2 * cos(u * 7)) * fade
			self.hand:Toy(
				"bud" .. i .. one.key,
				BUDS[(i + math.floor(one.seed)) % 4 + 1],
				CFrame.new(one.feet + Vector3.new(cos(a), 0, sin(a)) * high * 0.45),
				scale
			)
		end
	end
	local swell = max(0, sin(clamp(t / 0.7, 0, 1) * pi))
	return CFrame.new(0, swell * high * 0.06, 0) * CFrame.Angles(0, 0, sin(t * 2) * 0.03 * clamp(3 - t, 0, 1))
end

function gestures.echo(self, one, t, high)
	-- It answers: three arcs out of it, one after the other, and it leans over to listen.
	for i = 0, 2 do
		local u = (t - 0.1 - i * 0.28) / 1
		if u > 0 and u < 1 then
			self.hand:Hoop(
				"ping" .. i .. one.key,
				CFrame.new(one.feet + UP * high * 0.6) * FLAT,
				high * (0.5 + u * 0.9),
				clamp(high * 0.035, 0.1, 1.6) * (1 - u),
				one.colour,
				12,
				u * 0.7
			)
		end
	end
	local dir = one.base:VectorToObjectSpace(toward(one))
	local lean = sin(clamp(t / one.last, 0, 1) * pi) * 0.14
	return CFrame.Angles(dir.Z * lean, 0, -dir.X * lean)
end

function Answers:Step(dt: number, eye: Vector3)
	self._out = 0
	local near = {}
	for key, one in self._all do
		one.t += dt
		if one.t >= one.last then
			if one.root and one.root.Parent and one.moved then
				one.root:PivotTo(one.base)
			end
			self._all[key] = nil
		elseif one.t >= 0 and self:_hold(one) then
			table.insert(near, one)
			one.far = (one.feet - eye).Magnitude
		end
	end
	table.sort(near, function(a, b)
		return a.far < b.far
	end)
	for index, one in near do
		if index > MOST or one.far > FAR then
			if one.moved then
				one.moved = false
				one.root:PivotTo(one.base)
			end
			continue
		end
		one.first = one.seen == nil
		one.seen = true
		-- Gestures lean and turn round the foot.
		local move = gestures[one.power](self, one, one.t, one.high)
		one.root:PivotTo(one.base * CFrame.new(0, one.low, 0) * move * CFrame.new(0, -one.low, 0))
		one.moved = true
	end
	for index = self._out + 1, #self._lamps do
		self._lamps[index].light.Enabled = false
	end
end

function Answers:Count(): number
	local count = 0
	for _ in self._all do
		count += 1
	end
	return count
end

function Answers:Clear()
	for key, one in self._all do
		if one.moved and one.root.Parent then
			one.root:PivotTo(one.base)
		end
		self._all[key] = nil
	end
end

return Answers
