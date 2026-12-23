--# selene: allow(mixed_table)
--[[
	Stories: how a line of the workshop evolves in its own way, instead of the ball of light (Show). Every story is written
	after the line's Story.luau there, but plays with one body: the old one goes in, the new one comes out.

		Stories[line] = {
			start(critter, show) -> tale          everything it wants to remember
			step(critter, tale, t, dt)            t runs from 0 to 1; at 1 she bursts out
			after(critter, tale) -> fn(dt) -> done?   lives on in the new body, also when the show is over
		}
]]

local Stories = {}

local clamp, exp, max, min, sin = math.clamp, math.exp, math.max, math.min, math.sin

local function smooth(a: number, b: number, x: number): number
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- ─── The thunder kittens ─────────────────────────────────────────────────────────────
-- The cloud at the end of the tail swallows her, a storm rages in it, she looks out once more, and it bursts.

local LONG = 6 -- seconds in the workshop
local CUES = {
	{ 0.30, play = "lookAround" },
	{ 1.10, play = "surprised", mark = "charge" },
	{ 2.05, mark = "cushion", second = "shock" },
	{ 2.90, mark = "strikeL" },
	{ 3.50, mark = "cushion" },
	{ 4.10, mark = "strikeR" },
	{ 4.75, mark = "cushion" },
	{ 5.15, mark = "strikeL" },
	{ 5.90, mark = "strike" },
}

local kittens = {}
Stories.staticat = kittens

function kittens.start(critter, show)
	local puppet = critter.puppet
	local size, middle = Vector3.new(0.5, 0.35, 0.5), Vector3.zero
	for _, one in puppet.rigid do
		if one.name == "cloud" then
			size, middle = one.size, one.mid
		end
	end
	local solver = puppet.solver
	local tall = if critter.form >= 3 then 2.3 else 1.28 -- the towers of the third form hide nothing
	local small = max(tall / size.Y, 1.12 / size.X)
	return {
		next = 1,
		castle = critter.form >= 3,
		small = small,
		large = small * max(1, show.tall / critter.height),
		high = size.Y,
		base = middle.Y - size.Y / 2 - (if solver.at.cloud then solver.at.cloud.Y else 0),
	}
end

function kittens.step(critter, tale, share: number)
	local puppet = critter.puppet
	local player, solver = puppet.player, puppet.solver
	local t = share * LONG
	local x = player.extra
	if not x then
		x = {}
		player.extra = x
	end
	while CUES[tale.next] and t >= CUES[tale.next][1] do
		local cue = CUES[tale.next]
		tale.next += 1
		if cue.play and player.clips[cue.play] then
			player:Play(cue.play)
		end
		if cue.mark then
			puppet:Spark(cue.mark)
		end
		if cue.second then
			puppet:Spark(cue.second)
		end
	end
	local L = solver.leg
	local up, down = smooth(0.7, 1.5, t), smooth(1.75, 2.05, t) ^ 2
	local grow = smooth(3.3, 5.4, t)
	local since = max(t - 2.05, 0)
	local gulp = 0.22 * exp(-since * 4) * sin(since * 16) -- it lands on her and wobbles
	local churn = down * (0.05 * sin(t * 9) + 0.04 * sin(t * 14.3)) * (1 + grow)
	local size = 1 + (tale.small * 0.55 - 1) * smooth(0.8, 1.7, t) * (1 - down) + (tale.small - 1) * down
	size += (tale.large - tale.small) * grow
	size *= 1 + gulp + churn - 0.30 * smooth(5.62, 5.92, t) -- draws itself together before it bursts
	x.over, x.puff = up, (size - 1) * up
	x.cz = down * -0.45 * solver.at.head.Z / L
	x.cloudTurn = down * (t - 1.75) * 70
	x.gloom = smooth(0.8, 1.8, t)
	x.rain = smooth(1.2, 1.7, t) * (1 - down)
	-- She looks out on top once more and is pulled in again.
	local out = smooth(2.55, 2.75, t) * (1 - smooth(3.25, 3.36, t))
	local top = -0.06 + tale.high * size * (if tale.castle then 0.5 else 1)
	x.ry = (top - 0.42) * out / L * (1 + 0.03 * sin(t * 20) * out)
	x.gz = if tale.castle then 1.45 * out else 0
	local under = 1.35 * (1 - down) - 0.06 * down
	x.cy = (under - solver.over.Y - tale.base * size) / L * up - x.ry * up
	x.cz -= x.gz
	x.squash = -0.6 * down * (1 - out) + 0.7 * out
	x.FLy, x.FRy, x.FLx, x.FRx = 1.0 * out, 1.1 * out, 0.4 * out, 0.4 * out
end

function kittens.after(critter)
	local puppet = critter.puppet
	local player, solver = puppet.player, puppet.solver
	local x: any = {}
	player.extra = x
	puppet:Spark("vanish")
	puppet:Spark("zapstars")
	puppet:Spark("storms")
	if critter.form == 4 then
		puppet:Spark("focus", 0, 2)
	end
	local u, fell = 0, 0
	return function(dt: number): boolean
		u += dt
		local s = 1 - smooth(0, 0.35, u)
		x.over, x.cy = s, -0.2 * s
		x.puff = -0.6 * s + 0.35 * sin(min(u * 8, math.pi)) * (1 - s)
		if critter.form < 4 then
			if u > 0.9 then
				player.extra = nil
				return true
			end
			return false
		end
		-- Only a mega: her drums come down one by one, and then she claps.
		local n = clamp((u - 0.7) / 0.16, 0, 8)
		solver.fallen = n
		if math.floor(n) > fell then
			fell = math.floor(n)
			player.hit, player.pulse = fell, 1
			solver.kick[fell] = { x = 0, v = 9 }
			puppet:Spark(if fell == 8 then "strike" else "don")
		end
		if u > 2.2 then
			solver.fallen, player.extra = nil, nil
			if not critter.goal and (not critter:Doing() or critter:Doing() == "proud") then
				critter:Own("thunderclap")
			end
			return true
		end
		return false
	end
end

return Stories
