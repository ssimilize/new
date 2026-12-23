local set = require("./_set")
return function(_, piece)
	return set("windup", piece, { marks = "tincheeks", mouth = "smile" }, { "hair/catnap" })
end
