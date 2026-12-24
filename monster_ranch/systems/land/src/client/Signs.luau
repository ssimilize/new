--[[
	Signs: what hangs in the sky while a weather lasts (Kit/signs), so that each of the ten has a name at one glance: a rainbow on clouds, the
	sleeping moon before the sun, curtains of light. Far out, all around whoever looks, over the hills; they come up from behind the land
	one after the other when the weather is here, and sink again when it goes.

		local signs = Signs.new(ctx)
		signs:Step(dt, eye, coat | nil, share)      every frame; share 0..1: how much of the weather is here
		signs:Count() -> number      signs:Destroy()
]]

local Lighting = game:GetService("Lighting")

local sin, cos, rad, min, max = math.sin, math.cos, math.rad, math.min, math.max

local FAR = 640 -- studs from the eye
local DEEP = -330 -- there they wait
local RISE = 1.6 -- seconds for one
local LATER = 0.16 -- the next one so much after it

-- name of the recipe; n: how many by quality; up: degrees over the horizon, from .. to; sway: degrees to and fro; drift: degrees a second around her;
-- at: "sun" (there, also when nothing else is seen) | "back" (across from the sun); turn: degrees a second around its own front.
type Row = { [string]: any }
local SIGNS: { [string]: { Row } } = {
	rainbow = {
		{ name = "rainbow", scale = 46, at = "back", up = { -2, -2 } },
		{ name = "rainbow", scale = 24, at = "sun", up = { 4, 4 } },
	},
	golden = {
		{ name = "rays", scale = 21, at = "sun", turn = 3 },
		{ name = "sparkle", scale = 9, n = { 5, 8, 10 }, up = { 13, 36 }, pulse = 0.22, drift = 0.4 },
	},
	shadow = {
		{ name = "eclipse", scale = 17, at = "sun", up = { 27, 27 } },
		{ name = "eyes", scale = 9, n = { 4, 6, 8 }, up = { 9, 30 }, sway = 3, blink = true },
	},
	aurora = { { name = "curtain", scale = 27, n = { 4, 6, 7 }, up = { 13, 20 }, drift = 0.7, sway = 2 } },
	frost = { { name = "crystal", scale = 13, n = { 5, 8, 10 }, up = { 12, 38 }, turn = 5, drift = 0.3 } },
	ember = {
		{ name = "flame", scale = 11, n = { 5, 8, 10 }, up = { 8, 32 }, sway = 7, pulse = 0.06, drift = 0.5 },
	},
	candy = {
		{ name = "sweet_1", scale = 11, n = { 3, 4, 5 }, up = { 10, 34 }, sway = 12 },
		{ name = "sweet_2", scale = 12, n = { 3, 4, 5 }, up = { 12, 36 }, sway = 9 },
	},
	thunder = { { name = "bolt", scale = 17, n = { 5, 7, 8 }, up = { 17, 27 }, sway = 1.5, drift = 1.1 } },
	comet = { { name = "comet", scale = 11, n = { 5, 7, 9 }, up = { 12, 38 }, drift = -3.2, lean = -24 } },
	prism = {
		{ name = "gem", scale = 10, n = { 5, 8, 10 }, up = { 11, 35 }, sway = 8, pulse = 0.05, spin = 14 },
	},
}

local Signs = {}
Signs.__index = Signs
Signs.Rows = SIGNS

function Signs.new(ctx: any): any
	return setmetatable({ _ctx = ctx, _list = {}, _time = 0, _up = 0 }, Signs)
end

function Signs:_hang(coat: string)
	local Kit = self._ctx.World.Kit
	local quality = self._ctx.Prefs.Quality()
	self._coat = coat
	for r, row in SIGNS[coat] or {} do
		local many = if row.n then row.n[quality] or row.n[2] else 1
		for i = 1, many do
			local dice = (i * 0.618 + r * 0.37) % 1
			local scale = row.scale * (if many > 1 then 0.72 + 0.5 * dice else 1)
			table.insert(self._list, {
				row = row,
				thing = Kit:Put(
					"toon/weather_" .. row.name,
					CFrame.new(0, DEEP * 4, 0),
					{ scale = scale, shadow = false }
				),
				round = ((i - 1) / many + (r - 1) * 0.13) * 2 * math.pi,
				up = if row.up then row.up[1] + (row.up[2] - row.up[1]) * ((i * 0.382 + 0.2) % 1) else 0,
				dice = dice,
				late = #self._list * LATER,
			})
		end
	end
end

function Signs:_drop()
	for _, one in self._list do
		self._ctx.World.Kit:Drop(one.thing)
	end
	table.clear(self._list)
	self._coat = nil
	self._up = 0
end

function Signs:Step(dt: number, eye: Vector3, coat: string?, share: number)
	self._time += dt
	local here = coat ~= nil and share > 0.4 and SIGNS[coat] ~= nil
	if self._coat and (not here or self._coat ~= coat) then
		self._up = min(self._up, RISE + #self._list * LATER) - dt * 2.2
		if self._up <= 0 then
			self:_drop()
		end
	elseif here then
		if not self._coat then
			self:_hang(coat :: string)
		end
		self._up += dt
	end
	if #self._list == 0 then
		return
	end
	local still = if self._ctx.Prefs.Motion() then 1 else 0.25
	local sun = Lighting:GetSunDirection()
	local low = sun.Y < 0 -- by night the moon is there instead
	if low then
		sun = -sun
	end
	local time = self._time
	for _, one in self._list do
		local row = one.row
		local t = max(0, min(1, (self._up - one.late) / RISE))
		local rise = 1 - (1 - t) ^ 3 * cos(t * 4.2) -- a little too high, then there
		local way: Vector3
		if row.at == "sun" and not row.up then
			way = sun
		else
			local a = one.round + rad(row.drift or 0) * time * still
			if row.at then
				a = math.atan2(sun.X, sun.Z) + (if row.at == "back" then math.pi else 0)
			end
			local up = rad(one.up + 1.2 * sin(time * 0.7 + one.dice * 9) * still)
			way = Vector3.new(sin(a) * cos(up), sin(up), cos(a) * cos(up))
		end
		local at = eye + way * FAR
		at = Vector3.new(at.X, at.Y + (DEEP - 0.5 * way.Y * FAR) * (1 - rise), at.Z)
		local frame = CFrame.lookAt(at, at * 2 - eye) -- its front to her
		if row.spin then
			frame *= CFrame.Angles(0, rad(row.spin) * time * still, 0)
		end
		local roll = (row.lean or 0)
			+ (row.sway or 0) * sin(time * 1.1 + one.dice * 20) * still
			+ (row.turn or 0) * time * still
		frame *= CFrame.Angles(0, 0, rad(roll))
		if row.pulse then -- nearer and further away is larger and smaller
			frame += (eye - at) * row.pulse * sin(time * 2.1 + one.dice * 30) * still
		end
		if row.blink and (time * 0.21 + one.dice * 7) % 1 < 0.03 then -- shut for a moment
			frame += Vector3.new(0, 4 * DEEP, 0)
		end
		one.thing:PivotTo(frame)
	end
end

function Signs:Count(): number
	return #self._list
end

function Signs:Destroy()
	self:_drop()
end

return Signs
