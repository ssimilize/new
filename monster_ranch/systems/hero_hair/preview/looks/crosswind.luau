local set = require("./_set")
return function(_, piece)
	return set("crosswind", piece, { mouth = "smile" }, { "hair/sunwave" })
end
