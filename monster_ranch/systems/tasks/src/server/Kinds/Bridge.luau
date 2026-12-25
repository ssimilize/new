--[[
	Living bridge, server. Somebody lies across the gap; the travellers walk over; feet tickle. Rules: shared/Kinds/Bridge, shared/Lie.

	open[task].now = { seed, by = false | user, size, lie = Lie state | false }

	Begin          she stands at the gap -> { fit = "short" | "fits" | "steep" }; short: she plops into the water, that is all
	Act "hold"     finger down        Act "loose"   finger up
	Whoever does nothing for IDLE seconds, or has not done it after MOST, stands on the bank again: the next one may.
	Whoever becomes too small while they walk (a loan flew home) gets wet; the travellers wait again, nobody is lost.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Tasks
local Fit = require(Shared.Fit)
local Lie = require(Shared.Lie)
local Plan = require(Shared.Kinds.Bridge)

local Bridge = {}
Bridge.REACH = 34 -- studs from the middle of the gap, beside half of it, at which one may lie down
Bridge.IDLE = 18 -- seconds without holding
Bridge.MOST = 120 -- seconds one may lie there, whatever one does: others want to be a bridge as well

local function plan(place: any, now: any): any
	return Plan.make(now.seed, place.wide, place.who)
end

function Bridge.Open(_shelf: any, _place: any, seed: number): any
	return { seed = seed, by = false, size = 0, lie = false }
end

local function up(shelf: any, place: any, now: any)
	local player = now.by and shelf.Player(now.by)
	now.by, now.lie = false, false
	if player then
		shelf.Free(player)
		local x, z = Fit.out(place, 0, -place.wide / 2 - 16) -- on the bank again, and not in the water
		shelf.Mount:Put(player, x, shelf.Height(x, z), z, "bridge")
	end
	shelf.Show(place.id)
end

function Bridge.Begin(shelf: any, place: any, now: any, player: any): any
	if now.by then
		shelf.Fail("Somebody lies there already.")
	elseif not shelf.Mount:Near(player, place.x, place.z, Bridge.REACH + place.wide / 2) then
		shelf.Fail("Go a little closer.")
	end
	local size = shelf.Size(player)
	local fit = Fit.across(size, place.wide)
	if fit == "short" then
		shelf.Oops(player, place.id, "splash")
		return { fit = fit }
	end
	shelf.Join(player, place, nil, true)
	local bx, bz = Fit.out(place, 0, -place.wide / 2 - 4)
	shelf.Mount:Put(player, place.x, shelf.Height(bx, bz), place.z, "bridge")
	now.by, now.size, now.lie = player.UserId, size, Lie.new(shelf.Now())
	shelf.Show(place.id)
	return { fit = fit }
end

function Bridge.Act(shelf: any, place: any, now: any, player: any, what: string)
	if now.by ~= player.UserId or (what ~= "hold" and what ~= "loose") then
		shelf.Fail("Not just now.")
	end
	if (what == "hold") ~= now.lie.holding then -- the same word again is no sign of life
		shelf.Did(player)
	end
	Lie.hold(now.lie, plan(place, now), shelf.Now(), what == "hold", Lie.GRACE)
	shelf.Show(place.id)
end

-- Seconds since her finger last moved.
local function idle(shelf: any, player: any): number
	local this = shelf.Mine(player)
	return if this and shelf.Now() - this.at < Bridge.MOST
		then shelf.Now() - (this.deed or this.at)
		else math.huge
end

function Bridge.Tick(shelf: any, place: any, now: any)
	if not now.by then
		return
	end
	local player = shelf.Player(now.by)
	local still = if player then idle(shelf, player) else math.huge
	if not player or still == math.huge or not now.lie.holding and still > Bridge.IDLE then
		up(shelf, place, now)
	elseif Fit.across(shelf.Size(player), place.wide) == "short" then
		up(shelf, place, now)
		shelf.Oops(player, place.id, "splash")
	else
		local mode = now.lie.mode
		if Lie.step(now.lie, plan(place, now), shelf.Now(), Lie.GRACE) then
			up(shelf, place, now)
			shelf.Solve(place.id, { player })
		elseif now.lie.mode ~= mode then
			shelf.Show(place.id)
		end
	end
end

function Bridge.Left(shelf: any, place: any, now: any, player: any)
	if now.by == player.UserId then
		up(shelf, place, now)
	end
end

-- What a player who plays it well does next: hold, let go when it tickles.
function Bridge.Hint(shelf: any, place: any, now: any, player: any): any
	if now.by ~= player.UserId then
		return { x = place.x, z = place.z, size = Fit.needs(place.wide) }
	end
	Lie.step(now.lie, plan(place, now), shelf.Now(), Lie.GRACE)
	local mode = now.lie.mode
	return if now.lie.holding and mode == "tickle"
		then { what = "loose" }
		elseif not now.lie.holding and mode ~= "tickle" then { what = "hold" }
		else nil
end

return Bridge
