--[[
	What lies in the Lua heap of a client that has been played, by the folder it belongs to (scripts/heap -- --walk yes):
		local rows, total = require("./lib/weighed")(Loader, harness, isInstance)
		    rows    { { name, code, data, largest = { { path, MB } } } }, in MB, the largest first

	code    every module that was required, compiled as Roblox does it (level 1, lines for errors) and laid into a heap: what its functions,
	        constants and lines take there. Studio adds the names of the locals.
	data    tables, strings and buffers that can be reached from what a module returns, each counted once, for the first who holds it. Sizes as in
	        a 64-bit Luau: 16 bytes a value, 32 a named field. What only a local of a function knows cannot be seen from here.
]]

local luau = require("@lune/luau")

local MB = 2 ^ 20
local DEEP = 7 -- so many names of a trail are told

local function folder(short: string): string
	return string.match(short, "^content/[^/]+")
		or string.match(short, "^core/client/[^/]+/[^/]+%.luau$")
		or string.match(short, "^core/client/[^/]+/[^/]+")
		or string.match(short, "^systems/[^/]+/src/[^/]+")
		or string.match(short, "^[^/]+/[^/]+")
		or short
end

local function power(count: number): number
	return if count == 0 then 0 else 2 ^ math.ceil(math.log(count, 2))
end

-- What the functions of a source take. The collector may run in the middle: then once more.
local kept = {}
local function code(source: string): number
	local ok, compiled = pcall(luau.compile, source, { optimizationLevel = 1, debugLevel = 1 })
	if not ok then
		return 0
	end
	for _ = 1, 4 do
		local before = gcinfo()
		local made = luau.load(compiled, { debugName = "weighed" })
		local taken = gcinfo() - before
		if taken > 0 then
			table.insert(kept, made)
			return taken * 1024
		end
	end
	return #compiled * 1.7 -- the usual share
end

return function(Loader: any, harness: any, isInstance: (any) -> boolean): (any, number, any, any)
	local rows: { [string]: any } = {}
	local seen: { [any]: boolean } = {}
	local root = Loader.root
	local paths = {}
	for path in harness._modules do
		table.insert(paths, path)
	end
	-- Content and packages first: what they hold is theirs, also when a system keeps it as well.
	local function rank(path: string): number
		return if string.find(path, "/content/", 1, true)
			then 1
			elseif string.find(path, "/packages/", 1, true) then 2
			elseif string.find(path, "/src/shared/", 1, true) then 3
			elseif string.find(path, "/core/", 1, true) then 4
			else 5
	end
	table.sort(paths, function(a, b)
		return if rank(a) ~= rank(b) then rank(a) < rank(b) else a < b
	end)
	local total = 0
	local queues, modules = {}, {}
	for _, path in paths do
		local short = if string.sub(path, 1, #root) == root then string.sub(path, #root + 2) else path
		local name = folder(short)
		local row = rows[name] or { name = name, code = 0, data = 0, count = 0, holds = {} }
		rows[name] = row
		row.count += 1
		local own = code(Loader.files[path] or "")
		row.code += own
		table.insert(modules, { short, own })
		table.insert(queues, { row = row, short = short, value = harness._modules[path] })
	end
	-- The kernel and its parts know each other and everybody knows them: each is a root of its own, or the first who is asked holds them all.
	local kernel = harness.kernel
	seen[kernel] = true
	seen[harness] = true
	local roots = {}
	for name, part in kernel.Core do
		if type(part) == "table" and not seen[part] then
			seen[part] = true
			local row = { name = "Core." .. name, code = 0, data = 0, count = 0, holds = {} }
			rows[row.name] = row
			table.insert(roots, { row = row, short = "Core." .. name, value = part, root = true })
		end
	end
	seen[kernel.Core] = true
	table.move(queues, 1, #queues, #roots + 1, roots)
	local last = { name = "the kernel", code = 0, data = 0, count = 0, holds = {} }
	rows[last.name] = last
	table.insert(roots, { row = last, short = "kernel", value = kernel, root = true })
	for _, queue in roots do
		local row = queue.row
		if queue.root then
			seen[queue.value] = nil
		end
		local function visit(value: any, trail: string, depth: number): number
			local kind = type(value)
			if kind == "string" then
				if seen[value] then
					return 0
				end
				seen[value] = true
				return 25 + #value
			elseif kind == "buffer" then
				if seen[value] then
					return 0
				end
				seen[value] = true
				return 16 + buffer.len(value)
			elseif kind == "function" then
				if seen[value] then
					return 0
				end
				seen[value] = true
				return 64
			elseif kind == "userdata" then
				if seen[value] or isInstance(value) then
					return 0
				end
				seen[value] = true
				return 80
			elseif
				kind ~= "table"
				or seen[value]
				or isInstance(value)
				or value == harness
				or value == harness.world
			then
				return 0
			end
			seen[value] = true
			local list, fields, inner = 0, 0, 0
			local length = rawlen(value)
			for key, one in next, value do
				if type(key) == "number" and key >= 1 and key <= length then
					list += 1
				else
					fields += 1
					inner += visit(key, trail, depth + 1)
				end
				if depth < 150 then
					inner += visit(
						one,
						if depth < DEEP then trail .. "." .. string.sub(tostring(key), 1, 24) else trail,
						depth + 1
					)
				end
			end
			local own = 64 + 16 * power(list) + 32 * power(fields) + inner
			if own > MB / 4 and depth <= DEEP then
				table.insert(row.holds, { trail, own / MB })
			end
			return own
		end
		row.data += visit(queue.value, queue.short, 0)
	end
	local sorted = {}
	for _, row in rows do
		row.code /= MB
		row.data /= MB
		total += row.code + row.data
		table.sort(row.holds, function(a, b)
			return a[2] > b[2]
		end)
		table.insert(sorted, row)
	end
	table.sort(sorted, function(a, b)
		return a.code + a.data > b.code + b.data
	end)
	table.sort(modules, function(a, b)
		return a[2] > b[2]
	end)
	return sorted, total, kept, modules
end
