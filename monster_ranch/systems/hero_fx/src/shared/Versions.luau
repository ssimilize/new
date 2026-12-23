--!strict
--[[
	Versions: one piece, told as it is needed. An awakening is told three times: the film of 6 to 8 seconds where there is time
	for it, 1.6 seconds in the flight, and a cheap one for everybody else who stands by. And every effect has three qualities:
	on a weak device it keeps its idea and its drawings and loses particles.

		hero:Awaken(Versions.of(piece, "flight", quality), { done = fn })
		hero:Effect(Versions.of(piece, nil, quality))
		Versions.of(piece, "film" | "flight" | "far" | nil, quality 1..3 | nil) -> piece
]]

type Any = any
local Versions = {}
local SHARE = { 0.4, 0.7, 1 }
local made: { [Any]: { [string]: Any } } = {}

-- All sprays of the piece get thinner together: rates and bursts.
local function thin(kit: Any, share: number)
	local spray = kit.Spray
	kit.Spray = function(self: Any, place: Any, row: Any): Any
		local own = table.clone(row)
		own.rate = if row.rate then row.rate * share else nil
		own.n = if row.n then math.ceil(row.n * share) else nil
		local handle = spray(self, place, own)
		local burst = handle.Burst
		function handle.Burst(_: Any, count: number)
			burst(handle, count * share)
		end
		return handle
	end
end

function Versions.of(piece: Any, as: string?, quality: number?): Any
	local own = if as and as ~= "film" then piece[as] else nil
	local share = SHARE[quality or 3]
	if not own and share == 1 then
		return piece
	end
	local known = made[piece]
	if not known then
		known = {}
		made[piece] = known
	end
	local key = (if own then as :: string else "") .. tostring(share)
	if not known[key] then
		local other = table.clone(piece)
		if own then
			other.seconds, other.rows, other.budget = own.seconds, own.rows, own.budget
		end
		other.start = function(kit: Any): Any
			if own then
				kit.as = as
			end
			if share < 1 then
				thin(kit, share)
			end
			return piece.start(kit)
		end
		known[key] = other
	end
	return known[key]
end

return Versions
