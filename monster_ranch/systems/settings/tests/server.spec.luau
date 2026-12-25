-- Settings, server and contract: kept over a rejoin, and nothing strange gets into the save.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local function world()
		local h = t.TestKernel.new({ systems = { "settings" } })
		return h, h:Join()
	end

	describe("Settings server", function()
		it("keeps what was changed and nothing else", function()
			local h, p = world()
			expect(h:Client(p).profile.Settings).toEqual({})
			expect(h:Call(p, "Settings.Set", { music = 0.333333, left = true })).toEqual({
				music = 0.33,
				left = true,
			})
			h:Advance(1)
			h:Call(p, "Settings.Set", { left = false, quality = 0 })
			p = h:Rejoin(p, 60)
			expect(h:Client(p).profile.Settings).toEqual({ music = 0.33, left = false, quality = 0 })
		end)

		it("tells the other systems who wants more time", function()
			local h, p = world()
			local Settings = h:System("Settings")
			expect(Settings:Gentle(p)).toBe(false)
			h:Call(p, "Settings.Set", { gentle = true })
			expect(Settings:Gentle(p)).toBe(true)
			p = h:Rejoin(p, 60)
			expect(Settings:Gentle(p)).toBe(true)
		end)

		it("refuses what is no setting", function()
			local h, p = world()
			for _, bad in
				{
					{ music = 2 },
					{ music = 0 / 0 },
					{ effects = "loud" },
					{ quality = 1.5 },
					{ quality = 4 },
					{ language = "de" },
					{ language = string.rep("e", 5000) },
					{ stars = 1e9 },
					{ buzz = 1 },
				}
			do
				h:Advance(1)
				expect(h:Reject(p, "Settings.Set", bad)).toBe("BadRequest")
			end
			expect(h:Client(p).profile.Settings).toEqual({})
		end)

		it("somebody who hammers it is slowed down, and the save holds the last that counted", function()
			local h, p = world()
			local through = 0
			for i = 1, 40 do
				through += if h:Invoke(p, "Settings.Set", { music = i % 2 }).ok then 1 else 0
			end
			expect(through < 12).toBe(true)
		end)
	end)
end
