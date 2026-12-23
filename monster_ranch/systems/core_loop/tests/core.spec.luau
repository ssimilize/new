--!strict
local spec = require("@lib/spec")
local Core = require("../src/shared/Core")
local Upgrades = require("../../../content/Upgrades")

local describe, it, expect = spec.describe, spec.it, spec.expect

local content: Core.Content = {
	baseRate = 1,
	softCap = { at = 100, power = 0.5 },
	upgrades = {
		{ id = "a", name = "A", rate = 2, baseCost = 10, growth = 1.5, maxLevel = 2 },
		{ id = "b", name = "B", rate = 50, baseCost = 100, growth = 2 },
	},
}

describe("content/Upgrades", function()
	it("is valid", function()
		local ok, why = Core.validate(Upgrades)
		expect(why).toBeNil()
		expect(ok).toBe(true)
	end)
end)

describe("Core.rate", function()
	it("is the base rate with no upgrades", function()
		expect(Core.rate(content, {})).toBe(1)
	end)
	it("adds each upgrade's rate per level", function()
		expect(Core.rate(content, { a = 2 })).toBe(5)
	end)
	it("bends past the soft cap and stays continuous at it", function()
		expect(Core.rawRate(content, { b = 8 })).toBe(401)
		expect(Core.rate(content, { b = 8 })).toBeCloseTo(100 * (401 / 100) ^ 0.5)
		expect(Core.rate(content, { a = 0, b = 0 })).toBeLessThan(100)
		local justOver = { b = 2 } -- raw 101
		expect(Core.rate(content, justOver)).toBeCloseTo(100 * 1.01 ^ 0.5)
	end)
end)

describe("Core.cost", function()
	it("grows geometrically and floors", function()
		local a = content.upgrades[1]
		expect(Core.cost(a, 0)).toBe(10)
		expect(Core.cost(a, 1)).toBe(15)
		expect(Core.cost(a, 2)).toBe(22)
	end)
end)

describe("Core.buy", function()
	it("spends coins and raises the level", function()
		local s = Core.newState()
		s.coins = 30
		expect((Core.buy(s, content, "a"))).toBe(true)
		expect(s.coins).toBe(20)
		expect(s.levels.a).toBe(1)
	end)
	it("refuses unknown, unaffordable and maxed upgrades", function()
		local s = Core.newState()
		expect(select(2, Core.buy(s, content, "zzz"))).toBe("unknown")
		expect(select(2, Core.buy(s, content, "a"))).toBe("poor")
		s.coins = 1000
		Core.buy(s, content, "a")
		Core.buy(s, content, "a")
		expect(select(2, Core.buy(s, content, "a"))).toBe("maxed")
		expect(s.levels.a).toBe(2)
	end)
end)

describe("Core.tick", function()
	it("earns rate * dt and tracks lifetime earnings", function()
		local s = Core.newState()
		s.levels.a = 1
		expect(Core.tick(s, content, 2)).toBe(6)
		s.coins -= 6
		Core.tick(s, content, 1)
		expect(s.coins).toBe(3)
		expect(s.earned).toBe(9)
	end)
	it("ignores negative time", function()
		local s = Core.newState()
		expect(Core.tick(s, content, -5)).toBe(0)
	end)
end)

describe("Core.validate", function()
	it("rejects duplicate ids", function()
		local bad = table.clone(content)
		bad.upgrades = { content.upgrades[1], content.upgrades[1] }
		local ok = Core.validate(bad)
		expect(ok).toBe(false)
	end)
end)
