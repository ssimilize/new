--!strict
--[[
	Sock football: two shoes that lie on the lawn with their mouths open, a rolled sock, two teams, and for each team eight lights in one common
	hand: whoever grows takes from it. Whoever runs into the ball kicks it, harder the larger one is. The ball has a size as well.

	The field: x runs from shoe to shoe (team 1 defends the one at -GOAL, and looks to +x), z across. Rules.lawns gives the middle and the turn.

		Sock.into(lawn, wx, wz) -> x, z          from the world onto the field           Sock.out(lawn, x, z) -> wx, wz
		Sock.new() -> ball                       { x, z, h, vx, vz, vh, size }, h = its foot over the grass, size 0 .. 3
		Sock.step(ball, dt, wide) -> "bounce" | "hat" | 1 | 2 | nil      a number: it is in the shoe of the other side, that team has the goal
		Sock.kick(ball, x, z, vx, vz, size) -> boolean                   somebody of that size runs into it
		Sock.wide(seconds) -> half the mouth of a shoe      they yawn when nothing happens
		Sock.touch(size, ballSize) -> studs      so near the two touch

	now (row.now of the lawn) = { goals = { n, n }, scored = false | team, by = key | false, wide = the clock of the mouths began, hands = { left, left } }
	who[key].team = 1 | 2, who[key].size of the folk
]]
local Config = require(script.Parent.Parent.Config)
local Rules = require(script.Parent.Parent.Rules)

local Sock: any = {
	ROUNDS = 5, -- until somebody has three
	GOALS = 3,
	LONG = 55, -- seconds; then the mouths have opened as wide as they go
	MOST = 80, -- and then it was a draw
	FOLK = 6,
	HAND = 8, -- lights of a team
	GOAL = 45, -- studs from the middle to the mouths
	MOUTH = 9, -- half of it
	YAWN = 17,
	TALL = 17,
	RADIUS = { 1.1, 2.8, 7, 19 }, -- of the ball, by size
	PACE = { 21, 31, 24, 22 }, -- studs a second, by size: a lawn is small
	KICK = { 30, 46, 62, 84 }, -- the least a running body gives it
	REST = 0.3, -- seconds before the same one kicks again
}

local DRAG = { 0.9, 0.62, 0.5, 0.75 } -- a share of its speed each second
local GRAVITY = 70

export type Ball = { x: number, z: number, h: number, vx: number, vz: number, vh: number, size: number }

function Sock.into(lawn: any, wx: number, wz: number): (number, number)
	local s, c = math.sin(lawn.turn), math.cos(lawn.turn)
	local dx, dz = wx - lawn.x, wz - lawn.z
	return dx * c - dz * s, dx * s + dz * c
end

function Sock.out(lawn: any, x: number, z: number): (number, number)
	local s, c = math.sin(lawn.turn), math.cos(lawn.turn)
	return lawn.x + x * c + z * s, lawn.z - x * s + z * c
end

function Sock.new(): Ball
	return { x = 0, z = 0, h = 16, vx = 0, vz = 0, vh = 0, size = 1 }
end

function Sock.wide(seconds: number): number
	return Sock.MOUTH + (Sock.YAWN - Sock.MOUTH) * math.clamp((seconds - 28) / 20, 0, 1)
end

function Sock.touch(size: number, ball: number): number
	return Rules.half(size) + Sock.RADIUS[ball + 1] + 0.8
end

-- One small step of it. The caller cuts long times into pieces (0.05), on both sides the same.
function Sock.step(ball: Ball, dt: number, wide: number): any
	local r = Sock.RADIUS[ball.size + 1]
	local keep = 1 - math.min(DRAG[ball.size + 1] * dt * (if ball.h > 0.05 then 0.3 else 1), 1)
	ball.vx *= keep
	ball.vz *= keep
	ball.vh -= GRAVITY * dt
	local px = ball.x
	ball.x += ball.vx * dt
	ball.z += ball.vz * dt
	ball.h += ball.vh * dt
	local said: any = nil
	if ball.h <= 0 then
		ball.h = 0
		if ball.vh < -12 then
			ball.vh *= -0.45
			said = "bounce"
		else
			ball.vh = 0
		end
	end
	local side = if ball.x > 0 then 1 else -1
	local over = math.abs(ball.x) - (Sock.GOAL - r * 0.5)
	if over > 0 and math.abs(px) <= math.abs(ball.x) and ball.vx * side > 0 then
		if math.abs(ball.z) < wide and ball.h < Sock.TALL then
			if ball.size == 3 then -- too large: it sits on it like a hat, and rolls off again
				ball.vx, ball.vh = -side * 20, 34
				ball.vz = (if ball.z >= 0 then 1 else -1) * 9
				return "hat"
			elseif r < wide + 1 then
				return if side > 0 then 1 else 2
			end
		elseif math.abs(ball.z) < wide + 5 and ball.h < Sock.TALL then -- the rim of the shoe
			ball.x = side * (Sock.GOAL - r * 0.5)
			ball.vx *= -0.7
			return "bounce"
		end
	end
	local far = math.sqrt(ball.x * ball.x + ball.z * ball.z)
	local edge = Config.PLAY + 2 - math.min(r, 9)
	if far > edge then
		local nx, nz = ball.x / far, ball.z / far
		local out = ball.vx * nx + ball.vz * nz
		if out > 0 then
			ball.vx -= 1.75 * out * nx
			ball.vz -= 1.75 * out * nz
			said = if out > 6 then "bounce" else said
		end
		ball.x, ball.z = nx * edge, nz * edge
	end
	return said
end

function Sock.kick(ball: Ball, x: number, z: number, vx: number, vz: number, size: number): boolean
	local dx, dz = ball.x - x, ball.z - z
	local d = math.sqrt(dx * dx + dz * dz)
	if d > Sock.touch(size, ball.size) or ball.h > Rules.half(size) * 3.4 + 1.5 then
		return false
	end
	if d < 0.01 then
		dx, dz, d = 1, 0, 1
	end
	local nx, nz = dx / d, dz / d
	local v = math.sqrt(vx * vx + vz * vz)
	local runs = v > 5
	-- mostly where she runs, a little where it lies from her: one can aim, and a ball that is hit at its side goes aside
	local wx, wz = nx, nz
	if runs then
		wx, wz = nx * 0.45 + vx / v * 0.55, nz * 0.45 + vz / v * 0.55
		local w = math.max(math.sqrt(wx * wx + wz * wz), 0.05)
		wx, wz = wx / w, wz / w
	end
	-- the larger it is, the more it takes to move it
	local heavy = ({ 1.15, 1, 0.72, 0.4 })[ball.size + 1]
	local power = (if runs then math.max(Sock.KICK[size + 1], v * 1.3) else 12) * heavy
	ball.vx, ball.vz = wx * power, wz * power
	ball.vh = (if runs then 9 + size * 6 else 4) * heavy
	return true
end

return Sock
