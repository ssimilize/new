--[[
	Machine doctor, server. Nobody begins it: whoever stands in it counts, a friend set down as much as a second player or a wild one. Rules:
	shared/Kinds/Machine. Paid is who had a body in it or woke it with a trick, not who looks on.

	open[task].now = see shared; who = { [u<id>] = true } has helped
	Hint: a friend into the hoop, she between the plates as a house, then her trick (cast = true).
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Bodies = require(script.Parent.Parent.Bodies)
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Machine)

local Machine = {}

function Machine.Open(_shelf: any, _place: any, seed: number): any
	return {
		seed = seed,
		n = 1,
		a = false,
		b = false,
		c = false,
		at = false,
		ready = false,
		by = false,
		who = {},
	}
end

local function stand(shelf: any, place: any): ({ any }, { any })
	local bodies, here = Bodies.at(shelf, place, 60)
	for _, body in bodies do
		body.x, body.z = Fit.into(place, body.x + place.x, body.z + place.z)
	end
	return bodies, here
end

local function strikes(shelf: any, place: any): any
	for _, cast in shelf.Casts(place) do
		if math.sqrt(cast.x ^ 2 + cast.z ^ 2) <= Plan.STRIKE + (cast.reach or 0) then
			return cast
		end
	end
	return nil
end

function Machine.Tick(shelf: any, place: any, now: any)
	local bodies, here = stand(shelf, place)
	local a, b, c, who = Plan.state(Plan.make(now.seed).steps[now.n], bodies)
	local news = a ~= now.a or b ~= now.b or c ~= now.c
	now.a, now.b, now.c = a, b, c
	for _, body in who do
		local user = if body.glass then body.glass.user else string.match(body.key, "^m_(%-?%d+)_")
		if user then
			now.who["u" .. user] = true
		end
	end
	if not (a and b and c) then
		news = news or now.at ~= false
		now.at, now.ready = false, false
	elseif not now.at then
		now.at, news = shelf.Now(), true
	elseif shelf.Now() - now.at >= Plan.HOLD then
		Bodies.thank(shelf, who)
		if now.n == 1 then
			local cast = strikes(shelf, place)
			news = news or not now.ready
			now.ready = true
			if cast then
				-- it wakes, coughs, and something runs the wrong way round
				now.by = Plan.way(cast.power)
				now.n, now.at, now.ready, news = 2, false, false, true
				if cast.user then
					now.who["u" .. cast.user] = true
				end
			end
		else
			local helped = {}
			for _, player in here do
				if now.who["u" .. player.UserId] then
					table.insert(helped, player)
				end
			end
			shelf.Solve(place.id, helped)
			return
		end
	end
	if news then
		shelf.Show(place.id)
	end
end

-- Everybody has gone in the middle: it falls asleep again.
function Machine.Idle(shelf: any, place: any, now: any)
	if now.n > 1 or next(now.who) then
		shelf.Again(place.id)
	end
end

function Machine.Hint(shelf: any, place: any, now: any, player: any): any
	local step = Plan.make(now.seed).steps[now.n]
	local hx, hz = Fit.out(place, Plan.HOOP.x * step.hoop, Plan.HOOP.z)
	local mx, mz = Fit.out(place, 0, Plan.PADS[1].z)
	if now.ready then
		return { cast = true }
	end
	local lead = shelf.Mount:Lead(player)
	for _, body in stand(shelf, place) do
		local _, _, runs = Plan.state(step, { body })
		if runs and body.key ~= lead then
			return { x = mx, z = mz, size = 2, near = 2 }
		end
	end
	return { x = hx, z = hz, size = 0, near = 2, set = true }
end

return Machine
