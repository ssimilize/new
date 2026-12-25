--!strict
--[[
	The wrong-size picture: a camera with legs, and on its glass two outlines. One is somebody from this land, whom she makes larger or
	smaller with her finger; the other one is whoever rides there. In a picture near is large: a kitten in front of the lens is as tall as
	a house at the end of the meadow, and carries it on its head. Where the feet of an outline are says how far away it wants to stand.

		Picture.make(seed) -> { line, pictures = { picture x 3 } }
		    picture = { idea = "same" "head" "over", me = part, pal = part }      part = { size, far, side }: studs in front of the lens, studs to its right
		Picture.at(place, part) -> x, z                       in the world
		Picture.fits(place, part, x, z, size) -> boolean      does somebody of this size fill the outline there?
		Picture.line(part, studs, drop) -> bottom, high       of its outline, in studs on a glass one stud before the eye; drop = the ground there under
		                                                      the ground of the camera
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Rng = require(ReplicatedStorage.Packages.Rng)

export type Part = { size: number, far: number, side: number }
export type Picture = { idea: string, me: Part, pal: Part }

local Picture = {}

Picture.EYE = 2.6 -- studs of the lens over the ground: over a kitten's head, so that somebody can stand on it
Picture.HOLD = 1.3 -- seconds both must stand still in it
Picture.FAR = 95 -- studs: who goes so far has had enough
Picture.NATURAL = 2 -- the pal is a house when one comes
Picture.LINES = 4 -- how many different ones of a land pose

-- near, far: size and studs. As they are here both outlines are what `idea` says, whoever is which.
local IDEAS: { { [string]: { { number } } } } = {
	-- the pal at the back as a horse, she in front as a kitten
	{ same = { { 0, 8 }, { 1, 32 } }, over = { { 0, 5.6 }, { 1, 46 } }, head = { { 0, 7.4 }, { 1, 32 } } },
	-- the pal in front as a kitten, she at the back as a horse
	{ same = { { 0, 8 }, { 1, 32 } }, over = { { 0, 6 }, { 1, 40 } }, head = { { 0, 7.4 }, { 1, 32 } } },
	-- and its Big back again: a house at the back, she in front as a kitten
	{ same = { { 0, 5.4 }, { 2, 62 } }, head = { { 0, 10.6 }, { 2, 46 } } },
}
local ORDER = { "same", "over", "head" }

local function tall(size: number, far: number): number
	return Big.SIZES[size + 1].studs / far
end

function Picture.make(seed: number): { line: number, pictures: { Picture } }
	local rng = Rng.new(seed)
	local plan = { line = 1 + math.floor(rng:Next() * Picture.LINES), pictures = {} :: { Picture } }
	local last = ""
	for n, ideas in IDEAS do
		local open = {}
		for _, idea in ORDER do
			if ideas[idea] and idea ~= last then
				table.insert(open, idea)
			end
		end
		last = open[1 + math.floor(rng:Next() * #open)]
		local near, far = ideas[last][1], ideas[last][2]
		local side = if last == "head" then 0 elseif rng:Next() < 0.5 then -1 else 1
		local function part(row: { number }, way: number): Part
			local middle = side * way * (0.05 + tall(row[1], row[2]) * 0.5)
			return { size = row[1], far = row[2], side = middle * row[2] }
		end
		local front, back = part(near, -1), part(far, 1)
		local mine = n ~= 2
		plan.pictures[n] =
			{ idea = last, me = if mine then front else back, pal = if mine then back else front }
	end
	return plan
end

function Picture.at(place: any, part: Part): (number, number)
	local s, c = math.sin(place.turn or 0), math.cos(place.turn or 0)
	return place.x + part.far * s - part.side * c, place.z + part.far * c + part.side * s
end

function Picture.fits(place: any, part: Part, x: number, z: number, size: number): boolean
	if size ~= part.size then
		return false
	end
	local s, c = math.sin(place.turn or 0), math.cos(place.turn or 0)
	local dx, dz = x - place.x, z - place.z
	local far, side = dx * s + dz * c, dz * s - dx * c
	return math.abs(far - part.far) <= 0.6 + part.far * 0.2
		and math.abs(side - part.side) <= 0.6 + part.far * 0.07
end

function Picture.line(part: Part, studs: number, drop: number): (number, number)
	return (-Picture.EYE - drop) / part.far, studs / part.far
end

return Picture
