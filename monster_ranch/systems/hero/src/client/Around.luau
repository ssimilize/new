--[[
	Around: what the open world is like where she is, and what she makes of it: hands over her head in the rain, a shiver in the frost
	and in a night of Fluff, a yawn when it is late, a look up when the sky does something rare; and whoever comes out of the water
	shakes herself. In a dream and in a room there is no weather.

		Around.of(ctx, system) -> { night, rain, cold } | nil          nil: no open world (a stage, a spec, the old ranch)
		Around.start(ctx, system) -> step(dt)                          the changes: she notices them once, when they come
]]

local Around = {}

local EVERY = 0.5 -- seconds between two looks
local WET = 1.2 -- seconds in the water, and she is
local DRY = 0.35 -- seconds out of it, before she shakes: first she has to stand on something
local AGAIN = 40 -- seconds between two things the sky does to her
local LOW = 1 -- a size: on a house and on a hill her feet stay dry
local UP = Vector3.new(0, 60, 0)

-- A weather that comes (content/Coats): a row of Mind.REACT, and whether she looks up for it.
local COMES: { [string]: { react: string, up: boolean } } = {
	thunder = { react = "drops", up = false },
	frost = { react = "cold", up = true },
	rainbow = { react = "awe", up = true },
	comet = { react = "awe", up = true },
	aurora = { react = "awe", up = true },
}

local function late(hour: number): boolean
	return hour >= 20 or hour < 5
end

local function place(ctx: any, system: any): (any, string?)
	local Land, mine = ctx:Get("Land"), system:Of()
	if not Land or not Land.Weather or not mine or not mine.Hero:Ready() then
		return nil, nil
	end
	local Dreams = ctx:Get("Dreams")
	if Dreams and Dreams.Now and Dreams:Now() then
		return Land, nil
	end
	local at = mine.Hero:Feet().Position
	return Land, Land:At(at.X, at.Z)
end

function Around.of(ctx: any, system: any): any
	local Land, land = place(ctx, system)
	if not Land then
		return nil
	elseif not land then
		return { night = false, rain = false, cold = false }
	end
	local weather, night = Land:Weather(land), late(Land:Hour())
	return {
		night = night,
		rain = weather == "thunder",
		cold = weather == "frost" or land == "fluff" and night,
	}
end

function Around.start(ctx: any, system: any): (number) -> ()
	local wait, rest = 0, 0
	local known: string? = nil -- land and weather she has seen
	-- Everybody one sees: { seconds in the water, seconds out of it }
	local swims: { [any]: { number } } = setmetatable({}, { __mode = "k" }) :: any
	local function water(walker: any, dt: number)
		local how = walker:Carried()
		local ride = how and how.ride
		local now = swims[walker]
		if ride and ride.size <= LOW and (ride.swim or 0) > 0.6 then
			now = now or { 0, 0 }
			now[1], now[2] = now[1] + dt, 0
			swims[walker] = now
		elseif now then
			now[2] += dt
			if not ride or now[1] < WET then
				swims[walker] = nil
			elseif now[2] > DRY and not ride.air then
				swims[walker] = nil
				if not walker:Shows() then
					walker.bath = nil
					walker.Mind:React("wet")
				end
			end
		end
	end
	return function(dt: number)
		for _, walker in system:All() do
			water(walker, dt)
		end
		-- The sky.
		rest -= dt
		wait -= dt
		if wait > 0 then
			return
		end
		wait = EVERY
		local Land, land = place(ctx, system)
		if not land then
			known = nil
			return
		end
		local weather = Land:Weather(land)
		local now = land .. " " .. weather
		if now == known then
			return
		end
		local first = known == nil
		known = now
		local row = COMES[weather]
		local mine = system:Of()
		if row and not first and rest <= 0 and not mine:Shows() then
			rest = AGAIN
			mine.Mind:React(row.react)
			if row.up then
				mine.Mind:Notice(function()
					local hero = mine.Hero
					return if hero._gone then nil else hero:Feet().Position + hero:Feet().LookVector * 50 + UP
				end, 2.6, 0.7)
			end
		end
	end
end

return Around
