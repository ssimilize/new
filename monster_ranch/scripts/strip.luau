--[[
	Takes comments and indentation out of every script of a tree that is built (tools/playable.py). Never in the working tree:
		lune run scripts/strip -- <folder> <folder> ...         writes, from the root of the copy
		lune run scripts/strip -- --say <folder> ...            only says how much it would be
		lune run scripts/strip -- --unchecked <folder> ...      and tells Studio not to read the types of 3,000 scripts when it opens the place
	A file the compiler would read differently afterwards stays as it is and is named (lib/strip).
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local strip = require("./lib/strip")

local say, unchecked, folders = false, false, {}
for _, word in process.args do
	if word == "--say" then
		say = true
	elseif word == "--unchecked" then
		unchecked = true
	elseif word ~= "--" then
		table.insert(folders, word)
	end
end
assert(#folders > 0, "which folders?")
assert(say or not fs.isFile("tools/slot.py"), "this is the working tree: only a copy may lose its comments")

local files, before, after, kept = 0, 0, 0, {}
local function visit(path: string)
	for _, name in fs.readDir(path) do
		local at = path .. "/" .. name
		if fs.isDir(at) then
			visit(at)
		elseif string.match(name, "%.luau$") then
			local source = fs.readFile(at)
			local short = strip.text(source)
			if unchecked then
				short = strip.unchecked(short)
			end
			files += 1
			before += #source
			if strip.same(source, short) then
				after += #short
				if not say and short ~= source then
					fs.writeFile(at, short)
				end
			else
				after += #source
				table.insert(kept, at)
			end
		end
	end
end
for _, folder in folders do
	visit(folder)
end
print(
	string.format(
		"%d scripts: %.2f MB, were %.2f; %d stay as they are",
		files,
		after / 1e6,
		before / 1e6,
		#kept
	)
)
for _, path in kept do
	print("  " .. path)
end
