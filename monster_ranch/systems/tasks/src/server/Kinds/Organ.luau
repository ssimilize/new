--[[
	Snore organ, server. The four sleepers are bodies of the ledger ("p"), everybody may slide them. When all four are as their stumps say and
	nobody has touched one for a moment, the tune is right. Once it is solved they sleep on and say no to the finger.

	open[task].now = { seed, keys = { key }, sizes = { size } }
	Hint: one slide after the other, first what gives lights back.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Organ)

local Organ = {}

local STAND = 4 -- studs ahead of the middle: from there all four are within reach
local held: { [string]: number } = {} -- [task] = seconds it has been right and untouched

function Organ.Open(shelf: any, place: any, seed: number): any
	local plan = Plan.make(seed, place.land)
	local now = { seed = seed, keys = {}, sizes = table.clone(plan.start) } :: any
	held[place.id] = 0
	for n = 1, Plan.MANY do
		local x, z = Fit.out(place, Plan.spot(n))
		now.keys[n] = shelf.Piece(place, n, function()
			local state = shelf.All()[place.id]
			return {
				natural = plan.start[n],
				cap = 2,
				owner = false,
				may = not (state and state.till),
				x = x,
				z = z,
			}
		end)
	end
	return now
end

function Organ.Close(shelf: any, _place: any, now: any)
	for _, key in now.keys do
		shelf.DropPiece(key)
	end
end

function Organ.Things(now: any): { string }
	return now.keys
end

function Organ.Tick(shelf: any, place: any, now: any, seconds: number)
	local plan = Plan.make(now.seed, place.land)
	local changed, broken = false, false
	for n, key in now.keys do
		local size = shelf.Big:Size(key)
		if size ~= now.sizes[n] then
			broken = broken or now.sizes[n] == plan.wanted[n]
			now.sizes[n], changed = size, true
		end
	end
	if changed then
		held[place.id] = 0
		shelf.Show(place.id)
		for _, player in if broken then shelf.Mount:Within(place.x, place.z, Plan.PAID) else {} do
			shelf.Slip(player, place.id) -- one that was right has been moved away
		end
	elseif Plan.wrong(plan, now.sizes) == 0 then
		held[place.id] += seconds
		if held[place.id] >= Plan.REST then
			shelf.Solve(place.id, shelf.Mount:Within(place.x, place.z, Plan.PAID))
		end
	end
end

function Organ.Hint(shelf: any, place: any, now: any, _player: any): any
	local plan = Plan.make(now.seed, place.land)
	local x, z = Fit.out(place, 0, STAND)
	local hint = { x = x, z = z } :: any
	for pass = 1, 2 do
		for n, key in now.keys do
			local size = shelf.Big:Size(key)
			if not hint.key and size ~= plan.wanted[n] and (pass == 2 or size > plan.wanted[n]) then
				hint.key, hint.to = key, plan.wanted[n]
			end
		end
	end
	return hint
end

return Organ
