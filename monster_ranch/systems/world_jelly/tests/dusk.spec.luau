-- The jelly of the land at night (shared/Goo, deep; World.Kit:Lit) and its flavours (shared/Hues).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Roblox.CFrame.new
	local Hues, Things = t.Shared("WorldJelly", "Hues"), t.Shared("Land", "Things")
	local serverKit = require("../../../core/tests/lib/ServerKit")

	describe("Deep jelly", function()
		it("shines at night, by day it is as it was, and so is what comes back from the shelf", function()
			local h = t.TestKernel.new({ systems = { "things" } })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			serverKit(c, h)
			c:Boot()
			local Kit = c.kernel.Core.World.Kit
			c.world.workspace.CurrentCamera.CFrame = C(0, 5, 0)
			local bear = Kit:Put("jelly/gummy", C(0, 0, -30), { colour = Hues.Gummy[2] })
			for _ = 1, 900 do
				c:Advance(1 / 30, 1 / 30)
				if Kit:Plain() == 0 then
					break
				end
			end
			expect(Kit:Plain()).toBe(0)
			local function look(thing: any): { string }
				local out = {}
				for _, part in thing:GetDescendants() do
					if part:IsA("BasePart") then
						local colour = part.Color
						table.insert(
							out,
							string.format(
								"%s %.2f %.2f %.2f %.2f",
								part.Material.Name,
								part.Transparency,
								colour.R,
								colour.G,
								colour.B
							)
						)
					end
				end
				table.sort(out)
				return out
			end
			local day = look(bear)
			expect(#day).toBe(2) -- the heart and the skin
			expect(string.find(table.concat(day), "Neon")).toBe(nil)
			Kit:Lit(0.5) -- not yet dark enough
			expect(look(bear)).toEqual(day)
			Kit:Lit(0.8)
			local night = table.concat(look(bear), "; ")
			expect(string.find(night, "Neon") ~= nil).toBe(true)
			-- One that is put down at night shines at once.
			local other = Kit:Put("jelly/gummy", C(9, 0, -30), { colour = Hues.Gummy[2] })
			expect(table.concat(look(other), "; ")).toBe(night)
			Kit:Drop(other)
			Kit:Lit(0.5) -- and not yet light enough
			expect(table.concat(look(bear), "; ")).toBe(night)
			Kit:Lit(0.2)
			expect(look(bear)).toEqual(day)
			expect(look(Kit:Put("jelly/gummy", C(9, 0, -30), { colour = Hues.Gummy[2] }))).toEqual(day)
		end)

		it("gives the eight bears of the wave six flavours, and no two neighbours the same", function()
			local wave = {}
			for _, row in Things.of("jelly") do
				if row.recipe == "jelly/bear_glad" then
					table.insert(wave, row.colour)
				end
			end
			expect(#wave).toBe(8)
			local seen, kinds = {}, 0
			for i, colour in wave do
				expect(colour ~= wave[i % 8 + 1]).toBe(true)
				if not seen[colour:ToHex()] then
					seen[colour:ToHex()] = true
					kinds += 1
				end
			end
			expect(kinds).toBe(6)
			expect(Hues.of("jelly/whale", 0, 0)).toBe(nil)
		end)
	end)
end
