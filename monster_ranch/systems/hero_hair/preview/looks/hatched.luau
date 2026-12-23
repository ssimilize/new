local set = require("./_set")
return function(_, piece)
	return set("hatched", piece, { mouth = "smile" }, { "hair/peachfluff" })
end
