-- The kit of the worlds: recipes within their limits, baked by the server in small bites, baked by the client when the
-- server does not deliver, plain when nobody can.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V, C = t.Roblox.Vector3.new, t.Roblox.CFrame.new
	t.Loader.mount("core/tests/fixtures")

	-- before(c, h) runs in the finished world, before the client boots.
	local function client(before: ((any, any) -> ())?, systems: { string }?)
		local h = t.TestKernel.new({ systems = systems or {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		if before then
			before(c, h)
		end
		c:Boot()
		return c, c.kernel.Core.World
	end
	local serverKit = require("./lib/ServerKit")
	local function count(folder, class: string): number
		local n = 0
		for _, item in folder:GetDescendants() do
			n += if item:IsA(class) then 1 else 0
		end
		return n
	end
	local function run(c, fn)
		local done, result = false, nil
		c.world:Run(function()
			result = fn()
			done = true
		end)
		return function()
			return done, result
		end
	end

	describe("Recipes", function()
		local Recipes = t.Package("Craft.Recipes")
		local list, problems = Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems)

		it("load, in every system", function()
			expect(problems).toEqual({})
			expect(#list >= 63).toBe(true)
			expect(list[1].world).toBe("toon")
			expect(list[#list].world).toBe("moon")
		end)

		it("stay inside the limits: triangles, plain parts, no splinters, outside out", function()
			local sums, most, wrong = {}, {}, {}
			for _, entry in list do
				local fine, result = pcall(Recipes.compute, entry)
				if not fine then
					table.insert(
						wrong,
						entry.name .. " of " .. entry.system .. " cannot be built: " .. tostring(result)
					)
					continue
				end
				-- A limit for what one system makes for one world: packs, ranch, seesaw and pets share the toon craft.
				local share = entry.world .. " of " .. entry.system
				sums[share] = (sums[share] or 0) + result.triangles
				most[share] = Recipes.most(entry.world, entry.system)
				for _, problem in Recipes.judge(result) do
					table.insert(wrong, entry.name .. ": " .. problem)
				end
			end
			for share, sum in sums do
				if sum > most[share] then
					table.insert(wrong, share .. " has " .. sum .. " triangles")
				end
			end
			expect(wrong).toEqual({})
		end)

		it("in the README work as they stand there", function()
			local text = require("@lune/fs").readFile("core/client/World/README.md")
			local source = string.match(text, "```luau\n(return {.-\n})\n```")
			local made = 0
			for name, make in require("@lune/luau").load(source :: string, { environment = t.Roblox })() do
				local world = string.match(name, "^%a+")
				local result =
					Recipes.compute({ name = name, world = world, make = make, landmark = false, order = 1 })
				expect(Recipes.judge(result)).toEqual({})
				made += 1
			end
			expect(made).toBe(3)
		end)

		it("make the same thing every time", function()
			for _, index in { 3, 20, 40 } do
				local a, b = Recipes.compute(list[index]), Recipes.compute(list[index])
				expect(a.pieces[1].mesh.vertices).toEqual(b.pieces[1].mesh.vertices)
				expect(a.pieces[1].mesh.colours).toEqual(b.pieces[1].mesh.colours)
			end
		end)
	end)

	describe("Recipes in another stuff", function()
		it("take every thing: the same shape, dressed by another craft", function()
			local Recipes = t.Package("Craft.Recipes")
			local list = Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems)
			local stuffs = t.Content("Stuffs").List
			local tried, problems = 0, {}
			for index = 7, #list, 61 do
				local entry = Recipes.dressed(list[index], stuffs[index % #stuffs + 1].id)
				local ok, result = pcall(Recipes.compute, entry)
				tried += 1
				if not ok then
					table.insert(problems, entry.name .. ": " .. tostring(result))
				else
					expect(#result.pieces > 0).toBe(true)
				end
			end
			expect(problems).toEqual({})
			expect(tried > 5).toBe(true)
			expect(Recipes.dressed(list[1], "cheese") == nil).toBe(true)
		end)
	end)

	describe("The server's kit", function()
		it(
			"bakes what is asked for first, then a beginning, and sends a client only what it asked for",
			function()
				local server
				local c, World = client(function(c, h)
					server = serverKit(c, h)
				end, { "things" })
				local tree = World.Kit:Put("toon/fx_tree", C(0, 10, 0))
				local rock = World.Kit:Put("moon/fx_rock", C(9, 10, 0))
				c:Advance(0.5, 1 / 30)
				expect(count(rock, "MeshPart") > 0).toBe(true) -- the last world of all, and it did not have to wait
				c:Advance(30, 1 / 30)
				-- Unasked it bakes a beginning, not all there is: that is more than the engine allows a server.
				local megabytes = server.Kit.Memory:Report().sample.tags.Kit
				expect(megabytes > 60 and megabytes < 75).toBe(true)
				expect(#server.Kit.Folder:GetChildren() < #World.Kit:Names()).toBe(true)
				expect(server.Kit.Folder:GetAttribute("Done")).toBe(true)
				expect(server.Kit.Folder:FindFirstChild("toon/decor_gong")).toBe(nil)
				World.Kit:Put("toon/decor_gong", C(20, 10, 0))
				c:Advance(1, 1 / 30)
				expect(server.Kit.Folder:FindFirstChild("toon/decor_gong") ~= nil).toBe(true)
				expect(server.Kit.Memory:Report().breaches).toBe(0)
				expect(c.world.liveMeshes).toBe(0)
				expect(c:Problems()).toEqual({})
				-- Nothing of it lies where every client would get it.
				expect(c.world.game:GetService("ReplicatedStorage"):FindFirstChild("Kit") == nil).toBe(true)
				expect(server.Kit.Folder.Parent == nil).toBe(true)
				expect(count(tree, "MeshPart")).toBe(1)
				-- The client uses them as they are and bakes nothing. It has what it placed, what belongs to home, and no more.
				expect(World.Kit:Put("toon/fx_tree", C(0, 10, 0)).ClassName).toBe("MeshPart")
				local box = c.playerGui:FindFirstChild("Kit")
				expect(box:FindFirstChild("moon/fx_rock") ~= nil).toBe(true)
				expect(box:FindFirstChild("moon/fx_tree") == nil).toBe(true)
				expect(World.Kit.Memory:Report().sample.tags.Kit > 5).toBe(true)
				expect(World.Kit.Memory:Report().breaches).toBe(0)
			end
		)

		it("lets go what nobody has any more, and bakes it again for the next who asks", function()
			local server, module
			local c, World = client(function(c, h)
				server = serverKit(c, h)
				module = h.kernel._systems.Things.module.Kit
			end, { "things" })
			local function megabytes(): number
				return server.Kit.Memory:Report().sample.tags.Kit
			end
			local folder, names = server.Kit.Folder, World.Kit:Names()
			c:Advance(12, 1 / 30)
			-- Somebody walks through all the lands from the far end; what his client has no room for it gives back.
			local most, asked = 0, {}
			for i = #names, 1, -1 do
				if #asked == 900 then
					break
				end
				if not folder:FindFirstChild(names[i]) then
					table.insert(asked, names[i])
					module.Give(nil, { names[i] })
					c:Advance(1 / 30, 1 / 30)
					most = math.max(most, megabytes())
				end
			end
			c:Advance(10, 1 / 30)
			local gone = nil
			for _, name in asked do
				gone = gone or if folder:FindFirstChild(name) then nil else name
			end
			expect({ most > 115 and most < 125, most }).toEqual({ true, most })
			expect(gone ~= nil).toBe(true)
			module.Give(nil, { gone })
			c:Advance(1, 1 / 30)
			expect(folder:FindFirstChild(gone) ~= nil).toBe(true)
			expect(c.world.liveMeshes).toBe(0)
		end)

		it("works in bites: one long recipe never holds a frame", function()
			local real = os.clock
			-- The longest of the first 40 frames, and how much was made in them.
			local function longest(): (number, number)
				local server
				local c = client(function(c, h)
					c.globals.os.clock = real
					server = serverKit(c, h)
				end, { "things" })
				local most = 0
				local meter = t.Quiet.Meter()
				for _ = 1, 40 do
					meter:Look()
					local before = real()
					c.world:Frame(1 / 60)
					most = math.max(most, (real() - before) / meter:Speed())
				end
				return most, #server.Kit.Folder:GetChildren()
			end
			-- A recipe that holds a frame does it every time; another program on this PC does not.
			local least, made = math.huge, 0
			for _ = 1, 3 do
				local most, count = longest()
				least, made = math.min(least, most), math.max(made, count)
				if least < 0.12 then
					break
				end
			end
			-- 4 ms, and what one step of a computation takes on top (this PC runs without native code).
			local said = string.format("%.0f ms in one frame", least * 1000)
			expect({ least < 0.12, said }).toEqual({ true, said })
			expect(made < 20).toBe(true)
		end)

		it("gives up quietly where baking is not allowed; the client then stays plain", function()
			local server
			local c, World = client(function(c, h)
				c.globals.Content = setmetatable({
					fromObject = function()
						error("this place may not use editable meshes")
					end,
				}, { __index = c.globals.Content })
				server = serverKit(c, h)
			end, { "things" })
			c:Advance(5, 1 / 30)
			expect(server.Kit.Folder:GetAttribute("Done")).toBe(true)
			local tree = World.Kit:Put("toon/fx_tree", C(5, 0, 0), { scale = 2 })
			c:Advance(5, 1 / 30)
			expect(tree.ClassName).toBe("Model")
			expect(count(tree, "MeshPart")).toBe(0)
			local parts = count(tree, "Part")
			expect(parts >= 3 and parts <= 12).toBe(true)
			local answer = run(c, function()
				return World.Kit:Ready("toon/fx_tree", 5)
			end)
			c:Advance(1)
			local done, ready = answer()
			expect(done).toBe(true)
			expect(ready).toBe(false)
			c:ClearProblems()
		end)
	end)

	describe("World.Kit", function()
		it(
			"bakes a missing thing itself, one at a time, and turns the plain one into the real one",
			function()
				local most = 0
				local c, World = client()
				local tree = World.Kit:Put("toon/fx_tree", C(5, 10, 0), { scale = 2, parent = nil })
				local house = World.Kit:Put("toon/fx_house", C(50, 10, 0))
				expect(tree.ClassName).toBe("Model")
				expect(tree.Parent == c.world.workspace).toBe(true)
				for _ = 1, 60 do
					c:Advance(1 / 30, 1 / 30)
					most = math.max(most, c.world.liveMeshes)
				end
				expect(most <= 1).toBe(true)
				expect(count(tree, "MeshPart")).toBe(1)
				expect(count(tree, "Part")).toBe(0)
				expect(count(house, "MeshPart")).toBe(1)
				expect(c.world.liveMeshes).toBe(0)
				-- The same place and size as one that is made directly.
				local again = World.Kit:Put("toon/fx_tree", C(5, 10, 0), { scale = 2 })
				local part = tree:FindFirstChild("1")
				expect(again.ClassName).toBe("MeshPart")
				expect((again.Position - part.Position).Magnitude < 1e-3).toBe(true)
				expect((again.Size - part.Size).Magnitude < 1e-3).toBe(true)
				expect((again:GetPivot().Position - V(5, 10, 0)).Magnitude < 1e-3).toBe(true)
				expect(again.CanCollide or again.CanQuery or again.CanTouch).toBe(false)
				expect(c:Problems()).toEqual({})
			end
		)

		it("puts several pieces into one Model, scales and colours them", function()
			local c, World = client()
			local ready = run(c, function()
				return World.Kit:Ready({ "jelly/fx_rock", "toon/fx_lamp" }, 20)
			end)
			c:Advance(5, 1 / 30)
			expect(select(2, ready())).toBe(true)
			local rock = World.Kit:Put(
				"jelly/fx_rock",
				C(0, 0, 0),
				{ colour = t.Roblox.Color3.new(0.5, 1, 1), scale = 3 }
			)
			expect(rock.ClassName).toBe("Model")
			expect(count(rock, "MeshPart")).toBe(2)
			local small = World.Kit:Put("jelly/fx_rock", C(9, 0, 0))
			local a, b = rock:FindFirstChild("1"), small:FindFirstChild("1")
			expect((a.Size - b.Size * 3).Magnitude < 1e-3).toBe(true)
			expect((a.Position - (b.Position - V(9, 0, 0)) * 3).Magnitude < 1e-3).toBe(true)
			expect(a.Transparency > 0.2).toBe(true)
			expect(math.abs(a.Color.R - 0.5) < 0.01).toBe(true)
			expect(World.Kit:Get("jelly/fx_rock").Parent == nil).toBe(true)
		end)

		it("makes a thing of another stuff when somebody asks for it", function()
			local c, World = client()
			local plain = World.Kit:Put("toon/fx_tree", C(0, 0, 0))
			local jelly = World.Kit:Put("toon/fx_tree@jelly", C(20, 0, 0))
			for _ = 1, 90 do
				c:Advance(1 / 30, 1 / 30)
			end
			local function clear(thing): boolean
				for _, item in thing:GetDescendants() do
					if item:IsA("MeshPart") and item.Transparency > 0.05 then
						return true
					end
				end
				return thing:IsA("MeshPart") and thing.Transparency > 0.05
			end
			expect(count(jelly, "MeshPart") > 0).toBe(true)
			expect(clear(jelly)).toBe(true)
			expect(clear(plain)).toBe(false)
			expect(World.Kit:Has("toon/fx_tree@plush")).toBe(true)
			expect(World.Kit:Has("toon/fx_tree@cheese")).toBe(false)
			for _, name in World.Kit:Names("toon") do
				expect(string.find(name, "@") == nil).toBe(true)
			end
			expect(c:Problems()).toEqual({})
		end)

		it("lets what stands already take and lose its shadow when the level moves", function()
			local c, World = client()
			local prefs = c.kernel.Prefs
			prefs.Auto(false)
			prefs.Quality(1) -- one slow second at the start
			local big = World.Kit:Put("clay/fx_rock", C(0, 0, 0), { scale = 20 })
			local never = World.Kit:Put("clay/fx_rock", C(80, 0, 0), { scale = 20, shadow = false })
			local plain = World.Kit:Put("clay/fx_rock", C(120, 0, 0))
			c:Advance(4, 1 / 30)
			local size = plain:GetExtentsSize() -- now that its pieces are there
			local middle = -- 3.8 studs: casts at level 3 only
				World.Kit:Put("clay/fx_rock", C(40, 0, 0), { scale = 3.8 / math.max(size.X, size.Y, size.Z) })
			c:Advance(1, 1 / 30)
			local function casts(thing): boolean
				local part = if thing:IsA("BasePart")
					then thing
					else thing:FindFirstChildWhichIsA("BasePart", true)
				return part.CastShadow
			end
			expect(casts(big)).toBe(true)
			expect(casts(never)).toBe(false)
			prefs.Quality(2)
			c:Advance(1, 1 / 30)
			expect(casts(big)).toBe(true)
			expect(casts(middle)).toBe(false)
			prefs.Quality(3)
			c:Advance(1, 1 / 30)
			expect(casts(middle)).toBe(true)
			expect(casts(never)).toBe(false)
			prefs.Quality(2)
			c:Advance(1, 1 / 30)
			expect(casts(middle)).toBe(false)
		end)

		it("lets go of what nobody used for minutes on a phone, and keeps it on a PC", function()
			for _, touch in { true, false } do
				local h = t.TestKernel.new({ systems = {} })
				local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, touch = touch })
				c:Boot()
				local Kit = c.kernel.Core.World.Kit
				expect(Kit.Roomy).toBe(not touch)
				-- Real at once, or the plain one first because it has to be made again.
				local function real(): boolean
					local thing = Kit:Put("clay/fx_rock", C(0, 0, 0))
					local found = thing:IsA("MeshPart") or count(thing, "MeshPart") > 0
					Kit:Drop(thing)
					return found
				end
				expect(real()).toBe(false)
				c:Advance(3, 1 / 30)
				expect(real()).toBe(true)
				c:Advance(200, 0.5)
				expect(real()).toBe(not touch)
			end
		end)

		it("uses dropped things again, as good as new", function()
			local c, World = client()
			World.Kit:Put("clay/fx_rock", C(0, 0, 0))
			c:Advance(3, 1 / 30)
			local first = World.Kit:Put(
				"clay/fx_rock",
				C(0, 0, 0),
				{ scale = 4, colour = t.Roblox.Color3.new(1, 0, 0) }
			)
			World.Kit:Drop(first)
			expect(first.Parent == nil).toBe(true)
			local second = World.Kit:Put("clay/fx_rock", C(3, 0, 0))
			expect(second == first).toBe(true)
			local other = World.Kit:Put("clay/fx_rock", C(3, 0, 0))
			expect((second.Size - other.Size).Magnitude < 1e-3).toBe(true)
			expect((second:GetPivot().Position - V(3, 0, 0)).Magnitude < 1e-3).toBe(true)
			expect(second.Color.G > 0.99).toBe(true)
		end)

		it("never hands out again what went with the folder it lay in", function()
			local c, World = client()
			World.Kit:Put("clay/fx_rock", C(0, 0, 0))
			c:Advance(3, 1 / 30)
			local folder = c.Instance.new("Folder")
			folder.Parent = c.world.workspace
			local lost = World.Kit:Put("clay/fx_rock", C(0, 0, 0), { parent = folder })
			local held = World.Kit:Get("clay/fx_rock") -- out of the world, but whole
			folder:Destroy()
			World.Kit:Drop(lost)
			World.Kit:Drop(held)
			local first, second =
				World.Kit:Put("clay/fx_rock", C(1, 0, 0)), World.Kit:Put("clay/fx_rock", C(2, 0, 0))
			expect(first == held).toBe(true)
			expect(second ~= lost).toBe(true)
			expect(second.Parent ~= nil).toBe(true)
			-- Given back twice: whole all the same for the next one.
			World.Kit:Drop(first)
			World.Kit:Drop(first)
			local third = World.Kit:Put("clay/fx_rock", C(4, 0, 0))
			expect(third == first).toBe(true)
			expect(third.Parent ~= nil).toBe(true)
		end)

		it("names a recipe that does not exist, and knows the ones that do", function()
			local _, World = client()
			local ok, err = pcall(function()
				World.Kit:Put("toon/spaceship", C(0, 0, 0))
			end)
			expect(ok).toBe(false)
			expect(string.find(err, "toon/spaceship", 1, true) ~= nil).toBe(true)
			expect(World.Kit:Has("toon/fx_tree")).toBe(true)
			expect(#World.Kit:Names("moon") >= 7).toBe(true)
		end)
	end)
end
