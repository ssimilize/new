--[[
	Flag: somebody was here before. On the cloth is the player's own pet, the heaviest one of today. Who has none yet, on the
	very first flight, sees who threw them up here: Big Mama, and what her kitten will be one day.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)

type Any = any

local SCALE = 2.6
local MAMA, HEAVY = "staticat", 100000 -- her line, and kilograms

local Flag = {}

local store: Any, player: Any = nil, nil

function Flag.Init(ctx: Any)
	store, player = ctx.Store, ctx.Player
end

-- Her line, her weight, and her row in the save: what she wears.
function Flag.Hero(): (string, number, Any)
	local pets = store and store:Get("profile.Pets.pets")
	local best, most, row = nil, -1, nil
	for line, pet in pets or {} do
		local kg = Laws.kg(pet.eaten or 0, pet.rank)
		if kg > most or kg == most and line < best :: string then
			best, most, row = line, kg, pet
		end
	end
	if not best then
		return MAMA, HEAVY, nil
	end
	return best, most, row
end

function Flag.Raise(place: Any, cframe: CFrame)
	if place.Data.flag then
		return
	end
	place.Data.flag = true
	place:Put("moon/pole", cframe, { scale = SCALE, shadow = false })
	local cloth = cframe * CFrame.new(6.3 * SCALE, 19 * SCALE, 0)
	place:Put("moon/cloth", cloth, { scale = SCALE, shadow = false })
	local line, kg, pet = Flag.Hero()
	if not (place.Critters and place.Critters.Portrait) then
		return
	end
	local board = Instance.new("Part")
	board.Name = "FlagPicture"
	board.Anchored, board.CanCollide, board.CanQuery, board.CanTouch = true, false, false, false
	board.Transparency = 1
	board.Size = Vector3.new(7.4 * SCALE, 7 * SCALE, 0.1)
	board.CFrame = cloth * CFrame.new(-0.6 * SCALE, 0, 0.75 * SCALE) * CFrame.Angles(0, math.pi, 0)
	-- In PlayerGui: the engine draws no ViewportFrame in a gui that lies in the workspace (seen in Studio, 24 Dec 2026).
	local gui = Instance.new("SurfaceGui")
	gui.Name = "FlagPicture"
	gui.ResetOnSpawn = false
	gui.Adornee = board
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 14
	gui.LightInfluence = 0
	local ok, frame = pcall(function()
		return (place.Critters.Portrait(line, Laws.form(kg), { coat = pet and pet.worn, act = "cheer" }))
	end)
	if ok and frame then
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundTransparency = 1
		frame.Parent = gui
	end
	board.Parent = place.Folder
	gui.Parent = player:WaitForChild("PlayerGui")
	place:Own(function()
		gui:Destroy()
		board:Destroy()
	end)
end

return Flag
