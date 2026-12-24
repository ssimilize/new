local set = require("./_set")
return function(_, piece)
	return set("stitches", piece, { mouth = "smile" })
end
