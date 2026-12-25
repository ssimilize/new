--!native
--[[
	Garlic Press: hair pushed through holes. Round strings come out of her head, bend over and end in a soft tip that rolls up a little; no lock,
	no point, no parting. (Cut off blunt they were slats of wood.) All of it shakes after her head on twos. Page: design/hero/lands/clay.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Tone = require(Build.Tone)
local Clay = require(Systems.HeroWear.Build.Clay)
local V = Vector3.new
local rad, sin, cos, max = math.rad, math.sin, math.cos, math.max

local OWN = 0x86C740 -- the hair it was drawn in

-- Rows of holes: { height (degrees up the head), how many, first turn, how long, how far out }. The front ones are shorter: they end over
-- the brows.
local ROWS = {
	{ 80, 2, 20, 0.95, 0.44 },
	{ 58, 8, 0, 1.12, 0.46 },
	{ 35, 11, 14, 1.2, 0.4 },
	{ 12, 13, 0, 1.1, 0.32 },
	{ -11, 13, 12, 0.88, 0.25 },
	{ -31, 10, 0, 0.52, 0.2 },
}

return {
	id = "garlicpress",
	slot = "hair",
	name = "Garlic Press",
	set = "byhand",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.72, side = 0.36, shade = 0.12 },
	cap = { back = -0.72, lift = 0.05, cell = 0.24, ink = false, ring = 200, ears = false },
	back = function(w, _hair)
		local c, HEAD = w.colours, w.M.head
		local far, near = w.far, w.Head.near
		local _, whole = Act.heap(w, { quick = 11, much = 0.9 })
		local shade = Tone.mix(w, OWN, c.hair, Clay.tone(c.hair), 1)
		local n = 0
		for r, row in ROWS do
			local many = if far then math.ceil(row[2] / 2) else row[2]
			for i = 1, many do
				local turn = row[3] + 360 * (i - 1) / many
				local a = (turn + 180) % 360 - 180
				-- Low down there are none before her face.
				if
					(r == 4 and math.abs(a) < 66)
					or (r == 5 and math.abs(a) < 88)
					or (r == 6 and math.abs(a) < 112)
				then
					continue
				end
				n += 1
				local odd = sin(n * 2.4)
				local e = rad(row[1] + 4 * odd)
				local way = V(sin(rad(a)) * cos(e), sin(e), -cos(rad(a)) * cos(e))
				local front = math.clamp((-way.Z - 0.35) / 0.4, 0, 1)
				local long = row[4] * (1 + 0.13 * sin(n * 1.7)) * (1 - 0.5 * front)
				local out = row[5] * (1 + 0.2 * odd)
				-- From the scalp straight out, then over, then down; never into the head.
				local foot = w.Hair.at(a, row[1] + 4 * odd, -0.02) - HEAD
				local flat = V(way.X, 0, way.Z)
				flat = if flat.Magnitude > 0.1 then flat.Unit else V(sin(n * 2), 0, cos(n * 2))
				local lean = flat:Cross(V(0, 1, 0)) * (0.12 * odd)
				local up = max(way.Y, 0)
				local path = {
					foot,
					foot + way * (out * 0.75) + V(0, 0.14 + 0.12 * up, 0),
					foot + flat * (out * (0.8 + 0.7 * up)) + way * (out * 0.35) + V(0, 0.13 * up, 0) + lean,
					foot + flat * (out * (1.0 + 1.0 * up)) + V(0, -long * 0.42, 0) + lean * 1.6,
					foot + flat * (out * (0.95 + 1.0 * up)) + V(0, -long * 0.85, 0) + lean * 1.8,
				}
				for k = 3, 5 do
					local p = path[k]
					for _ = 1, 6 do
						local d = near(p.X, p.Y, p.Z)
						if d > 0.17 then
							break
						end
						p += V(p.X, 0, p.Z).Unit * (0.18 - d)
					end
					-- (Nor beside her eye: from the side one looks at a face, not at a curtain.)
					if (front > 0.4 or p.Z < -0.44) and p.Y < 0.5 then
						p = V(p.X, 0.5 + 0.03 * odd, p.Z)
					end
					path[k] = p
				end
				-- The tip rolls up, away from her head, now to one side, now to the other.
				local tip = path[5]
				path[6] = tip
					+ flat * 0.17
					+ flat:Cross(V(0, 1, 0)) * (if n % 2 == 0 then 0.07 else -0.07)
					+ V(0, -0.02 + 0.05 * odd, 0)
				local places = {}
				for k, p in w.Lock.along(w.Lock.soft(path, 4), if far then 3 else 6) do
					places[k] = HEAD + p
				end
				local tone = if n % 5 == 0 then c.tip elseif n % 5 == 3 then shade else c.hair
				w:Put(
					Clay.roll(w, places, 0.145 * (1 + 0.1 * odd), {
						colour = tone,
						sides = 7, -- (No more: this mop is worn behind other fronts, and together they may weigh 10,000.)
						ink = 4,
						ends = 0.68,
						soft = true,
						uneven = 0.12,
						seed = n,
					}),
					{
						name = "string",
						bind = whole(places[#places - 2]),
						home = "neck",
						tones = { tint = Clay.tone },
						line = 0.026,
						thin = false,
						far = true,
					}
				)
			end
		end
	end,
	front = function() end, -- (all of it is one mop)
}
