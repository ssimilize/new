local set = require("./_set")
return function(_, piece)
	return set("yellowrooms", piece, { mouth = "smile" }, { "hair/moontails" })
end
