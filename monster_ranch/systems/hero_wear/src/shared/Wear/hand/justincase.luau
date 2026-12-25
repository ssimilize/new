--!native
--[[
	Just in Case: a safety pin of brass, made for giants. She holds it in the middle, or it would knock against her head. It stands
	open, its point beside its cap: shut it was a paddle. When she uses it, it snaps shut like a crocodile, and springs open again
	after a while. Page: design/hero/lands/plush.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Plush = require(Build.Plush)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local sin, cos, clamp = math.sin, math.cos, math.clamp

local LOW, TOP, APART = -1.3, 1.16, 0.56
local OPEN = 23 -- degrees

return {
	id = "justincase",
	slot = "hand",
	name = "Just in Case",
	set = "readyornot",
	tier = 3,
	sound = "clank",
	channels = { "metal", "hair", "accent" },
	make = function(w)
		local c, mix, Move = w.colours, w.Colour.mix, w.Move
		local far = w.far
		local held
		held = Held.new(w, {
			lean = 32,
			bones = { { at = V(APART * 0.5, LOW, 0) }, { at = V(APART * 0.5, LOW - 0.24, 0) } },
			move = function(i, s)
				if i == 2 then
					-- Wide open, it quivers with every step; shut with a snap.
					local shut = s.event == "use" and s.since > 0.12 and s.since < 0.95
					local want = if shut
						then 0
						else -OPEN - clamp(math.abs(s.jolt.Y) * 0.05 + math.abs(s.jolt.X) * 0.04, 0, 8)
					if s.event == "use" and s.since <= 0.12 then
						want -= 12
					end
					local open = Move.spring(s.own, "open", want, if shut then 34 else 14, 0.2, s.dt)
					return CFrame.Angles(0, 0, math.rad(math.min(open, 2)))
				end
				local swing =
					Move.spring(s.own, "swing", clamp(s.jolt.X * 0.1 - s.turn * 0.1, -40, 40), 9, 0.1, s.dt)
				return CFrame.Angles(0, 0, math.rad(swing + 4 * sin(s.time * 2)))
			end,
		})
		local steel = { line = 0.028, thin = false, far = true, finish = "gold" }
		local function own(name: string, more: any?): any
			local put = table.clone(steel) :: any
			put.name = name
			for k, v in more or {} do
				put[k] = v
			end
			return put
		end
		local brass, shine = c.metal, mix(c.metal, 0xFFFFFF, 0.72)
		local function bright(t: number): number
			return if (t > 0.5 and t < 0.64) or (t > 0.7 and t < 0.74) then shine else brass
		end
		-- The coil at the lower end, and the arm in her fist that goes up from it: one wire.
		local wire = {}
		local STEPS = if far then 5 else 13
		for i = 0, STEPS do
			local a = math.rad(-20 - 400 * i / STEPS)
			wire[i + 1] = V(APART * 0.5 + cos(a) * 0.36, LOW + sin(a) * 0.36, 0.1 - 0.2 * i / STEPS)
		end
		table.insert(wire, V(-0.02, LOW + 0.34, -0.05))
		for i = 1, 4 do
			table.insert(wire, V(0, LOW + 0.4 + (TOP - LOW - 0.4) * i / 4, 0))
		end
		held:Put(
			Clay.roll(w, wire, 0.082, { colour = bright, uneven = 0, sides = 6, ink = 4, ends = 1 }),
			own("wire")
		)
		-- The other arm: thinner, with a point.
		held:Put(
			Clay.roll(w, {
				V(APART * 0.5 + 0.31, LOW + 0.05, 0.07),
				V(APART + 0.02, LOW + 0.3, 0.03),
				V(APART, LOW + 0.6, 0),
				V(APART, TOP - 0.6, 0),
				V(APART - 0.01, TOP - 0.04, 0),
				V(APART - 0.02, TOP + 0.16, 0),
			}, function(t)
				return if t > 0.9 then 0.014 else 0.068
			end, { colour = bright, uneven = 0, sides = 6, ink = 4, ends = 1 }),
			own("point"),
			2
		)
		-- The cap: a hood of the same brass that ends in a curl on the side of the point, a heart stamped through it to the lining.
		local x0 = APART * 0.5
		local cap = w.Loft.make({
			{ TOP - 0.2, 0.3, 0.12, 0.12, x0 - 0.03 },
			{ TOP - 0.16, 0.36, 0.15, 0.15, x0 },
			{ TOP + 0.06, 0.4, 0.165, 0.165, x0 + 0.01 },
			{ TOP + 0.26, 0.36, 0.15, 0.15, x0 + 0.02 },
			{ TOP + 0.38, 0.2, 0.09, 0.09, x0 + 0.02 },
		}, { sides = if far then 7 else 14, crisp = 180, colour = brass })
		if not far then
			w.Cut.split(cap, function(x, y, _)
				local u, v = math.abs(x - x0), y - TOP - 0.1
				return math.max(
					0.064 - math.sqrt((u - 0.052) ^ 2 + (v - 0.03) ^ 2),
					math.min(0.112 - u + math.min(v, 0), 0.03 - v)
				)
			end, c.hair)
			w.Cut.split(cap, function(x, y, _)
				local u, v = x - x0 + 0.22, y - TOP - 0.06
				return math.min(0.03 - math.abs(u + 0.12 * v), 0.13 - math.abs(v))
			end, shine)
		end
		held:Put(cap, own("cap", { line = 0.034 }))
		held:Put(
			Clay.roll(w, {
				V(x0 + 0.3, TOP - 0.13, 0),
				V(x0 + 0.37, TOP - 0.2, -0.02),
				V(x0 + 0.31, TOP - 0.27, -0.03),
				V(x0 + 0.24, TOP - 0.22, -0.03),
			}, 0.052, { colour = brass, uneven = 0, sides = 5, ink = 4, ends = 1 }),
			own("curl")
		)
		-- On the coil hangs a small label.
		if not far then
			held:Put(
				Small.move(w, Plush.label(w, 0xFFFDF6), CFrame.new(APART * 0.5, LOW - 0.24, 0)),
				own("label", { finish = "matt", line = 0.018, tones = false }),
				3
			)
		end
	end,
}
