--[[
	Spots: the places of a land that mean something, from the rows of its page (Pages/<land>.spots). World studs.

	  Spots.of(land, kind) -> { { id, x, z, r, ... } }
	      bath      id = stuff, r                     print   id, r: the footprint           hill      id, r: an old one asleep
	      champion  id                                hole    id: a mouse hole               bed       id: for a ranch that walks
	      place     id, r: what one wants to see      gate    id = land behind it            home      id = "s1" .. "s24" (Toon)
	      seesaw    seam, to = land behind it         task    id, what = kind of problem     door      id, size: asks for this body, r
	      square, clear   id, r: flat and free, for games and tasks        gap   id, wide, r = direction from bank to bank
	  Spots.near(land, x, z, reach) -> is anything of that nearer than its own r + reach? Nothing is strewn there

	`reach` is the same as `r`, for older callers.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Pages = require(script.Parent.Pages)
local Words = require(script.Parent.Words)

-- How much room a spot has when its row does not say it.
local ROOM = {
	bath = 14,
	champion = 16,
	hole = 7,
	gate = 20,
	seesaw = 25,
	task = 18,
	door = 14,
	home = 66,
	bed = 90,
	gap = 30,
}
local KINDS = {
	bath = true,
	print = true,
	hill = true,
	champion = true,
	hole = true,
	bed = true,
	place = true,
	gate = true,
	seesaw = true,
	task = true,
	door = true,
	home = true,
	square = true,
	clear = true,
	gap = true,
}

local Spots = {}

local function seam(a: string, b: string): any
	for _, row in Lands.SEAMS do
		if (row.a == a and row.b == b) or (row.a == b and row.b == a) then
			return row
		end
	end
	return nil
end

local made: { [string]: { [string]: { any } } } = {}
local function all(land: string): { [string]: { any } }
	if made[land] then
		return made[land]
	end
	local home, out = Lands.ById[land], {}
	for kind in KINDS do
		out[kind] = {}
	end
	for _, row in Words.rows(Pages[land].spots .. "\n" .. (Pages[land].more or "")) do
		local kind, id = row[1], tostring(row[2])
		local list = out[kind] or error("Spots: there is no kind " .. tostring(kind))
		if kind == "bed" and not string.find(id, "^b_") then -- as the page had them; content/Lands has all
			continue
		end
		local spot: any = { id = id }
		local from = 3
		if kind == "task" then
			spot.what, from = row[3], 4
		end
		spot.x, spot.z = home.x + row[from], home.z + row[from + 1]
		local last = row[from + 2]
		if kind == "door" then -- of a page: size = the body it asks for; of ours: how much room is around it
			spot.size, last =
				if last and last <= 3 then last else nil, if last and last > 3 then last else nil
		elseif kind == "gap" then
			spot.wide, last = last, row[from + 3]
			spot.angle = math.rad(last or 0)
			last = spot.wide / 2 + 12
		elseif kind == "seesaw" then
			local border = seam(land, id) or error(land .. " has no seam to " .. id)
			spot.seam, spot.to = border.id, id
		end
		spot.r = last or ROOM[kind] or 20
		spot.reach = spot.r
		table.insert(list, spot)
	end
	-- A land whose page is not written yet: seesaws beside the middle of each seam, three Hills, one of everything.
	if #out.seesaw == 0 then
		for _, border in Lands.SEAMS do
			if border.a == land or border.b == land then
				local dx, dz = home.x - border.x, home.z - border.z
				local far = math.sqrt(dx * dx + dz * dz)
				local to = if border.a == land then border.b else border.a
				table.insert(out.seesaw, {
					id = to,
					seam = border.id,
					to = to,
					x = border.x + dx / far * 50 + dz / far * 30,
					z = border.z + dz / far * 50 - dx / far * 30,
					r = ROOM.seesaw,
					reach = ROOM.seesaw,
				})
				table.insert(
					out.gate,
					{ id = to, x = border.x, z = border.z, r = ROOM.gate, reach = ROOM.gate }
				)
			end
		end
	end
	local function plain(kind: string, rows: { { any } })
		if #out[kind] == 0 then
			for n, at in rows do
				table.insert(out[kind], {
					id = at[4] or tostring(n),
					x = home.x + at[1],
					z = home.z + at[2],
					r = at[3],
					reach = at[3],
				})
			end
		end
	end
	plain("hill", { { 330, -330, 90 }, { -300, -260, 90 }, { 320, 240, 90 } })
	plain("bath", { { -240, 60, 16, home.stuff } })
	plain("print", { { 60, -260, 10 } })
	plain("champion", { { 200, 120, 16 }, { -200, -120, 16 }, { 0, 330, 16 } })
	plain("hole", { { -120, 430, 7 }, { 430, 40, 7 }, { -430, -60, 7 } })
	made[land] = out
	return out
end

function Spots.of(land: string, kind: string): { any }
	return all(land)[kind] or error("no such spot: " .. tostring(kind))
end

function Spots.near(land: string, x: number, z: number, reach: number): boolean
	for kind, list in all(land) do
		if kind ~= "place" then -- a place is filled by its own rows
			for _, spot in list do
				local far = (if kind == "print" and spot.r > 40 then 0 else spot.r) + reach
				if (spot.x - x) ^ 2 + (spot.z - z) ^ 2 < far * far then
					return true
				end
			end
		end
	end
	return false
end

return Spots
