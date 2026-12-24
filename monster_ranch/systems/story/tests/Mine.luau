-- A phone that complains of everything but what other systems say of each other: two of them make a shape of the same name.
local THEIRS = { "^%[Kit%] %w+/[%w_]+ is made twice" }

return function(c: any): any
	local problems = c.Problems
	c.Problems = function(self)
		return problems(self, THEIRS)
	end
	return c
end
