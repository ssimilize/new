--[[
	Golden, on the phone: a thing with a golden rim is touched, by me or by somebody near, and does its act (shared/Golden). The thing is
	moved here; only my own body is thrown by my phone, everybody else's by theirs.

	  Golden.new(ctx, stream) -> golden
	  golden:Touch(key) -> boolean      I touch it. It answers at once; the server tells the others and lends us the speed
	  golden:Play(fact)                 { key, user, size, n, x, z }: x, z = where that one stood
	  golden:Look()                     a few times a second: the one prompt over the nearest one
	  golden:Step(dt)

	Cue Golden (key, recipe, act, size, n, mine)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Acts = require(ReplicatedStorage.Systems.Land.Golden)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Things = require(ReplicatedStorage.Systems.Land.Things)

local V3 = Vector3.new

local MOST = 6 -- acts at once on one phone; the seventh thing only makes its sound
local LIT = 25 -- seconds a lamp stays lit
local PROMPT = { 5, 9, 18, 34 } -- studs from its rim, by my size

local PITCH = { 1.5, 1.05, 0.72, 0.46 }
-- What one hears when it begins, what when it throws; the burst then.
local SOUND: { [string]: { any } } = {
	spin = { "spin", "whoosh", "stars" },
	spit = { "gulp", "pop", "splash" },
	pling = { "ding", nil, "sparkle" },
	light = { "bend", "ding", "ring" },
	catapult = { "creak", "launch", "step" },
	tip = { "asks", "poof", "poof" },
	tow = { "roll", "whoosh", "dust" },
	lift = { "breath", "whoosh", "bubbles" },
	kick = { "bounce", "thud", "land" },
	burst = { "wobble", "poof", "feathers" },
	whoosh = { "gulp", "launch", "smoke" },
	tune = { "open", "bell", "hearts" },
}
local LADDER = { 1, 1.125, 1.26, 1.5, 1.68 } -- five notes that never sound wrong
local TUNE = { 1, 1.26, 1.5, 1.26, 1.68, 1.5, 1.26, 2 }

local Golden = {}
Golden.__index = Golden

function Golden.new(ctx: any, stream: any)
	return setmetatable({
		_ctx = ctx,
		_stream = stream,
		_acts = {}, -- [key] = act that runs
		_lit = {}, -- [key] = { light, till }
		_many = 0,
		_time = 0,
	}, Golden)
end

local function dims(self: any, row: any): (number, number, number)
	local size = self._ctx:Get("Big"):Size(row.key, row.natural)
	local factor = Rules.SIZES[size + 1].studs / Rules.SIZES[row.natural + 1].studs
	return size, row.wide * factor, row.tall * factor
end

local function me(self: any): (any, Vector3?)
	local Mount = self._ctx:Get("Mount")
	local at = Mount and Mount.Place and Mount:Place()
	return Mount, at and at.Position
end

function Golden:Touch(key: string): boolean
	local Mount, at = me(self)
	local row = Things.get(key)
	if not Mount or not at or not row or not Acts.of(row.recipe) or Mount:Busy() or self._acts[key] then
		return false
	end
	local size = dims(self, row)
	local user = self._ctx.Player.UserId
	-- It answers in this frame. How many touches in a row these were, only the server knows: its word comes before the throw.
	self:Play({ key = key, user = user, size = size, n = 1, x = at.X, z = at.Z })
	task.spawn(function()
		local ok, said = self._ctx.Net:Request("Touch", { key = key })
		local act = self._acts[key]
		if act and act.user == user then
			if ok and said.ok then
				act.n = said.n
			else
				act.idle = true -- nobody has lent the speed, so nobody is thrown
			end
		end
	end)
	return true
end

local function burst(self: any, act: any, name: string?, at: Vector3)
	if name then
		self._ctx.Stage.Fx:Burst(name, at, { size = math.clamp(act.wide / 6, 0.6, 7) })
	end
end

function Golden:Play(fact: any)
	local row = Things.get(fact.key)
	local name = row and Acts.of(row.recipe)
	if not name then
		return
	end
	local old = self._acts[fact.key]
	if old then
		if old.user == fact.user then
			old.n = fact.n -- mine, told again
			return
		end
		self:_end(fact.key, old)
	end
	local size, wide, tall = dims(self, row)
	local dx, dz = fact.x - row.x, fact.z - row.z
	local far = math.sqrt(dx * dx + dz * dz)
	if far < 0.05 then
		dx, dz, far = math.sin(row.r), math.cos(row.r), 1
	end
	local roots = {}
	if self._many < MOST then
		local Life = self._ctx.World.Life
		for _, part in { row, table.unpack(row.parts or {}) } do
			local root = self._stream:Root(part)
			if root and root.Parent then
				local life = Life:Add(root, { far = 900 })
				table.insert(roots, { root = root, life = life, base = life:Home(), row = part })
			end
		end
	end
	local act = {
		row = row,
		name = name,
		user = fact.user,
		n = fact.n,
		size = size,
		wide = wide,
		tall = tall,
		wx = dx / far,
		wz = dz / far,
		roots = roots,
		foot = V3(row.x, math.max(Ground.Floor(row.x, row.z), row.y or -math.huge), row.z),
		t = 0,
		long = Acts.long(name, size),
		beat = 0,
	}
	self._acts[fact.key] = act
	self._many += 1
	local sound = SOUND[name]
	local pitch = PITCH[size + 1] * (if name == "pling" then LADDER[math.min(fact.n, 5)] else 1)
	self._ctx.Stage.Sound:Play(
		sound[1],
		{ at = act.foot + V3(0, tall / 2, 0), pitch = pitch, volume = 0.7 + 0.08 * size }
	)
	self._ctx.Cue:Publish(
		"Golden",
		fact.key,
		row.recipe,
		name,
		size,
		fact.n,
		fact.user == self._ctx.Player.UserId
	)
end

function Golden:_end(key: string, act: any)
	self._acts[key] = nil
	self._many -= 1
	for _, one in act.roots do
		if one.root.Parent then
			one.life:Move(one.base)
			self._stream:Carry(one.row, nil)
		end
		one.life:Stop()
	end
end

-- It throws: whom it reaches, and that is for this phone only me.
function Golden:_throw(act: any, beat: any)
	local Mount, at = me(self)
	local sound = SOUND[act.name]
	local top = act.foot + V3(0, act.tall * 0.7, 0)
	if sound[2] then
		local note = if act.name == "tune" then TUNE[act.beat] else 1
		self._ctx.Stage.Sound:Play(
			sound[2],
			{ at = top, pitch = PITCH[act.size + 1] * note, volume = 0.6 + 0.1 * act.size }
		)
	end
	if act.name ~= "tune" or act.beat % 2 == 0 then
		burst(self, act, sound[3], top)
	end
	if act.name == "light" then
		self:_light(act)
	end
	if not Mount or not at or Mount:Busy() or act.idle then
		return
	end
	local mine = act.user == self._ctx.Player.UserId
	local dx, dz = at.X - act.row.x, at.Z - act.row.z
	local rim = math.sqrt(dx * dx + dz * dz) - act.wide / 2
	local body = Mount:Size()
	local reach = Acts.reach(act.name, act.size) + (if mine then 0.7 * Rules.SIZES[body + 1].studs + 6 else 0)
	if (not mine and not beat[4]) or rim > reach or at.Y > act.foot.Y + act.tall * 1.3 + 0.5 * reach then
		return
	end
	local up, out = Acts.throw(beat, act.name, act.size, body, act.n)
	if up < 12 and out < 12 then
		return
	end
	local x, z = Acts.way(act.name, act.wx, act.wz, dx, dz, act.row.r)
	Mount:Fling(math.max(up, 14), x * out, z * out)
end

-- A lamp is a lamp for a while, for everybody.
function Golden:_light(act: any)
	local one = act.roots[1]
	local part = one
		and (if one.root:IsA("BasePart") then one.root else one.root:FindFirstChildWhichIsA("BasePart", true))
	if not part then
		return
	end
	local lit = self._lit[act.row.key]
	if lit and lit.light.Parent then
		lit.till = self._time + LIT
		return
	end
	local light = Instance.new("PointLight")
	light.Name = "Golden"
	light.Color = Color3.fromRGB(255, 214, 130)
	light.Brightness = 0
	light.Range = math.clamp(act.tall * 2.2, 12, 60)
	light.Shadows = false
	light.Parent = part
	self._lit[act.row.key] = { light = light, till = self._time + LIT }
end

function Golden:Step(dt: number)
	self._time += dt
	for key, act in self._acts do
		act.t += dt
		local share = act.t / act.long
		local beats = Acts.beats(act.name, act.size)
		while act.beat < #beats and share >= beats[act.beat + 1][1] do
			act.beat += 1
			self:_throw(act, beats[act.beat])
		end
		if share >= 1 then
			self:_end(key, act)
		else
			local x, y, z, lean, turn = Acts.pose(act.name, share, act.size, act.tall, act.wx, act.wz, act.n)
			local foot = act.foot
			local move = CFrame.new(foot.X + x, foot.Y + y, foot.Z + z)
				* CFrame.fromAxisAngle(V3(act.wz, 0, -act.wx), lean)
				* CFrame.Angles(0, turn, 0)
				* CFrame.new(-foot)
			for _, one in act.roots do
				if one.root.Parent then
					one.life:Move(move * one.base)
					self._stream:Carry(one.row, move)
				end
			end
		end
	end
	for key, lit in self._lit do
		local left = lit.till - self._time
		if left <= 0 or not lit.light:IsDescendantOf(workspace) then
			lit.light:Destroy()
			self._lit[key] = nil
		else
			lit.light.Brightness = 2.4 * math.min(1, left / 2, (LIT - left) * 3 + 0.1)
		end
	end
end

-- The prompt: the nearest one, when I stand before it.
function Golden:Look()
	local ctx = self._ctx
	local Hud, Mount, at = ctx:Get("Hud"), me(self)
	local best, near, high = nil, math.huge, 0
	if Hud and Hud.Offer and Mount and at and not Mount:Busy() then
		local reach = PROMPT[Mount:Size() + 1]
		for _, row in Acts.near(at.X, at.Z, reach + 40) do
			if not self._acts[row.key] and self._stream:Root(row) then
				local _, wide, tall = dims(self, row)
				local far = math.sqrt((row.x - at.X) ^ 2 + (row.z - at.Z) ^ 2) - wide / 2
				if far < reach and far < near then
					best, near, high = row, far, tall
				end
			end
		end
	end
	if (self._offer and self._offer.key) == (best and best.key) then
		return
	end
	if self._offer then
		self._offer.stop()
		self._offer = nil
	end
	if best then
		local key = best.key
		self._offer = {
			key = key,
			stop = Hud:Offer("golden", {
				what = "golden",
				icon = "hand",
				x = best.x,
				z = best.z,
				y = Ground.Floor(best.x, best.z) + math.min(high * 0.8, 40),
				up = 1.5,
				reach = 60,
				order = -1, -- whoever has something to say goes first
				fn = function()
					self:Touch(key)
				end,
			}),
		}
	end
end

return Golden
