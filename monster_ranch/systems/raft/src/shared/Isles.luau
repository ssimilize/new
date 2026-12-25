--!strict
--[[
	Isles: the twelve islets, and which five are out today. Each is one small scene with one thing to do in twenty seconds. Pure.

	  Isles.today(day) -> { row, row, row, row, row }      by the place they lie at (Config.PLACES); two days never show the same five
	  Isles.ById[id] = { id, does, need, name }
	     does   hop: she lands on it      stay: she stands there for a second, again and again      step: another key each time      through: she goes
	            through it
	     need   so often, by everybody together
	  Isles.high(x, z, id?) -> studs | nil                what is under her feet, over the sea of the lagoon; x, z in its own frame
	  Isles.place(n) -> CFrame                            the top of the n-th islet in the world, y over the sea of the lagoon
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)
local Config = require(script.Parent.Config)

export type Row = { id: string, does: string, need: number, name: string }

local Isles = {}

Isles.List = {
	{ id = "piano", does = "step", need = 8, name = "A piano for crabs" },
	{ id = "tub", does = "hop", need = 4, name = "Most's bathtub" },
	{ id = "candle", does = "stay", need = 3, name = "The candle that is a lighthouse" },
	{ id = "door", does = "through", need = 1, name = "The door that stands alone" },
	{ id = "hats", does = "hop", need = 4, name = "The tree of hats" },
	{ id = "bed", does = "stay", need = 6, name = "A bed" },
	{ id = "swing", does = "stay", need = 3, name = "A swing" },
	{ id = "phone", does = "stay", need = 2, name = "The telephone" },
	{ id = "tea", does = "stay", need = 5, name = "Tea for whoever comes" },
	{ id = "globe", does = "hop", need = 3, name = "Snow in a glass" },
	{ id = "clock", does = "hop", need = 1, name = "The cuckoo" },
	{ id = "drum", does = "hop", need = 5, name = "The drum" },
} :: { Row }
Isles.ById = {} :: { [string]: Row }
for _, row in Isles.List do
	Isles.ById[row.id] = row
end

-- The twelve in an order of three days or so; the next day goes on where this one has ended, so all are seen within three days.
function Isles.today(day: number): { Row }
	local out, many = {}, #Isles.List
	local first = day * #Config.PLACES
	for i = 0, #Config.PLACES - 1 do
		local round = (first + i) // many
		local rng = Rng.new(Rng.seed("raft", round))
		local order = table.clone(Isles.List)
		for k = many, 2, -1 do
			local other = rng:Int(1, k)
			order[k], order[other] = order[other], order[k]
		end
		local row = order[(first + i) % many + 1]
		-- over the end of one round the same could come twice on one day
		while table.find(out, row) do
			row = order[(table.find(order, row) :: number) % many + 1]
		end
		out[i + 1] = row
	end
	return out
end

-- What one can stand on there: { x, z, half its width, half its length, height }. Its side is a ramp, so nobody is thrown up it.
Isles.TOPS = {
	tub = { { 0, -1.5, 5.2, 3.7, 3.3 } },
	bed = { { 0, 0, 3.6, 5.2, 3 } },
	drum = { { 0, 0, 5, 5, 2.6 } },
	tea = { { 0, 0, 4, 4, 2.4 } },
	piano = { { 0, -4.6, 7, 1.6, 3 } },
	clock = { { 0, -4, 1, 1, 2 } },
	globe = { { 0, -2, 4, 4, 2.4 } },
	candle = { { 0, -3, 4.4, 4.4, 0.7 } },
} :: { [string]: { { number } } }

function Isles.high(x: number, z: number, id: string?): number?
	local r = math.sqrt(x * x + z * z)
	if r > Config.WIDE + 2 then
		return nil
	end
	local y = if r < 8 then Config.TOP else Config.TOP - (r - 8) * 0.72 -- the beach goes on under the water
	for _, top in Isles.TOPS[id or ""] or {} do
		local u, v = math.abs(x - top[1]) / top[3], math.abs(z - top[2]) / top[4]
		local far = (1 - math.max(u, v, math.sqrt(u * u + v * v) * 0.92)) * math.min(top[3], top[4])
		if far > 0 then
			y = math.max(y, Config.TOP + math.min(top[5], far * 2.4))
		end
	end
	return y
end

function Isles.place(n: number): CFrame
	local at = Config.PLACES[n]
	return CFrame.new(Config.X + at[1], Config.TOP, Config.Z + at[2]) * CFrame.Angles(0, math.rad(at[3]), 0)
end

return Isles
