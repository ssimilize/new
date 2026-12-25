-- A cheat that works today: Mount.Lift takes anybody who stands near on one's back, whether she has asked for it or not.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")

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

	describe("Mount and a cheat", function()
		known("nobody is carried off who has not asked to ride", "expected true to be false", function()
			-- The real Folk is there: it holds the questions, and there is none.
			local h = t.TestKernel.new({
				systems = {
					"big",
					"bag",
					"land",
					"friends",
					"mount",
					"wild",
					"hold",
					"story",
					"ring",
					"folk",
				},
			})
			local Mount, Big, Folk = h:System("Mount"), h:System("Big"), h:System("Folk")
			expect(Folk ~= nil).toBe(true)
			function Big:Pool()
				return 12
			end
			local cheat, victim = h:Join(), h:Join()
			h:Advance(1)
			h:Call(cheat, "Big.Size", { key = Mount:Lead(cheat), size = 2 })
			h:Call(victim, "Big.Size", { key = Mount:Lead(victim), size = 1 })
			h:Advance(1)
			local at = Mount:Where(cheat)
			Mount:Put(victim, at.x + 6, at.y, at.z, "test")
			for _, one in { cheat, victim } do -- the film of the first evening is over
				if Mount:Busy(one) then
					Mount:Give(one, Mount:Busy(one))
				end
			end
			h:Advance(1)
			-- One request, and no question from her before it.
			local answer = h:Invoke(cheat, "Mount.Lift", { user = victim.UserId })
			local taken = Mount:Behind(victim) == cheat
			local shrunk = Big:Size(Mount:Lead(victim)) == 0
			-- He walks away with her; what she sends about her own steps counts for nothing.
			local from = Mount:Where(victim).x
			for step = 1, 40 do
				h:Advance(0.2)
				local he = Mount:Where(cheat)
				h:Invoke(cheat, "Mount.Walk", { x = he.x + 5, y = he.y, z = he.z, r = 0 })
				if step % 5 == 0 then
					h:Invoke(victim, "Mount.Walk", { x = from, y = at.y, z = at.z, r = 0 })
				end
			end
			local far = Mount:Where(victim).x - from
			-- She gets off, and is up there again half a second later.
			h:Call(victim, "Mount.Off")
			local free = Mount:Behind(victim) == nil
			h:Advance(0.5)
			h:Invoke(cheat, "Mount.Lift", { user = victim.UserId })
			local again = Mount:Behind(victim) == cheat
			print(
				string.format(
					"mount: lift ok %s, taken %s, shrunk to a kitten %s, carried %d studs, got off %s, taken again %s",
					tostring(answer.ok),
					tostring(taken),
					tostring(shrunk),
					far,
					tostring(free),
					tostring(again)
				)
			)
			expect(taken and shrunk and far > 100 and free and again).toBe(false)
		end)
	end)
end
