-- The lab place for Studio (labs/critters) plays through without a complaint.
return function(t)
	t.describe("Critters: the lab", function()
		t.it("shows one form, the sizes and the crowd", function()
			t.Loader.mount("labs/critters/systems")
			local h = t.TestKernel.new({ systems = { "bodies" } })
			local c = t.ClientHarness.new(h, h:Join(), { clients = { "lab" } })
			local Lab = c:require(c.systems.Lab)
			local space = c.world.workspace
			for _, part in { "clear", "forms", "sizes", "crowd" } do
				space:SetAttribute("LabPart", part)
				space:SetAttribute("LabForm", 1)
				space:SetAttribute("LabLine", "staticat") -- one line: this is about the lab, the lines have specs of their own
				local done = false
				c.world:Run(function()
					Lab.Round()
					done = true
				end)
				for _ = 1, 1600 do
					c:Advance(0.1, 0.1)
					if done then
						break
					end
				end
				t.expect(part .. tostring(done)).toBe(part .. "true")
			end
			t.expect(c:Problems()).toEqual({})
		end)
	end)
end
