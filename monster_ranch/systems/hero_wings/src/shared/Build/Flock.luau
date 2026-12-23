--!native
--[[
	Flock: things that hang in the air on both sides of her and are her wings all the same: shards, cranes, leaves, clouds.

		Flock.chain(w, {
			name
			items   { { at = Vector3 standing, fly = Vector3 in the flight?, dive = Vector3? } ... }     her right side
			limbs   { { from = n, at = Vector3, move = fn(s) -> CFrame } }     a joint on thing n: a wing of a crane
			bob 0.07, slow 1.9 (how they hang in the air), row 0.34 (how far a stroke carries them), lag 0.5
			tilt 60 (how far they turn to whoever flies behind), sway 7, quick 10, spin 0
		}) -> chains by side, on(n) -> bind          a limb is n = #items + its number

	Without `fly` the outline she has standing is laid flat, a little wider.
]]
type Any = any

local Flock = {}

local V = Vector3.new

function Flock.chain(w: Any, o: Any): (any, any)
	local Move = w.Move
	local items, limbs = o.items, o.limbs or {}
	local many = #items
	local bob, slow, row, lag = o.bob or 0.07, o.slow or 1.9, o.row or 0.34, o.lag or 0.5
	local tilted, swing, fast, spin = o.tilt or 60, o.sway or 7, o.quick or 10, o.spin or 0
	local fly, down = {}, {}
	for n, one in items do
		local at: Vector3 = one.at
		fly[n] = one.fly or V(at.X * 1.2, 2.15, (at.Y - 2.45) * 1.05 + 0.4)
		down[n] = one.dive or V(at.X * 0.72, 2.2, (at.Y - 2.45) * 0.55 + 0.7)
	end
	local chains = {}
	for side = 1, -1, -2 do
		local flip = V(side, 1, 1)
		local points, from = {}, {}
		for n, one in items do
			points[n], from[n] = one.at * flip, 0
		end
		for n, one in limbs do
			points[many + n], from[many + n] = one.at * flip, one.from
		end
		table.insert(points, items[1].at * flip + V(0, 0.5, 0))
		chains[side] = w:Chain({
			name = o.name,
			kind = "own",
			side = side,
			above = "waist",
			points = points,
			from = from,
			move = function(i: number, s: any): CFrame
				if i > many then
					return limbs[i - many].move(s)
				end
				local own, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
				local strong = s.beat / 24 * flat * (1 - dive)
				local rest: Vector3 = items[i].at
				local stroke = Move.beat(s.phase - lag * (i - 1)) * strong
				local air: Vector3 = fly[i] + V(0.1 * stroke, 0, row * stroke)
				local goal = rest:Lerp(air:Lerp(down[i], dive), flat)
				goal += V(
					0,
					bob * math.sin(t * slow - i * 0.9 - (if k < 0 then 0.6 else 0)) * (1 - 0.6 * flat),
					0
				)
				goal += s.air * 0.004 + V(0.08 * s.open, 0.03 * s.open, 0)
				local quick = fast - (i % 4) * 1.1
				local at = V(
					Move.spring(own, i * 5, goal.X - s.turn * 0.0035 * k, quick, 0.5, dt),
					Move.spring(own, i * 5 + 1, goal.Y, quick, 0.5, dt),
					Move.spring(own, i * 5 + 2, goal.Z, quick, 0.5, dt)
				)
				local tip = Move.spring(own, i * 5 + 3, flat * (tilted + (84 - tilted) * dive), 9, 0.5, dt)
				local turn = swing * math.sin(t * slow * 0.7 - i * 1.3) * (1 - 0.6 * flat)
				return CFrame.new((at - rest) * V(k, 1, 1))
					* Move.turn(tip, 0, 0)
					* Move.turn(0, turn + spin * t * k, k * (turn * 0.5 + 12 * stroke))
			end,
		})
	end
	return chains,
		function(n: number): any
			return function(x: number, _, _, to: { number }): number
				to[1], to[2] = chains[if x > 0 then 1 else -1].bones[n], 1
				return 1
			end
		end
end

return Flock
