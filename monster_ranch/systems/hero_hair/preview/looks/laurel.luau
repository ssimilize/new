local set = require("./_set")
return function(_, piece)
	return set("laurel", piece, { mouth = "smile" }, { "hair/ringlets" })
end
