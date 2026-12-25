--[[
	Inside: the wagons, while I am in there. One long room (shared/Room) far below the land; what flies by behind the windows runs past the room,
	not the room past it. Only the wagon I am in and the open one before it stand.
	A doll's house: a wall, a gate or a ceiling between her camera and her steps out of the picture (_doll), so the eye never bumps into one.

		Inside.Names(see) -> { recipe }     Inside.new(ctx, see)     inside:Step(dt, see, now)     inside:Fact(fact)     inside:Destroy()
		for a wagon:  inside.ctx  inside.folder  inside:At(n) -> CFrame (+x right, +z ahead)  inside:Me() -> x, z, size (in wagon n)
		              inside:Thing(name) -> Folk thing   inside:Say(sound, at, pitch?, volume?)   inside:Slip(fact, at): thrown back
		              inside:Wants(size | nil)  the silhouette that would help     inside:Hand(kind, where | nil)  the white hand
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Train
local Config = require(Shared.Config)
local Room = require(Shared.Room)
local Tasks = Players.LocalPlayer.PlayerScripts.Systems.Tasks
local Ghost = require(Tasks.Ghost)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local L, H, T, D = Room.LONG, Room.HALF, Room.TALL, Room.DOOR
local WHOLE = Room.start(4) + Room.ENGINE
local SPEED = 62 -- of the land outside
local PASS = { -- what flies by
	toon = { "toon/lolly", "toon/sunflower" },
	plush = { "plush/tree", "plush/spool" },
	jelly = { "jelly/cane", "jelly/cherry" },
}
local TINT = { toon = nil, plush = Color3.fromRGB(255, 220, 240), jelly = Color3.fromRGB(190, 255, 235) }

local Inside = {}
Inside.__index = Inside

local WAGONS = {
	sleep = "Sleep",
	jars = "Jars",
	loot = "Loot",
	upside = "Upside",
	kitchen = "Kitchen",
	stoker = "Stoker",
}

-- kinds: before anybody is in there, so that everything is made when she steps in
function Inside.Names(see: any, kinds: { string }?): { string }
	local list = {
		"train/in_wall",
		"train/in_floor",
		"train/in_ceil",
		"train/in_gate",
		"train/in_door",
		"train/in_lamp",
		"train/in_hill",
		"train/in_sky",
		table.unpack(PASS[see.land]),
	}
	for _, kind in kinds or see.inside.kinds do
		for _, name in (require :: any)(script.Parent.Wagons[WAGONS[kind]]).Names do
			table.insert(list, name)
		end
	end
	return list
end

function Inside.new(ctx: any, see: any): any
	local self = setmetatable({
		ctx = ctx,
		of = see.at,
		land = see.land,
		kinds = see.inside.kinds,
		base = Room.frame(see.land),
		rooms = {},
		wagons = {},
		pass = {},
		time = 0,
		sway = 0,
	}, Inside) :: any
	self.folder = Instance.new("Folder")
	self.folder.Name = "TrainInside"
	self.folder.Parent = workspace
	self.open = see.inside.room
	ctx:Get("Mount"):World(Room.world(see.land, function()
		return self.open
	end))
	for n = 1, 5 do
		local at = self.base * V(0, 0, (n - 0.5) * WHOLE / 5)
		ctx:Get("Land"):Roof(
			"train_" .. n,
			{ x = at.X, z = at.Z, r = WHOLE / 5 * 0.62, low = Config.UNDER - 1, high = Config.UNDER + T }
		)
	end
	local Kit = ctx.World.Kit
	self.still = {}
	for side = -1, 1, 2 do
		-- Behind the engine and behind the last platform: her eye may stand behind an open end (_doll).
		table.insert(
			self.still,
			Kit:Put(
				"train/in_sky",
				self.base * CF(0, 30, if side < 0 then -120 else WHOLE + 90) * TURN(0, side * math.pi / 2, 0),
				{ parent = self.folder, shadow = false, scale = 3.4 }
			)
		)
		table.insert(
			self.still,
			Kit:Put(
				"train/in_sky",
				self.base * CF(side * 78, 12, WHOLE / 2) * TURN(0, if side < 0 then 0 else math.pi, 0),
				{ parent = self.folder, shadow = false }
			)
		)
		for n = 0, 3 do
			table.insert(self.pass, {
				it = Kit:Put(
					"train/in_hill",
					self.base,
					{ parent = self.folder, shadow = false, colour = TINT[see.land] }
				),
				x = side * 46,
				y = -4,
				z = n * 62,
				gap = 248,
				speed = SPEED * 0.45,
				turn = if side < 0 then 0 else math.pi,
			})
		end
		for n = 0, 5 do
			local names = PASS[see.land]
			table.insert(self.pass, {
				it = Kit:Put(
					names[(n + (side + 1) // 2) % #names + 1],
					self.base,
					{ parent = self.folder, shadow = false }
				),
				x = side * (31 + n * 5 % 9), -- the eye may stand 18 out
				y = -3,
				z = n * 41 + side * 9,
				gap = 246,
				speed = SPEED,
				turn = n * 1.7,
			})
		end
	end
	self.light = ctx.Stage.Light:Push("train_inside", { exposure = 0.05, vignette = 0.18 }, 0.05)
	self.ghost = Ghost.new(ctx)
	local Hud = ctx:Get("Hud")
	if Hud then
		self.door = Hud:Door(function()
			ctx.Net:Request("Leave")
		end)
	end
	ctx.Stage.Sound:Play("thud", { pitch = 0.9 })
	ctx.Stage.Buzz("light")
	return self
end

-- ─── For the wagons ──────────────────────────────────────────────────────────────────

function Inside:At(n: number): CFrame
	return self.base * CF(0, 0, Room.start(n))
end

function Inside:Me(n: number): (number, number, number)
	local Mount = self.ctx:Get("Mount")
	local at = Mount:Place()
	if not at then
		return 0, -99, 0
	end
	local own = self:At(n):PointToObjectSpace(at.Position)
	return own.X, own.Z, Mount:Size()
end

function Inside:Thing(name: string, options: any?): any
	return self.ctx:Get("Folk"):Thing(name, self.folder, options or { shadow = true })
end

function Inside:Say(sound: string, at: Vector3?, pitch: number?, volume: number?)
	self.ctx.Stage.Sound:Play(sound, { at = at, pitch = pitch, volume = volume })
end

function Inside:Wants(size: number?)
	local Hud = self.ctx:Get("Hud")
	if self.wants == size or not Hud then
		return
	end
	self.wants = size
	if self.finger then
		self.finger()
		self.finger = nil
	end
	if size then
		self.finger = Hud:Finger("tap", size, 1.2)
	end
end

function Inside:Hand(kind: string?, where: any)
	if kind then
		self.ghost:Show(kind, where)
	else
		self.ghost:Hide()
	end
end

-- She is thrown back to where the piece begins: in a bow, with whoever has caught her.
function Inside:Slip(n: number, back: number)
	local _, z = self:Me(n)
	local far = math.max(3, z - back)
	local air = 0.62
	self.ctx:Get("Mount"):Fling(140 * air / 2, 0, -far / air * 1.25)
end

local function mine(fact: any): boolean
	return fact.who == "u" .. Players.LocalPlayer.UserId
end

-- ─── The rooms ───────────────────────────────────────────────────────────────────────

local function lamp(parent: Instance, cframe: CFrame, range: number): any
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		"TrainLamp", true, false, false, false, false
	part.Transparency, part.Size, part.CFrame = 1, V(0.4, 0.4, 0.4), cframe
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows =
		Color3.fromRGB(255, 226, 168), range, 1.7, false
	light.Parent = part
	part.Parent = parent
	return part
end

function Inside:_room(n: number)
	local Kit, at = self.ctx.World.Kit, self:At(n)
	local room =
		{ still = {}, lamps = {}, door = nil, open = if self.now and self.now.room > n then 1 else 0 } :: any
	-- side, top, line: the plane it stands in, see _doll
	local function put(name: string, cframe: CFrame, plane: any?)
		local it = Kit:Put(name, cframe, { parent = self.folder, shadow = false })
		table.insert(room.still, { it = it, plane = plane or {} })
	end
	local over = n < Room.N and self.kinds[n] == "upside" -- this one hangs the wrong way round
	local flip = if over then CF(0, T, 0) * TURN(0, 0, math.pi) else CFrame.identity
	for half = 0, 1 do
		local z = 11.5 + half * 23
		for side = -1, 1, 2 do
			put(
				"train/in_wall",
				at * flip * CF(side * H, 0, z) * TURN(0, if side < 0 then 0 else math.pi, 0),
				{ side = if over then -side else side }
			)
		end
		put("train/in_floor", at * flip * CF(0, 0, z), { top = over })
		put("train/in_ceil", at * flip * CF(0, T, z), { top = not over })
		room.lamps[half + 1] = {
			it = Kit:Put("train/in_lamp", at, { parent = self.folder, shadow = false }),
			at = at * flip * CF(if half == 0 then -5.6 else 5.6, T, z), -- never before what one walks towards
			light = lamp(self.folder, at * CF(0, T - 5, z), 36),
		}
	end
	if n == 1 then
		put("train/in_gate", at, { line = Room.start(1) })
		put("train/in_door", at, { line = Room.start(1) })
	end
	if n < Room.N then
		put("train/in_gate", at * CF(0, 0, L), { line = Room.start(n + 1) })
		room.door = self:Thing("train/in_door")
	else
		put("train/in_gate", at * CF(0, 0, Room.ENGINE - 0.2), { line = WHOLE })
	end
	self.rooms[n] = room
	if n < Room.N then
		self.wagons[n] = (require :: any)(script.Parent.Wagons[WAGONS[self.kinds[n]]]).new(
			self,
			n,
			self.now.rooms["r" .. n]
		)
	else
		self.wagons[n] = (require :: any)(script.Parent.Wagons.Engine).new(self, n, self.now.engine)
	end
end

-- Is this one between the eye and her? me = how far ahead she is; both from the back of the train.
local function between(plane: any, eye: Vector3, me: number): boolean
	if plane.side then
		return eye.X * plane.side > H - 0.8
	elseif plane.line then
		return if me > plane.line then eye.Z < plane.line + 0.8 else eye.Z > plane.line - 0.8
	end
	return plane.top == true and eye.Y > T - 0.8
end

function Inside:_doll(me: number)
	local eye = self.base:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
	for n, room in self.rooms do
		for _, one in room.still do
			local parent = if between(one.plane, eye, me) then nil else self.folder
			if one.it.Parent ~= parent then
				one.it.Parent = parent
			end
		end
		room.away = n < Room.N and between({ line = Room.start(n + 1) }, eye, me)
	end
end

function Inside:_gone(n: number)
	local Kit, room = self.ctx.World.Kit, self.rooms[n]
	self.wagons[n]:Destroy()
	for _, one in room.still do
		one.it.Parent = self.folder
		Kit:Drop(one.it)
	end
	for _, one in room.lamps do
		Kit:Drop(one.it)
		one.light:Destroy()
	end
	if room.door then
		room.door:Destroy()
	end
	self.rooms[n], self.wagons[n] = nil, nil
end

function Inside:Step(dt: number, see: any, now: number)
	if not see or not see.inside then
		return
	end
	self.time += dt
	local time, open = self.time, see.inside.room
	if self.room and open > self.room then
		-- A door has given up: up it goes, moustache first.
		local at = self:At(open).Position + V(0, 4, 0)
		self:Say("bounce", at, 1.2)
		self:Say("bell", at, 1.3)
		self.ctx.Stage.Fx:Burst("stars", at, { size = 2.4 })
		self.ctx.Stage.Buzz("light")
	end
	self.now, self.room, self.open = see.inside, open, open
	local _, z = self:Me(1)
	local here = Room.at(z)
	for n = 1, Room.N do
		local want = n <= open and math.abs(n - here) <= 1
		if want and not self.rooms[n] then
			self:_room(n)
		elseif self.rooms[n] and not want then
			self:_gone(n)
		end
	end
	-- Outside everything runs, the nearer the faster; inside the lamps lean into it.
	for _, one in self.pass do
		one.z = (one.z - one.speed * dt) % one.gap
		one.it:PivotTo(self.base * CF(one.x, one.y, one.z - 30) * TURN(0, one.turn, 0))
	end
	self:_doll(z)
	local popped = see.phase == "popped"
	local shake = if popped then math.min(1, (now - see.since) / Config.POP.hold) else 0
	for n, room in self.rooms do
		for k, one in room.lamps do
			local swing = 0.13 * math.sin(time * 2.4 + k + n)
				+ 0.05 * math.sin(time * 5.1 + n)
				+ shake * 0.7 * math.sin(time * 23 + k)
			one.it:PivotTo(one.at * TURN(0, 0, swing))
			one.light.CFrame = one.at * TURN(0, 0, swing) * CF(0, -4.6, 0)
		end
		if room.door then
			local up = if open > n then 1 else 0
			room.open += (up - room.open) * math.min(1, dt * 7)
			local rattle = if room.open < 0.02 then 0.012 * math.sin(time * 31) else 0
			room.door:At(self:At(n + 1) * CF(0, room.open * (D + 1.2), 0) * TURN(0, math.pi, rattle))
			room.door:Show(room.open < 0.98 and not room.away)
		end
	end
	for n, wagon in self.wagons do
		wagon:Step(
			dt,
			if n < Room.N then see.inside.rooms["r" .. n] else see.inside.engine,
			now,
			n == here and not popped
		)
	end
	if popped and not self.swells then
		self.swells = true
		self:Say("wobble", nil, 0.6)
		self:Say("grow", nil, 0.7)
		self.ctx.Stage.Camera:Shake(0.7, self.base * V(0, 4, z))
	end
	if math.floor(time * 2.2) ~= self.clicked then
		self.clicked = math.floor(time * 2.2)
		self:Say("chuff", self.base * V(0, 2, z + 20), if self.clicked % 2 == 0 then 1 else 0.88, 0.35)
	end
	self.ghost:Step(dt)
end

function Inside:Fact(fact: any)
	local wagon = self.wagons[fact.room]
	if wagon and wagon.Fact then
		wagon:Fact(fact, mine(fact))
	end
end

function Inside:Destroy()
	for n in self.rooms do
		self:_gone(n)
	end
	self:Wants(nil)
	self.ghost:Hide()
	self.ghost.gui:Destroy()
	for n = 1, 5 do
		self.ctx:Get("Land"):Roof("train_" .. n, nil)
	end
	local Kit = self.ctx.World.Kit
	for _, one in self.pass do
		Kit:Drop(one.it)
	end
	for _, it in self.still do
		Kit:Drop(it)
	end
	self.ctx:Get("Mount"):World(nil)
	self.light:Release(0.4)
	if self.door then
		self.door()
	end
	self.folder:Destroy()
end

return Inside
