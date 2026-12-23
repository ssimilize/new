-- Signal: order, isolation of errors, disconnecting while it fires.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Signal = t.Package("Signal")

	describe("Signal", function()
		it("fires handlers in order with arguments, once only once", function()
			local s = Signal.new()
			local got = {}
			s:Connect(function(a, b)
				table.insert(got, a + b)
			end)
			s:Once(function(a)
				table.insert(got, a * 10)
			end)
			s:Fire(1, 2)
			s:Fire(3, 4)
			expect(got).toEqual({ 3, 10, 7 })
		end)

		it("lets a handler disconnect itself while firing, and Destroy drops all", function()
			local s = Signal.new()
			local n = 0
			local c
			c = s:Connect(function()
				n += 1
				c:Disconnect()
			end)
			s:Connect(function()
				n += 100
			end)
			s:Fire()
			s:Fire()
			expect(n).toBe(201)
			expect(s:Count()).toBe(1)
			s:Destroy()
			s:Fire()
			expect(n).toBe(201)
			expect(s:Count()).toBe(0)
		end)

		it("reports a failing handler and runs the others", function()
			local s = Signal.new()
			local ran = false
			s:Connect(function()
				error("boom")
			end)
			s:Connect(function()
				ran = true
			end)
			s:Fire()
			expect(ran).toBe(true)
			expect(#t.warnings).toBe(1)
			expect(t.warnings[1]).toContain("boom")
		end)
	end)
end
