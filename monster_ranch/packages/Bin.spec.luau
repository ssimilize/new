-- Bin: cleans everything it was given, once, newest first.
return function(t)
	local Bin = t.Package("Bin")
	local Signal = t.Package("Signal")

	local describe, it, expect = t.describe, t.it, t.expect

	describe("Bin", function()
		it("cleans functions, connections, threads and destroyables, newest first", function()
			local log = {}
			local bin = Bin.new()
			bin:Add(function()
				table.insert(log, "fn")
			end)
			local signal = Signal.new()
			local conn = bin:Add(signal:Connect(function() end))
			local co = bin:Add(coroutine.create(function()
				coroutine.yield()
			end))
			coroutine.resume(co)
			bin:Add({
				Destroy = function()
					table.insert(log, "Destroy")
				end,
			})
			bin:Destroy()
			expect(log).toEqual({ "Destroy", "fn" })
			expect(conn.Connected).toBe(false)
			expect(coroutine.status(co)).toBe("dead")
			expect(bin:Count()).toBe(0)
		end)

		it("keeps cleaning when one item errors", function()
			local cleaned = false
			local bin = Bin.new()
			bin:Add(function()
				cleaned = true
			end)
			bin:Add(function()
				error("bad cleanup")
			end)
			bin:Destroy()
			expect(cleaned).toBe(true)
		end)

		it("rejects values it cannot clean", function()
			expect(function()
				Bin.new():Add(5 :: any)
			end).toThrow("cannot clean")
		end)
	end)
end
