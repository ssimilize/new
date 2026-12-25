-- Collector: the rules of what comes out of the collector. The numbers: Config.COLLECTOR.
local Collector = {}

--[[
	Where the thread of the lost button leads: of what is open in her land the nearest thing she has never done, and when she has done
	them all the nearest one. rows = { { id, kind, x, z, till? } } (Tasks:Open); a resting one is not there. done(kind) -> boolean
]]
function Collector.thread(rows: { any }, x: number, z: number, done: (string) -> boolean): any
	local best, far, new = nil, math.huge, false
	for _, row in rows do
		if not row.till then
			local away = math.sqrt((row.x - x) ^ 2 + (row.z - z) ^ 2)
			local fresh = not done(row.kind)
			if (fresh and not new) or (fresh == new and away < far) then
				best, far, new = row, away, fresh
			end
		end
	end
	return best
end

--[[
	Higher jumps, made on her own screen as a spring does it: told where she is every frame, it says with what speed to throw her up,
	once, when she has just left the ground. state = {} before the first time. times = so many times as high.
]]
function Collector.takeoff(state: any, x: number, y: number, z: number, dt: number, times: number): number?
	local oldX, oldY, oldZ = state.x, state.y, state.z
	state.x, state.y, state.z = x, y, z
	if not oldY or dt <= 0 then
		state.rest = 0
		return nil
	end
	local up = (y - oldY) / dt
	if math.abs(up) < 4 then
		state.rest += dt
		return nil
	end
	local rested = state.rest
	state.rest = 0
	local along = math.sqrt((x - oldX) ^ 2 + (z - oldZ) ^ 2) / dt
	if rested >= 0.15 and up > 30 and up > along * 1.2 then
		return up * math.sqrt(times) -- the height goes with the square of the speed
	end
	return nil
end

return Collector
