--[[
	Ways: what one Hill does on its way and no other does. A row says it (`ways`), the rules know nothing of it: all of this is a picture of
	`leg` and `mood`, the same for everybody.

	  house = "hop"       from one end of a leg to the other in jumps; her shadow lies where she comes down, and there a bed of flowers shoots
	                      up that throws whoever is small
	  house = "ink"       he goes in a cloud of ink, and five drawings of him run round him in it; he is the one with eyes
	  horse = "drawn"     seven more run beside him: drawings, and flat from the side
	  kitten = "well"     he sits in his own Inkwell up to the eyes, and dives when he is found: bubbles
	  kitten = "cover"    `cover` stands on each of its hiding places (a tulip, a puddle, a sock, an egg), and under one somebody sneezes
	  house = "rain"      she cries for joy; puddles stay where she was
	  horse = "string"    a string hangs behind her
	  house = "roll"      she rolls like a dumpling
	  house = "slide"     he slides on his belly        horse = "waddle"   and thinks he is running

	  house = "hop"       in Jelly Lagoon a ring wave runs out from each landing: jump over it on the beat
	  horse = "skip"      a skip on every beat but the fourth
	  house = "fly"       low circles over a shadow     horse = "skim"     on the skin of the water
	  house = "drift"     the wind carries him; a gust turns him inside out and he comes down
	  horse = "lamps"     the lamp he runs to goes on first

		Ways.new(ctx, row, height) -> way
		way:Step(place: CFrame, now, see) -> CFrame     where it is drawn       way:Destroy()
]]

local Event = require(game:GetService("ReplicatedStorage").Systems.Hills.Event)

local Ways = {}
Ways.__index = Ways

local JUMP, HIGH = 46, 24 -- studs of one jump, and how high
local CLOUD, INKY = 44, Color3.fromRGB(52, 28, 92) -- how wide the ring of drawings is, and what colour its cloud
local THROW = 24 -- so near one is thrown
local SNEEZE = 2.6
local SNEEZES = { plush = "feathers", jelly = "bubbles" }
local RING, RUN = 18, 40 -- balls in the ring of a wave, studs it runs in a second
local BEAT = 0.5
local floor, max, sin, sqrt = math.floor, math.max, math.sin, math.sqrt

function Ways.new(ctx: any, row: any, height: (number, number) -> number): any
	return setmetatable(
		{ ctx = ctx, row = row, height = height, ways = row.ways or {}, covers = {}, beds = {}, cards = {} },
		Ways
	)
end

function Ways:_kit(name: string, at: CFrame, scale: number?): any
	return self.ctx.World.Kit:Put(name, at, { scale = scale })
end

-- ─── hop ─────────────────────────────────────────────────────────────────────────────

function Ways:_shadow(at: Vector3?, wide: number)
	if not self.shade then
		local part = Instance.new("Part")
		part.Name = "HillShadow"
		part.Shape = Enum.PartType.Cylinder
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.fromRGB(26, 52, 40)
		part.Anchored, part.CastShadow = true, false
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Parent = workspace
		self.shade = part
	end
	self.shade.Transparency = if at then 0.55 else 1
	if at then
		self.shade.Size = Vector3.new(0.3, wide, wide)
		self.shade.CFrame = CFrame.new(at + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	end
end

-- A ring runs out from where she came down; who does not jump over it on the beat is lifted off her feet.
function Ways:_ring(now: number)
	local ring = self.ring
	if not ring then
		return
	end
	local t = now - ring.at
	local far = t * RUN
	if t > 2 then
		for _, ball in ring.balls do
			ball:Destroy()
		end
		self.ring = nil
		return
	end
	local high = 6 * (1 - t / 2) + 0.4
	for i, ball in ring.balls do
		local a = i / RING * 2 * math.pi
		local x, z = ring.x + math.cos(a) * far, ring.z + sin(a) * far
		ball.Size = Vector3.new(4 + far * 0.36, high, high * 1.4)
		ball.CFrame = CFrame.new(x, max(0, self.height(x, z)) + high * 0.2, z)
			* CFrame.Angles(0, -a + math.pi / 2, 0)
	end
	local Mount = self.ctx:Get("Mount")
	local mine = Mount and Mount:Place()
	if mine and not ring.hit and Mount:Size() <= 1 then
		local out = (mine.Position - Vector3.new(ring.x, mine.Position.Y, ring.z))
		local ground = max(0, self.height(mine.Position.X, mine.Position.Z))
		if math.abs(out.Magnitude - far) < 3 and out.Magnitude > 4 then
			ring.hit = true
			if mine.Position.Y - ground < high * 0.7 then
				Mount:Fling(44, out.Unit.X * 20, out.Unit.Z * 20)
				self.ctx.Stage.Buzz("medium")
			end
		end
	end
end

function Ways:_wave(at: Vector3, now: number)
	local balls = if self.ring then self.ring.balls else {}
	for i = #balls + 1, RING do
		local ball = Instance.new("Part")
		ball.Name = "HillWave"
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = ball
		ball.Color = if i % 2 == 0 then Color3.fromRGB(232, 253, 255) else Color3.fromRGB(110, 218, 236)
		ball.Material = Enum.Material.SmoothPlastic
		ball.Anchored, ball.CastShadow = true, false
		ball.CanCollide, ball.CanQuery, ball.CanTouch = false, false, false
		ball.Parent = workspace
		balls[i] = ball
	end
	self.ring = { at = now, x = at.X, z = at.Z, balls = balls }
end

function Ways:_land(at: Vector3, now: number)
	local Stage = self.ctx.Stage
	if self.row.land == "jelly" then
		at = Vector3.new(at.X, max(0, at.Y), at.Z)
		Stage.Fx:Burst("splash", at, { size = 6, ground = at.Y })
		Stage.Sound:Play("step.giant", { at = at })
		self:_wave(at, now)
		return
	end
	Stage.Fx:Burst("petals", at + Vector3.new(0, 4, 0), { size = 5, ground = at.Y })
	Stage.Fx:Burst("dust", at, { size = 5, ground = at.Y })
	Stage.Sound:Play("step.giant", { at = at })
	table.insert(self.beds, { thing = self:_kit("toon/flowers", CFrame.new(at), 1.6), at = at, since = now })
	local Mount = self.ctx:Get("Mount")
	local mine = Mount and Mount:Place()
	if mine and Mount:Size() <= 1 and (mine.Position - at).Magnitude < THROW then
		local out = (mine.Position - at) * Vector3.new(1, 0, 1)
		out = if out.Magnitude > 1 then out.Unit else Vector3.xAxis
		Mount:Fling(62, out.X * 26, out.Z * 26)
	end
end

function Ways:_hop(place: CFrame, now: number, see: any): CFrame
	local leg = see.leg
	local long = sqrt((leg.x1 - leg.x0) ^ 2 + (leg.z1 - leg.z0) ^ 2)
	local many = max(1, math.round(long / JUMP))
	local share = math.clamp((now - leg.at) / max(leg.till - leg.at, 0.01), 0, 1)
	local n = math.min(many - 1, floor(share * many))
	local going = see.mood == "run" and long > 6 and share < 1
	local key = leg.at .. "/" .. (if going then n else many)
	if key ~= self.jump then
		if self.jump and self.up then
			self:_land(Vector3.new(place.X, self.height(place.X, place.Z), place.Z), now)
		end
		self.jump, self.up = key, going
	end
	if not going then
		self:_shadow(nil, 0)
		return place
	end
	local t = share * many - n
	local x, z = Event.at(leg, leg.at + (leg.till - leg.at) * (n + 1) / many)
	self:_shadow(Vector3.new(x, self.height(x, z), z), 14 + 14 * t)
	return place + Vector3.new(0, sin(t * math.pi) * HIGH, 0)
end

-- ─── under a cover ───────────────────────────────────────────────────────────────────

-- Something stands on each of its hiding places, and under one of them somebody cannot hold still.
function Ways:_garden(now: number, see: any)
	local on = see.size == 0 and see.mood == "hide"
	if on and #self.covers == 0 then
		for i, p in self.row.hides do
			local at = CFrame.new(p[1], self.height(p[1], p[2]), p[2]) * CFrame.Angles(0, i * 1.9, 0)
			local lit = self.ways.lit
			table.insert(self.covers, {
				thing = self:_kit(self.ways.cover, at, self.ways.scale),
				lit = lit and self:_kit(lit, at * CFrame.new(0, -200, 0)),
				at = at,
			})
		end
	elseif not on then
		self:_mow()
	end
	local x, z = Event.at(see.leg, now)
	local sits = now >= see.leg.till
	for i, one in self.covers do
		local lean, up = 0.05 * sin(now * 1.4 + i), 0
		local here = sits and (one.at.X - x) ^ 2 + (one.at.Z - z) ^ 2 < 9
		if here then
			-- It tickles, it tickles more, atchoo.
			local t = (now - see.leg.till) % SNEEZE / SNEEZE
			lean = sin(now * 34) * 0.12 * t * t
			up = if t < 0.12 then 1 - t / 0.12 else 0
			local count = floor((now - see.leg.till) / SNEEZE)
			if count > 0 and count ~= self.sneezed then
				self.sneezed = count
				local at = one.at.Position + Vector3.new(0, 9, 0)
				self.ctx.Stage.Fx:Burst(SNEEZES[self.row.land] or "petals", at, { size = 1.4 })
				self.ctx.Stage.Sound:Play("poof", { at = at })
				self.ctx.Stage.Sound:Voice(self.row.line, "surprised", { kg = 1, at = at })
			end
		end
		local at = one.at * CFrame.new(0, up * 1.6, 0) * CFrame.Angles(lean - up * 0.3, 0, lean)
		if one.lit then -- the lamp he sits under is the only one that is on
			one.lit:PivotTo(if here then at else at * CFrame.new(0, -200, 0))
			at = if here then at * CFrame.new(0, -200, 0) else at
		end
		one.thing:PivotTo(at)
	end
end

function Ways:_mow()
	for _, one in self.covers do
		self.ctx.World.Kit:Drop(one.thing)
		if one.lit then
			self.ctx.World.Kit:Drop(one.lit)
		end
	end
	table.clear(self.covers)
	self.sneezed = nil
end

-- ─── wool ────────────────────────────────────────────────────────────────────────────

-- How far it has come, for everything that turns or wobbles with the way.
function Ways:_gone(place: CFrame): number
	local last = self.last or place.Position
	local step = (place.Position - last) * Vector3.new(1, 0, 1)
	self.last = place.Position
	self.far = (self.far or 0) + (if step.Magnitude < 20 then step.Magnitude else 0)
	return self.far
end

-- She cries for joy: rain all round her, and where she was a puddle stays for a while.
function Ways:_rain(place: CFrame, now: number)
	local Fx = self.ctx.Stage.Fx
	if now > (self.squirt or 0) then
		self.squirt = now + 0.3
		local a = now * 3.1
		local at = place.Position + Vector3.new(math.cos(a) * 22, 1, sin(a) * 22)
		Fx:Burst("splash", at, { size = 4, ground = place.Y })
	end
	if self:_gone(place) - (self.wept or -99) > 26 then
		self.wept = self.far
		local at = place.Position
		local y = self.height(at.X, at.Z)
		table.insert(self.beds, {
			thing = self:_kit(self.ways.cover, CFrame.new(at.X, y, at.Z), 2.6),
			at = Vector3.new(at.X, y, at.Z),
			since = now,
		})
	end
end

-- A string behind her, as behind a balloon that got away: beads on the wind.
function Ways:_string(place: CFrame, now: number)
	if not self.beads then
		self.beads = {}
		for i = 1, 9 do
			local bead = Instance.new("Part")
			bead.Name = "HillString"
			bead.Shape = Enum.PartType.Ball
			bead.Size = Vector3.one * (1.5 - i * 0.07)
			bead.Color = if i % 2 == 0 then Color3.fromRGB(233, 84, 107) else Color3.fromRGB(255, 252, 244)
			bead.Material = Enum.Material.SmoothPlastic
			bead.Anchored, bead.CastShadow = true, false
			bead.CanCollide, bead.CanQuery, bead.CanTouch = false, false, false
			bead.Parent = workspace
			self.beads[i] = bead
		end
	end
	for i, bead in self.beads do
		local want = place
			* Vector3.new(
				sin(now * 3 - i * 0.7) * i * 0.35,
				4 - i * 0.28 + sin(now * 5 - i) * 0.5,
				4 + i * 1.7
			)
		local far = (bead.Position - want).Magnitude
		bead.Position = if far > 40 then want else bead.Position:Lerp(want, 0.3)
	end
end

function Ways:_cut()
	for _, bead in self.beads or {} do
		bead:Destroy()
	end
	self.beads = nil
end

function Ways:_wool(place: CFrame, now: number, see: any): CFrame
	local ways = self.ways
	local away = see.mood == "run" and now < see.leg.till
	if ways.horse == "string" and see.size == 1 and see.mood == "run" then
		self:_string(place, now)
	else
		self:_cut()
	end
	if see.size == 2 then
		if ways.house == "rain" and see.mood == "run" then
			self:_rain(place, now)
		elseif ways.house == "roll" and away then
			-- Wrapped up to the ears, downhill like a dumpling.
			local turn = self:_gone(place) / 13
			return place * CFrame.new(0, 13, 0) * CFrame.Angles(-turn, 0, 0) * CFrame.new(0, -13, 0)
		elseif ways.house == "slide" and away then
			-- On his belly, and his feet push.
			local egg = 0.06 * sin(now * 4)
			if now > (self.squirt or 0) then
				self.squirt = now + 0.35
				self.ctx.Stage.Fx:Burst("snow", place.Position, { size = 4, ground = place.Y })
			end
			return place * CFrame.new(0, 6, 9) * CFrame.Angles(-1.32, 0, egg)
		end
	elseif see.size == 1 and ways.horse == "waddle" and away then
		return place * CFrame.Angles(0, 0.14 * sin(now * 9), 0.2 * sin(now * 9))
	end
	return place
end

-- ─── ink ─────────────────────────────────────────────────────────────────────────────

-- So many drawings of it are there now; none that is too many stays.
function Ways:_cards(many: number, scale: number)
	if #self.cards > 0 and (many == 0 or self.cardScale ~= scale) then
		for _, card in self.cards do
			self.ctx.World.Kit:Drop(card)
		end
		table.clear(self.cards)
	end
	while #self.cards < many do
		table.insert(
			self.cards,
			self:_kit(self.row.land .. "/" .. self.row.form .. "_drawing", CFrame.new(0, -500, 0), scale)
		)
	end
	self.cardScale = scale
end

function Ways:_ink(place: CFrame, now: number)
	self:_cards(5, 2.5)
	local at = place.Position
	for i, card in self.cards do
		local a = i / 5 * 6.283 + now * 0.5
		local far = CLOUD + 8 * sin(now * 1.3 + i * 2)
		local x, z = at.X + math.cos(a) * far, at.Z + sin(a) * far
		local y = self.height(x, z) + math.abs(sin(now * 5 + i)) * 2.4
		-- As if somebody held it up from behind: it leans, and looks away from him.
		card:PivotTo(
			CFrame.new(x, y, z)
				* CFrame.Angles(0, math.pi / 2 - a, 0)
				* CFrame.Angles(-0.08, 0, 0.12 * sin(now * 5 + i))
		)
	end
	if now > (self.squirt or 0) then
		self.squirt = now + 0.45
		local a = now * 2.4
		self.ctx.Stage.Fx:Burst(
			"smoke",
			at + Vector3.new(math.cos(a) * 26, 10, sin(a) * 26),
			{ size = 9, colour = INKY, ground = at.Y }
		)
	end
end

function Ways:_herd(place: CFrame, now: number, see: any)
	self:_cards(7, 0.85)
	local on = place - place.Position
	for i, card in self.cards do
		local aside = (if i % 2 == 0 then 1 else -1) * (4 + i * 3.4)
		local along = 9 * sin(now * 0.7 + i * 2.1) - 4
		local at = place * Vector3.new(aside, 0, along)
		local y = self.height(at.X, at.Z) + math.abs(sin(now * 9 + i)) * 2.2
		-- The pet looks along -z, a card along +z.
		card:PivotTo(CFrame.new(at.X, y, at.Z) * on * CFrame.Angles(0, math.pi, 0.1 * sin(now * 9 + i)))
	end
	if see.mood == "laugh" and now > (self.squirt or 0) then
		self.squirt = now + 0.8
		self.ctx.Stage.Fx:Burst("smoke", place.Position, { size = 3, colour = INKY, ground = place.Y })
	end
end

function Ways:_well(place: CFrame, now: number, see: any): CFrame
	local well = self.ways.well
	local x, z = place.X, place.Z
	if (x - well[1]) ^ 2 + (z - well[2]) ^ 2 > well[3] ^ 2 then
		return place
	end
	local brim = self.height(well[1] + well[3] + 5, well[2])
	local dives = now < see.leg.till
	if now > (self.bubble or 0) then
		self.bubble = now + (if dives then 0.12 else 0.7)
		local up = Vector3.new(x, brim, z)
		self.ctx.Stage.Fx:Burst("bubbles", up, { size = if dives then 1.4 else 0.8, ground = brim })
	end
	-- Up to the eyes, and now and then a little higher to see who comes.
	local peeps = max(0, sin(now * 1.7)) ^ 3 * 0.5
	return place + Vector3.new(0, brim - place.Y - (if dives then 3.4 else 1.1 - peeps), 0)
end

-- ─────────────────────────────────────────────────────────────────────────────────────

-- ─── jelly ───────────────────────────────────────────────────────────────────────────

-- Where there is water a house wades, and what is smaller swims.
local WADE = { ["0"] = -0.5, ["1"] = -2, ["2"] = -9 }

function Ways:_wet(place: CFrame, now: number, see: any): CFrame
	local ways, leg = self.ways, see.leg
	local deep = WADE[tostring(see.size)]
	if deep and place.Y < deep then
		place += Vector3.new(0, deep - place.Y, 0)
	end
	local away = see.mood == "run" and now < leg.till
	local since, left = now - leg.at, leg.till - now
	if see.size == 2 and (ways.house == "fly" or ways.house == "drift") then
		if not away then
			self:_shadow(nil, 0)
			return place
		end
		local x, z = Event.at(leg, now)
		self:_shadow(Vector3.new(x, max(0, self.height(x, z)), z), 24)
		local up = math.min(1, since / 0.8, left / 0.8)
		up = up * up * (3 - 2 * up)
		if ways.house == "fly" then
			-- Low circles over her own shadow.
			local a = now * 2.2
			return place
				* CFrame.new(math.cos(a) * 7 * up, (15 + 3 * sin(now * 1.7)) * up, sin(a) * 7 * up)
				* CFrame.Angles(0, 0, 0.3 * sin(a) * up)
		end
		-- The wind carries him; at the last gust he turns inside out, and down he comes.
		local gust = math.clamp((1.4 - left) / 1.1, 0, 1)
		return place
			* CFrame.new(5 * sin(now * 0.9) * up, 26 * up + 13 * up, 0)
			* CFrame.Angles(gust * 2 * math.pi, 0, 0.22 * sin(now * 1.3) * up)
			* CFrame.new(0, -13 * up, 0)
	end
	if see.size == 1 and away then
		if ways.horse == "skip" then
			local n = floor(now / BEAT)
			return if n % 4 == 3
				then place
				else place + Vector3.new(0, 4.5 * sin(now / BEAT % 1 * math.pi), 0)
		elseif ways.horse == "skim" then
			if now > (self.squirt or 0) then
				self.squirt = now + 0.25
				self.ctx.Stage.Fx:Burst("splash", place.Position, { size = 2, ground = max(0, place.Y) })
			end
			local lift = max(0, 1.5 - place.Y)
			return place
				* CFrame.new(0, lift + 0.5 * sin(now * 5), 0)
				* CFrame.Angles(0, 0, 0.16 * sin(now * 2.6))
		elseif ways.horse == "lamps" and leg.at ~= self.lamp then
			-- He runs to the next lamp because it is on.
			self.lamp = leg.at
			local y = self.height(leg.x1, leg.z1)
			local at = Vector3.new(leg.x1 + 4, y, leg.z1 + 4)
			table.insert(self.beds, { thing = self:_kit(ways.lit, CFrame.new(at)), at = at, since = now })
		end
	end
	return place
end

function Ways:Step(place: CFrame, now: number, see: any): CFrame
	self:_ring(now)
	if self.row.land == "jelly" then
		place = self:_wet(place, now, see)
	end
	if self.ways.house == "ink" then
		if see.size == 2 and see.mood ~= "home" then
			self:_ink(place, now)
		elseif see.size == 1 and see.mood ~= "home" then
			self:_herd(place, now, see)
		else
			self:_cards(0, 0)
		end
		return if see.size == 0 and see.mood == "hide" then self:_well(place, now, see) else place
	end
	if self.ways.kitten == "cover" then
		self:_garden(now, see)
	end
	for i = #self.beds, 1, -1 do -- a bed shoots up and is gone after six seconds
		local bed = self.beds[i]
		local t = now - bed.since
		if t > 6 then
			self.ctx.World.Kit:Drop(bed.thing)
			table.remove(self.beds, i)
		else
			local up = math.min(1, t / 0.18) - max(0, t - 5)
			bed.thing:PivotTo(CFrame.new(bed.at - Vector3.new(0, 9 * (1 - up), 0)))
		end
	end
	if self.ways.house == "hop" then
		if see.size == 2 then
			return self:_hop(place, now, see)
		end
		self:_shadow(nil, 0)
	end
	return self:_wool(place, now, see)
end

function Ways:Destroy()
	for _, ball in if self.ring then self.ring.balls else {} do
		ball:Destroy()
	end
	self.ring = nil
	self:_cut()
	self:_mow()
	self:_cards(0, 0)
	for _, bed in self.beds do
		self.ctx.World.Kit:Drop(bed.thing)
	end
	if self.shade then
		self.shade:Destroy()
	end
end

return Ways
