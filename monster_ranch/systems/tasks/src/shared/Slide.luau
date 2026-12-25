--!strict
--[[
	The slide: whoever has the silver piece "run" of a land (all six mouse holes in one go) finds them joined from then on. In at one, a
	picture of each of the others over it, one tap, two seconds in the dark with the things of that house flying by, out at the other.
	A friend who goes in right behind her comes along.

		Slide.others(task) -> { place }     the holes one can slide to from here, always in the same order; {} = no hole
		Slide.may(from, to) -> boolean
	Global  Tasks.slides = { [from] = { to, till } }      it stands open behind somebody until then
	Session Tasks.slide = false | { from, to, at }        I am in it
]]
local Config = require(script.Parent.Config)

local Slide = {}

Slide.SECONDS = 2
Slide.BEHIND = 6 -- seconds it stands open for whoever follows
Slide.NEAR = 22 -- studs from the hole
Slide.UNDER = Config.UNDER - 60 -- below the burrow, where somebody may be playing

function Slide.others(task: string): { any }
	for _, places in Config.PLACES :: any do
		local list, here = {}, false
		for _, place in places do
			if place.kind == "hole" then
				if place.id == task then
					here = true
				else
					table.insert(list, place)
				end
			end
		end
		if here then
			return list
		end
	end
	return {}
end

function Slide.may(from: string, to: string): boolean
	for _, place in Slide.others(from) do
		if place.id == to then
			return true
		end
	end
	return false
end

return Slide
