-- The galleries of preview/decor_<world>: every piece of a world on the ranch's own lawn before its fence, two to a
-- picture and big in it, a player beside them. `only`: "box,tree", to
-- look at a few.
local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Rig = require(script.Parent.Rig)

local FLOOR = 300
local EACH = 2
-- Long things are seen from the side.
-- How far a part reaches above its own origin, where that is a lot.
local TALL = { ufo = 6.8, rocket = 7.8, orbit_arms = 5.2, wagon = 13, mirror = 10.5 }
local TURN = { toon_snail = 58 }

local function tall(row: any): number
	local most = 5
	for _, part in row.parts do
		most = math.max(
			most,
			(part[3] or 0) + (TALL[part[1]] or if string.find(part[1], "3$") then 5.5 else 3.5)
		)
	end
	return math.max(most, row.tall or 0)
end

-- What stands around: grass that rolls a little, the fence, some flowers.
local function set(Kit: any): { any }
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position =
		true, Vector3.new(600, 2, 600), Vector3.new(0, FLOOR - 1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	local names = {}
	local function put(name: string, x: number, z: number, turn: number?, y: number?)
		if Kit:Has(name) then
			Kit:Put(name, CFrame.new(x, FLOOR + (y or 0), z) * CFrame.Angles(0, math.rad(turn or 0), 0))
			table.insert(names, name)
		end
	end
	put("toon/lawn", 0, 0, 0, -0.14)
	for i = -4, 4 do
		put("toon/fence", i * 20, 17, 180)
	end
	return names
end

return function(s: any, world: string, only: string?)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toon", 0)
	Kit:Ready(set(Kit), 60)
	local rows, all = {}, table.clone(Decor.List)
	for _, row in Decor.Corner do
		table.insert(all, row)
	end
	table.move(Decor.Season, 1, #Decor.Season, #all + 1, all)
	for _, row in all do
		if
			row.world == world
			and (not only or table.find(string.split(only, ","), string.match(row.id, "_(.+)$") :: string))
		then
			table.insert(rows, row)
		end
	end
	for first = 1, #rows, EACH do
		local made, names, label = {}, {}, {}
		local last = math.min(first + EACH - 1, #rows)
		local width, high = 0, 0
		for i = first, last do
			width += rows[i].size * 2 + 1
			high = math.max(high, tall(rows[i]))
		end
		local x = -width / 2
		for i = first, last do
			local row = rows[i]
			x += row.size + 0.5
			local turn = TURN[row.id] or (if i == first then 16 else -14)
			local things, list = Rig.Put(
				Kit,
				row.id,
				CFrame.new(-x, FLOOR, 0) * CFrame.Angles(0, math.rad(180 + turn - x * 1.1), 0)
			)
			x += row.size + 0.5
			for _, thing in things do
				table.insert(made, thing)
			end
			table.move(list, 1, #list, #names + 1, names)
			table.insert(label, row.name)
		end
		local avatar =
			s:Avatar(CFrame.new(width / 2 + 0.6, FLOOR + 3, 1.5) * CFrame.Angles(0, math.rad(-28), 0))
		Kit:Ready(names, 60)
		-- As close as the wider of width and height allows; a little from above.
		local far = math.max(width * 0.98 + 3, high * 2.05)
		s:Camera(
			CFrame.lookAt(
				Vector3.new(0.6, FLOOR + high * 0.5 + far * 0.2, -far),
				Vector3.new(0.6, FLOOR + high * 0.45, 0)
			),
			30
		)
		s:Step(0.2)
		s:Shot(table.concat(label, ", "))
		avatar:Destroy()
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
end
