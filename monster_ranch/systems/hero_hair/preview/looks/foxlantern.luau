local set = require("./_set")
return function(_, piece)
	return set("foxlantern", piece, { marks = "fox" })
end
