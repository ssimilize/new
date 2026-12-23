-- The ten coats on one pet, then her ranks 1, 3, 6 and 9, then outfits. The coats are painted on her real texture only
-- with PET_PICTURES="<main checkout>/monster-ranch-idle/art/export|meteorlynx" (scripts/runtime/MockPictures.luau).
return function(s)
	local C = s.Core.Critters
	s:Camera(CFrame.lookAt(Vector3.new(0, 7, 40), Vector3.new(0, 5.4, 0)), 23)
	local pets = {}
	local function row(list, make)
		for _, pet in pets do
			pet:Destroy()
		end
		table.clear(pets)
		for i, what in list do
			local options = make(what)
			options.line = options.line or "cometkit"
			options.size = options.size or 4
			options.still, options.own, options.detail = true, true, "full"
			local pet = C.New(options)
			local columns = math.min(5, #list)
			local column, up = (i - 1) % columns, (i - 1) // columns
			pet:Place(
				CFrame.new((column - (columns - 1) / 2) * 5.4, up * 6.4, -up * 2)
					* CFrame.Angles(0, math.pi + 0.5, 0)
			)
			table.insert(pets, pet)
		end
	end
	row(s.Content.Coats.List, function(coat)
		return { form = 2, coat = coat.id }
	end)
	s:Step(2.5)
	local failed = C.World.skins.failed
	if failed then
		print("a coat could not be painted: " .. tostring(failed))
	end
	s:Shot("coats")
	s:Step(0.6)
	s:Shot("coats a moment later")
	row({ 1, 3, 6, 9 }, function(rank)
		return { form = 1, line = "staticat", rank = rank }
	end)
	s:Step(1)
	s:Shot("ranks 1 3 6 9")
	row(
		{ "party", "cap", "flower", "crown", "sailor", "propeller", "nightcap", "goggles", "wings", "shell" },
		function(name)
			local back = name == "wings" or name == "shell"
			return {
				form = 2,
				line = "staticat",
				outfit = { scarf = true, hat = if back then nil else name, back = if back then name else nil },
			}
		end
	)
	s:Step(1)
	s:Shot("outfits")
end
