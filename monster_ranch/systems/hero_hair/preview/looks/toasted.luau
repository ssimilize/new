local set = require("./_set")
return function(_, piece)
	return set("toasted", piece, { mouth = "smile" })
end
