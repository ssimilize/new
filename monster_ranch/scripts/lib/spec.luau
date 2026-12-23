--!strict
--[[
	Tiny spec library for Lune (no dependencies). A spec file:

		local spec = require("@lib/spec")
		local describe, it, expect = spec.describe, spec.it, spec.expect
		describe("thing", function()
			it("works", function() expect(1 + 1).toBe(2) end)
		end)

	`it` runs its case at once under pcall, so one failing case never stops the others.
	Require the modules under test at the top of the file, not inside a case.
	expect(v): toBe, toEqual (deep), toBeCloseTo(n, eps?), toBeNil, toBeTruthy, toBeFalsy,
	toBeGreaterThan, toBeLessThan, toContain (string or array), toThrow(text?).
]]

export type Result = { name: string, ok: boolean, message: string? }

local Spec = {}

local stack: { string } = {}
local results: { Result } = {}

local function fullName(name: string): string
	if #stack == 0 then
		return name
	end
	return table.concat(stack, " > ") .. " > " .. name
end

local function record(name: string, ok: boolean, err: any)
	local message = if ok then nil else string.gsub(tostring(err), "%s*\n%s*", " | ")
	table.insert(results, { name = name, ok = ok, message = message })
end

function Spec.describe(name: string, fn: () -> ())
	table.insert(stack, name)
	local ok, err = pcall(fn :: () -> any)
	if not ok then
		record(fullName("(describe body)"), false, err) -- an error outside any `it`
	end
	table.remove(stack)
end

function Spec.it(name: string, fn: () -> ())
	local ok, err = pcall(fn :: () -> any)
	record(fullName(name), ok, err)
end

function Spec.reset()
	table.clear(stack)
	table.clear(results)
end

function Spec.results(): { Result }
	return results
end

local function show(v: any): string
	return if type(v) == "string" then string.format("%q", v) else tostring(v)
end

-- deepEqual(a, b): nil when equal, else the path of the first difference.
local function deepEqual(a: any, b: any, path: string): string?
	if a == b then
		return nil
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return string.format("%s: expected %s, got %s", path, show(b), show(a))
	end
	for k, v in b do
		local why = deepEqual(a[k], v, path .. "." .. tostring(k))
		if why then
			return why
		end
	end
	for k in a do
		if b[k] == nil then
			return string.format("%s.%s: unexpected key", path, tostring(k))
		end
	end
	return nil
end

function Spec.expect(value: any)
	local function check(ok: boolean, message: string)
		if not ok then
			error(message, 3)
		end
	end
	return {
		toBe = function(expected: any)
			check(value == expected, string.format("expected %s, got %s", show(expected), show(value)))
		end,
		toEqual = function(expected: any)
			local why = deepEqual(value, expected, "value")
			check(why == nil, why or "")
		end,
		toBeCloseTo = function(expected: number, eps: number?)
			local e = eps or 1e-6
			check(
				type(value) == "number" and math.abs(value - expected) <= e,
				string.format("expected %s within %g, got %s", show(expected), e, show(value))
			)
		end,
		toBeNil = function()
			check(value == nil, "expected nil, got " .. show(value))
		end,
		toBeTruthy = function()
			check(not not value, "expected a truthy value, got " .. show(value))
		end,
		toBeFalsy = function()
			check(not value, "expected a falsy value, got " .. show(value))
		end,
		toBeGreaterThan = function(n: number)
			check(
				type(value) == "number" and value > n,
				string.format("expected > %s, got %s", show(n), show(value))
			)
		end,
		toBeLessThan = function(n: number)
			check(
				type(value) == "number" and value < n,
				string.format("expected < %s, got %s", show(n), show(value))
			)
		end,
		toContain = function(item: any)
			local found = if type(value) == "string"
				then string.find(value, tostring(item), 1, true) ~= nil
				else type(value) == "table" and table.find(value, item) ~= nil
			check(found, string.format("expected %s to contain %s", show(value), show(item)))
		end,
		toThrow = function(text: string?)
			local ok, err = pcall(value)
			check(not ok, "expected the function to throw")
			if text then
				check(
					string.find(tostring(err), text, 1, true) ~= nil,
					string.format("expected error containing %q, got %s", text, tostring(err))
				)
			end
		end,
	}
end

return Spec
