--[[
	Back, client: way 17. On others I see who sits on their back, my monster looks at it, and one tap points at it. Of my own I only see what
	gives it away: a shadow with ears that are not mine, and at water a mirror that shows both of us.

	Store     session.Odd.back, session.Odd.backs        Told   cling, fell, pointed (src/server/Back.luau)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Config = require(ReplicatedStorage.Systems.Odd.Config)

local BACK = Config.BACK
local V3, UP = Vector3.new, Vector3.yAxis
local SEEN = 260 -- studs
local LOOKS = 60 -- studs, and more for a large one: my monster cannot help looking
local PATIENT = 7 -- seconds at the mirror; then a finger shows what helps
local LEANS = -0.5 -- so far the puddle leans back
local ACTS = { "wave", "peek", "shake", "dance" }

local Back = {}
Back.__index = Back

function Back.new(shelf: any): any
	local self = setmetatable({
		shelf = shelf,
		sits = {}, -- [uid] = { guest, line, stuff, cling }: on others
		falls = {}, -- { guest, from, to, t, small }
		mine = false,
		time = 0,
		idle = 0,
		giggle = 6,
	}, Back) :: any
	local Store = shelf.ctx.Store
	Store:Watch("session.Odd.backs", function(now)
		self:_backs(now or {})
	end)
	Store:Watch("session.Odd.back", function(now)
		self:_back(now or false)
	end)
	return self
end

-- ─── On others ───────────────────────────────────────────────────────────────────────

function Back:_backs(now: any)
	for uid, sit in self.sits do
		local row = now[uid]
		if not row or row.line ~= sit.line or row.stuff ~= sit.stuff then
			self:_down(uid)
		end
	end
	for uid, row in now do
		if not self.sits[uid] then
			self.sits[uid] =
				{ line = row.line, stuff = row.stuff, user = tonumber(string.sub(uid, 2)), cling = 0 }
		end
	end
end

function Back:_down(uid: string)
	local sit = self.sits[uid]
	if sit.guest then
		sit.guest:Destroy()
	end
	self.sits[uid] = nil
	if self.offer and self.offer.uid == uid then
		self.offer.stop()
		self.offer = nil
	end
end

-- How high it is on a back of this height: one sees it from afar, and it never covers her.
local function high(tall: number): number
	return math.clamp(tall * 0.4, 1.1, 22)
end

-- Upright on her rump, as one stands on a cart.
local function rump(critter: any, time: number): CFrame
	local head, back = critter:Local("head").Position, critter:Local("back").Position
	local long = back - head
	local at = back + V3(long.X, 0, long.Z) * 0.42 - V3(0, 0.05 * critter.height, 0)
	return critter.place * CFrame.new(at) * CFrame.Angles(0, 0, 0.07 * math.sin(time * 2.1))
end

function Back:_sit(sit: any, critter: any, dt: number)
	if not sit.guest then
		sit.guest = self.shelf.Guest({ line = sit.line, stuff = sit.stuff, tall = high(critter.height) })
		sit.guest:Act(ACTS, 4.5)
		sit.tall = critter.height
	end
	if math.abs(sit.tall - critter.height) > 0.05 * sit.tall then
		sit.tall = critter.height
		sit.guest:Tall(high(critter.height), 0.15)
	end
	sit.cling = math.max(0, sit.cling - dt)
	local shiver = if sit.cling > 0 then 0.12 * math.sin(self.time * 44) * sit.cling else 0
	sit.guest:Place(rump(critter, self.time) * CFrame.Angles(0, shiver, 0))
	sit.guest:Step(dt)
end

function Back:_look(dt: number)
	local Mount, me = self.shelf.Mount(), self.shelf.Mount():Place().Position
	local mine = Mount:Body()
	local best, most = nil, math.huge
	for uid, sit in self.sits do
		local critter = Mount:Body(sit.user)
		local far = if critter and critter.place then (critter.place.Position - me).Magnitude else math.huge
		if far < SEEN + 2 * (if critter then critter.height else 0) then
			self:_sit(sit, critter, dt)
			if far - critter.height / 2 < most then
				best, most = uid, far - critter.height / 2
			end
		elseif sit.guest then
			sit.guest:Destroy()
			sit.guest = nil
		end
	end
	local half = if mine then mine.height / 2 else 0
	local near = best and most < BACK.point + half and not self.sits[best].pointed
	self:_offer(if near then best else nil)
	self.gaze = (self.gaze or 0) - dt
	if mine and self.gaze <= 0 then
		self.gaze = 2.5
		if best and most < LOOKS + half and self.sits[best].guest then
			mine:LookAt(self.sits[best].guest.critter)
			self.looked = true
		elseif self.looked then
			mine:LookAt(nil)
			self.looked = false
		end
	end
end

function Back:_offer(uid: string?)
	local Hud = self.shelf.Hud()
	if self.offer and self.offer.uid ~= uid then
		self.offer.stop()
		self.offer = nil
	end
	if not uid or self.offer or not Hud then
		return
	end
	local sit = self.sits[uid]
	self.offer = {
		uid = uid,
		stop = Hud:Offer("oddBack", {
			icon = "hand",
			at = function(): Vector3?
				local guest = sit.guest
				return guest and guest.place.Position
			end,
			up = 3,
			reach = BACK.point,
			order = 40, -- before the button of folk for a player (31): one tap, then that one is back; whoever asks (50) comes first
			fn = function()
				self:_point(sit)
			end,
		}),
	}
end

function Back:_point(sit: any)
	local ctx = self.shelf.ctx
	sit.pointed = true
	local mine = self.shelf.Mount():Body()
	if mine then
		mine:Do("wave")
	end
	task.spawn(function()
		if not ctx.Net:Request("Point", { user = sit.user }) then
			sit.pointed = nil
		end
	end)
end

-- ─── On me ───────────────────────────────────────────────────────────────────────────

function Back:_back(now: any)
	local before = self.mine
	self.mine = now
	if not now then
		self:_rest()
		return
	end
	if before and before.tries ~= now.tries then
		self.idle = 0
		self:_finger(nil)
	end
	local a, b = before and before.mirror or false, now.mirror
	if a and (not b or b.x ~= a.x or b.z ~= a.z) then
		self:_glass(false)
	end
	if b and not self.glass then
		self:_glass(b)
	end
end

function Back:_rest()
	self:_glass(false)
	self:_finger(nil)
	if self.ears then
		self.ears:Destroy()
		self.ears = nil
	end
end

function Back:_finger(size: number?)
	local Hud = self.shelf.Hud()
	if self.finger and self.finger.size ~= size then
		self.finger.stop()
		self.finger = nil
	end
	if size and not self.finger and Hud then
		self.finger = { size = size, stop = Hud:Finger("tap", size, 0) }
	end
end

function Back:_glass(row: any)
	local glass = self.glass
	if glass then
		if glass.looked then
			glass.looked:LookAt(nil)
		end
		glass.thing:Destroy()
		glass.me:Destroy()
		glass.guest:Destroy()
		self.glass = nil
	end
	local mine = self.shelf.Mount():Body()
	if not row or not mine then
		return
	end
	local shelf = self.shelf
	self.glass = {
		x = row.x,
		z = row.z,
		t = 0,
		thing = shelf.Thing("odd/mirror"),
		me = shelf.Guest({ line = mine.line, stuff = mine.stuff, coat = mine.coat, tall = 2 }),
		guest = shelf.Guest({ line = row.line, stuff = row.stuff, tall = 1 }),
	}
	self.glass.guest:Act({ "wave", "peek" }, 2.6)
end

-- The eye stands behind her: a puddle right before her would be hidden by her own back. So it rises beside her, to the left, where no
-- buttons are, or to the right if there is no water on the left. It stays while she only turns a little.
function Back:_beside(glass: any, mine: any, tall: number): Vector3
	local Land, right = self.shelf.Land(), workspace.CurrentCamera.CFrame.RightVector
	right = V3(right.X, 0, right.Z)
	right = if right.Magnitude > 0.1 then right.Unit else Vector3.xAxis
	local row, me = V3(glass.x, 0, glass.z), mine.place.Position
	local clear = 0.55 * tall + 0.4 * mine.height
	local spot = glass.spot
	if spot and math.abs((spot - me):Dot(right)) > 0.7 * clear and glass.tall == tall then
		return spot
	end
	local off = (row - me):Dot(right)
	local best = nil
	for _, side in { -1, 1 } do
		local at = row + right * (side * clear - off)
		if not best or Land:Floor(best.X, best.Z) > 0 and Land:Floor(at.X, at.Z) <= 0 then
			best = at
		end
	end
	glass.tall, glass.spot = tall, best
	return best
end

-- A puddle that lifts its far edge, so that she sees into it; as in all water, whoever is in it stands on his head.
function Back:_shows(glass: any, dt: number)
	local shelf = self.shelf
	local ctx, mine = shelf.ctx, shelf.Mount():Body()
	glass.t += dt
	local tall = math.clamp(mine.height * 1.2, 5, 70)
	local up = math.min(1, glass.t / 0.7)
	local eye = workspace.CurrentCamera.CFrame.Position
	local spot = self:_beside(glass, mine, tall)
	glass.at = if glass.at then glass.at:Lerp(spot, 1 - math.exp(-6 * dt)) else spot
	local at = V3(glass.at.X, math.max(0, shelf.Land():Floor(glass.at.X, glass.at.Z)), glass.at.Z)
	local way = V3(eye.X - at.X, 0, eye.Z - at.Z)
	local face = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
	local spring = 1 - (1 - up) ^ 3 * math.cos(up * 7)
	local frame = CFrame.lookAlong(at + UP * (0.04 * tall * math.sin(self.time * 1.7)), -face)
	local scale = tall / 2 * math.max(0.02, spring)
	local pool = frame
		* CFrame.Angles(LEANS + 0.03 * math.sin(self.time * 1.3), 0, 0.03 * math.sin(self.time))
	glass.thing:At(pool, scale)
	-- She looks out at herself, a little turned, her feet at the far edge; and on her back somebody waves.
	local small = tall * 0.58 * math.max(0.05, spring)
	local inside = pool
		* CFrame.new(0.05 * tall, 0.86 * tall * math.max(0.05, spring), 0.22 * tall)
		* CFrame.Angles(0, 0, math.pi)
		* CFrame.Angles(0, math.pi - 0.75, 0)
	if math.abs((glass.small or 0) - small) > 0.02 * tall then
		glass.small = small
		glass.me:Tall(small, 0)
		glass.guest:Tall(high(small) * 1.45, 0)
	end
	glass.me:Place(inside)
	glass.guest:Place(rump(glass.me.critter, self.time))
	glass.guest:Step(dt)
	if glass.t - dt <= 0 then
		ctx.Stage.Fx:Burst("splash", at, { size = 0.6 + tall * 0.06 })
		shelf.Sound("bubble", at, { pitch = 1.2 })
	elseif glass.t > 1 and not glass.said then
		glass.said = true
		-- Whoever has her back to the water sees where her monster looks.
		mine:LookAt(glass.me.critter)
		glass.looked = mine
		glass.me:Do("jump", { seconds = 0.4 })
		shelf.Sound("surprised", at)
	end
	self.idle += dt
	if self.idle > PATIENT then
		-- Large first, then away under it.
		local size = shelf.Mount():Size()
		self:_finger(if size >= BACK.drop then 0 else BACK.drop)
	end
end

local function sun(): Vector3
	local ok, way = pcall(function()
		return (Lighting :: any):GetSunDirection()
	end)
	return if ok and typeof(way) == "Vector3" and way.Y > 0.12 then way else V3(-0.62, 0.66, 0.42).Unit
end

-- Two ears more than she has, at the top of her shadow. They wiggle when she stands.
function Back:_shade(mine: any)
	if not self.ears then
		self.ears = self.shelf.Thing("odd/ears")
	end
	local ray = sun()
	local top = rump(mine, 0).Position + UP * high(mine.height) * 0.75
	local ground = mine.place.Position.Y
	local far = math.min((top.Y - ground) / ray.Y, mine.height * 2.4)
	local x, z = top.X - ray.X * far, top.Z - ray.Z * far
	local Land = self.shelf.Land()
	local y = Land:Floor(x, z)
	local wide = high(mine.height) * 1.5 -- larger than any ears she could have
	local way = V3(-ray.X, 0, -ray.Z).Unit
	local side = way:Cross(UP)
	local rise = Land:Floor(x + way.X * wide, z + way.Z * wide)
		- Land:Floor(x - way.X * wide, z - way.Z * wide)
	local tilt = Land:Floor(x + side.X * wide, z + side.Z * wide)
		- Land:Floor(x - side.X * wide, z - side.Z * wide)
	local on = math.abs(rise) < 2 * wide
		and math.abs(tilt) < 2 * wide
		and y > -0.5
		and mine.place.Position.Y - y < 3
	self.ears:Show(on)
	if on then
		local along = (way * 2 * wide + UP * rise).Unit
		local across = (side * 2 * wide + UP * tilt).Unit
		local normal = across:Cross(along).Unit
		local wiggle = 1 + 0.2 * math.sin(self.time * 9) * math.max(0, math.sin(self.time * 0.9))
		self.ears:At(
			CFrame.fromMatrix(
				V3(x, y, z) + normal * (0.1 + wide * 0.05),
				normal:Cross(along).Unit,
				normal,
				along
			),
			wide,
			V3(1, 1, wiggle)
		)
	end
end

function Back:_me(dt: number)
	local mine = self.shelf.Mount():Body()
	if not mine or not mine.place then
		return
	end
	self:_shade(mine)
	if self.glass then
		self:_shows(self.glass, dt)
	end
	self.giggle -= dt
	if self.giggle <= 0 then
		self.giggle = 16
		self.shelf.Sound("giggle", mine.place.Position + UP * mine.height, { pitch = 1.7, volume = 0.35 })
	end
end

-- ─── It falls ────────────────────────────────────────────────────────────────────────

function Back:Told(news: any)
	local shelf = self.shelf
	local Mount, ctx = shelf.Mount(), shelf.ctx
	local critter = Mount:Body(news.user)
	if not critter or not critter.place then
		return
	end
	local at = critter.place.Position + UP * critter.height
	if news.what == "cling" then
		local sit = self.sits["u" .. news.user]
		if sit then
			sit.cling = 1.2
		end
		shelf.Sound("squeak", at, { pitch = 1.3 })
	elseif news.what == "pointed" then
		ctx.Stage.Fx:Burst("stars", at, { size = 0.8 })
		shelf.Sound("asks", at, { pitch = 1.4 })
		critter:Do("shake")
	elseif news.what == "fell" then
		local Big = require(ReplicatedStorage.Content.Big)
		local was = Big.SIZES[news.was + 1].studs
		local look = critter.place.LookVector
		local feet = critter.place.Position
		local tall = high(was)
		local lands = feet + V3(look.X, 0, look.Z) * (3.5 + tall * 0.5)
		local Land = shelf.Land()
		local guest = shelf.Guest({ line = news.line, stuff = news.stuff, tall = tall, own = true })
		guest:Do("fly")
		shelf.Sound("whoosh", feet + UP * was, { pitch = 1.3 })
		table.insert(self.falls, {
			guest = guest,
			t = 0,
			tall = tall,
			from = feet - V3(look.X, 0, look.Z) * was * 0.35 + UP * was * 0.8,
			to = V3(lands.X, Land:Floor(lands.X, lands.Z), lands.Z),
			look = V3(look.X, 0, look.Z).Unit,
		})
	end
end

local HANGS, DROPS = 0.75, 0.55

function Back:_fall(fall: any, dt: number): boolean
	local shelf = self.shelf
	local before = fall.t
	fall.t += dt
	local t = fall.t
	local face = CFrame.lookAlong(Vector3.zero, -fall.look)
	if t < HANGS then
		-- Nobody is under it any more. It has not noticed yet; then it has.
		local paddles = 0.28 * math.sin(t * 30) * (t / HANGS)
		fall.guest:Place(
			CFrame.new(fall.from + UP * 0.25 * math.sin(t * 9)) * face * CFrame.Angles(0, 0, paddles)
		)
	elseif t < HANGS + DROPS then
		local u = (t - HANGS) / DROPS
		local at = fall.from:Lerp(fall.to, u)
		at = V3(at.X, fall.from.Y + (fall.to.Y - fall.from.Y) * u * u, at.Z)
		fall.guest:Place(CFrame.new(at) * face * CFrame.Angles(-u * 2 * math.pi, 0, 0))
	else
		if before < HANGS + DROPS then
			fall.guest.critter:Squash(0.8)
			fall.guest:Do("roll", { seconds = 1 })
			shelf.ctx.Stage.Fx:Burst("land", fall.to, { size = 0.6 + fall.tall * 0.12 })
			shelf.Sound("bounce", fall.to, { pitch = 1.3 })
			shelf.Sound("giggle", fall.to, { pitch = 1.5 })
		end
		fall.guest:Place(CFrame.new(fall.to) * face)
	end
	return t < BACK.falls + 0.15
end

function Back:Step(dt: number)
	self.time += dt
	if next(self.sits) or self.looked then
		self:_look(dt)
	end
	if self.mine then
		self:_me(dt)
	end
	for n = #self.falls, 1, -1 do
		if not self:_fall(self.falls[n], dt) then
			self.falls[n].guest:Destroy()
			table.remove(self.falls, n)
		end
	end
end

function Back:Destroy()
	for uid in table.clone(self.sits) do
		self:_down(uid)
	end
	for _, fall in self.falls do
		fall.guest:Destroy()
	end
	table.clear(self.falls)
	self.mine = false
	self:_rest()
end

return Back
