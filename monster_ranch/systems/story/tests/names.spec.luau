-- Every sound, effect, picture and recipe that the client of the story asks for by its name exists. A wrong name is only silence in the
-- game, or an empty prompt, and no other spec would notice.
local fs = require("@lune/fs")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local HERE = "systems/story/src/client"

	local function files(folder: string, list: { string }): { string }
		for _, name in fs.readDir(folder) do
			local path = folder .. "/" .. name
			if fs.isDir(path) then
				files(path, list)
			elseif string.find(name, "%.luau$") then
				table.insert(list, path)
			end
		end
		return list
	end
	-- The keys of a table one tab deep, as all these lists are written.
	local function keys(path: string, into: { [string]: boolean }): { [string]: boolean }
		for name in string.gmatch("\n" .. fs.readFile(path), "\n\t([%w_]+) = ") do
			into[name] = true
		end
		return into
	end

	local mine: { [string]: string } = {}
	for _, path in files(HERE, {}) do
		mine[string.sub(path, #HERE + 2)] = fs.readFile(path)
	end

	local function unknown(patterns: { string }, known: { [string]: boolean }): { string }
		local list, seen = {}, 0
		for path, text in mine do
			for _, pattern in patterns do
				for name in string.gmatch(text, pattern) do
					seen += 1
					if not known[name] then
						table.insert(list, path .. ": " .. name)
					end
				end
			end
		end
		expect(seen > 0).toBe(true)
		return list
	end

	describe("What the story asks for by name", function()
		it("are sounds that can be heard", function()
			local known = keys("core/client/Stage/Sounds.luau", {})
			for _, file in { "Sizes", "Wilds", "Golden" } do
				local text = fs.readFile("core/client/Stage/" .. file .. ".luau")
				for _, pattern in { "\n%s*Make%.([%w_]+) = ", '\n%s*Make%["([%w_%.]+)"%] = ' } do
					for name in string.gmatch(text, pattern) do
						known[name] = true
					end
				end
			end
			expect(unknown({
				'Sound:Play%(%s*"([%w_%.]+)"',
				'Sound:Loop%(%s*"([%w_%.]+)"',
				':_play%(%s*"([%w_%.]+)"',
			}, known)).toEqual({})
		end)

		it("are effects, and pictures for its prompts", function()
			expect(unknown({ 'Fx:Burst%(%s*"([%w_]+)"' }, keys("core/client/Stage/Effects.luau", {}))).toEqual({})
			expect(unknown({ 'icon = "([%w_]+)"' }, keys("core/client/UI/Pictures.luau", {}))).toEqual({})
			-- And those of the pointer at the edge of the screen: Hud's kit stops at a name it does not know.
			local drawn, missing = keys("core/client/UI/Pictures.luau", {}), {}
			for id, name in t.Shared("Story", "Pull").ICONS do
				if not keys("systems/hud/src/client/Kit/Acts.luau", drawn)[name] then
					table.insert(missing, id .. ": " .. name)
				end
			end
			expect(missing).toEqual({})
		end)

		it("are recipes", function()
			local known: { [string]: boolean } = {}
			local systems = t.Loader.game:GetService("ReplicatedStorage").Systems
			for _, entry in t.Loader.get("Packages.Craft.Recipes").collect(systems) do
				known[entry.name] = true
			end
			local lands = '"(%l+/[%l_%d]+)"'
			expect(unknown(
				{ lands },
				setmetatable(known, {
					__index = function(_, name)
						return string.sub(name, -1) == "_" or nil -- the rest of it is a number
					end,
				}) :: any
			)).toEqual({})
		end)
	end)
end
