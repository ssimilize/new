-- A whole visit on the small phone of the first of three players: the real client from the horizon back to the horizon. One spec file for each
-- giant (client_*.spec.luau), so that they run side by side.
return function(t: any): any
	local expect = t.expect
	local Evening = require("./Evening")(t)
	local Screen = {}

	function Screen.play(giant: string)
		local c: any
		local seen: { [string]: boolean } = {}
		local most, before = 0, 0
		local function count(): number
			local n = 0
			for _, one in c.world.workspace:GetDescendants() do
				if one:IsA("MeshPart") then
					n += 1
				end
			end
			return n
		end
		local one = Evening.play(giant, 3, {
			watch = function(h: any, players: { any })
				h:Invoke(players[1], "Story.Seen", { step = "mama" })
				c = t.ClientHarness.new(h, players[1], {
					clients = { "big", "land", "friends", "mount", "hud", "world_toon", "hills", "dusk" },
					ground = false,
					viewport = t.Roblox.Vector2.new(568, 320),
				})
				before = count()
				return function(seconds: number)
					local see = c.kernel:Get("Dusk"):Now()
					if see then
						seen[if see.mood == "wish" then see.wish else see.mood] = true
						if see.mood == "wish" and see.share > 0.4 then
							most = math.max(most, count())
						end
					end
					c:Advance(seconds, 0.125)
				end
			end,
		})
		expect(c:Problems()).toEqual({})
		for _, what in { "comes", "glad", "joy", "goes" } do
			if not seen[what] then
				error("never on the screen: " .. what)
			end
		end
		for _, wish in one.wished do
			expect(seen[wish]).toBe(true)
		end
		expect(most > before).toBe(true) -- he was there
		c:Advance(3, 0.25)
		print(
			string.format(
				"%s on the phone: %d pieces before, %d at most, %d after",
				giant,
				before,
				most,
				count()
			)
		)
		expect(count() <= before + 5).toBe(true) -- and leaves nothing behind
		expect(c:Problems()).toEqual({})
	end

	return Screen
end
