-- A whole visit on the small phone of the first of three players: the real client from the horizon back to the horizon. One spec file for each
-- giant (client_*.spec.luau), so that they run side by side.
return function(t: any): any
	local expect = t.expect
	local Evening = require("./Evening")(t)
	local Screen = {}

	-- What belongs to a giant: the first word of a recipe's name (shared/Kit).
	local OWN = { dusk = true, angler = true, kraken = true, sheep = true }

	function Screen.play(giant: string)
		local c: any
		local seen: { [string]: boolean } = {}
		local most, before = 0, 0
		local function count(): number
			local n = 0
			for _, one in c.world.workspace:GetChildren() do
				local word = string.match(one.Name, "^(%l+)/")
				n += if word and OWN[word] then 1 else 0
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
				-- Here a minute of the game passes in a few seconds, and the pieces are cooked in true ones: first they have to be there.
				local row = t.Shared("Dusk", "Config").ById[giant]
				local Client = c.systems:FindFirstChild("Dusk")
				local names = c
					:require(
						Client.Figures[string.upper(string.sub(row.figure, 1, 1)) .. string.sub(row.figure, 2)]
					)
					.Names()
				for _, name in c:require(Client.Table).Names(row) do
					table.insert(names, name)
				end
				local Kit, waits = c.kernel:_context("Dusk").World.Kit, 0
				while not Kit:Expect(names) do
					c:Advance(1, 0.125)
					waits += 1
					if waits > 300 then
						error("a piece of him never comes")
					end
				end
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
				"%s on the phone: %d things before, %d at most, %d after",
				giant,
				before,
				most,
				count()
			)
		)
		expect(count() == before).toBe(true) -- and leaves nothing behind
		expect(c:Problems()).toEqual({})
	end

	return Screen
end
