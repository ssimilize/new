--!strict
--[[
	Jars: three jars full of Big, and a door with three glass eyes: each shows how large the jar before it should be. Shrink one, and its light is in
	your hand; let another grow. Nothing is lost, there is always just enough.

		state = { jars = { { key, x, z, natural, want } }, open }
		world.size(key) -> size
]]

local Rules = require(game:GetService("ReplicatedStorage").Content.Big)

local Jars = { CAP = 2 }

-- natural, want: the same lights before and after
local ROUNDS = {
	{ { 2, 0, 0 }, { 1, 1, 1 } },
	{ { 1, 1, 1 }, { 0, 2, 0 } },
	{ { 2, 0, 1 }, { 1, 2, 0 } },
	{ { 0, 2, 0 }, { 1, 1, 1 } },
	{ { 1, 0, 2 }, { 2, 1, 0 } },
	{ { 0, 2, 1 }, { 2, 0, 1 } },
}

function Jars.new(rng: any, name: string): any
	local round, jars = ROUNDS[rng:Int(1, #ROUNDS)], {}
	for n = 1, 3 do
		jars[n] = {
			key = `r_{name}_{n}`,
			x = (n - 2) * 6.6,
			z = 25 + (if n == 2 then 4 else 0),
			natural = round[1][n],
			want = round[2][n],
		}
	end
	return { jars = jars, open = false }
end

function Jars.step(state: any, _bodies: { any }, _now: number, world: any): { any }
	if state.open then
		return {}
	end
	for _, jar in state.jars do
		if world.size(jar.key) ~= jar.want then
			return {}
		end
	end
	state.open = true
	return { { what = "open" } }
end

function Jars.hint(state: any, _body: any, world: any): any
	for _, sign in { -1, 1 } do
		for _, jar in state.jars do
			local size = world.size(jar.key)
			if (jar.want - size) * sign > 0 then
				return { x = jar.x, z = jar.z - 7, key = jar.key, to = jar.want }
			end
		end
	end
	return nil
end

function Jars.lights(jars: { any }, what: string): number
	local n = 0
	for _, jar in jars do
		n += Rules.cost(jar[what])
	end
	return n
end

return Jars
