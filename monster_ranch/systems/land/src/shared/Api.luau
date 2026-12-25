--[[
	Api: what both sides of Land answer from the pure functions. Api(Land) puts them on the system.

	  Land:At(x, z) -> land id              Land:Height(x, z) -> studs, where feet stand      Land:Floor(x, z)   only the ground
	  Land:Height(x, z, y)                  the same for feet at y: what hangs in the air counts only for whoever is on it
	  Land:Slope(x, z), Land:Road(x, z)     Land:Top(x, z) -> studs | nil      Land:RegisterTop(name, fn, x, z, r)   see Ground
	  Land:Thing(key) -> row | nil          Land:Things(x, z, reach) -> { row }      Land:All(land) -> { row }   what has a key
	  Land:Rows(land) -> { row }            everything that stands there, also without a key
	  Land:Natural(recipe) -> 0..3 | nil    Land:Place(row, factor?) -> CFrame
	  Land:Spots(land, kind) -> { spot }    see Spots
	  Land:Rim(recipe) -> boolean           one of the twelve kinds of its land that do something in four sizes (Twelve)
	  Land:RegisterTide(basin, fn(unix) -> 0..1)      how much of the water of a basin is away (Tide): the same on both sides
	  Land:Water(x, z) -> studs             how high the water stands now: 0, lower in a basin that runs dry (server and client)
	  Land:Hound() -> CFrame                how far the dog of Toon is from where he lies: identity, but for twelve minutes a week he
	                                        stands and turns (Dog). Whoever has put something on him: hound * where it lay
	  Land:Open(land) -> boolean            whether one can go there. A land that is folded (shared/Fold) has no things and no spots
]]
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
local Dog = require(script.Parent.Dog)
local Ground = require(script.Parent.Ground)
local Spots = require(script.Parent.Spots)
local Things = require(script.Parent.Things)
local Tide = require(script.Parent.Tide)
local Twelve = require(script.Parent.Twelve)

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
	Spots = function(land: string, kind: string): { any }
		return if Lands.open(land) then Spots.of(land, kind) else {}
	end,
	Hound = function(): CFrame
		return if Dog.At.lift == 0 then CFrame.identity else Dog.frame() * CFrame.new(-Dog.X, 0, -Dog.Z)
	end,
	Open = Lands.open,
	Rim = Twelve.has,
	RegisterTide = Tide.Register,
}

return function(Land: any)
	for name, fn in OF do
		Land[name] = function(_, ...)
			return fn(...)
		end
	end
end
