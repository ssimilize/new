-- The outermost points of every monster by bone, in shares of 1000 of her height, for labs/body/seat.py: lune run labs/body/outline
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local all = {}

-- Ears that hang by themselves are not in the measured outline (Mochibun's thick loops hid the hero to his hair, bus 6): then a ball round
-- both ends of every joint of theirs stands for them. How thick they are, in thousandths of her height:
local THICK = { mochibun = 125, boolet = 90 }
local BALL = {
	{ 0, 1, 0 },
	{ 0, -1, 0 },
	{ 0.7, 0, 0.7 },
	{ -0.7, 0, 0.7 },
	{ 0.7, 0, -0.7 },
	{ -0.7, 0, -0.7 },
	{ 0, 0.6, 0.8 },
	{ 0, 0.6, -0.8 },
	{ 0.8, 0.6, 0 },
	{ -0.8, 0.6, 0 },
}
for _, line in fs.readDir("content/pets") do
	if not fs.isFile("content/pets/" .. line .. "/Rigs.luau") then
		continue
	end
	local rigs = require("../../content/pets/" .. line .. "/Rigs") :: any
	for form, r in rigs do
		if type(r) ~= "table" or not r.outline or not r.marks then
			continue
		end
		-- what hangs on the tail goes down with it when she trails it
		local names, by, tail, joint = {}, {}, {}, nil
		for i, bone in string.split(r.bones, ";") do
			local f = string.split(bone, " ")
			names[i] = f[1]
			if string.sub(f[1], 1, 4) == "tail" or tail[names[tonumber(f[2])]] then
				tail[f[1]] = true
				joint = joint or { tonumber(f[3]), tonumber(f[4]), tonumber(f[5]) }
			end
		end
		local o = string.split(r.outline, " ")
		for i = 1, #o - 3, 4 do
			local name = names[tonumber(o[i])]
			local x, y, z = tonumber(o[i + 1]), tonumber(o[i + 2]), tonumber(o[i + 3])
			if name and x and y and z then
				by[name] = by[name] or {}
				table.insert(by[name], { x, y, z })
			end
		end
		for _, bone in string.split(r.bones, ";") do
			local f = string.split(bone, " ")
			if string.find(f[1], "^ear") and not by[f[1]] and f[8] then
				local points, thick = {}, THICK[line] or 60
				for from = 3, 6, 3 do
					for _, way in BALL do
						table.insert(points, {
							math.round(tonumber(f[from]) :: number / 10 + way[1] * thick),
							math.round(tonumber(f[from + 1]) :: number / 10 + way[2] * thick),
							math.round(tonumber(f[from + 2]) :: number / 10 + way[3] * thick),
						})
					end
				end
				by[f[1]] = points
			end
		end
		all[line .. form] =
			{ by = by, tail = tail, joint = joint, crown = r.marks.crown, back = r.marks.back }
	end
end
fs.writeFile("build/body/outlines.json", serde.encode("json", all))
local n = 0
for _ in all do
	n += 1
end
print(n .. " bodies in build/body/outlines.json")
