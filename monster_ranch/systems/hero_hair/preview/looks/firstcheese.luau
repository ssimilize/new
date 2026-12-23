local set = require("./_set")
return function(_, piece)
	return set("firstcheese", piece, { mouth = "smile" }, { "hair/cloudhair" })
end
