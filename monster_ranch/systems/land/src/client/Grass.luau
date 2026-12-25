--!native
--!optimize 2
--[[
	Grass: the tufts around whoever looks, only on this machine. A square of cells follows the eye; a tuft that falls out behind
	is set down again in front. Which cell has one, and which, is a pure function of the place, so a meadow looks the same when
	one comes back. How coarse the cells are depends on how high the eye is over the ground: small ones stand in a forest.

		Grass.new(ctx) -> grass      grass:Step(eye, dt?, her?)      grass:Count() -> tufts that stand      grass:Destroy()
		grass:Again(x, z, r)         something was built there, or taken away (Roof)
		grass:Round(id, { x, z, r } | nil)     what stands inside bows outward and lies flat until nil: a ring for a fight. Said again with a
		                             larger r more of it bows. Whoever is set down in it later lies already.
	her = what must be seen: whatever stands between the eye and her makes way, to the side it stands on, and comes back behind her. The camera
	cannot walk round a blade of grass, and nine tenths of a kitten's picture was two of them (24 Dec 2026). And what is nearer to the lens
	than she is lies down when it is high: the jungle stands around her and behind her, never before the picture.
	For a kitten a mushroom is a tree: what stands close to her or to the lens is changed for the round one of Kit/near (CLOSE).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)
local Spots = require(ReplicatedStorage.Systems.Land.Spots)
local Roof = require(script.Parent.Roof)
local Cover = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Cover)

local floor, noise, max, min, abs = math.floor, math.noise, math.max, math.min, math.abs

-- up to this height of the eye over the ground: cell in studs, cells from side to side by Prefs.Quality, scale
local STEPS = {
	{ up = 7, cell = 4.6, many = { 12, 20, 26 }, low = 1.1, high = 2.3 },
	{ up = 34, cell = 7.5, many = { 14, 28, 38 }, low = 0.7, high = 1.5 },
	{ up = 1e9, cell = 24, many = { 0, 18, 26 }, low = 1.4, high = 2.6 },
}
local TALL = Vector3.new(335, 0, 330) -- Tall Grass (design/wild/lands/toon.md)
-- What lies between the blades for a kitten: { recipe, share of the cells, scale }.
local TINY: { [string]: { any } } = {
	toon = {
		{ "toon/tiny_clover", 0.09, 1.1 },
		{ "toon/tiny_shroom", 0.045, 1.2 },
		{ "toon/tiny_dew", 0.05, 1 },
		{ "toon/tiny_lady", 0.018, 0.9 },
		{ "toon/tiny_crumb", 0.014, 1 },
		{ "toon/tiny_luck", 0.001, 1.1 },
	},
	jelly = {
		{ "jelly/tiny_sprinkle", 0.13, 1.5 },
		{ "jelly/decor_gum", 0.05, 1.4 },
		{ "jelly/star", 0.012, 0.5 },
		{ "jelly/cherry", 0.03, 0.25 },
	},
	clay = { { "clay/clod", 0.08, 0.4 }, { "clay/star", 0.01, 0.4 } },
	plush = { { "plush/decor_pin", 0.05, 1.2 }, { "plush/yarn", 0.03, 0.35 }, { "plush/star", 0.01, 0.5 } },
	foil = { { "foil/star", 0.04, 0.6 } },
	painted = { { "painted/decor_dab", 0.05, 0.8 }, { "painted/star", 0.012, 0.4 } },
	film = { { "film/flower", 0.04, 0.4 }, { "film/star", 0.01, 0.4 } },
	fluff = {
		{ "fluff/feather", 0.06, 0.6 },
		{ "fluff/decor_mallow", 0.03, 0.9 },
		{ "fluff/star", 0.01, 0.5 },
	},
	moon = { { "moon/rock", 0.05, 0.25 }, { "moon/star", 0.02, 0.5 } },
}
local SOFT = { "clover", "luck", "flower", "feather" }
local HARD: { [string]: boolean } = {} -- the others of these
for _, list in TINY do
	for _, one in list do
		local soft = false
		for _, word in SOFT do
			soft = soft or string.find(one[1], word, 1, true) ~= nil
		end
		HARD[one[1]] = not soft
	end
end
local PUT = 0.0008 -- seconds a frame
-- Kit/near, and studs from the eye or from her at which it takes the place of the simple one, by Prefs.Quality; one in each look.
local CLOSE = {
	["toon/tiny_shroom"] = "toon/near_shroom",
	["toon/tiny_clover"] = "toon/near_clover",
	["toon/tiny_luck"] = "toon/near_luck",
	["toon/tuft_bud"] = "toon/near_bud",
	["toon/tuft_pink"] = "toon/near_pink",
	["toon/tuft_sun"] = "toon/near_sun",
	["toon/tuft_lilac"] = "toon/near_lilac",
	["toon/tuft_clover"] = "toon/near_cushion",
}
local ROUND = { 7, 12, 17 }
local MOST = { 5, 12, 20 } -- so many of them: in a field of blossoms there is one at every step
local LOOKS = 0.1 -- seconds
local SLACK = 1.25
local MOWN = 6 -- studs beside a road and around a mouse hole in which nothing is higher than a kitten sees over
local OVER = 4 -- so high it may be there
local HIGH = { tuft_tall = 7.4, blades = 12 } -- how tall a tuft is at scale 1; the others:
local TUFT = 3.6
local WIDE = { blades = 4.4, tuft_clover = 2.3 } -- from its foot to its side, at scale 1; the others:
local SLIM = 1.4
local LANE = 1.7 -- studs that stay free on either side of the line from the eye to her
local LEAN = math.rad(38) -- how far a tuft bends that stood right in it
local DOWN = 0.9 -- how flat a tuft lies that is high and close before the lens
local LENS = 4 -- studs around the lens where nothing stands up
local BEND = 0.09 -- seconds to two thirds of the way
local FARTHEST = 60 -- studs between eye and her; further away nobody looks for her
local BESIDE = 14 -- studs beside a road with half as many tufts: a way has to look like a way from far
-- A round of grass that lies: seconds until the wave is at its edge, and for one tuft to fall; to rise again; studs it may still be high.
local WAVE, FALL, RISE, FLAT = 0.2, 0.16, 0.6, 0.8
local HOME = 54 -- studs around a site where nothing of this grows

local Grass = {}
Grass.__index = Grass

function Grass.new(ctx: any)
	return setmetatable({
		_ctx = ctx,
		_kit = ctx.World.Kit,
		_slots = {},
		_step = 0,
		_todo = {},
		_count = 0,
		_bent = {},
		_old = {},
		_rounds = {}, -- [id] = { x, z, r }
		_falls = {}, -- [slot] = true: it is on its way down or up
		_near = {}, -- [slot] = true: the round one stands there
		_looked = 0,
		_time = 0,
	}, Grass)
end

-- What stood here goes, but not all in one frame: up to 1,400 tufts are a jerk, and a bald lawn is none either. See _tidy.
local function clear(self: any)
	for _, slot in self._slots do
		if slot.thing then
			table.insert(self._old, slot.thing)
		end
	end
	table.clear(self._slots)
	table.clear(self._todo)
	table.clear(self._bent)
	table.clear(self._falls)
	table.clear(self._near)
	self._count = 0
end

-- How a tuft lies that has fallen away from x, z: share 0 = it stands, 1 = it is down.
function Grass.fallen(at: CFrame, x: number, z: number, half: number, tall: number, share: number): CFrame
	local p = at.Position
	local dx, dz = p.X - x, p.Z - z
	local far = math.sqrt(dx * dx + dz * dz)
	if far < 0.05 then
		dx, dz, far = 1, 0, 1
	end
	dx, dz = dx / far, dz / far
	-- along the ground there, its top a little over it
	local drop = Ground.Height(p.X + dx * tall, p.Z + dz * tall) - p.Y
	local lean = math.pi / 2 - math.atan2(drop, tall) - math.rad(9)
	-- a bush on its side is as thick as it was wide: it goes into the ground until only its upper blades are left
	local sink = max(0, tall * math.cos(lean) + half * math.sin(lean) - max(0, drop) - FLAT)
	return CFrame.new(p.X, p.Y - sink * share, p.Z)
		* CFrame.fromAxisAngle(Vector3.new(dz, 0, -dx), lean * share)
		* at.Rotation
end

-- In a round that lies: what is a plant falls over; a mushroom, a stone or a star would lie there like a plate, so it goes into the ground.
function Grass.laid(slot: any, x: number, z: number, share: number): CFrame
	if slot.hard then
		return slot.at - Vector3.new(0, (slot.tall + slot.half) * share, 0)
	end
	return Grass.fallen(slot.at, x, z, slot.half, slot.tall, share)
end

function Grass:_inside(slot: any): any
	local p = slot.at.Position
	for _, round in self._rounds do
		if (p.X - round.x) ^ 2 + (p.Z - round.z) ^ 2 < round.r * round.r then
			return round
		end
	end
	return nil
end

function Grass:Round(id: string, round: any)
	local was = self._rounds[id]
	self._rounds[id] = round and table.clone(round) or nil
	if not was and not round then
		return
	end
	for _, slot in self._slots do
		if not slot.thing or slot.waits then
			continue
		end
		local now = self:_inside(slot)
		if now and not slot.lies then
			local p = slot.at.Position
			local far = math.sqrt((p.X - now.x) ^ 2 + (p.Z - now.z) ^ 2)
			slot.lies, slot.low = { x = now.x, z = now.z }, slot.low or 0
			slot.waves = self._time + WAVE * far / now.r
			slot.up = nil
			self._bent[slot], self._falls[slot] = nil, true
		elseif slot.lies and not now then
			slot.up = slot.lies
			slot.lies = nil
			slot.waves = self._time + 0.3 * ((slot.gx * 7 + slot.gz * 13) % 5) / 5 -- not all at once, as grass does
			self._falls[slot] = true
		end
	end
end

function Grass:_fall(dt: number)
	for slot in self._falls do
		if self._time < slot.waves then
			continue
		end
		local from = slot.lies or slot.up
		slot.low = if slot.lies then min(1, slot.low + dt / FALL) else max(0, slot.low - dt / RISE)
		local u = slot.low
		-- down like a mown one, faster and faster; up with a swing over its place
		local share = if slot.lies
			then u * u
			else u * u * (3 - 2 * u) - 0.16 * math.sin(math.pi * u) * (1 - u)
		slot.thing:PivotTo(Grass.laid(slot, from.x, from.z, share))
		if slot.lies and u >= 1 or slot.up and u <= 0 then
			self._falls[slot] = nil
			slot.up = nil
			if u <= 0 then
				slot.thing:PivotTo(slot.at)
			end
		end
	end
end

-- At the door of a mouse?
local function beside(id: string, x: number, z: number): boolean
	for _, hole in Spots.of(id, "hole") do
		if (hole.x - x) ^ 2 + (hole.z - z) ^ 2 < (hole.r + MOWN) ^ 2 then
			return true
		end
	end
	return false
end

-- Is it one of the places where all of it stays short?
local function short(id: string, x: number, z: number): boolean
	for _, one in Config.SHORT[id] or {} do
		local land = Lands.ById[id]
		if abs(x - land.x - one[1]) < one[3] and abs(z - land.z - one[2]) < one[4] then
			return true
		end
	end
	return false
end

-- What grows in this cell? Recipe and place, or nil.
local function grown(gx: number, gz: number, step: any): (string?, CFrame?, number?)
	local n = Rng.seed("tuft", gx, gz, step.cell)
	local a, b, c, d = n % 997 / 997, n // 997 % 991 / 991, n // 13 % 983 / 983, n // 89 % 977 / 977
	local x, z = (gx + 0.15 + 0.7 * a) * step.cell, (gz + 0.15 + 0.7 * b) * step.cell
	local bloom = Ground.Bloom(x, z)
	local tiny: any = nil
	if step.cell < 5 then
		local at = (a * 31 + b * 17) % 1
		for _, row in TINY[Ground.At(x, z)] do
			at -= row[2]
			if at < 0 then
				tiny = row
				break
			end
		end
	end
	-- in tufts and glades, not as if somebody had sown them; close together where it blooms
	if
		not tiny
		and c
			> (if bloom then 1.1 else 0.42) + 1.1 * noise(x / 37, z / 37, 3.1) + 0.5 * noise(
				x / 11,
				z / 11,
				7.7
			) + (if step.cell < 5 then 0.25 else 0)
	then
		return nil
	end
	local id = Ground.At(x, z)
	if id == "plush" and not tiny and not bloom and d < 0.4 then -- a carpet with room to walk in it
		return nil
	end
	local look = Palette.Of[id]
	local h, road, edge = Ground.Fine(x, z)
	if
		road > 0
		or h < 1.5
		or Ground.Patch(x, z)
		or Ground.Top(x, z)
		or (id == "toon" and Dog.lying(x, z))
		or Roof.floor(x, z)
	then
		return nil
	end
	local slot = Ground.Look(x, z, h, Ground.Slope(x, z), road)
	if slot == look.road or slot == look.cliff or slot == Palette.SEAM or slot == Palette.BED then
		return nil
	end
	local tone = Palette.Tuft[id]
	if tone and edge < BESIDE and n // 7 % 2 == 0 then
		return nil
	end
	if id == "toon" then
		for _, site in Lands.SITES do
			if (site.x - x) ^ 2 + (site.z - z) ^ 2 < HOME * HOME then
				return nil
			end
		end
	end
	local low = short(id, x, z)
	if tiny then
		if low then
			return nil
		end
		return tiny[1], CFrame.new(x, h, z) * CFrame.Angles(0, a * 6.28, 0), tiny[3] * (0.75 + 0.5 * d)
	end
	local name = id .. "/" .. (tone and tone[slot] or "tuft")
	local mown = step.cell < 5 and (edge < MOWN or beside(id, x, z))
	if id == "toon" and step.cell < 5 and not mown and (x - TALL.X) ^ 2 + (z - TALL.Z) ^ 2 < 82 * 82 then -- the jungle, only for a kitten
		return "toon/blades", CFrame.new(x, h, z) * CFrame.Angles(0, a * 6.28, 0), 0.75 + 0.5 * d
	end
	local blossoms = bloom and Ground.Field(x, z) > 0
	if blossoms and d < 0.86 then
		name = id .. "/blossom_tuft"
		if step.cell > 20 then -- from a hill's back: whole cushions of them
			return name, CFrame.new(x, h, z) * CFrame.Angles(0, a * 6.28, 0), 2.6 + 1.6 * d
		end
	elseif id == "toon" then
		if Ground.Paw(x, z) then -- pressed flat
			return nil
		end
		local flower = bloom and slot == bloom and Palette.Flower[bloom]
		if flower and d < 0.93 then
			name = "toon/tuft_" .. flower
		elseif slot == look.clover and d < 0.7 then
			name = "toon/tuft_clover"
		elseif d < 0.1 then
			name = "toon/tuft_bud"
		elseif d > (if slot == look.patch then 0.75 else 0.92) then
			name = if low then name else "toon/tuft_tall"
		end
	end
	if id == "jelly" and not blossoms and a > 0.94 then -- somebody has rolled this one in sugar
		name = "jelly/tuft_sugar"
	end
	if id == "plush" and not blossoms then
		d = 0.45 + 0.55 * d -- knots of one size, more or less
	end
	local scale = step.low + (step.high - step.low) * d * d
	if (id == "jelly" or id == "plush") and not blossoms then
		scale *= if id == "plush" then 0.56 else 0.72 -- a gumdrop and a knot of wool fill what a blade of grass only crosses
	end
	if mown or low then
		scale =
			math.min(scale, (if low then Config.LOW else OVER) / (HIGH[string.match(name, "/(.+)$")] or TUFT))
	end
	-- The knots of the quilt lie in rows, which wind slowly over the hills; everything else looks where it likes.
	local turn = if id == "plush" and not blossoms
		then 2.4 * noise(x / 90, z / 90, 5.3) + 0.25 * (a - 0.5)
		else a * 6.28
	return name, CFrame.new(x, Ground.Height(x, z), z) * CFrame.Angles(0, turn, 0), scale
end

local function place(self: any, slot: any, step: any)
	local name, at, scale = grown(slot.gx, slot.gz, step)
	if slot.thing and (not name or slot.name ~= name) then
		self._kit:Drop(slot.thing)
		slot.thing = nil
		self._count -= 1
	end
	slot.at, slot.push, slot.down = at, 0, 0
	slot.lies, slot.up, slot.low = nil, nil, 0
	self._bent[slot], self._falls[slot], self._near[slot] = nil, nil, nil
	slot.plain, slot.scale = name, scale
	if name then
		local kind = string.match(name, "/(.+)$")
		slot.half, slot.tall = (WIDE[kind] or SLIM) * scale, (HIGH[kind] or TUFT) * scale
		slot.hard = HARD[name] == true
		if slot.thing then
			slot.thing:PivotTo(at)
		else
			slot.thing = self._kit:Put(name, at, { scale = scale, shadow = false })
			slot.name = name
			self._count += 1
		end
		local round = next(self._rounds) and self:_inside(slot)
		if round then -- it lies already
			slot.lies, slot.low = { x = round.x, z = round.z }, 1
			slot.thing:PivotTo(Grass.laid(slot, round.x, round.z, 1))
		end
	end
end

-- How far a tuft has to go aside, and to which side of the line (1 | -1).
function Grass.aside(eye: Vector3, her: Vector3, foot: Vector3, half: number, tall: number): (number, number)
	local dx, dz = her.X - eye.X, her.Z - eye.Z
	local long = math.sqrt(dx * dx + dz * dz)
	if long < 0.5 or long > FARTHEST then
		return 0, 1
	end
	local wx, wz = dx / long, dz / long
	local fx, fz = foot.X - eye.X, foot.Z - eye.Z
	local along = fx * wx + fz * wz
	local across = fz * wx - fx * wz
	local side = if across < 0 then -1 else 1
	-- behind the lens and in front of her it goes back to its place, not all at once
	local share = math.min(1, (along + half + 1.5) / 1.5, (long + 1.5 - along) / 1.5)
	if share <= 0 then
		return 0, side
	end
	local line = eye.Y + (her.Y - eye.Y) * math.clamp(along / long, 0, 1)
	if foot.Y + tall < line - 0.9 then -- one sees over it
		return 0, side
	end
	return math.max(0, LANE + half - math.abs(across)) * share, side
end

-- How far a tuft lies down because it would fill the picture: 0 = it stands. Only what is nearer to the lens than she is, inside the picture
-- and higher than one looks over it.
function Grass.down(eye: Vector3, her: Vector3, foot: Vector3, half: number, tall: number): number
	local dx, dz = her.X - eye.X, her.Z - eye.Z
	local long = math.sqrt(dx * dx + dz * dz)
	if long < 0.5 or long > FARTHEST then
		return 0
	end
	local fx, fz = foot.X - eye.X, foot.Z - eye.Z
	local along = (fx * dx + fz * dz) / long
	local across = math.abs(fz * dx - fx * dz) / long
	if along < -half or along > long * 0.95 then
		return 0
	end
	local ahead = max(along, 0)
	local over = foot.Y + tall - (eye.Y - 0.3 * ahead) -- so much of it is higher than the lower third of the picture
	local out = across - half - 1.3 * ahead -- so far beside the picture
	-- right at the lens a blade is a black bar down the whole picture, even at its edge
	local lens = math.clamp((LENS + half - math.sqrt(fx * fx + fz * fz)) / 1.5, 0, 1)
	return DOWN
		* math.clamp(over / 1.2, 0, 1)
		* math.max(
			lens,
			math.clamp(1 - out / 1.5, 0, 1) * math.clamp((0.95 * long - along) / (0.25 * long), 0, 1)
		)
end

function Grass:_part(eye: Vector3, her: Vector3?, dt: number)
	local bent = self._bent
	local many, step = self._many, STEPS[self._step]
	if her and many > 0 and self._step < 3 then
		-- As wide as the picture is where she stands.
		local far = math.sqrt((her.X - eye.X) ^ 2 + (her.Z - eye.Z) ^ 2)
		local reach = LANE + 4.4 * 1.3 + min(far, 14)
		local x0, x1 = math.min(eye.X, her.X) - reach, math.max(eye.X, her.X) + reach
		local z0, z1 = math.min(eye.Z, her.Z) - reach, math.max(eye.Z, her.Z) + reach
		if x1 - x0 < FARTHEST + 2 * reach and z1 - z0 < FARTHEST + 2 * reach then
			for gx = floor(x0 / step.cell), floor(x1 / step.cell) do
				for gz = floor(z0 / step.cell), floor(z1 / step.cell) do
					local slot = self._slots[gx % many * many + gz % many]
					if
						slot
						and slot.thing
						and slot.gx == gx
						and slot.gz == gz
						and not bent[slot]
						and not slot.lies
						and not slot.up
					then
						local foot = slot.at.Position
						if
							Grass.aside(eye, her, foot, slot.half, slot.tall) > 0
							or Grass.down(eye, her, foot, slot.half, slot.tall) > 0
						then
							bent[slot] = true
							slot.side = nil
						end
					end
				end
			end
		end
	end
	local k = 1 - math.exp(-dt / BEND)
	for slot in bent do
		local wish, side, down = 0, slot.side or 1, 0
		if her then
			wish, side = Grass.aside(eye, her, slot.at.Position, slot.half, slot.tall)
			down = Grass.down(eye, her, slot.at.Position, slot.half, slot.tall)
		end
		if slot.side == nil or slot.push < 0.05 then
			slot.side = side
		elseif slot.side ~= side and wish > 0 then
			wish, down = 0, 0 -- the line has gone over it: first back, then to the other side
		end
		slot.push += (wish - slot.push) * k
		slot.down += (down - slot.down) * k
		if wish == 0 and down == 0 and slot.push < 0.03 and slot.down < 0.02 then
			slot.push, slot.down = 0, 0
			bent[slot] = nil
			slot.thing:PivotTo(slot.at)
		elseif her then
			local wx, wz = her.X - eye.X, her.Z - eye.Z
			local long = math.max(0.5, math.sqrt(wx * wx + wz * wz))
			local way = Vector3.new(-wz / long, 0, wx / long) * slot.side
			local foot = slot.at.Position + way * slot.push
			if slot.down > LEAN / (math.pi / 2) then -- more than it bends anyway: it lies, away from the line
				local at = CFrame.new(foot) * slot.at.Rotation
				slot.thing:PivotTo(
					Grass.fallen(at, foot.X - way.X, foot.Z - way.Z, slot.half, slot.tall, slot.down)
				)
			else
				local lean = max(LEAN * math.min(1, slot.push / (LANE + slot.half)), slot.down * math.pi / 2)
				slot.thing:PivotTo(
					CFrame.new(foot - Vector3.new(0, 0.7 * slot.half * math.sin(lean), 0))
						* CFrame.fromAxisAngle(Vector3.new(way.Z, 0, -way.X), lean)
						* slot.at.Rotation
				)
			end
		end
	end
end

-- The one takes the place of the other as it stands just now: bent, lying, or straight.
function Grass:_change(slot: any, name: string)
	local at = slot.thing:GetPivot()
	self._kit:Drop(slot.thing)
	slot.thing = self._kit:Put(name, at, { scale = slot.scale, shadow = false })
	slot.name = name
	self._near[slot] = if name ~= slot.plain then true else nil
end

function Grass:_round(eye: Vector3, her: Vector3?)
	local near, many, step = self._near, self._many, STEPS[self._step]
	local reach = if self._step == 1 then ROUND[self._ctx.Prefs.Quality()] or ROUND[2] else 0
	local function far(slot: any): number
		local p = slot.at.Position
		local d = (p.X - eye.X) ^ 2 + (p.Z - eye.Z) ^ 2
		return math.sqrt(if her then min(d, (p.X - her.X) ^ 2 + (p.Z - her.Z) ^ 2) else d)
	end
	for slot in near do
		if far(slot) > reach * SLACK then
			self:_change(slot, slot.plain)
			break
		end
	end
	if reach == 0 or many == 0 then
		return
	end
	local count, last, most = 0, nil, 0 -- how many there are, and the farthest of them
	for slot in near do
		count += 1
		local d = far(slot)
		if d > most then
			last, most = slot, d
		end
	end
	local best, least = nil, reach
	local mid = if her then her else eye
	for gx = floor((min(eye.X, mid.X) - reach) / step.cell), floor((max(eye.X, mid.X) + reach) / step.cell) do
		for gz = floor((min(eye.Z, mid.Z) - reach) / step.cell), floor((max(eye.Z, mid.Z) + reach) / step.cell) do
			local slot = self._slots[gx % many * many + gz % many]
			if
				slot
				and slot.thing
				and slot.gx == gx
				and slot.gz == gz
				and not near[slot]
				and CLOSE[slot.plain]
			then
				local d = far(slot)
				if d < least then
					best, least = slot, d
				end
			end
		end
	end
	if best and count >= (MOST[self._ctx.Prefs.Quality()] or MOST[2]) then
		if least * SLACK > most then
			return
		end
		self:_change(last, last.plain)
	end
	if best and self._kit:Expect(CLOSE[best.plain], 5) then -- until it is baked the simple one stays
		self:_change(best, CLOSE[best.plain])
	end
end

-- The old lawn stays until most of the new one stands, then it goes within a third of a second.
function Grass:_tidy()
	local old = self._old
	if #old > 0 and #self._todo <= 0.35 * self._many * self._many then
		self._away = self._away or max(6, math.ceil(#old / 20))
		for _ = 1, min(#old, self._away) do
			self._kit:Drop(table.remove(old))
		end
	elseif #old == 0 then
		self._away = nil
	end
end

function Grass:Step(eye: Vector3, dt: number?, her: Vector3?)
	local up = eye.Y - Ground.Height(eye.X, eye.Z)
	local index = self._step
	-- a little slack, or a camera at the border would change it all the time
	if index == 0 or up > STEPS[index].up * 1.25 or (index > 1 and up < STEPS[index - 1].up * 0.8) then
		index = 1
		while up > STEPS[index].up do
			index += 1
		end
	end
	local step = STEPS[index]
	local many = step.many[self._ctx.Prefs.Quality()] or step.many[2]
	if index ~= self._step or many ~= self._many then
		clear(self)
		self._step, self._many, self._sort = index, many, true
		self._bx = nil
	end
	local bx, bz = floor(eye.X / step.cell) - many // 2, floor(eye.Z / step.cell) - many // 2
	local todo = self._todo
	if bx ~= self._bx or bz ~= self._bz then
		self._bx, self._bz = bx, bz
		for i = 0, many - 1 do
			for j = 0, many - 1 do
				local key = i * many + j
				local gx, gz = bx + (i - bx) % many, bz + (j - bz) % many
				local slot = self._slots[key]
				if not slot then
					slot = {}
					self._slots[key] = slot
				end
				if slot.gx ~= gx or slot.gz ~= gz then
					slot.gx, slot.gz = gx, gz
					if not slot.waits then
						slot.waits = true
						table.insert(todo, slot)
					end
				end
			end
		end
	end
	if self._sort then -- what lies at her feet comes first; the last one is taken
		self._sort = nil
		local ex, ez = eye.X / step.cell - 0.5, eye.Z / step.cell - 0.5
		for _, slot in todo do
			slot.far = (slot.gx - ex) ^ 2 + (slot.gz - ez) ^ 2
		end
		table.sort(todo, function(a, b)
			return a.far > b.far
		end)
	end
	local more = Cover.Work(PUT)
	while #todo > 0 and more() do
		local slot = table.remove(todo) :: any
		slot.waits = nil
		place(self, slot, step)
	end
	self._time += dt or 1
	self:_fall(dt or 1)
	self:_part(eye, her, dt or 1)
	if self._time - self._looked >= LOOKS then
		self._looked = self._time
		self:_round(eye, her)
	end
	self:_tidy()
end

function Grass:Again(x: number, z: number, r: number)
	local step = STEPS[self._step]
	for _, slot in self._slots do
		if
			not slot.waits
			and ((slot.gx + 0.5) * step.cell - x) ^ 2 + ((slot.gz + 0.5) * step.cell - z) ^ 2 < (r + step.cell) ^ 2
		then
			slot.waits = true
			table.insert(self._todo, slot)
		end
	end
end

function Grass:Count(): number
	return self._count
end

function Grass:Destroy()
	clear(self)
	for _, thing in self._old do
		self._kit:Drop(thing)
	end
	table.clear(self._old)
end

return Grass
