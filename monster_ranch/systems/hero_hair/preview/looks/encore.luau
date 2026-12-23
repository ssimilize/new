local set = require("./_set")
return function(_, piece)
	return set("encore", piece, { marks = "star" })
end
