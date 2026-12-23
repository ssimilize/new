--!strict
--[[
	Tiny JSON encoder for Lune scripts with stable output: object keys keep the order given to
	Json.object(t, order) (other keys follow, sorted); plain tables are arrays when they are
	sequences, objects otherwise. Json.array({}) and Json.object({}) say what an empty table is.
]]

local Json = {}

local ORDER: { [any]: { string } | boolean } = setmetatable({}, { __mode = "k" }) :: any
local ARRAY: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any

function Json.object<T>(t: T, order: { string }?): T
	ORDER[t] = order or true
	return t
end

function Json.array<T>(t: T): T
	ARRAY[t] = true
	return t
end

local ESCAPES = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }

local function str(s: string): string
	return '"'
		.. string.gsub(s, '[%c"\\]', function(c: string)
			return ESCAPES[c] or string.format("\\u%04x", string.byte(c))
		end)
		.. '"'
end

local function isArray(t: { [any]: any }): boolean
	if ARRAY[t] then
		return true
	elseif ORDER[t] then
		return false
	end
	local n = #t
	if n == 0 then
		return next(t) == nil -- {} is an array unless marked
	end
	local count = 0
	for _ in t do
		count += 1
	end
	return count == n
end

local function encode(v: any, out: { string })
	local kind = type(v)
	if v == nil then
		table.insert(out, "null")
	elseif kind == "boolean" then
		table.insert(out, tostring(v))
	elseif kind == "number" then
		if v ~= v or v == math.huge or v == -math.huge then
			table.insert(out, "null")
		elseif v == math.floor(v) and math.abs(v) < 2 ^ 53 then
			table.insert(out, string.format("%d", v))
		else
			table.insert(out, string.format("%.10g", v))
		end
	elseif kind == "string" then
		table.insert(out, str(v))
	elseif kind == "table" then
		if isArray(v) then
			table.insert(out, "[")
			for i, item in ipairs(v) do
				if i > 1 then
					table.insert(out, ",")
				end
				encode(item, out)
			end
			table.insert(out, "]")
		else
			local keys: { string } = {}
			local seen: { [string]: boolean } = {}
			local order = ORDER[v]
			if type(order) == "table" then
				for _, k in order do
					if v[k] ~= nil then
						table.insert(keys, k)
						seen[k] = true
					end
				end
			end
			local rest: { string } = {}
			local original: { [string]: any } = {}
			for k in v do
				local name = tostring(k)
				original[name] = k
				if not seen[name] then
					table.insert(rest, name)
				end
			end
			table.sort(rest)
			table.move(rest, 1, #rest, #keys + 1, keys)
			table.insert(out, "{")
			for i, k in keys do
				if i > 1 then
					table.insert(out, ",")
				end
				table.insert(out, str(k) .. ":")
				encode(v[original[k]], out)
			end
			table.insert(out, "}")
		end
	else
		table.insert(out, str(tostring(v)))
	end
end

function Json.encode(v: any): string
	local out = {}
	encode(v, out)
	return table.concat(out)
end

return Json
