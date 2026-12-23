--!strict
local spec = require("@lib/spec")
local Bin = require("./Bin")
local Signal = require("./Signal") -- connections are one of the things a Bin cleans

local describe, it, expect = spec.describe, spec.it, spec.expect

describe("Bin", function()
	it("cleans functions, connections, threads and destroyables, newest first", function()
		local log = {}
		local bin = Bin.new()
		bin:add(function()
			table.insert(log, "fn")
		end)
		local signal = Signal.new()
		local conn = bin:add(signal:connect(function() end))
		local co = bin:add(coroutine.create(function()
			coroutine.yield()
		end))
		coroutine.resume(co)
		bin:add({
			Destroy = function()
				table.insert(log, "Destroy")
			end,
		})
		bin:destroy()
		expect(log).toEqual({ "Destroy", "fn" })
		expect(conn.connected).toBe(false)
		expect(coroutine.status(co)).toBe("dead")
		expect(bin:count()).toBe(0)
	end)

	it("keeps cleaning when one item errors", function()
		local cleaned = false
		local bin = Bin.new()
		bin:add(function()
			cleaned = true
		end)
		bin:add(function()
			error("bad cleanup")
		end)
		bin:destroy()
		expect(cleaned).toBe(true)
	end)

	it("rejects values it cannot clean", function()
		expect(function()
			Bin.new():add(5 :: any)
		end).toThrow("cannot clean")
	end)
end)
