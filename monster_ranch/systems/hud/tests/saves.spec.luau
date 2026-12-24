-- Her book cannot be written for a moment (Kernel.Saves): the map says so, once in words, and says when it is good again.
return function(t)
	local it, expect = t.it, t.expect

	it("hangs a clock on the map while saving fails, and takes it away again", function()
		local h = t.TestKernel.new({ systems = {} })
		local p = h:Join()
		local c = t.ClientHarness.new(h, p, { clients = { "hud" } })
		c:Advance(2)
		local Hud = c.kernel:Get("Hud")
		local function clock()
			return Hud:Find("map"):FindFirstChild("Unsaved", true) ~= nil
		end
		h.kernel.Net:Fire(p, "Kernel.Saves", { ok = true }) -- nothing was wrong: nothing is said
		c:Advance(0.5)
		expect(clock() or c:HasText("Everything is saved")).toBe(false)
		h.kernel.Net:Fire(p, "Kernel.Saves", { ok = false })
		c:Advance(0.5)
		expect(clock() and c:HasText("Saving is slow right now. Stay a little!")).toBe(true)
		h.kernel.Net:Fire(p, "Kernel.Saves", { ok = true })
		c:Advance(7)
		expect(clock()).toBe(false)
	end)
end
