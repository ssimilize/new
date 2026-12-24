--!strict
--[[
	Pull: a cord and whoever has it in the mouth, as pure numbers. The server keeps what is true (step), the client asks the same functions
	for the frame it draws, so a cord feels the same before the answer comes.

	  Pull.new(row) -> state                                  { row, out = 0..1, full = has it been said, holders = { [who] = holder } }
	  Pull.grab(state, who, force, x, z, wide?) -> boolean    too strong for a thread: false, it slips at once
	  Pull.put(state, who, force, x, z, wide?)                where that one stands now, what it pulls, how far its mouth is from its middle
	  Pull.let(state, who)                                    it lets go
	  Pull.step(state, dt) -> { { what, who? } }              what: "full" at the end of its way, "slip" too strong together, "home" back again
	  Pull.length(row, out) -> studs                          from the hook to the mouth
	  Pull.leash(state, wide?) -> x, z, far                   she cannot walk further than this from there
	  Pull.fling(row, out, before, after, size) -> up, along  or nil: she became so small that the cord takes her with it; along = to the hook
	  Pull.reach(row, force) -> 0..1

	Force counts as far as the cord is taut: whoever stands beside the hook only holds it.
]]

local Config = require(script.Parent.Config)

export type Holder = { force: number, x: number, z: number, wide: number }
export type State = { row: any, out: number, full: boolean, holders: { [any]: Holder } }

local Pull = {}

function Pull.new(row: any): State
	return { row = row, out = 0, full = false, holders = {} }
end

function Pull.reach(row: any, force: number): number
	local out, first = 0, row.steps[1][1]
	for _, step in row.steps do
		-- A hair of tolerance: a kitten's 0.2 comes out of sums.
		if force >= step[1] - 1e-6 then
			out = step[2]
		end
	end
	return if out > 0 then out else Config.TWITCH * math.clamp(force / first, 0, 1)
end

function Pull.length(row: any, out: number): number
	return Config.REST + (if row.dir then 0 else out * row.give)
end

-- The hook: it runs along with a zip.
function Pull.hook(state: State): (number, number)
	local row = state.row
	if row.dir then
		return row.x + row.dir[1] * row.give * state.out, row.z + row.dir[2] * row.give * state.out
	end
	return row.x, row.z
end

function Pull.leash(state: State, wide: number?): (number, number, number)
	local x, z = Pull.hook(state)
	return x, z, Pull.length(state.row, state.out) + Config.TAUT + Config.SLACK + (wide or 0)
end

function Pull.taut(state: State, holder: Holder): number
	local row = state.row
	local x, z = Pull.hook(state)
	local dx, dz = holder.x - x, holder.z - z
	local far = if row.dir then dx * row.dir[1] + dz * row.dir[2] else math.sqrt(dx * dx + dz * dz)
	return math.clamp((far - holder.wide - Pull.length(row, state.out)) / Config.TAUT, 0, 1)
end

function Pull.force(state: State): number
	local sum = 0
	for _, holder in state.holders do
		sum += holder.force * Pull.taut(state, holder)
	end
	return sum
end

function Pull.grab(state: State, who: any, force: number, x: number, z: number, wide: number?): boolean
	if state.row.most and force > state.row.most then
		return false
	end
	state.holders[who] = { force = force, x = x, z = z, wide = wide or 0 }
	return true
end

function Pull.put(state: State, who: any, force: number, x: number, z: number, wide: number?)
	local holder = state.holders[who]
	if holder then
		holder.force, holder.x, holder.z, holder.wide = force, x, z, wide or 0
	end
end

function Pull.let(state: State, who: any)
	state.holders[who] = nil
end

function Pull.step(state: State, dt: number): { any }
	local row, news = state.row, {}
	local force = Pull.force(state)
	if row.most and force > row.most then
		for who in state.holders do
			table.insert(news, { what = "slip", who = who })
		end
		table.clear(state.holders)
		force = 0
	end
	-- One that is held does not run home, it stops where it is: letting go is something one does.
	local goal, held = Pull.reach(row, force), next(state.holders) ~= nil
	local before = state.out
	if goal > before then
		state.out = math.min(goal, before + Config.SPEED * dt)
	elseif not held and row.back ~= false then
		local seconds = row.back or 0.25
		state.out = math.max(0, before - dt / seconds)
	end
	-- Whoever lets go a hair before the end has pulled it all the same.
	if state.out >= Config.FULL and not state.full then
		state.full = true
		table.insert(news, { what = "full" })
	elseif state.full and state.out < 0.5 then
		state.full = false
	end
	if state.out == 0 and before > 0 then
		table.insert(news, { what = "home" })
	end
	return news
end

function Pull.fling(row: any, out: number, before: number, after: number, size: number): (number?, number?)
	if not row.springs or after >= before or Pull.reach(row, after) >= out - 0.15 then
		return nil, nil
	end
	local F = Config.FLING
	local speed = F.by * out * (row.need * row.give) ^ F.grows / math.sqrt(Config.HEAVY[size + 1])
	speed = math.min(speed, F.most)
	return speed * F.up, speed * F.along
end

return Pull
