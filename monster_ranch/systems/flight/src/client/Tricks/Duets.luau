--[[
	Duets: what two tricks make together when their elements fit (the rules: Tally, `use.duet`; both count 1.5 times).
	  Duets.Of(first, second) -> { seconds, play(act, partner, life) }?      first and second are rows of content/Lines
	The act of the second pet plays it; `partner` is the act of the first. Its things belong to the finale and go with it.
]]

local Duets = {}

function Duets.Of(_first: any, _second: any): any?
	return nil
end

return Duets
