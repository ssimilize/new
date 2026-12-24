--[[
	Lining: what is under the quilt, as numbers. A long low room right below her belly: red light through cloth, stuffing in drifts, one seam as a street,
	pockets in both walls with somebody's lost things, and in the middle a knot of red thread that shuts the way to her chin. In through the open zip.
	Places are studs from the middle of the land, as everywhere in Plush; heights are of the world.

	  Lining.mouth(out) -> x0, x1                 the stretch of the zip that is open
	  Lining.enters(size, x, z, out) -> boolean
	  Lining.floor(x, z) -> height, drift | nil
	  Lining.street(x) -> z                       where the seam runs
	  Lining.order(seed) -> { 1..3 }              in which order the ends of the knot want to be pulled
	  Lining.inside(day) -> { [n] = what }        what lies in the pockets on this day: { recipe, scale } or { line } for the pocket where they sleep
	  Lining.way(x, z, loose) -> "chin" | "zip" | nil      stands in a way out
	  Lining.world(loose: () -> number) -> world  for Mount:World
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

local LINING = Config.LINING
local Lining = {}

function Lining.mouth(out: number): (number, number)
	local row = Config.ById.zip
	return row.x - row.give * out, row.x
end

function Lining.enters(size: number, x: number, z: number, out: number): boolean
	local x0, x1 = Lining.mouth(out)
	return size <= 1
		and out >= LINING.open
		and x > x0 + 4
		and x < x1 - 4
		and math.abs(z - Config.ById.zip.z) < LINING.slit
end

function Lining.street(x: number): number
	return 13 * math.sin((x - LINING.east) / 38)
end

function Lining.floor(x: number, z: number): (number, any)
	for _, drift in LINING.drifts do
		local d = ((x - drift.x) ^ 2 + (z - drift.z) ^ 2) / (drift.r * drift.r)
		if d < 1 then
			return LINING.y + drift.high * math.sqrt(1 - d), drift
		end
	end
	return LINING.y, nil
end

function Lining.order(seed: number): { number }
	return Rng.new(seed):Shuffle({ 1, 2, 3 })
end

function Lining.inside(day: number): { any }
	local rng = Rng.new(day * 7919 + 5)
	local list = rng:Shuffle(LINING.lost)
	local found = {}
	for n = 1, LINING.pockets do
		found[n] = list[(n - 1) % #list + 1]
	end
	-- In one of them somebody sleeps, warm and in a row.
	found[1 + math.floor(rng:Next() * LINING.pockets)] = { line = "mochibun" }
	return found
end

function Lining.way(x: number, _z: number, loose: number): string?
	if x < LINING.west + 8 and loose >= 3 then
		return "chin"
	elseif x > LINING.east - 6 then
		return "zip"
	end
	return nil
end

function Lining.world(loose: () -> number): any
	local X, Z = Config.LAND.x, Config.LAND.z
	return {
		ground = function(x: number, z: number): number
			return (Lining.floor(x - X, z - Z))
		end,
		floor = function(x: number, z: number, top: number): (number?, any)
			local y, drift = Lining.floor(x - X, z - Z)
			if drift and y <= top + 1 then
				return y, nil
			end
			return nil, nil
		end,
		push = function(x: number, z: number, r: number): (number, number, any, number)
			local u, v = x - X, z - Z
			local pad = math.min(r, 8)
			local nu = math.clamp(u, LINING.west + 2, LINING.east - 2)
			local nv = math.clamp(v, -LINING.half + pad, LINING.half - pad)
			-- The knot fills the only gap in the wall; from both sides one gets as far as it.
			local wall = pad + 3
			if math.abs(nu - LINING.knot) < wall then
				local gap = math.abs(nv - Lining.street(LINING.knot)) < LINING.gap - math.min(pad, 5)
				if not (gap and loose() >= 3) then
					nu = LINING.knot + (if nu > LINING.knot then wall else -wall)
				end
			end
			local far = math.sqrt((nu - u) ^ 2 + (nv - v) ^ 2)
			if far < 1e-4 then
				return x, z, nil, 0
			end
			return nu + X, nv + Z, "wall", far
		end,
		roof = function(_x: number, z: number): (number?, any)
			return LINING.y + LINING.high * math.sqrt(math.max(0, 1 - ((z - Z) / (LINING.half * 1.35)) ^ 2)),
				"roof"
		end,
	}
end

return Lining
