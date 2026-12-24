--!native
--[[
	Just in Case: a safety pin of brass, made for giants. She holds it in the middle, or it would knock against her head. One arm lies
	shut in the cap. When she uses it, it springs open, thinks about it, and snaps shut. Page: design/hero/lands/plush.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Plush = require(Build.Plush)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local sin, cos, clamp = math.sin, math.cos, math.clamp

local LOW, TOP, APART = -1.38, 1.16, 0.56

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
			lean = 9,
			bones = { { at = V(APART * 0.5, LOW, 0) }, { at = V(APART * 0.5, LOW - 0.16, 0) } },
			move = function(i, s)
				if i == 2 then
					-- Out of the cap, wide open; shut again with a snap that makes it quiver.
					local want = if s.event == "use" and s.since < 0.75 then -34 else 0
					local open = Move.spring(s.own, "open", want, if want == 0 then 30 else 13, 0.22, s.dt)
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
			wire[i + 1] = V(APART * 0.5 + cos(a) * 0.29, LOW + sin(a) * 0.29, 0.1 - 0.2 * i / STEPS)
		end
		table.insert(wire, V(0.01, LOW + 0.27, -0.05))
		for i = 1, 4 do
			table.insert(wire, V(0, LOW + 0.3 + (TOP - LOW - 0.3) * i / 4, 0))
		end
		held:Put(
			Clay.roll(w, wire, 0.082, { colour = bright, uneven = 0, sides = 6, ink = 4, ends = 1 }),
			own("wire")
		)
		-- The other arm: thinner, with a point.
		held:Put(
			Clay.roll(w, {
				V(APART * 0.5 + 0.23, LOW + 0.05, 0.07),
				V(APART - 0.02, LOW + 0.24, 0.03),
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
		-- The cap: of the colour of her wool, one face of light.
		local cap = w.Loft.make({
			{ TOP - 0.24, 0.2, 0.12, 0.12, APART * 0.5 },
			{ TOP - 0.2, 0.42, 0.165, 0.165, APART * 0.5 },
			{ TOP + 0.08, 0.45, 0.185, 0.185, APART * 0.5 },
			{ TOP + 0.3, 0.38, 0.17, 0.17, APART * 0.5 },
			{ TOP + 0.42, 0.14, 0.09, 0.09, APART * 0.5 },
		}, { sides = if far then 7 else 14, crisp = 180, colour = c.hair })
		if not far then
			w.Cut.split(cap, function(x, y, _)
				local u, v = x - APART * 0.5 - 0.02 * (y - TOP), y - TOP - 0.06
				return math.min(0.024 - math.abs(u - 0.15), 0.13 - math.abs(v))
			end, mix(c.hair, 0xFFFFFF, 0.55))
			w.Cut.split(cap, function(_, y)
				return 0.02 - math.abs(y - TOP + 0.17)
			end, Plush.tone(c.hair))
		end
		held:Put(cap, own("cap", { finish = "satin", line = 0.034, tones = { tint = Plush.tone } }))
		-- On the coil hangs a small label.
		if not far then
			held:Put(
				Small.move(w, Plush.label(w, 0xFFFDF6), CFrame.new(APART * 0.5, LOW - 0.17, 0)),
				own("label", { finish = "matt", line = 0.018, tones = false }),
				3
			)
		end
	end,
}
