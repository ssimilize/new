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
	end)
end
