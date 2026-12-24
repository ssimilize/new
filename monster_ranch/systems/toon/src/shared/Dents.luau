--!strict
--[[
	Dents: four prints in a row, for a kitten, a horse, a house and a hill. Who stands in the one that fits makes it hum, and it hums on for
	a while; all four at once are a chord.

		Dents.fits(x, z, size) -> 1..4 | nil
		Dents.new() -> state = { till = { number, 4 }, who = { any, 4 }, rests }
		Dents.step(state, now, bodies = { { who, x, z, size } }) -> changed, chord = { who } | nil       everybody who made one hum, once
]]
local Config = require(script.Parent.Config)

local Dents = {}

function Dents.fits(x: number, z: number, size: number): number?
	local dent = Config.DENTS[size + 1]
	local dx, dz = x - dent.x, z - dent.z
	return if dx * dx + dz * dz <= dent.r * dent.r then size + 1 else nil
end

function Dents.new(): any
	return { till = { 0, 0, 0, 0 }, who = {}, rests = 0 }
end

function Dents.step(state: any, now: number, bodies: { any }): (boolean, { any }?)
	local changed = false
	for i = 1, 4 do
		if state.till[i] > 0 and state.till[i] <= now then
			state.till[i], state.who[i] = 0, nil
			changed = true
		end
	end
	if now < state.rests then
		return changed, nil
	end
	for _, body in bodies do
		local i = Dents.fits(body.x, body.z, body.size)
		if i then
			changed = changed or state.till[i] == 0
			state.till[i], state.who[i] = now + Config.HUMS, body.who
		end
	end
	for i = 1, 4 do
		if state.till[i] == 0 then
			return changed, nil
		end
	end
	local all = {}
	for i = 1, 4 do
		if not table.find(all, state.who[i]) then
			table.insert(all, state.who[i])
		end
		state.till[i], state.who[i] = 0, nil
	end
	state.rests = now + Config.RESTS
	return true, all
end

return Dents
