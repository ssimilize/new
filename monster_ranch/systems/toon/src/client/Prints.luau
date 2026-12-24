--[[
	Prints: four paw prints in the grass, one for each size, and five wet stones between the toes of the lake.
	Who stands in the print that fits hears it hum, and it glows on for a while after one has left it: long enough to pour oneself into the
	next one, or to call a friend. All four at once are a chord, and everybody who made it flies.
	The stones sound when one steps on them. Three of them, one after the other, are how one calls Bolster.

	  Prints.new(ctx) -> prints      prints:Step(at, beat, near)      prints:Chord(users)
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Toon
local Config = require(Shared.Config)
local Dents = require(Shared.Dents)

local QUIET, HUMS = Color3.fromRGB(70, 138, 52), Color3.fromRGB(255, 214, 92)
local SEEN = 420
local STEPS = 1.5 -- studs over a stone one is still on it

local Prints = {}
Prints.__index = Prints

function Prints.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		Mount = ctx:Get("Mount"),
		Land = ctx:Get("Land"),
		dents = {}, -- [n] = { thing, hums }
		on = nil :: number?, -- the stone under me
		song = {},
		bobs = {}, -- [stone] = beat at which it was stepped on
		beat = 0,
	}, Prints)
end

local function pitch(note: number): number
	return 2 ^ (note / 12)
end

function Prints:_put(n: number, hums: boolean)
	local dent = Config.DENTS[n]
	local Kit = self.ctx.World.Kit
	local old = self.dents[n]
	if old then
		Kit:Drop(old.thing)
	end
	local y = self.Land:Height(dent.x, dent.z)
	self.dents[n] = {
		hums = hums,
		thing = Kit:Put(
			"toon/dent",
			CFrame.new(dent.x, y + 0.06 * dent.scale, dent.z) * CFrame.Angles(0, math.rad(140), 0),
			{ scale = dent.scale, colour = if hums then HUMS else QUIET }
		),
	}
end

function Prints:_dents(at: Vector3, beat: number, near: boolean)
	local middle = Config.DENTS[3]
	near = near and (at - Vector3.new(middle.x, at.Y, middle.z)).Magnitude < SEEN
	if not near then
		for n, dent in self.dents do
			self.ctx.World.Kit:Drop(dent.thing)
			self.dents[n] = nil
		end
		return
	end
	local till = self.ctx.Store:Get("global.Toon.dents") or {}
	local now = self.ctx:Now()
	local fits = if self.Mount:Busy() then nil else Dents.fits(at.X, at.Z, self.Mount:Size())
	local Stage = self.ctx.Stage
	for n, row in Config.DENTS do
		local hums = (till[n] or 0) > now or fits == n
		local shown = self.dents[n]
		if not shown or shown.hums ~= hums then
			self:_put(n, hums)
			if shown and hums then
				Stage.Fx:Burst("sparkle", Vector3.new(row.x, at.Y + 1, row.z), { size = 1 + row.scale })
				Stage.Buzz("light")
			end
		end
		-- It hums its note, on every second beat, the next one between them: so one hears how many there are.
		if hums and math.floor(beat / 2 + n / 4) ~= math.floor(self.beat / 2 + n / 4) then
			Stage.Sound:Play("bell", {
				at = Vector3.new(row.x, at.Y, row.z),
				pitch = pitch(row.note) * 0.5,
				volume = 0.55,
			})
		end
	end
end

function Prints:Chord(users: { number })
	local Stage = self.ctx.Stage
	for n, row in Config.DENTS do
		local at = Vector3.new(row.x, self.Land:Height(row.x, row.z) + 1, row.z)
		Stage.Sound:Play("bell", { at = at, pitch = pitch(row.note) * 0.5, delay = n * 0.06 })
		Stage.Fx:Burst("stars", at, { size = 2 + row.scale })
	end
	local middle = Config.DENTS[3]
	Stage.Sound:Play(
		"fanfare",
		{ at = Vector3.new(middle.x, self.Land:Height(middle.x, middle.z), middle.z) }
	)
	if table.find(users, self.ctx.Player.UserId) and not self.Mount:Busy() then
		self.Mount:Fling(Config.THROWN[self.Mount:Size() + 1])
		Stage.Buzz("heavy")
	end
end

function Prints:_row(n: number): any
	if not self.rows then
		self.rows = {}
		for _, row in self.Land:All("toon") do
			if string.find(row.recipe, "wetstone_", 1, true) then
				for i, stone in Config.STONES do
					if math.abs(row.x - stone.x) < 4 and math.abs(row.z - stone.z) < 4 then
						self.rows[i] = row
					end
				end
			end
		end
	end
	return self.rows[n]
end

function Prints:_stones(at: Vector3, beat: number)
	local on = nil
	if not self.Mount:Busy() then
		for n, stone in Config.STONES do
			local dx, dz = at.X - stone.x, at.Z - stone.z
			if
				dx * dx + dz * dz < Config.STONE ^ 2
				and at.Y < self.Land:Water(stone.x, stone.z) + 14 + STEPS
			then
				on = n
			end
		end
	end
	if on and on ~= self.on then
		local stone = Config.STONES[on]
		local place = Vector3.new(stone.x, at.Y, stone.z)
		local Stage = self.ctx.Stage
		-- A small one plays high, a large one low, as an instrument does.
		Stage.Sound:Play("wood", { at = place, pitch = pitch(stone.note) * (1.3 - self.Mount:Size() * 0.2) })
		Stage.Fx:Burst("splash", place, { size = 1.2 + self.Mount:Size() })
		self.bobs[on] = beat
		table.insert(self.song, on)
		while #self.song > #Config.SONG do
			table.remove(self.song, 1)
		end
		local whole = #self.song == #Config.SONG
		for i, n in Config.SONG do
			whole = whole and self.song[i] == n
		end
		if whole then
			table.clear(self.song)
			Stage.Sound:Play("fanfare", { at = place })
			Stage.Fx:Burst("stars", place + Vector3.new(0, 4, 0), { size = 4 })
			self.ctx.Cue:Publish("Chord")
		end
	end
	self.on = on
	for n, since in self.bobs do
		local t = beat - since
		local row = self:_row(n)
		if row then -- it dips under her and comes up again
			self.Land:Lay(
				row,
				if t > 3 then nil else CFrame.new(0, -1.1 * math.exp(-1.4 * t) * math.cos(t * 5), 0)
			)
		end
		if t > 3 then
			self.bobs[n] = nil
		end
	end
end

function Prints:Step(at: Vector3, beat: number, near: boolean)
	self:_dents(at, beat, near)
	if near then
		self:_stones(at, beat)
	end
	self.beat = beat
end

return Prints
