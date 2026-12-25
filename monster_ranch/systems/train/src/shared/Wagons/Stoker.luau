--!strict
--[[
	Stoker: he wants to fight, head first. He takes aim at whoever is nearest and runs. A kitten he runs over without noticing it, straight into the
	back wall, and then he sees stars; now it needs somebody large who gives him a push. THREE times, and the third time he takes the door with him.
	Whoever stands large in his way is butted back to the beginning.

		state = { phase = "waits" | "aims" | "runs" | "dizzy" | "laughs" | "flies", since, x = his lane, z = where the phase began, n = pushes, slips, open }
		Stoker.at(state, now) -> x, z, u          where he is; u = how much of the phase is over
]]

local Stoker = {
	NEED = 3,
	HOME = 38, -- there he takes aim
	WALL = 8, -- there he runs against
	LONG = { waits = math.huge, aims = 1.9, runs = 0.95, dizzy = 6, laughs = 1.8, flies = 1.3 },
	WIDE = 5, -- half of the lane
	PUSH = 7.5,
}

function Stoker.new(_rng: any): any
	return { phase = "waits", since = 0, x = 0, z = Stoker.HOME, n = 0, slips = 0, open = false }
end

function Stoker.at(state: any, now: number): (number, number, number)
	local long = (Stoker.LONG :: any)[state.phase]
	local u = if long == math.huge then 0 else math.clamp((now - state.since) / long, 0, 1)
	if state.phase == "runs" then
		return state.x, state.z + (Stoker.WALL - state.z) * u, u
	elseif state.phase == "flies" then
		return state.x * (1 - u), state.z + (Stoker.HOME - state.z) * u, u
	elseif state.phase == "laughs" then
		return state.x * (1 - u), state.z + (Stoker.HOME - state.z) * math.max(0, u * 2 - 1), u
	end
	return state.x, state.z, u
end

local function turn(state: any, phase: string, now: number, facts: { any })
	local x, z = Stoker.at(state, now)
	state.x, state.z, state.phase, state.since = x, z, phase, now
	table.insert(facts, { what = phase })
end

function Stoker.step(state: any, bodies: { any }, now: number, _world: any): { any }
	local facts: { any } = {}
	if state.open then
		return facts
	end
	local x, z, u = Stoker.at(state, now)
	local phase = state.phase
	if phase == "waits" then
		if #bodies > 0 then
			turn(state, "aims", now, facts)
		end
	elseif phase == "aims" then
		if u >= 1 then
			local lane, far = 0, math.huge
			for _, body in bodies do
				if not body.pal and z - body.z < far then
					lane, far = body.x, z - body.z
				end
			end
			turn(state, "runs", now, facts)
			state.x = math.clamp(lane, -6, 6)
		end
	elseif phase == "runs" then
		for _, body in bodies do
			if
				not body.pal
				and body.size >= 1
				and math.abs(body.x - x) < Stoker.WIDE
				and math.abs(body.z - z) < 6
			then
				state.slips += 1
				table.insert(facts, { what = "slip", who = body.id, back = 3 })
				turn(state, "laughs", now, facts)
				return facts
			end
		end
		if u >= 1 then
			turn(state, "dizzy", now, facts)
		end
	elseif phase == "dizzy" then
		for _, body in bodies do
			if not body.pal and body.size >= 1 and (body.x - x) ^ 2 + (body.z - z) ^ 2 < Stoker.PUSH ^ 2 then
				state.n += 1
				table.insert(facts, { what = "push", n = state.n, who = body.id })
				turn(state, "flies", now, facts)
				if state.n >= Stoker.NEED then
					state.open = true
					table.insert(facts, { what = "open" })
				end
				return facts
			end
		end
		if u >= 1 then
			turn(state, "laughs", now, facts)
		end
	elseif u >= 1 then
		turn(state, "aims", now, facts)
	end
	return facts
end

function Stoker.hint(state: any, _body: any): any
	if state.phase == "dizzy" then
		return { x = state.x, z = state.z + 3, size = 1 }
	end
	return { x = 0, z = 20, size = 0 }
end

return Stoker
