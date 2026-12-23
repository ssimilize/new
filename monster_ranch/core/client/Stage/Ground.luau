--[[
	Ground: what weight does to a ranch. A giant lands, and everything small hops, like in a shaken snow globe, a little
	later the further away it stands; her feet leave prints that heal.

		local remove = ground:Add(thing)              a Model or part that stands still: it may hop
		local remove = ground:Add(function(rise, tilt) end)      something that moves by itself (a pet, a piece that is played
		                                              with): it is told how high (studs) and how crooked (CFrame), 0 at the end.
		                                              A place after it (ground:Add(fn, where)) says how far away it stands
		ground:Jolt(where, power)                     power 0..1. Stage.Moment does it for "land.giant" and heavy bangs
		ground:Print(cframe, wide, { craft })         one foot, seen from above: it looks to the lookVector of cframe
		ground:Clear()

	Hops cost nothing while nothing hops. At most HOPS at once, the nearest first; what already hops is not asked again.
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)
local Where = require(script.Parent.Where)

local Ground = {}
Ground.__index = Ground

local HOPS = { 16, 40, 80 } -- by quality
local PRINTS = { 4, 8, 14 }
local REACH, WAVE = 150, 170 -- studs, and studs a second
local FALL = 70 -- studs / s2
local HEALS = 9 -- seconds
local AWAY = CFrame.new(0, -5000, 0)
local new, angles = CFrame.new, CFrame.Angles
local exp, max, min, sin, sqrt = math.exp, math.max, math.min, math.sin, math.sqrt

-- How a print looks in each craft: how deep the colour, how long it stays, and what happens around it.
local MADE = {
	toon = { dark = 0.3, stays = 1 },
	jelly = { dark = 0.12, stays = 0.35, wobble = 1 }, -- it springs back
	clay = { dark = 0.34, stays = 1.6, rim = true },
	plush = { dark = 0.2, stays = 0.8, wobble = 0.3 },
	foil = { dark = 0.25, stays = 1.2, rim = true },
	painted = { dark = 0.45, stays = 1 },
	film = { dark = 0.35, stays = 1 },
	fluff = { dark = 0.16, stays = 1.2, rim = true },
	moon = { dark = 0.32, stays = 3, rim = true }, -- there is no wind
}
-- One sole and three toes: across, ahead, wide, in shares of the width.
local SOLE = { { 0, 0, 1 }, { -0.34, 0.66, 0.36 }, { 0, 0.78, 0.4 }, { 0.34, 0.66, 0.36 } }

function Ground.new(steps: any, speed: () -> number, fx: any, sound: any)
	return setmetatable({
		_steps = steps,
		_speed = speed,
		_fx = fx,
		_sound = sound,
		_rng = Rng.new(),
		_level = 2,
		_things = {} :: { [any]: any },
		_hops = {} :: { any },
		_prints = {} :: { any },
		_next = 0,
		_time = 0,
		_folder = nil :: any,
		_job = nil :: any,
	}, Ground)
end

function Ground:Quality(level: number)
	self._level = level
end

function Ground:Add(thing: any, where: any?): () -> ()
	local entry = { thing = thing, where = where, on = true }
	self._things[entry] = true
	return function()
		if not entry.on then
			return
		end
		entry.on = false
		self._things[entry] = nil
		if entry.hop then
			self:_rest(entry)
		end
	end
end

-- Exactly as it stood.
function Ground:_rest(entry: any)
	local hop = entry.hop
	entry.hop = nil
	if type(entry.thing) == "function" then
		entry.thing(0, CFrame.identity)
	elseif entry.thing.Parent then
		entry.thing:PivotTo(hop.home)
	end
	local index = table.find(self._hops, entry)
	if index then
		table.remove(self._hops, index)
	end
end

function Ground:_wake()
	if not self._job then
		self._job = self._steps:Add(function(dt)
			self:_step(dt * self._speed())
		end, { name = "Stage.Ground" })
	end
end

function Ground:Jolt(where: any, power: number?)
	local strong = math.clamp(power or 1, 0, 1)
	local middle = Where.position(where)
	local found = {}
	for entry in self._things do
		if entry.hop then
			continue
		end
		local free = type(entry.thing) == "function"
		if not free and not entry.thing:IsDescendantOf(workspace) then
			continue
		end
		local home = if free then nil else entry.thing:GetPivot()
		local stands = if home then home.Position elseif entry.where then Where.position(entry.where) else nil
		local away = if stands then (stands - middle).Magnitude else 40
		if away < REACH then
			table.insert(found, { entry = entry, home = home, away = away })
		end
	end
	table.sort(found, function(a, b)
		return a.away < b.away
	end)
	local rng = self._rng
	for index = 1, min(#found, HOPS[self._level] - #self._hops) do
		local one = found[index]
		local high = 6 * strong * (1 - one.away / REACH) * rng:Float(0.65, 1.25)
		if high < 0.08 then
			break
		end
		local lean = 0.45 * strong * rng:Float(-1, 1)
		one.entry.hop = {
			home = one.home,
			starts = self._time + one.away / WAVE,
			first = 2 * sqrt(2 * high / FALL),
			high = high,
			lean = lean,
			aside = 0.45 * strong * rng:Float(-1, 1),
			loud = index % 6 == 1, -- a few are heard, the rest one believes
		}
		table.insert(self._hops, one.entry)
	end
	if #self._hops > 0 then
		self:_wake()
	end
end

function Ground:_step(dt: number)
	self._time += dt
	local now = self._time
	for index = #self._hops, 1, -1 do
		local entry = self._hops[index]
		local hop = entry.hop
		local t = now - hop.starts
		if t <= 0 then
			continue
		end
		-- A hop, a small one after it, still.
		local first, second = hop.first, hop.first * 0.45
		local rise, share
		if t < first then
			local u = t / first
			rise, share = 4 * hop.high * u * (1 - u), sin(u * math.pi)
		elseif t < first + second then
			local u = (t - first) / second
			rise, share = 0.8 * hop.high * u * (1 - u), -0.35 * sin(u * math.pi)
			if hop.loud then
				hop.loud = false
				self._sound:Play("wood", {
					at = if hop.home then hop.home.Position else nil,
					pitch = self._rng:Float(1, 1.7),
					volume = 0.35,
				})
			end
		else
			self:_rest(entry)
			continue
		end
		local tilt = angles(hop.lean * share, 0, hop.aside * share)
		if type(entry.thing) == "function" then
			entry.thing(rise, tilt)
		elseif entry.thing:IsDescendantOf(workspace) then
			entry.thing:PivotTo((hop.home + Vector3.new(0, rise, 0)) * tilt)
		else
			entry.hop = nil
			table.remove(self._hops, index)
		end
	end

	local open = false
	for _, print in self._prints do
		local left = print.ends - now
		if print.on and left <= 0 then
			print.on = false
			for _, part in print.parts do
				part.CFrame = AWAY
			end
		elseif print.on then
			open = true
			local age = now - print.born
			-- Pressed in at once; at the end it closes from the rim.
			local size = min(1, age / 0.07) * min(1, left / (print.lasts * 0.4))
			if print.wobble then
				size *= 1 + print.wobble * 0.25 * exp(-age * 4) * sin(age * 26)
			end
			if math.abs(size - print.shown) > 0.01 then
				print.shown = size
				for number, part in print.parts do
					local wide = max(SOLE[number][3] * print.wide * size, 0.05)
					part.Size = Vector3.new(part.Size.X, wide, wide * (if number == 1 then 1.15 else 1))
				end
			end
		end
	end
	if #self._hops == 0 and not open and self._job then
		self._job:Disconnect()
		self._job = nil
	end
end

function Ground:Print(cframe: CFrame, wide: number, options: any?)
	local craft = self._fx:Craft(options and options.craft)
	local made = MADE[craft] or MADE.toon
	if not self._folder then
		local folder = Instance.new("Folder")
		folder.Name = "StagePrints"
		folder.Parent = workspace
		self._folder = folder
	end
	local most = PRINTS[self._level]
	self._next = self._next % most + 1
	local print = self._prints[self._next]
	if not print then
		print = { parts = {} }
		for number = 1, #SOLE do
			local part = Instance.new("Part")
			part.Name = "Print"
			part.Shape = Enum.PartType.Cylinder
			part.Material = Enum.Material.SmoothPlastic
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
			part.CastShadow = false
			part.Parent = self._folder
			print.parts[number] = part
		end
		self._prints[self._next] = print
	end
	local colours = self._fx:_palette(nil, craft)
	local tone = colours.base:Lerp(colours.ink, made.dark)
	local flat = CFrame.lookAlong(
		cframe.Position,
		(cframe.LookVector * Vector3.new(1, 0, 1) + Vector3.new(0, 0, -1e-4)).Unit
	)
	for number, part in print.parts do
		local toe = SOLE[number]
		part.Color = tone
		-- The later one lies a hair higher: two prints on each other never flicker.
		part.Size = Vector3.new(0.12 + 0.01 * self._next, 0.05, 0.05)
		part.CFrame = flat * new(toe[1] * wide, 0.02, -toe[2] * wide) * angles(0, 0, math.pi / 2)
	end
	print.on, print.born, print.wide, print.shown = true, self._time, wide, 0
	print.lasts, print.wobble = HEALS * made.stays, made.wobble
	print.ends = self._time + print.lasts
	if made.rim then
		self._fx:Burst("step", cframe.Position, { size = wide * 0.25, craft = craft })
	end
	self:_wake()
end

function Ground:Clear()
	for index = #self._hops, 1, -1 do
		self:_rest(self._hops[index])
	end
	if self._folder then
		self._folder:Destroy()
		self._folder = nil
	end
	table.clear(self._prints)
	self._next = 0
	if self._job then
		self._job:Disconnect()
		self._job = nil
	end
end

return Ground
