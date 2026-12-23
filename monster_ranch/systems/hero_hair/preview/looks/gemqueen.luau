local set = require("./_set")
return function(_, piece)
	return set("gemqueen", piece, { mouth = "smile" }, { "hair/highpony" })
end
