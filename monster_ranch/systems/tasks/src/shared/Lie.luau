--!strict
--[[
	Lie: lying still while many small feet walk over you. The same machine runs on the server, which believes it, and on the
	phone of whoever lies there, which must not wait for it.

	The one who lies holds. Then they walk. Feet tickle: at the giggles of the plan everybody stops, the belly shakes, and
	she has WINDOW seconds to let go and laugh a little. Whoever goes on holding bursts: everybody hops high, that takes longer, and
	nobody falls. Then hold again.

		local state = Lie.new(now)
		Lie.hold(state, plan, now, on, grace?)      finger down or up
		Lie.step(state, plan, now, grace?) -> done  plays it up to now
		Lie.walked(state, now) -> seconds the walkers have walked

	plan = { giggles = { seconds walked, rising }, total = seconds walked until the last one is across }
	state = { mode, walked, at, till, next, holding, bursts }      mode "rest" "walk" "tickle" "laugh" "burst" "done"
	A state is only numbers and words, so it travels as it is.
]]

export type Plan = { giggles: { number }, total: number }
export type State = {
	mode: string,
	walked: number,
	at: number, -- when `walked` was true
	till: number, -- when a tickle, laugh or burst is over
	next: number, -- which giggle comes next
	holding: boolean,
	bursts: number,
}

local Lie = {}

Lie.WINDOW = 1.1
Lie.LAUGH = 0.7
Lie.BURST = 1.9
Lie.GRACE = 0.25 -- what the way to the server may cost

function Lie.new(now: number): State
	return { mode = "rest", walked = 0, at = now, till = 0, next = 1, holding = false, bursts = 0 }
end

function Lie.walked(state: State, now: number): number
	return if state.mode == "walk" then state.walked + math.max(0, now - state.at) else state.walked
end

local function go(state: State, now: number)
	state.mode = if state.holding then "walk" else "rest"
	state.at = now
end

function Lie.step(state: State, plan: Plan, now: number, grace: number?): boolean
	while true do
		if state.mode == "walk" then
			local goal = plan.giggles[state.next] or plan.total
			local when = state.at + goal - state.walked
			if now < when then
				return false
			end
			state.walked, state.at = goal, when
			if plan.giggles[state.next] then
				state.mode, state.till = "tickle", when + Lie.WINDOW
			else
				state.mode = "done"
			end
		elseif state.mode == "tickle" then
			if now < state.till + (grace or 0) then
				return false
			end
			state.mode, state.next, state.bursts = "burst", state.next + 1, state.bursts + 1
			state.at, state.till = state.till, state.till + Lie.BURST
		elseif state.mode == "laugh" or state.mode == "burst" then
			if now < state.till then
				return false
			end
			go(state, state.till)
		else
			return state.mode == "done"
		end
	end
end

function Lie.hold(state: State, plan: Plan, now: number, on: boolean, grace: number?): boolean
	local done = Lie.step(state, plan, now, grace)
	if done or state.holding == on then
		return done
	end
	if state.mode == "walk" then
		state.walked = Lie.walked(state, now)
	end
	state.holding = on
	if state.mode == "tickle" and not on then
		state.mode, state.next = "laugh", state.next + 1
		state.at, state.till = now, now + Lie.LAUGH
	elseif state.mode == "walk" or state.mode == "rest" then
		go(state, now)
	end
	return false
end

return Lie
