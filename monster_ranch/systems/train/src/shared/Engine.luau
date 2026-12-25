--!strict
--[[
	Engine: the machine that swallows Big. It breathes through a mouth that is now small, now large; the trick of a monster of that size goes down
	the wrong way. Hic. Three of them, and it cannot keep anything any more.

		state = { mouths = { size, size, size }, n = hiccups so far, at = unix of the last, users = { [who] = true }, open }
		Engine.cast(state, body, now) -> fact | nil      { what = "hic", n } | { what = "burp" } (the wrong size: it only smacks its lips) | nil: too far
]]

local Engine = { AT = { x = 0, z = 34 }, REACH = 26, AGAIN = 0.8 }

function Engine.new(rng: any): any
	local first = rng:Int(0, 1)
	return {
		mouths = { first, 1 - first, if rng:Chance(0.5) then first else 1 - first },
		n = 0,
		at = 0,
		users = {},
		open = false,
	}
end

function Engine.cast(state: any, body: any, now: number): any
	if state.open or now - state.at < Engine.AGAIN then
		return nil
	elseif (body.x - Engine.AT.x) ^ 2 + (body.z - Engine.AT.z) ^ 2 > Engine.REACH ^ 2 then
		return nil
	elseif body.size ~= state.mouths[state.n + 1] then
		return { what = "burp", who = body.id, size = body.size }
	end
	state.n += 1
	state.at = now
	state.users[body.id] = true
	state.open = state.n >= #state.mouths
	return { what = "hic", n = state.n, who = body.id }
end

function Engine.hint(state: any, _body: any): any
	return if state.open then nil else { x = 0, z = 18, size = state.mouths[state.n + 1], cast = true }
end

return Engine
