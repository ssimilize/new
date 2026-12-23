local set = require("./_set")
return function(_, piece)
	return set("comet", piece, { mouth = "smile" }, { "hair/starfall" })
end
