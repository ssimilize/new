-- What stands before her eyes comes first (core/client/World/Kit, core/server/Kit): bus 3 of 24 Dec 2026 filmed a mushroom that was a
-- pink cylinder for thirty seconds, because it waited behind all that somebody might see later.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Roblox.CFrame.new
	local serverKit = require("./lib/ServerKit")

	describe("What is near", function()
		it("is never seen plain, and is real before what is far", function()
			local h = t.TestKernel.new({ systems = { "things" } })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			serverKit(c, h)
			c:Boot()
			local Kit = c.kernel.Core.World.Kit
			c.world.workspace.CurrentCamera.CFrame = C(0, 5, 0)
			local names = Kit:Names("toon")
			local far, near, asked = {}, nil, {}
			for i = #names, #names - 40, -1 do -- the last of the list: nobody has asked for them yet
				if #far < 24 then
					table.insert(far, Kit:Put(names[i], C(0, 0, -400 - i), {}))
				elseif not near then
					asked = names[i]
					near = Kit:Put(names[i], C(0, 0, -12), {})
				end
			end
			expect(Kit:Plain(60)).toBe(1)
			local seen, first, late = 0, nil, nil
			for step = 1, 900 do
				c:Advance(1 / 30, 1 / 30)
				if not first and Kit:Plain(60) == 0 then
					first = step
					late = Kit:Plain()
				end
				if not first then
					for _, part in near:GetDescendants() do
						if part:IsA("BasePart") and part.LocalTransparencyModifier < 1 then
							seen += 1
						end
					end
				end
				if Kit:Plain() == 0 then
					break
				end
			end
			expect({ asked, seen }).toEqual({ asked, 0 })
			expect(first ~= nil and late > 0).toBe(true)
			for _, part in near:GetDescendants() do
				if part:IsA("BasePart") then
					expect(part.LocalTransparencyModifier).toBe(0)
				end
			end
		end)

		it("asks for what somebody expects before the whole meadow", function()
			local h = t.TestKernel.new({ systems = { "things" } })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			serverKit(c, h)
			c:Boot()
			local Kit = c.kernel.Core.World.Kit
			c.world.workspace.CurrentCamera.CFrame = C(0, 5, 0)
			local names = Kit:Names("toon")
			local wanted = names[#names - 45]
			Kit:Put(names[1], C(1, 0, -20))
			Kit:Expect(wanted)
			expect(Kit:_farOf(Kit:_entry(wanted))).toBe(0)
			expect(Kit:_farOf(Kit:_entry(names[1])) > 0).toBe(true)
		end)

		-- Bus 6: the house right before her was a plain slab for a quarter of a minute, while the clover was made.
		it(
			"counts by how large it looks, and lets no more than sixteen stand before what she turns to next",
			function()
				local h = t.TestKernel.new({ systems = { "things" } })
				local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
				local server = serverKit(c, h)
				c:Boot()
				local Kit = c.kernel.Core.World.Kit
				c.world.workspace.CurrentCamera.CFrame = C(0, 5, 0)
				local names = Kit:Names("toon")
				local small, large = Kit:_entry(names[#names - 50]), Kit:_entry(names[#names - 51])
				for entry, row in { [small] = { 6, 1 }, [large] = { 40, 30 } } do
					local instance = Kit:Put(entry.name, C(0, 5, -row[1]))
					Kit._put[instance].form = { largest = row[2] }
					entry.far = nil
				end
				expect(Kit:_farOf(large) < Kit:_farOf(small)).toBe(true)
				local given = server.Given
				for i = #names - 49, #names do
					Kit:Put(names[i], C(0, 0, -30 - i))
				end
				local most = 0
				for _ = 1, 40 do
					c:Advance(1 / 30, 1 / 30)
					most = math.max(most, Kit._nears)
				end
				expect(server.Given > given).toBe(true)
				expect(most > 0 and most <= 16).toBe(true)
				for _ = 1, 600 do
					c:Advance(1 / 30, 1 / 30)
				end
				expect(Kit._nears).toBe(0)
				expect(#Kit._urgent).toBe(0)
			end
		)

		-- Bus 6: she stood before her own house for ten seconds, because its room had long been asked for, at the end of the line.
		it("is asked for once more when it had only been asked for ahead", function()
			local h = t.TestKernel.new({ systems = { "things" } })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			serverKit(c, h)
			c:Boot()
			local Kit = c.kernel.Core.World.Kit
			Kit:Soon({ "toon" })
			local entry
			for _ = 1, 60 do
				c:Advance(1 / 30, 1 / 30)
				for _, name in Kit:Names("toon") do
					local one = Kit:_entry(name)
					if one.asked and not one.near and not one.form then
						entry = one -- the last one that waits
					end
				end
				if entry then
					break
				end
			end
			expect(entry ~= nil).toBe(true)
			local dues = Kit._dues
			Kit:Expect(entry.name)
			expect(entry.urgent).toBe(true)
			local steps = 0
			while not entry.form and steps < 300 do
				c:Advance(1 / 30, 1 / 30)
				steps += 1
				expect(Kit._dues <= dues + 128).toBe(true)
			end
			expect(entry.form ~= nil and steps < 60).toBe(true)
			for _ = 1, 3 do -- and no third time
				Kit:Expect(entry.name)
			end
			expect(entry.urgent).toBe(nil)
			local count = 0
			for _ in Kit._due do
				count += 1
			end
			expect(Kit._dues).toBe(count)
		end)

		it(
			"is no box for a large thing either, however far, and it grows in, never half to be seen through",
			function()
				local h = t.TestKernel.new({ systems = { "things" } })
				local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
				serverKit(c, h)
				c:Boot()
				local Kit = c.kernel.Core.World.Kit
				c.world.workspace.CurrentCamera.CFrame = C(0, 5, 0)
				local names = Kit:Names("toon")
				local hill = Kit:Put(names[#names - 45], C(0, 0, -400), { scale = 40 })
				local boxes, small, rags, last, size = 0, 0, 0, 0, 0
				for _ = 1, 900 do
					c:Advance(1 / 30, 1 / 30)
					local plain = Kit:Plain() > 0
					for _, part in hill:GetDescendants() do
						if part:IsA("BasePart") then
							last = part.LocalTransparencyModifier
							boxes += if plain and last < 1 then 1 else 0
							rags += if last > 0 and last < 1 then 1 else 0
							small += if not plain and part.Size.Magnitude > size then 1 else 0
							size = if plain then size else math.max(size, part.Size.Magnitude)
						end
					end
					if not plain and next(Kit._rising) == nil then
						break
					end
				end
				expect({ boxes, rags, last }).toEqual({ 0, 0, 0 })
				expect(small > 3).toBe(true) -- it took several frames
			end
		)

		-- The whale of the bay had ribs and no body: she who moves her had read her size while she was still a crumb.
		it("has its full size at once if somebody else moves it and reads how large it is", function()
			local h = t.TestKernel.new({ systems = { "things" } })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			serverKit(c, h)
			c:Boot()
			local Kit = c.kernel.Core.World.Kit
			c.world.workspace.CurrentCamera.CFrame = C(0, 5, 0)
			local names = Kit:Names("toon")
			local hill = Kit:Put(names[#names - 45], C(0, 0, -400), { scale = 40 })
			local function size(): number
				local most = 0
				for _, part in hill:GetDescendants() do
					if part:IsA("BasePart") then
						most = math.max(most, part.Size.Magnitude)
					end
				end
				return most
			end
			local read
			Kit:Watch(hill, function()
				read = size()
			end)
			for _ = 1, 900 do
				c:Advance(1 / 30, 1 / 30)
				if Kit:Plain() == 0 then -- he is told of the plain one too, and that one is empty
					break
				end
			end
			expect(Kit:Plain()).toBe(0)
			expect(read > 20).toBe(true)
			c:Advance(3, 1 / 30)
			expect(size()).toBe(read)
		end)
	end)
end
