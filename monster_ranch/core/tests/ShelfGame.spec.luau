-- The whole client of the open world as a built place has it: what the list takes is not there (core/server/ShelfList) and comes 0.15 s
-- after it is asked for. Nothing may break over it, and what a newcomer sees at the start asks for nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../scripts/lib/layout")
	local Loader = t.Loader

	local function names(side: string): { string }
		local Release = t.Content("Release")
		local list = {}
		for _, system in Layout.systems(t.Root) do
			if (system :: any)[side] and not Release.Off[system.name] then
				table.insert(list, system.name)
			end
		end
		return list
	end

	describe("The game with its shelves", function()
		it(
			"starts, dresses her in what lies on a shelf, and makes the things of a land that is closed",
			function()
				local h = t.TestKernel.new({ systems = names("server") })
				local p = h:Join()
				local c =
					t.ClientHarness.new(h, p, { clients = names("client"), ground = false, noBoot = true })
				local shared = c.world.game:GetService("ReplicatedStorage")
				local index = require("../../scripts/lib/shelves")(Loader)
				for _, unit in index do
					unit.read = nil -- one tree plays server and phone here: nothing of it may be read before
				end
				local Shelves = Loader.chunk(Loader.root .. "/core/server/Shelves.luau", c:_env(nil))()
				local server = Shelves.new(index, { [""] = shared, ["~"] = c.core.Parent })
				expect(server.missing).toEqual({})
				c:require(shared.Packages.Craft.Recipes).Index = require("../../scripts/lib/kits")(Loader)
				local Shelf = c:require(shared.Packages.Shelf)
				local her = {
					Parent = true,
					FindFirstChildOfClass = function(_, class)
						return if class == "PlayerGui" then c.playerGui else nil
					end,
				}
				local asked: { string } = {}
				Shelf.Ask = function(keys)
					table.move(keys, 1, #keys, #asked + 1, asked)
					c.world.task.delay(0.15, function()
						server:Ask(her, keys)
					end)
				end
				c.world.game:GetService("RunService").Heartbeat:Connect(function()
					server:Step()
				end)
				c:Boot()
				c:Advance(2, 1 / 30)
				expect(c:Problems()).toEqual({})
				if #asked > 0 then
					error("asked for at the start already: " .. table.concat(asked, ", "))
				end

				-- A hat, wings and an aura nobody has read yet.
				local Make = c:require(c.core.Hero.Make)
				local got = {}
				for _, slot in { "hat", "wings", "aura" } do
					local other
					for key in index do -- a name of today, whatever they are called
						if string.match(key, "%.Wear%." .. slot .. "%.") and (not other or key < other) then
							other = key
						end
					end
					assert(other, "no " .. slot .. " lies on a shelf")
					local name = slot .. "/" .. (string.match(other, "[^.]+$") :: string)
					expect(Make.here(name)).toBeNil()
					c.world:Run(function()
						got[slot] = Make.piece(name)
					end)
				end
				c:Advance(1, 1 / 30)
				for _, slot in { "hat", "wings", "aura" } do
					expect(type(got[slot])).toBe("table")
				end

				-- The sky of a dream, and one thing of a land that is closed.
				c.world:Run(function()
					Shelf.need(c.core.Stage.Sky.Painters, "academy")
				end)
				local Recipes = c:require(shared.Packages.Craft.Recipes)
				local thing
				for _, entry in Recipes.collect(shared.Systems) do
					if entry.system == "WorldClay" then
						c.world:Run(function()
							thing = Recipes.compute(entry)
						end)
						break
					end
				end
				c:Advance(1, 1 / 30)
				expect(c.core.Stage.Sky.Painters:FindFirstChild("academy") ~= nil).toBe(true)
				expect(thing ~= nil and #thing.plain > 0).toBe(true)

				-- A monster of a land that is closed: a blob with borrowed bones, then herself.
				local Critters = c:require(c.core.Critters)
				local Fur = c:require(c.core.Hero.Fur)
				local pet: any
				local sends = #asked
				c.world:Run(function()
					pet = Critters.New({ line = "castlet", form = 2, own = false })
					pet:Place(c.world.workspace.CurrentCamera.CFrame * c:_env(nil).CFrame.new(0, 0, -300))
				end)
				c:Advance(0.6, 1 / 30)
				for i = sends + 1, #asked do -- a blob on the horizon fetches nothing in the first five seconds
					expect(string.find(asked[i], "castlet", 1, true)).toBeNil()
				end
				c.world:Run(function()
					pet:Place(c.world.workspace.CurrentCamera.CFrame * c:_env(nil).CFrame.new(0, 0, -20))
				end)
				expect(pet.waiting).toBe(true)
				expect(pet.egg ~= nil).toBe(true)
				expect(Critters.Mine("castlet")).toBe(false)
				expect(Fur.of("castlet", 2)).toBeNil()
				local far = pet.height
				c:Advance(1.5, 1 / 30)
				expect(pet.waiting).toBe(false)
				expect(pet.rig.form).toBe("castlet/2")
				expect(pet.name).toBe("castlet/2")
				expect(pet.puppet ~= nil).toBe(true)
				expect(math.abs(pet.height - far) < 0.01 * far).toBe(true)
				expect(Fur.of("castlet", 2) ~= nil).toBe(true)
				expect(c.core.Critters.Kit.lines.pebblet:FindFirstChild("Moves")).toBeNil() -- nobody asked for those
				c.world:Run(function()
					pet:Do("proud")
				end)
				c:Advance(1, 1 / 30)
				expect(c:Problems()).toEqual({})
				c.world:Run(function()
					pet:Destroy()
				end)
				for _, why in c.world.warnings do
					if string.find(why, "[Shelf]", 1, true) then
						error(why)
					end
				end
			end
		)

		it("bakes on the server out of files that have left the tree", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { clients = {}, ground = false, noBoot = true })
			local shared = c.world.game:GetService("ReplicatedStorage")
			local index = require("../../scripts/lib/shelves")(Loader)
			local Shelves = Loader.chunk(Loader.root .. "/core/server/Shelves.luau", c:_env(nil))()
			local server = Shelves.new(index, { [""] = shared, ["~"] = c.core.Parent })
			c:require(shared.Packages.Shelf).Take = function(key)
				return server:Take(key)
			end
			local Recipes = c:require(shared.Packages.Craft.Recipes)
			Recipes.Index = require("../../scripts/lib/kits")(Loader)
			local list, problems = Recipes.collect(shared.Systems)
			expect(problems).toEqual({})
			local wrong, seen, count = {}, {}, 0
			for _, entry in list do
				local kit = shared.Systems[entry.system]:FindFirstChild("Kit")
				local first = entry.system
				for file, names in Recipes.Index[entry.system] do -- one thing of each file
					first = if names[entry.name] ~= nil then entry.system .. "." .. file else first
				end
				if kit and index["Systems." .. string.gsub(first, "%.", ".Kit.")] and not seen[first] then
					seen[first] = true
					count += 1
					local ok, problem = pcall(Recipes.compute, entry)
					if not ok then
						table.insert(wrong, entry.name .. ": " .. tostring(problem))
					end
				end
			end
			expect(wrong).toEqual({})
			expect(count > 30).toBe(true)
			expect(c.world.warnings).toEqual({})
		end)
	end)
end
