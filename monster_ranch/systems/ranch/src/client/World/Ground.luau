--[[
	Ground: what stands on every ranch, the own one and those of the neighbours, in the frame of the plot.

		Ground.near(put, own)   put(name, cframe, options) for each thing; 50 things
		Ground.far(put)      what is seen of it from the other side of the plaza: 3 things
		Ground.POND ...      places that content/Ranch.luau does not know
]]

local Ranch = require(game:GetService("ReplicatedStorage").Content.Ranch)

local Cat = require(script.Parent.Cat)

local Ground = {}

Ground.POND = Vector3.new(-40, 0, -6)
Ground.WATER = 0.5 -- height of its water
Ground.BELL = Vector3.new(12, 0, -57)
Ground.HILL = 6 -- height of her hill
Ground.SPAWN = Vector3.new(47, 0, 10) -- beside the pad
-- What the first look falls on: a little left of the seesaw, so that Big Mama's face is in the picture as well as the tower.
Ground.LOOK = Vector3.new(-3.7, 0, -25)

local HALF = 60
local PANEL = 20

local function yaw(degrees: number): CFrame
	return CFrame.Angles(0, math.rad(degrees), 0)
end

local function fence(put: any, wide: number)
	local count = 0
	local function run(from: Vector3, to: Vector3, turn: number)
		local way = to - from
		local panels = math.max(1, math.floor(way.Magnitude / wide + 0.5))
		for index = 0, panels - 1 do
			count += 1
			put(
				if count % 5 == 3 then "toon/fence_peep" else "toon/fence",
				CFrame.new(from + way * ((index + 0.5) / panels)) * yaw(turn),
				{ scale = way.Magnitude / panels / PANEL, shadow = false, hop = true }
			)
		end
	end
	run(Vector3.new(-HALF, 0, -HALF), Vector3.new(-9, 0, -HALF), 0)
	run(Vector3.new(9, 0, -HALF), Vector3.new(HALF, 0, -HALF), 0)
	run(Vector3.new(HALF, 0, HALF), Vector3.new(-HALF, 0, HALF), 180)
	run(Vector3.new(-HALF, 0, HALF), Vector3.new(-HALF, 0, -HALF), 90)
	run(Vector3.new(HALF, 0, -HALF), Vector3.new(HALF, 0, HALF), -90)
end

-- Where daisies stand: x, z, size. Around the places where somebody stands and looks.
Ground.DAISIES = {
	{ 40.5, 13, 0.65 },
	{ -27, 10, 1.1 }, -- none beside the pad: there one looks at the medal shelf
	{ 47, 19, 0.6 },
	{ 31, 11.5, 0.9 },
	{ 34, -10, 0.8 },
	{ 20, -8, 1.1 },
	{ 16, 30, 1 },
	{ -12, 40, 1.1 },
	{ -20, -26, 1.2 },
	{ -53, -28, 1 },
	{ 26, 50, 1.2 },
	{ -10, -12, 0.9 },
	{ 54, 30, 1.1 },
	{ -14, -53, 1 },
	{ -53, 52, 1.2 },
}

function Ground.near(put: any, own: boolean?)
	put("toon/lawn", CFrame.identity, { shadow = false })
	put("toon/turf", CFrame.identity, { shadow = false })
	put("toon/paths", CFrame.new(0, 0.12, 0), { shadow = false })
	Cat.put(put, own)
	put(
		"toon/hill",
		CFrame.new(Ranch.HILL),
		{ shadow = false, live = { breathe = 0.03, period = 10, phase = 0 } }
	)
	put("toon/pond", CFrame.new(Ground.POND))
	fence(put, 20)
	for index, row in Ground.DAISIES do
		put(
			({ "toon/daisies", "toon/daisies_pink", "toon/daisies_blue" })[index % 3 + 1],
			CFrame.new(row[1], 0.1, row[2]) * yaw(35 + 50 * math.sin(index * 2.2)),
			{ scale = row[3], shadow = false, hop = true }
		)
	end
end

function Ground.far(put: any)
	put("toon/lawn_far", CFrame.identity, { shadow = false })
	put("toon/gate_far", CFrame.new(Ranch.GATE), { shadow = false })
	put("toon/hill", CFrame.new(Ranch.HILL), { shadow = false })
end

-- The name on the board of a gate, readable from both sides. `font`: a Font.
function Ground.sign(folder: any, plot: CFrame, name: string, font: any): any
	local board = Instance.new("Part")
	board.Name = "Sign"
	board.Anchored = true
	board.CanCollide, board.CanQuery, board.CanTouch, board.CastShadow = false, false, false, false
	board.Transparency = 1
	board.Size = Vector3.new(9.8, 2.5, 0.74)
	board.CFrame = plot
		* CFrame.new(Ranch.GATE + Vector3.new(0, 10.8, 0))
		* CFrame.Angles(0, 0, math.rad(-1.6))
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 32
		gui.LightInfluence = 0.3
		gui.MaxDistance = 260
		local label = Instance.new("TextLabel")
		label.Name = "Name"
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.FontFace = font
		label.Text = name
		label.TextColor3 = Color3.fromRGB(74, 45, 28)
		label.TextScaled = true
		label.Parent = gui
		gui.Parent = board
	end
	board.Parent = folder
	return board
end

return Ground
