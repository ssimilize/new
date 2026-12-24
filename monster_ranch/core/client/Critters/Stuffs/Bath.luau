--[[
	Bath: she is dipped into a stuff and comes out made of it, in one second, from the feet up. The liquid rises through her; below it
	she is new, above it she is what she was (Bands). It falls down again and she shakes herself.

		Bath.new(critter, stuff, seconds?) -> bath      both bodies are asked for at once; she waits as she is until they are there
		bath:Step(dt)       every frame (Critter._move)
		bath:Put()          the liquid, with everything that hangs on her (Critter._dressed)
		bath:Destroy(cut)   ends it; what she asked for she gets in any case
		bath.handle         Done when she is dry
]]

local Handle = require(script.Parent.Parent.Handle)
local Wear = require(script.Parent.Parent.Wear)

local Bath = {}
Bath.__index = Bath

local v3, cf3 = Vector3.new, CFrame.new
local clamp, cos, max, pi, sin = math.clamp, math.cos, math.max, math.pi, math.sin

Bath.Count = 10 -- slices
local RIM, DROPS = 13, 9 -- lumps around the edge of the liquid, drops that jump out of it
local FALL = 0.35 -- seconds in which it runs off again
local PATIENCE = 20 -- seconds it waits for its bodies; after that she is changed without a show

local SLICED = { key = "slices" } -- what she wears meanwhile: no body that anybody could ask for

local M = Enum.Material
local function rgb(hex: number): Color3
	return Color3.fromHex(string.format("%06x", hex))
end

-- What the tub is full of: colours, material, how clear it is.
Bath.Of = {
	ink = { { rgb(0x1A1030), rgb(0x33225A) }, M.SmoothPlastic, 0 },
	jelly = { { rgb(0xFF5FAE), rgb(0xFF9BCB) }, M.SmoothPlastic, 0.25 },
	clay = { { rgb(0xD97F52), rgb(0xE9A06F) }, M.Plaster, 0 },
	plush = { { rgb(0xFFB3C7), rgb(0xFFE6D2) }, M.Fabric, 0 },
	foil = { { rgb(0xC9D2E6), rgb(0xFF86C2) }, M.Foil, 0 },
	paint = { { rgb(0x2F6BFF), rgb(0xFFC531), rgb(0xFF4F5E), rgb(0x34C77B) }, M.SmoothPlastic, 0 },
	film = { { rgb(0x202020), rgb(0xEFEDE6) }, M.Plaster, 0 },
	fluff = { { rgb(0xFFF6EA), rgb(0xFFD3E4) }, M.Plaster, 0 },
	moon = { { rgb(0xDDE4FF), rgb(0xAEBBF2) }, M.Neon, 0 },
}

function Bath.new(critter: any, stuff: string, seconds: number?)
	local self: any = setmetatable({
		critter = critter,
		stuff = stuff,
		seconds = seconds or 1,
		t = 0,
		up = 0, -- how far it has risen, 0..1 of her
	}, Bath)
	self.handle = Handle.new(function()
		self:Destroy(true)
	end)
	local meshes, name = critter.world.meshes, critter.name
	self.name = name
	local dress = critter:Clothe(critter.form, stuff)
	self.dress = dress
	self.wants = {} -- key -> slot of the three bodies this takes; nobody makes them any more when it is over
	self.waited = 0
	critter.bath = self
	-- The whole new body first: with it she is changed at the end, whatever becomes of the show.
	local function ask(slot: string, of: any, slices: number?)
		self.wants[meshes.key(name, false, of, slices)] = slot
		self[slot] = meshes:Get(name, false, nil, of, critter, slices)
	end
	ask("whole", dress)
	ask("new", dress, Bath.Count)
	ask("old", critter.worn, Bath.Count)
	self.was = critter.worn
	return self
end

function Bath:_begin()
	local critter = self.critter
	self.running = true
	local painted = critter.mesh
		and not critter.worn
		and critter.looks.painted
		and (critter.mesh :: any).TextureContent
	critter:_drop()
	critter.worn = SLICED
	critter.light = false
	critter.mesh = critter.puppet:Wear(self.old, self.new)
	critter.fresh = true
	self.mesh = critter.mesh
	if painted then -- the coat of a body as she was built
		for _, one in critter.puppet.parts do
			if one.name == "skin" and not one.next then
				one.part.TextureContent = painted
			end
		end
	end
	critter.looks:Paint()
	self.level = 0
	critter.puppet:Cut(0)
	-- How wide she is in every slice: that much liquid it takes to cover the cut.
	local wide = {}
	for _, template in { self.old, self.new } do
		for _, one in template.parts do
			local band = one.band or 1
			local low, high = one.mid - one.size / 2, one.mid + one.size / 2
			local was = wide[band]
			wide[band] = if was then { was[1]:Min(low), was[2]:Max(high) } else { low, high }
		end
	end
	local last
	for band = 1, Bath.Count do
		last = wide[band] or last
		wide[band] = last
	end
	self.wide = wide
	local look = Bath.Of[self.stuff]
	local home = critter.model
	local function piece(i: number): BasePart
		local part = Wear.piece("ball", Vector3.one * 0.1, look[1][i % #look[1] + 1], look[2], home)
		part.Transparency = look[3]
		return part
	end
	local rng = critter.world.rng
	self.pool = piece(0)
	self.rim, self.drops = {}, {}
	for i = 1, RIM do
		self.rim[i] = {
			part = piece(i),
			way = (i + rng:Next() * 0.5) / RIM * 2 * pi,
			size = 0.8 + 0.5 * rng:Next(),
			t = rng:Next() * 6,
		}
	end
	for i = 1, DROPS do
		self.drops[i] = {
			part = piece(i + 1),
			way = rng:Next() * 2 * pi,
			from = 0.05 + 0.8 * i / DROPS,
			size = 0.5 + 0.8 * rng:Next(),
			up = 1.6 + rng:Next() * 1.4,
		}
	end
	critter.world:Cue("bathe", critter, 0.7)
end

function Bath:Step(dt: number)
	local critter = self.critter
	-- Too far off to be seen, a show of her own, or somebody gave her another body meanwhile.
	local lost = self.running and not self.dry and critter.mesh ~= self.mesh
	if critter.name ~= self.name or critter.level ~= "full" or critter.show or lost then
		self:Destroy(true)
		return
	elseif not self.running then
		local ready = critter.world.meshes.ready
		for key, slot in self.wants do
			self[slot] = ready[key]
		end
		self.waited += dt
		if self.whole and self.new and self.old then
			self:_begin()
		elseif self.waited > PATIENCE then
			self:Destroy(true)
		end
		return
	end
	self.t += dt
	critter.now = true
	local u = clamp(self.t / self.seconds, 0, 1)
	local rise = u * u * (3 - 2 * u)
	self.up = rise * 1.04
	local level = math.floor(self.up * Bath.Count + 0.35)
	if not self.dry then
		if level ~= self.level then
			self.level = level
			critter.puppet:Cut(level)
		end
		if u >= 1 then
			self.dry = true
			critter:Stuff(self.stuff)
			if critter.worn == SLICED then
				critter:_fetch() -- the same body as before, whole again
			end
			critter:Squash(-0.2)
			if not critter.still or #critter.acts == 0 then
				critter:Do("shake", { seconds = 0.8 })
			end
		end
	elseif self.t > self.seconds + FALL then
		self:Destroy(false)
	end
end

function Bath:Put()
	if not self.running or self.over then
		return
	end
	local critter, wide = self.critter, self.wide
	local b = critter.body
	local k = b.k
	local high = self.new.high
	local fall = clamp((self.t - self.seconds) / FALL, 0, 1)
	local up = self.up * (1 - fall * fall)
	local at = clamp(up * Bath.Count, 0.5, Bath.Count - 0.5) + 0.5
	local below = math.floor(at)
	local a, c = wide[below], wide[math.min(below + 1, Bath.Count)]
	local low, top = a[1]:Lerp(c[1], at - below), a[2]:Lerp(c[2], at - below)
	local y = up * high
	local mid = v3((low.X + top.X) / 2, y, (low.Z + top.Z) / 2)
	local swell = (1 + 0.5 * fall) * clamp(self.t / 0.12, 0.05, 1)
	local rx, rz = ((top.X - low.X) / 2 * 1.06 + 0.035) * swell, ((top.Z - low.Z) / 2 * 1.06 + 0.035) * swell
	local thin = 1 - fall
	self.pool.Size = v3(rx * 2, 0.12 * thin + 0.01, rz * 2) * k
	critter:_put(self.pool, cf3(mid * k))
	for _, one in self.rim do
		local size = (0.085 + 0.02 * sin(self.t * 14 + one.t)) * one.size * (0.35 + 0.65 * thin)
		local way = one.way + self.t * 0.8
		local place = mid + v3(cos(way) * rx, 0.012 * sin(self.t * 11 + one.t), sin(way) * rz)
		one.part.Size = v3(size, size * 0.85, size) * k
		critter:_put(one.part, cf3(place * k))
	end
	for _, one in self.drops do
		local t = self.t - one.from * self.seconds
		local size = 0
		local place = mid
		if t > 0 then
			local from = one.from * high
			place = v3(
				mid.X + cos(one.way) * (rx + t * 0.7),
				from + one.up * t - 3.6 * t * t,
				mid.Z + sin(one.way) * (rz + t * 0.7)
			)
			size = if place.Y > 0 then 0.05 * one.size * max(0, 1 - t * 0.9) else 0
		end
		one.part.Size = Vector3.one * max(size, 0.001) * k
		critter:_put(one.part, cf3(place * k))
	end
end

function Bath:Destroy(cut: boolean)
	if self.over then
		return
	end
	self.over = true
	local critter = self.critter
	critter.bath = nil
	if self.running then
		self.pool:Destroy()
		for _, list in { self.rim, self.drops } do
			for _, one in list do
				one.part:Destroy()
			end
		end
	end
	local meshes = critter.world.meshes
	for _, dress in { self.dress or 0, self.was or 0 } do
		meshes:Drop(meshes.key(self.name, false, if dress == 0 then nil else dress, Bath.Count))
	end
	if not critter.gone and not self.dry then
		if self.running and critter.mesh == self.mesh then
			critter:_drop() -- she must not stay in slices
		end
		critter:Stuff(self.stuff)
		if critter.level ~= "off" then
			critter:_fetch()
		end
	end
	self.handle:_finish(cut)
end

return Bath
