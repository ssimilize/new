-- A monster of ink casts once more after two seconds, over things that are still awake from the first time. A player by eye had the light of
-- all casts stop at the first gust of her rabbit (previews/reports/eyes_fourth.md, row 2: "error in error handling", which is how Lune says
-- that a place was taken from nothing). The real server and client; the rabbit has only just come to her.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local FRAME = 1 / 30

	describe("Ink on the screen", function()
		it("her new rabbit's first gust wakes a thing twice, and it ends where it stood", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount", "powers" } })
			local p = h:Join()
			local Big, Land, Friends, Mount =
				h:System("Big"), h:System("Land"), h:System("Friends"), h:System("Mount")
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "big", "land", "friends", "mount", "hud", "powers" } }
			)
			c:Advance(0.5, FRAME)
			for reason in t.Content("Big").GRANTS do
				Big:Grant(p, reason)
			end
			local id = Friends:Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 3 })
			c:Advance(0.5, FRAME)
			c:Request("Friends.Team", { ids = { id } }) -- through her phone: what h:Call changes it does not get to know
			local thing
			for _, row in Land:Things(0, 0, 500) do
				if row.key and row.natural == 1 and not row.lost then
					thing = row
					break
				end
			end
			local x, z = thing.x + 14, thing.z
			Mount:Put(p, x, Land:Height(x, z), z, "test")
			Big:SetSize(p, Mount:Lead(p), 2)
			c:Advance(2.5, FRAME)
			local Powers = c.kernel:Get("Powers")
			for _ = 1, 20 do
				if Powers:Ready() then
					break
				end
				c:Advance(0.5, FRAME)
			end
			if not Powers:Ready() then
				local her = c.kernel:Get("Mount")
				error(
					string.format(
						"she cannot cast: rides %s, busy %s, her phone knows him as %s",
						tostring(her:Lead()),
						tostring(her:Busy()),
						tostring((c.kernel:Get("Friends"):Get(id) or {}).line)
					)
				)
			end
			c:ClearProblems()
			local answers, waves, log = Powers._play.answers, {}, {}
			local wake = answers.Wake
			answers.Wake = function(self, key, power, options)
				local old = self._all[key]
				if #log < 40 then
					local was = if old
						then string.format(" was %.1f of %.1f %s", old.t, old.last, tostring(old.root))
						else ""
					table.insert(log, key .. " " .. power .. was)
				end
				if old and old.root then
					waves[key] = old.base
				end
				return wake(self, key, power, options)
			end
			c:Press("Q")
			c:Advance(3.5, FRAME)
			answers.Wake = nil
			if not next(waves) then -- something has to be awake still when the second wave comes
				error(
					"nothing was awake twice: "
						.. (if #log == 0 then "nobody woke" else table.concat(log, ", "))
				)
			end
			expect(table.concat(c:Problems(), " | ")).toBe("")
			c:Advance(6, FRAME)
			expect(answers:Count()).toBe(0)
			for key, base in waves do
				local root = answers.root(key)
				expect(root == nil or (root:GetPivot().Position - base.Position).Magnitude < 0.01).toBe(true)
			end
			expect(table.concat(c:Problems(), " | ")).toBe("")
		end)
	end)
end
