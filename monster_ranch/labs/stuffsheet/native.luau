-- Lune's Vector3 is an object of Rust and a hundred times slower than Luau's own vector: a body in a stuff took 25 seconds. Here
-- the files that only calculate are rewritten to the vector while they are loaded (in this process only), and a body takes two.
--		require("./native")(Loader, { "core/client/Critters/Stuffs/Form.luau", ... })   before anybody requires them
-- Known: a:Dot(b) Cross Lerp Min Max, .Magnitude, .Unit, Vector3.new zero one xAxis yAxis zAxis, CFrame with vectors in Extra:Ball.

local WORDS = {
	["if"] = true,
	["and"] = true,
	["or"] = true,
	["not"] = true,
	["return"] = true,
	["then"] = true,
	["else"] = true,
	["in"] = true,
	["while"] = true,
	["until"] = true,
	["elseif"] = true,
}

-- Where the expression begins that ends right before `stop`.
local function start(text: string, stop: number): number
	local i = stop - 1
	while i > 0 do
		while string.find(string.sub(text, i, i), "%s") do
			i -= 1
		end
		local c = string.sub(text, i, i)
		if c == ")" or c == "]" or c == "}" then
			local depth = 0
			repeat
				local one = string.sub(text, i, i)
				if one == ")" or one == "]" or one == "}" then
					depth += 1
				elseif one == "(" or one == "[" or one == "{" then
					depth -= 1
				end
				i -= 1
			until depth == 0
			-- a call or an index: what is called stands right before it
			if not string.find(string.sub(text, i, i), "[%w_%)%]]") then
				return i + 1
			end
		else
			local from = i
			while string.find(string.sub(text, from, from), "[%w_]") do
				from -= 1
			end
			local word = string.sub(text, from + 1, i)
			if WORDS[word] then
				return i + 1
			end
			local before = string.sub(text, from, from)
			if (before == "." and string.sub(text, from - 1, from - 1) ~= ".") or before == ":" then
				i = from - 1
			else
				return from + 1
			end
		end
	end
	return 1
end

local CALLS =
	{ Dot = "vector.dot", Cross = "vector.cross", Lerp = "vlerp", Min = "vector.min", Max = "vector.max" }
local HEAD = table.concat({
	"local vlerp = function(a, b, t) return if type(a) == 'vector' then a + (b - a) * t else a:Lerp(b, t) end",
	"local vmag = function(a) return if type(a) == 'vector' then vector.magnitude(a) else a.Magnitude end",
	"local vunit = function(a) return if type(a) == 'vector' then a / vector.magnitude(a) else a.Unit end",
	"local vto = function(a) return if type(a) == 'vector' then Vector3.new(a.x, a.y, a.z) else a end",
	"local vof = function(a) return vector.create(a.X, a.Y, a.Z) end",
	"",
}, "; ")

local function rewrite(source: string): string
	-- Comments go first (they may hold anything), but the lines stay where they are.
	local head = string.match(source, "^%-%-!native") or ""
	source = string.gsub(source, "%-%-%[%[.-%]%]", function(all)
		return (string.gsub(all, "[^\n]", ""))
	end)
	source = string.gsub(source, "%-%-[^\n]*", "")
	source = string.gsub(source, "frame %* %(c %* size%)", "vof(frame * vto(c * size))")
	source = string.gsub(
		source,
		"frame:VectorToWorldSpace%(%(c / size%)%.Unit%)",
		"vof(frame:VectorToWorldSpace(vto(vunit(c / size))))"
	)
	source = string.gsub(source, "CFrame%.new(%b())", function(inner)
		return if string.find(inner, ",") and not string.find(inner, "v3")
			then "CFrame.new" .. inner
			else "CFrame.new(vto" .. inner .. ")"
	end)
	source = string.gsub(source, "CFrame%.fromMatrix(%b())", function(inner)
		return "(function(a, b, c) return CFrame.fromMatrix(vto(a), vto(b), vto(c)) end)" .. inner
	end)
	source = string.gsub(source, "Vector3%.new", "vector.create")
	source = string.gsub(source, "Vector3%.zero", "vector.zero")
	source = string.gsub(source, "Vector3%.one", "vector.one")
	source = string.gsub(source, "Vector3%.([xyz])Axis", function(axis)
		return if axis == "x"
			then "vector.create(1, 0, 0)"
			elseif axis == "y" then "vector.create(0, 1, 0)"
			else "vector.create(0, 0, 1)"
	end)
	for name, call in CALLS do
		while true do
			local a, b = string.find(source, ":" .. name .. "%(")
			if not a then
				break
			end
			local from = start(source, a)
			source = string.sub(source, 1, from - 1)
				.. call
				.. "("
				.. string.sub(source, from, a - 1)
				.. ", "
				.. string.sub(source, b + 1)
		end
	end
	for name, call in { Magnitude = "vmag", Unit = "vunit" } do
		while true do
			local a, b = string.find(source, "%." .. name .. "%f[^%w_]")
			if not a then
				break
			end
			local from = start(source, a)
			source = string.sub(source, 1, from - 1)
				.. call
				.. "("
				.. string.sub(source, from, a - 1)
				.. ")"
				.. string.sub(source, b + 1)
		end
	end
	return head .. source, HEAD
end

-- Everything in it that is a Vector3 becomes a vector (a rig: small, read once).
local function convert(value: any, seen: any?): any
	local met = seen or {}
	if typeof(value) == "Vector3" then
		return vector.create(value.X, value.Y, value.Z)
	elseif type(value) == "table" and not met[value] and getmetatable(value) == nil then
		met[value] = true
		local copy = {}
		for k, v in value do
			copy[k] = convert(v, met)
		end
		return copy
	end
	return value
end

return {
	load = function(Loader: any, files: { string })
		for _, file in files do
			local path = Loader.root .. "/" .. file
			local source, head = rewrite(Loader.files[path])
			-- The helpers stand in the first line, after what makes the file fast.
			source = "--!native\n" .. head .. "do end; " .. string.gsub(source, "^%-%-!native\r?\n", "", 1)
			Loader.setSource(path, source)
		end
	end,
	convert = convert,
	rewrite = rewrite,
}
