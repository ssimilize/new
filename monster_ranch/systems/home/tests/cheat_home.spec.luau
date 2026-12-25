-- A hole that is closed: the two gifts of the night at the gate were there again after every ten minutes away, on the same day.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Calendar, Config = t.Content("Calendar"), t.Shared("Home", "Config")

	describe("Home and a cheat", function()
		it("the scenes of one night give their gifts once a day", function()
			local at = {}
			local h = t.TestKernel.new({
				systems = { "big", "bag", "home" },
				stubs = {
					Land = {
						Height = function()
							return 0
						end,
					},
					Mount = {
						Where = function(_, p)
							return at[p.UserId]
						end,
						Near = function()
							return true
						end,
						Busy = function()
							return nil
						end,
						Fresh = function()
							return true
						end,
						Put = function(_, p, x, y, z)
							at[p.UserId] = { x = x, y = y, z = z }
						end,
					},
					Story = {
						Did = function(_, _, step)
							return step == "mama"
						end,
					},
					Friends = {
						List = function()
							return { "m1", "m2", "m3", "m4", "m5", "m6" }
						end,
						Team = function()
							return { "m1", "m2", "m3" }
						end,
						Get = function(_, _, id)
							return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
						end,
						Key = function(_, p, id)
							return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
						end,
					},
				},
			})
			local p = h:Join()
			h:Advance(1)
			-- So that four times ten minutes do not cross a morning.
			while Calendar.day(h.kernel.Clock.Now()) ~= Calendar.day(h.kernel.Clock.Now() + 7200) do
				h:Advance(600)
			end
			local day, gave = Calendar.day(h.kernel.Clock.Now()), 0
			for _ = 1, 4 do
				p = h:Rejoin(p, Config.AWAY + 1)
				at[p.UserId] = { x = 0, y = 0, z = 60 }
				h:Advance(3)
				local got = 0
				for n in h:Session(p, "Home").pranks or {} do
					local answer = h:Invoke(p, "Home.Prank", { n = n })
					got += if answer.ok then answer.data.gift.n else 0
					h:Advance(1)
				end
				gave += if got > 0 then 1 else 0
			end
			expect(Calendar.day(h.kernel.Clock.Now())).toBe(day)
			expect(gave).toBe(1)
		end)
	end)
end
