--!strict
--[[
	The parcel throw: a parcel lies on one end of a seesaw, she jumps onto the other. The larger she is beside the parcel, the further it
	flies. Over there somebody runs from mat to mat with open arms and thinks of the parcel he wishes for: a small one or a large one. So
	two sizes have to be right, and the moment. When a friend stands over there on a mat, he runs to her and stays: she says how far.

		Parcel.make(seed) -> { wishes = { 0 | 1 }, stays = { { band, from, to } }, all }      seconds; they come round again
		Parcel.at(plan, age, mate?) -> z, band | nil, left       where he is, on which mat he stands and for how many seconds more
		Parcel.mat(right, ahead) -> band | nil            the mat on which a friend stands there
		Parcel.band(own, parcel) -> 0..3                  0 = it plumps down before the seesaw; 1 2 3 = the mats
		Parcel.far(band) -> studs
		Parcel.lands(throw) -> time                       when it comes down
	now = { seed, at = since when he runs, mate = the mat of a friend | false, n = which parcel, got, key, throw = false | { at, own, size, band, hit } }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Parcel = {}

Parcel.GOAL = 4 -- parcels he wants
Parcel.PAD = -9 -- studs: the end she jumps onto; the parcel lies as far on the other side
Parcel.STAND = -16 -- where she best stands: beside the raised end, not under it
Parcel.REACH = 12 -- so near to it a tap makes her jump
Parcel.HOP = 0.55 -- seconds from the tap until she comes down on the plank
Parcel.FLY = 1.25 -- seconds it flies
Parcel.ARMS = 9 -- studs to both sides he can catch
Parcel.AFTER = 1.5 -- seconds until the next parcel lies there
local FAR = { 38, 66, 94 }
local WALK = 26 -- studs a second

function Parcel.band(own: number, parcel: number): number
	return if own < parcel then 0 else math.min(3, own - parcel + 1)
end

function Parcel.far(band: number): number
	return FAR[band] or 14
end

function Parcel.make(seed: number): any
	local rng, wishes, stays = Rng.new(seed), {}, {}
	for n = 1, 24 do
		wishes[n] = if n > 2 and wishes[n - 1] == wishes[n - 2]
			then 1 - wishes[n - 1]
			else math.floor(rng:Next() * 2)
	end
	local time, band = 0, 1 + math.floor(rng:Next() * 2)
	for n = 1, 16 do
		local stay = 2.6 + rng:Next() * 1.2
		stays[n] = { band = band, from = time, to = time + stay }
		local other
		repeat
			other = 1 + math.floor(rng:Next() * 3)
		until other ~= band and (n < 16 or other == stays[1].band) or n == 16 and band == stays[1].band
		time += stay + math.abs(FAR[other] - FAR[band]) / WALK
		band = other
	end
	return { wishes = wishes, stays = stays, all = time }
end

function Parcel.mat(right: number, ahead: number): number?
	for band, far in FAR do
		if math.abs(right) < Parcel.ARMS and math.abs(ahead - far) < Parcel.ARMS then
			return band
		end
	end
	return nil
end

function Parcel.at(plan: any, age: number, mate: (number | false)?): (number, number?, number)
	if mate then
		return FAR[mate], mate, 99
	end
	age %= plan.all
	for n, stay in plan.stays do
		if age <= stay.to then
			return FAR[stay.band], stay.band, stay.to - age
		end
		local after = plan.stays[n + 1] or plan.stays[1]
		local from = if plan.stays[n + 1] then after.from else plan.all
		if age < from then
			local t = (age - stay.to) / (from - stay.to)
			return FAR[stay.band] + (FAR[after.band] - FAR[stay.band]) * t, nil, 0
		end
	end
	return FAR[plan.stays[1].band], plan.stays[1].band, 0
end

function Parcel.lands(throw: any): number
	return throw.at + Parcel.HOP + (if throw.band == 0 then 0.5 else Parcel.FLY)
end

return Parcel
