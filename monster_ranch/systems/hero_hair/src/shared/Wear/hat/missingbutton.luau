--!native
--[[
	The Missing One: in the middle of the land there is a meadow where a button has come off. Here it is, sewn on over one ear, askew,
	with raspberry wool. It stands up like a large comb, a third of it in the hair, so that one sees all of it from ahead and from
	behind (flat on the side of her head it was a yellow ear from ahead). It wobbles on its threads, and spins once around when
	something good happens. Page: design/hero/lands/plush.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Small = require(Build.Small)
local Clay = require(Systems.HeroWear.Build.Clay)
local Plush = require(Systems.HeroWear.Build.Plush)
local V = Vector3.new
local rad, sin, cos, min, sqrt, abs = math.rad, math.sin, math.cos, math.min, math.sqrt, math.abs

local TURN, HIGH = rad(-88), rad(47)
local OUT = V(sin(TURN) * cos(HIGH), sin(HIGH), -cos(TURN) * cos(HIGH))
local AT = OUT * 1.36
local FACE = CFrame.new(AT) * CFrame.Angles(rad(6), rad(20), rad(14))
local R, HOLE, APART = 0.62, 0.085, 0.17
local JOY = { star = 1, gift = 1, cheer = 1.2, love = 1, laugh = 0.8 }

local ACTS = {
	{
		"button",
		AT,
		function(s, own)
			local x =
				Act.spring(own, "x", math.clamp(s.jolt.Y * 0.05 + s.air.Z * 0.3, -11, 14), 12, 0.12, s.dt)
			local y =
				Act.spring(own, "y", math.clamp(s.turn * 0.07 + s.jolt.X * 0.05, -12, 12), 12, 0.12, s.dt)
			local joy = JOY[s.event]
			local spin = if joy and s.since < joy then 360 * Act.soft(s.since / joy) else 0
			return FACE.Rotation
				* CFrame.Angles(rad(x + 1.5 * sin(s.time * 1.9)), rad(y), rad(spin))
				* FACE.Rotation:Inverse()
		end,
	},
}

return {
	id = "missingbutton",
	slot = "hat",
	name = "The Missing One",
	set = "readyornot",
	tier = 2,
	channels = { "accent", "hair" },
	make = function(w)
		local act = Act.new(w, ACTS)
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local function put(shape: any, name: string, place: CFrame, more: any?)
			local own = Small.at(w, place.Position, place.Rotation)
			own.name, own.far, own.bind, own.thin, own.line = name, true, act.button, false, 0.034
			own.tones = { tint = Plush.tone }
			for k, v in more or {} do
				own[k] = v
			end
			w:Put(shape, own)
		end
		local light = mix(c.accent, 0xFFFFFF, 0.42)
		local plate = Small.disc(w, {
			{ 0.09, 0.02 },
			{ 0.1, R - 0.18 },
			{ 0.165, R - 0.13 },
			{ 0.175, R - 0.06 },
			{ 0.12, R },
			{ -0.12, R },
			{ -0.175, R - 0.06 },
			{ -0.165, R - 0.13 },
			{ -0.1, R - 0.18 },
			{ -0.09, 0.02 },
		}, c.accent, if far then 9 else 22)
		if not far then
			local function hole(grow: number): any
				return function(x: number, y: number, z: number): number
					return if abs(z) < 0.02
						then -0.1
						else HOLE + grow - sqrt((abs(x) - APART) ^ 2 + (abs(y) - APART) ^ 2)
				end
			end
			local deep = Plush.tone(c.accent)
			-- In the hollow lies the shade of its rim, on the rim a bow of light.
			w.Cut.split(plate, function(x, y, z)
				local r = sqrt(x * x + y * y)
				return if abs(z) < 0.02 or r > R - 0.1
					then -0.05
					else min(sqrt((x + 0.05) ^ 2 + (y + 0.06) ^ 2) - R + 0.2, 0.05)
			end, deep)
			w.Cut.split(plate, function(x, y, z)
				local r, a = sqrt(x * x + y * y), math.deg(math.atan2(y, x))
				return if abs(z) < 0.02
					then -0.1
					else min(0.02 - abs(r - R + 0.055), (46 - abs(a - 52)) * 0.006)
			end, light)
			w.Cut.split(plate, hole(0.018), light)
			w.Cut.split(plate, hole(0), mix(deep, w.ink, 0.72))
		end
		put(plate, "button", FACE)
		-- Two stitches of wool lie across each other, before and behind; one end has come loose.
		for _, face in { -1, 1 } do
			for i, way in { 1, -1 } do
				local a, b = V(-APART * way, -APART, 0.06 * face), V(APART * way, APART, 0.06 * face)
				local up = V(0, 0, (0.075 + 0.035 * (i - 1)) * face)
				put(
					Clay.roll(
						w,
						{ a, a:Lerp(b, 0.16) + up, a:Lerp(b, 0.5) + up * 1.15, a:Lerp(b, 0.84) + up, b },
						0.055,
						{
							colour = if i == 1 then c.hair else mix(c.hair, 0xFFFFFF, 0.2),
							uneven = 0.05,
							sides = 6,
							ends = 0.9,
						}
					),
					"thread",
					FACE,
					{ line = 0.026 }
				)
			end
		end
		if not far then
			put(
				Clay.roll(w, {
					V(APART, -APART, -0.09),
					V(APART + 0.09, -APART - 0.05, -0.17),
					V(APART + 0.2, -APART - 0.02, -0.2),
					V(APART + 0.27, -APART - 0.12, -0.19),
					V(APART + 0.24, -APART - 0.25, -0.17),
				}, 0.03, { colour = c.hair, uneven = 0.06, sides = 5, ends = 1.1 }),
				"thread",
				FACE,
				{ line = 0.02 }
			)
		end
	end,
}
