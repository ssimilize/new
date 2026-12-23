-- Kaiju Bay, client: gives the world to the Stack, which builds it when a floor wears it and somebody comes near.
local Systems = game:GetService("ReplicatedStorage").Systems

local Ceiling = require(script.Ceiling)
local Moments = require(script.Moments)
local Place = require(script.Place)

local WorldKaiju = { Name = "WorldKaiju" }

function WorldKaiju.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if not stack then
		return
	end
	Moments.Say = ctx.UI.Say
	local function calm(): boolean
		return not ctx.Prefs.Motion()
	end
	Ceiling.Calm, Moments.Calm = calm, calm
	-- The player's own, the heaviest first: they play in the last scene.
	Moments.Pets = function(): { { line: string, kg: number, coat: string? } }
		local folder = Systems:FindFirstChild("Pets")
		local rules = folder and folder:FindFirstChild("Rules")
		local list = {}
		for line, pet in rules and ctx.Store:Get("profile.Pets.pets") or {} do
			table.insert(list, { line = line, kg = (require(rules) :: any).kg(pet), coat = pet.worn })
		end
		table.sort(list, function(a, b)
			return if a.kg == b.kg then a.line < b.line else a.kg > b.kg
		end)
		return list
	end
	stack:Add(Place)
end

return WorldKaiju
