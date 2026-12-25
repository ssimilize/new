--!strict
--[[
	Folk: those who fill a lawn. Three characters and two more for the larger games; they see late, turn like carts and fall over their paws.
	What somebody wants is said by the game (Games/<Game>); here is only how he gets there.

		Folk.CAST                                        { { key, line, hat, stuff, trait } }, in the order in which they come
		Folk.new(row, x, z, seed) -> body                a body of the lawn with .mind
		Folk.look(body, now, x, z, vx, vz) -> x, z       where he believes that somebody is: he looks only now and then
		Folk.step(body, dt, now, wish)                   wish = { x, z, speed, act? }: a place, how fast; nothing = he stands
		Folk.trip(body, now, seconds?)                   he lies on his nose
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)

type Any = any

local Folk = {}

export type Trait = {
	looks: number, -- seconds between two looks
	turns: number, -- radians a second
	ahead: number, -- seconds he runs before somebody
	slips: number, -- how often a sharp turn is too much for him
	noise: number, -- studs beside it
}

Folk.CAST = {
	-- wants it always, also when everybody else runs: too fast for his own legs
	{
		key = "f_greedy",
		line = "gulperling",
		stuff = "jelly",
		hat = "crown",
		trait = { looks = 0.38, turns = 3.4, ahead = 0.55, slips = 0.5, noise = 2 },
	},
	-- keeps away, takes heart for a moment, and is frightened by what he then has on his head
	{
		key = "f_timid",
		line = "mochibun",
		stuff = "plush",
		hat = "nightcap",
		trait = { looks = 0.3, turns = 4.6, ahead = 0.2, slips = 0.12, noise = 3 },
	},
	-- wherever you are, he is as well
	{
		key = "f_fan",
		line = "pengling",
		stuff = "ink",
		hat = "propeller",
		trait = { looks = 0.55, turns = 4, ahead = 0, slips = 0.25, noise = 4 },
	},
	{
		key = "f_sleepy",
		line = "drizzlet",
		stuff = "plush",
		hat = "sailor",
		trait = { looks = 0.8, turns = 3, ahead = 0.1, slips = 0.2, noise = 5 },
	},
	{
		key = "f_proud",
		line = "budling",
		stuff = "ink",
		hat = "party",
		trait = { looks = 0.32, turns = 5, ahead = 0.35, slips = 0.35, noise = 2 },
	},
}

function Folk.new(row: Any, x: number, z: number, seed: number): Any
	return {
		key = row.key,
		folk = row,
		x = x,
		z = z,
		vx = 0,
		vz = 0,
		yaw = 0,
		size = 0,
		mind = { rng = Rng.new(seed), seen = -1, sx = x, sz = z, down = 0, act = false, mood = 0 },
	}
end

function Folk.look(body: Any, now: number, x: number, z: number, vx: number, vz: number): (number, number)
	local mind, trait = body.mind, body.folk.trait
	if now - mind.seen > trait.looks then
		mind.seen = now
		local rng = mind.rng
		mind.sx = x + vx * trait.ahead + (rng:Next() - 0.5) * 2 * trait.noise
		mind.sz = z + vz * trait.ahead + (rng:Next() - 0.5) * 2 * trait.noise
	end
	return mind.sx, mind.sz
end

function Folk.trip(body: Any, now: number, seconds: number?)
	body.mind.down = now + (seconds or 1.1)
	body.mind.act = "tumble"
end

local function turned(from: number, to: number): number
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

function Folk.step(body: Any, dt: number, now: number, wish: Any?)
	local mind, trait = body.mind, body.folk.trait
	local v = math.sqrt(body.vx ^ 2 + body.vz ^ 2)
	if now < mind.down then
		wish = nil
	else
		mind.act = wish and wish.act or false
	end
	local want, top = body.yaw, 0
	if wish and wish.x then
		local dx, dz = wish.x - body.x, wish.z - body.z
		local d = math.sqrt(dx * dx + dz * dz)
		if d > 0.8 then
			want, top = math.atan2(-dx, -dz), math.min(wish.speed, d * 4)
		end
	end
	local off = turned(body.yaw, want)
	if top > 0 then
		-- Round a sharp corner at full speed: sometimes the paws go on where they were going.
		if v > 14 and math.abs(off) > 1.9 and body.size < 2 and mind.rng:Next() < trait.slips * dt * 6 then
			Folk.trip(body, now)
		end
		local heavy = 1 - body.size * 0.18
		body.yaw += math.clamp(off, -trait.turns * heavy * dt, trait.turns * heavy * dt)
		top *= math.max(math.cos(off), 0.25) -- he has to slow down for it
	end
	local rate = if now < mind.down then 1.6 elseif top > v then 5 else 7
	v += (top - v) * math.min(rate * dt, 1)
	body.vx, body.vz = -math.sin(body.yaw) * v, -math.cos(body.yaw) * v
	body.x += body.vx * dt
	body.z += body.vz * dt
end

return Folk
