-- A cheat that works today: whoever carries the stowaway on her back leaves and comes back, and the friend who points gets the treat again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local new = require("./World")
	local WAY = "onYourBack"

	-- CHEATS=1 runs a known hole as a plain case, which fails with what is wrong today. Without it the case passes as long as the hole is
	-- there (`says` = how it fails), and fails once it is mended: then make it an `it`. previews/reports/cheats.md
	local function known(name: string, says: string, fn: () -> ())
		it(name, function()
			if process.env.CHEATS then
				return fn()
			end
			local ok, why = pcall(fn)
			if ok then
				error("this hole is mended: make it a plain case")
			elseif not string.find(tostring(why), says, 1, true) then
				error(why, 0)
			end
		end)
	end

	describe("Somebody on your back, and a cheat", function()
		known(
			"one friend is thanked once a day for pointing at the same back",
			"expected 5 to be 1",
			function()
				local w = new(t)
				local friend = w:Join()
				local carrier, waited = w.p, 0
				for _ = 1, 5 do
					local since = 0
					while not w.h:System("Odd"):Now(carrier, WAY) and since < 120 do
						w.h:Advance(5)
						w:Ask()
						since += 5
					end
					waited += since
					w.h:Invoke(friend, "Odd.Point", { user = carrier.UserId })
					w:Leave(carrier)
					w.h:Advance(5)
					carrier = w.h:Join(carrier.UserId, carrier.Name)
					w.at[carrier] = { x = 0, y = 8, z = 0, r = 0 }
					w.h:Advance(1)
				end
				print(
					string.format(
						"odd: %d treats and %d hearts in %d seconds of waiting",
						#w.bag,
						#w.trusted,
						waited
					)
				)
				expect(#w.bag).toBe(1)
			end
		)
	end)
end
