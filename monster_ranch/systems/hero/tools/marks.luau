--!native
-- What the rigs say about the places she rides on:  lune run systems/hero/tools/marks [line ...]
local process = require("@lune/process")
local Bodies = require("./bodies")
local list = if process.args[1] then process.args else Bodies.lines()
local function n(v: any): string
	if type(v) == "table" then
		local out = {}
		for i, x in v do
			out[i] = if type(x) == "number" then string.format("%.2f", x) else n(x)
		end
		return table.concat(out, ",")
	end
	return tostring(v)
end
for _, line in list do
	for stage = 1, 4 do
		local rig = Bodies.rig(line, stage)
		if rig then
			local ears = {}
			for _, bone in rig.bones do
				if
					string.find(bone.name, "^ear")
					or string.find(bone.name, "^horn")
					or string.find(bone.name, "^ant")
				then
					table.insert(ears, bone.name)
				end
			end
			local m = rig.marks
			print(
				string.format(
					"%-11s %d %-10s crown %s  back %s  neck %s half %s  low %s high %s  %s",
					line,
					stage,
					tostring(rig.form),
					n(m.crown),
					n(m.back),
					n(m.neck),
					n(m.neckHalf),
					n(rig.bodyLow),
					n(rig.bodyHigh),
					table.concat(ears, " ")
				)
			)
		end
	end
end
