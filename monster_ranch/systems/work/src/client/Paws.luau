--[[
	Paws: one sees at a sleeper what she has worked at: flour on nose and brow at mill and oven, earth at the garden, the colour of the
	tub, and the prints of her paws in it, from her place to where she lies, fainter with every step.

		local off = Paws.on(ctx, critter, place, parent, from, to) -> function that wipes them away
]]
local Paws = {}

local V = Vector3.new
local FLOUR, EARTH = Color3.fromRGB(255, 252, 240), Color3.fromRGB(122, 74, 51)
local COLOURS: { [string]: { Color3 } } = {
	garden = { EARTH, Color3.fromRGB(255, 159, 208) }, -- the last one is on the nose
	mill = { FLOUR },
	oven = { FLOUR, Color3.fromRGB(255, 159, 206) }, -- icing
	dye = { Color3.fromRGB(63, 180, 255), Color3.fromRGB(255, 90, 95) },
	press = { Color3.fromRGB(185, 196, 216) },
}
local MOST = 9 -- prints

local function dab(size: Vector3, colour: Color3): Part
	local part = Instance.new("Part")
	part.Name = "Dab"
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	part.Material = Enum.Material.SmoothPlastic
	part.Color, part.Size = colour, size
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

-- Dabs on nose, cheek and brow.
local FACE = { { "mouth", 0.09, 0.7, 0.9 }, { "mouth", 0.065, -1.9, 0.2 }, { "head", 0.12, 0.5, -0.1 } }

function Paws.on(ctx: any, critter: any, place: string, parent: any, from: Vector3, to: Vector3): () -> ()
	local colours = COLOURS[place]
	if not colours then
		return function() end
	end
	local tall, stops = critter.height, {}
	for index, row in FACE do
		local wide = tall * row[2]
		local part = dab(V(wide, wide * 0.8, wide * 0.55), colours[(index - 1) % #colours + 1])
		table.insert(stops, critter:Attach(part, row[1], CFrame.new(wide * row[3], wide * row[4], 0)))
	end
	-- Two and two, left and right, as she went.
	local way = (to - from) * V(1, 0, 1)
	local step = math.clamp(tall * 0.55, 1.4, 5)
	local count = math.min(MOST, way.Magnitude // step)
	local Land = ctx:Get("Land")
	for n = 1, count do
		local side = if n % 2 == 0 then 1 else -1
		local ahead = way.Unit
		local at = from + ahead * step * n + V(-ahead.Z, 0, ahead.X) * side * tall * 0.14
		at = V(at.X, (if Land then Land:Height(at.X, at.Z) else from.Y) + 0.06, at.Z)
		local size = math.clamp(tall * 0.17, 0.4, 2.2) * (1 - 0.05 * n) -- there is less on them at every step
		local print = dab(V(size, 0.14, size * 1.25), colours[1])
		print.CFrame = CFrame.lookAt(at, at + ahead)
		print.Parent = parent
		table.insert(stops, function()
			print:Destroy()
		end)
	end
	return function()
		for _, stop in stops do
			stop()
		end
	end
end

return Paws
