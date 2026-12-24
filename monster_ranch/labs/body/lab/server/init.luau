-- Lab of lane body, server: everybody has twelve lights from the start, so that all four sizes can be ridden. Workspace attribute
-- LabPool changes the number. The driver may ask to stand somewhere. The nine baths, each in its own land out there, lie side by side
-- here (meadow.txt), with something beside each to try its law on.
local Where = require(game:GetService("ReplicatedStorage").Systems.Lab.Where)
local BATHS = {
	{ "ink", 100, 172 },
	{ "jelly", 145, 172 },
	{ "clay", 190, 172 },
	{ "plush", 235, 172 },
	{ "foil", 280, 172 },
	{ "paint", 100, 217 },
	{ "film", 145, 217 },
	{ "fluff", 190, 217 },
	{ "moon", 235, 217 },
}

local Lab = { Name = "Lab", Dependencies = { "Big", "Mount", "Land" } }

function Lab.Init(context)
	local Big, Mount, Land = context:GetSystem("Big"), context:GetSystem("Mount"), context:GetSystem("Land")
	function Big:Pool()
		return workspace:GetAttribute("LabPool") or 12
	end
	local spots = Land.Spots
	function Land:Spots(land, kind)
		local list = spots(self, land, kind)
		if land == "toon" and kind == "bath" then
			list = table.clone(list or {})
			for _, bath in BATHS do
				table.insert(list, { id = bath[1], x = bath[2] + Where.x, z = bath[3] + Where.z, r = 14 })
			end
		end
		return list
	end
	context.Net:Handle("Go", function(player, args)
		Mount:Put(player, args.x, Land:Height(args.x, args.z), args.z, "lab", args.r)
		return {}
	end)
end

return Lab
