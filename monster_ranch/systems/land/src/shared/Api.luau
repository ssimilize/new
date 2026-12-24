--[[
	Api: what both sides of Land answer from the pure functions. Api(Land) puts them on the system.

	  Land:At(x, z) -> land id              Land:Height(x, z) -> studs, where feet stand      Land:Floor(x, z)   only the ground
	  Land:Slope(x, z), Land:Road(x, z)     Land:Top(x, z) -> studs | nil      Land:RegisterTop(name, fn)   see Ground
	  Land:Thing(key) -> row | nil          Land:Things(x, z, reach) -> { row }      Land:All(land) -> { row }   what has a key
	  Land:Rows(land) -> { row }            everything that stands there, also without a key
	  Land:Natural(recipe) -> 0..3 | nil    Land:Place(row, factor?) -> CFrame
	  Land:Spots(land, kind) -> { spot }    see Spots
]]
local Ground = require(script.Parent.Ground)
local Spots = require(script.Parent.Spots)
local Things = require(script.Parent.Things)

local OF: { [string]: (...any) -> any } = {
	At = Ground.At,
	Height = Ground.Height,
	Floor = Ground.Floor,
	Slope = Ground.Slope,
	Road = Ground.Road,
	Top = Ground.Top,
	RegisterTop = Ground.RegisterTop,
	Thing = Things.get,
	Things = Things.near,
	All = Things.list,
	Rows = Things.of,
	Natural = Things.natural,
	Place = Things.place,
	Spots = Spots.of,
}

return function(Land: any)
	for name, fn in OF do
		Land[name] = function(_, ...)
			return fn(...)
		end
	end
end
