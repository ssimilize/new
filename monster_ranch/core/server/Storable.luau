--!native
--[[
	Storable: what a DataStore can keep. It refuses NaN, infinity, functions, Instances and every Roblox type, text that is no
	UTF-8, tables with numbers and names as keys, lists with holes, tables that contain themselves, and more than 4 MB; and it
	refuses the whole value then. Pure, needs no service: the mock stores of the specs use it too.

	  Storable.fit(data, good, tell) -> data'
	      The same table when all is well (day 100 of a save: see SaveGuard.spec for the time). Else a copy in which each wrong place
	      is what `good`, the value the store has now, says there; where it says nothing the place is left out. `data` itself is never
	      changed. tell(path, why) for each such place, "Settings.music", "is nan".
	      A list with holes is closed up instead, as long as at least half of its places are filled: that loses nothing.
	  Storable.refuses(value) -> string?     what a store would say: the first wrong place and why
]]

local Storable = { MOST = 4194304 }

type Tell = (path: string, why: string) -> ()

local HUGE = math.huge

-- Nothing wrong in here? The way every save goes, so it says no more than that. What lies DEEP inside each other is taken for a
-- table in itself; `mend` finds out.
local DEEP = 40
local utf8len = utf8.len
local function sound(value: any, depth: number): boolean
	local count, last, names = 0, 0, false
	for key, inner in value do
		local kind = type(key)
		if kind == "string" then
			names = true
			if not utf8len(key) then
				return false
			end
		elseif kind == "number" and key >= 1 and key % 1 == 0 then
			count += 1
			if key > last then
				last = key
			end
		else
			return false
		end
		kind = type(inner)
		if kind == "string" then
			if not utf8len(inner) then
				return false
			end
		elseif kind == "number" then
			if inner ~= inner or inner == HUGE or inner == -HUGE then
				return false
			end
		elseif kind == "table" then
			if depth == DEEP or not sound(inner, depth + 1) then
				return false
			end
		elseif kind ~= "boolean" then
			return false
		end
	end
	return count == last and not (names and count > 0)
end

local function wrong(value: any): string?
	local kind = type(value)
	if kind == "number" then
		return if value ~= value or math.abs(value) == HUGE then "is " .. tostring(value) else nil
	elseif kind == "string" then
		return if utf8.len(value) then nil else "is no UTF-8"
	end
	return if kind == "boolean" or kind == "table" then nil else "is a " .. typeof(value)
end

local function mend(value: any, good: any, path: string, above: { [any]: boolean? }, tell: Tell): any
	local why = if above[value] then "contains itself" else wrong(value)
	if why then
		tell(path, why)
		return good
	elseif type(value) ~= "table" then
		return value
	end
	local names, count, last, whole = 0, 0, 0, true
	for key in value do
		if type(key) == "number" then
			count += 1
			last = math.max(last, key)
			whole = whole and key >= 1 and key % 1 == 0
		elseif type(key) == "string" and utf8.len(key) then
			names += 1
		else
			tell(
				path,
				"has a key that is a "
					.. (if type(key) == "string" then "text without UTF-8" else typeof(key))
			)
		end
	end
	local list = names == 0 and count > 0
	if names > 0 and count > 0 then
		tell(path, "has numbers and names as keys")
		if type(good) == "table" then
			return good
		end
	elseif list and (not whole or last ~= count) then
		tell(path, "is a list with holes, or has numbers for names")
		if not whole or last > 2 * count then
			return good
		end
	end
	above[value] = true
	local out = {}
	local function one(key: any): any
		local before = if type(good) == "table" then good[key] else nil
		return mend(value[key], before, path .. "." .. tostring(key), above, tell)
	end
	if list then
		for place = 1, last do
			if value[place] ~= nil then
				table.insert(out, one(place)) -- nothing is inserted for nil
			end
		end
	else
		for key in value do
			if type(key) == "string" and utf8.len(key) then
				out[key] = one(key)
			end
		end
	end
	above[value] = nil
	return out
end

function Storable.fit(data: any, good: any, tell: Tell): any
	local out = nil
	for name, section in data do
		if type(name) ~= "string" or type(section) ~= "table" or not sound(section, 1) then
			out = out or table.clone(data)
			if type(name) == "string" then
				out[name] = mend(section, if type(good) == "table" then good[name] else nil, name, {}, tell)
			else
				tell(tostring(name), "is no name of a section")
				out[name] = nil
			end
		end
	end
	return out or data
end

-- Characters of the JSON, near enough: what a letter needs that is written as \n or \u0001 is left out.
local function size(value: any): number
	if type(value) == "table" then
		local sum = 2
		for key, inner in value do
			sum += size(inner) + 1 + (if type(key) == "string" then #key + 3 else 0)
		end
		return sum
	end
	return if type(value) == "string" then #value + 2 else #tostring(value)
end

function Storable.refuses(value: any): string?
	if type(value) == "table" and sound(value, 1) or type(value) ~= "table" and not wrong(value) then
		local much = size(value)
		return if much > Storable.MOST
			then string.format("the value has %d characters, 4 MB is the most", much)
			else nil
	end
	local first: string? = nil
	mend(value, nil, "value", {}, function(path, why)
		first = first or path .. " " .. why
	end)
	return first
end

return Storable
