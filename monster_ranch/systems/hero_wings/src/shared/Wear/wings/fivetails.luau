--!native
--[[
	Lantern Fox: five fluffy tails, each with a flame at its end, spread like a fan. They never move together: a wave runs
	from the middle to the outside, and when she stands still for long one of them flicks. In the flight the fan opens to who
	flies behind her and rows, the outer ones last. In a dive it closes to a torch.
]]
local Build = script.Parent.Parent.Parent.Build
local Brush = require(Build.Brush)

local V = Vector3.new

-- The right half and the one in the middle. fly = where it points in the flight, and to which side its tip bends.
local TAILS = {
	{
		id = 1,
		path = {
			V(0.2, 2.45, 0.62),
			V(0.62, 3.26, 0.92),
			V(1.06, 3.76, 1.12),
			V(1.45, 4.1, 1.26),
			V(1.44, 4.86, 1.36),
		},
		wide = { 0.12, 0.28, 0.42, 0.45, 0.36, 0.19, 0 },
		fly = { V(0.62, 0.1, 1), V(-0.4, 0.1, 1) },
	},
	{
		id = 2,
		path = {
			V(0.24, 2.1, 0.62),
			V(0.86, 2.56, 1.05),
			V(1.5, 2.7, 1.5),
			V(2.05, 3.02, 1.82),
			V(2.14, 4.02, 2.0),
		},
		wide = { 0.13, 0.36, 0.54, 0.57, 0.44, 0.22, 0 },
		fly = { V(1, 0.1, 0.12), V(0, 0.1, 1) },
	},
	{
		id = 3,
		path = { V(0, 2.0, 0.62), V(0, 1.86, 1.2), V(0, 2.02, 1.78), V(0, 2.52, 2.14), V(0, 3.32, 2.2) },
		wide = { 0.14, 0.34, 0.52, 0.58, 0.5, 0.3, 0 },
		fly = { V(0, -0.75, 0.75), V(0, 0.5, 1) },
	},
}

local function frame(way: Vector3, bend: Vector3): CFrame
	return CFrame.lookAt(Vector3.zero, way, bend)
end

return {
	id = "fivetails",
	slot = "wings",
	name = "Lantern Fox",
	set = "foxlantern",
	tier = 4,
	channels = { "hair", "tip" },
	make = function(w)
		local c, Move, soft = w.colours, w.Move, w.Bind.soft
		for _, tail in TAILS do
			local path, id = tail.path, tail.id
			local middle = path[1].X == 0
			local chains = {}
			for side = 1, if middle then 1 else -1, -2 do
				local flip = V(side, 1, 1)
				local points = { path[1] * flip, path[3] * flip, path[4] * flip, path[5] * flip }
				local rest = frame((path[3] - path[1]) * flip, (path[5] - path[3]) * flip)
				local open = frame(tail.fly[1] * flip, tail.fly[2] * flip) * rest:Inverse()
				chains[side] = w:Chain({
					name = "tail" .. id,
					kind = "own",
					side = side,
					above = "waist",
					points = points,
					from = { 0, 1, 2 },
					move = function(i: number, s: any): CFrame
						local own, flat, dt, t = s.own, s.flat, s.dt, s.time
						local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
						local late = (if middle then 0 else 3 - id) * 0.7
							+ (i - 1) * 0.75
							+ (if side < 0 then 0.5 else 0)
						local stroke = Move.beat(s.phase - late) * s.beat / 24 * flat * (1 - dive)
						local calm = 1 - 0.55 * flat
						-- Up and down, and from side to side, each with its own time.
						local nod = math.sin(t * 1.5 - late) * (1.6 + 1.5 * i) * calm
						local sway = math.sin(t * 1.05 - late * 1.2 + id) * (1.8 + 1.7 * i) * calm
						-- One flick, now this tail, now that one.
						local turn = (t + id * 3.7 + (if side < 0 then 6.1 else 0)) % 13
						local flick = if turn < 0.9 and i > 1
							then math.sin(turn / 0.9 * math.pi * 2) * 15 * calm
							else 0
						local pull =
							Move.spring(own, "pull", math.clamp(s.turn * 0.08, -15, 15), 9 - i, 0.4, dt)
						local drop =
							Move.spring(own, "drop", math.clamp(s.jolt.Y * 0.06, -16, 16), 10 - i, 0.3, dt)
						local bend = Move.turn(-nod - drop - 13 * stroke, 0, side * (sway + flick) + pull)
						if i > 1 then
							return bend
						end
						local fly = Move.spring(own, "fly", flat, 8 - 0.8 * id, 0.55, dt)
						local shut = Move.spring(own, "shut", dive, 9, 0.7, dt)
						local wide = CFrame.new():Lerp(open, math.clamp(fly, -0.1, 1.12))
						return CFrame.new(0, 0.35 * fly, 0.1 * fly)
							* Move.turn(8 * shut, 0, side * (if middle then 0 else 20 * shut - 5 * s.open))
							* wide
							* bend
					end,
				})
			end
			local brush = Brush.make(w, {
				path = path,
				wide = tail.wide,
				sides = if w.far then 6 else 14,
				rings = if w.far then 7 else 15,
				colour = c.hair,
				tip = c.tip,
				from = 0.75,
				teeth = 5,
				bite = 0.17,
				pair = not middle,
			})
			w:Put(brush.shape, {
				name = "tail" .. id,
				pair = not middle,
				finish = "matt",
				far = true,
				tones = { drawn = brush.drawn, level = 0, shine = 0, depth = 0.7 },
				bind = function(x, y, z, out)
					local bones = chains[if x < 0 and not middle then -1 else 1].bones
					local at = brush.near(x, y, z) * 2.4
					local n = if at < 1 then 1 else 2
					local share = soft(n - 0.45, n + 0.45, at)
					out[1], out[2], out[3], out[4] = bones[n], 1 - share, bones[n + 1], share
					return 2
				end,
			})
		end
	end,
}
