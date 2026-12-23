--!strict
local spec = require("@lib/spec")
local Signal = require("./Signal")

local describe, it, expect = spec.describe, spec.it, spec.expect

describe("Signal", function()
	it("fires handlers in order with arguments, once only once", function()
		local s = Signal.new()
		local got = {}
		s:connect(function(a: number, b: number)
			table.insert(got, a + b)
		end)
		s:once(function(a: number)
			table.insert(got, a * 10)
		end)
		s:fire(1, 2)
		s:fire(3, 4)
		expect(got).toEqual({ 3, 10, 7 })
	end)

	it("lets a handler disconnect itself while firing, and destroy drops all", function()
		local s = Signal.new()
		local n = 0
		local c
		c = s:connect(function()
			n += 1
			c:disconnect()
		end)
		s:connect(function()
			n += 100
		end)
		s:fire()
		s:fire()
		expect(n).toBe(201)
		s:destroy()
		s:fire()
		expect(n).toBe(201)
	end)
end)
