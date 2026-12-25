-- A wild one as tall as a hill, of each of the first three lands, in the ring from the first ladder to the last: the true server and all that
-- hangs on it, played by a thumb that sees its body and answers. Prints how long, how many beats, and what is there afterwards.
return function(t)
	local it, expect = t.it, t.expect
	local fs = require("@lune/fs")
	local Lands, Clash = t.Content("Lands"), t.Content("Big").clash
	local LINES = { toon = "staticat", plush = "pengling", jelly = "tempestray" }

	for _, land in { "toon", "plush", "jelly" } do
		it("wins against a Hill in " .. land .. ", and it stays with her", function()
			local h = t.TestKernel.new({
				systems = { "big", "land", "friends", "mount", "wild", "hold", "bag", "ring" },
			})
			local Big, Friends, Mount, Bag =
				h:System("Big"), h:System("Friends"), h:System("Mount"), h:System("Bag")
			local p = h:Join()
			for _, reason in { "friend", "toon", "jelly" } do -- three of her own: a house is the most
				Big:Grant(p, reason)
			end
			local ids = {}
			for n, line in { "staticat", "budling", "inklet" } do
				ids[n] = Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 0 })
			end
			h:Call(p, "Friends.Team", { ids = ids })
			h:Advance(1)
			local x, z = 300, 300
			Mount:Put(p, x, h:System("Land"):Height(x, z), z, "scene", 0)
			local key = h:System("Wild"):Spawn({
				line = LINES[land],
				stuff = Lands.ById[land].stuff,
				size = 3,
				x = x + 20,
				z = z - 20,
				life = 9999,
			})
			h:Advance(3)
			local began = h.kernel.Clock.Unix()
			local id = h:Call(p, "Ring.Challenge", { key = key }).fight
			local bodies, last, beats, over, news = {}, -1, 0, "not over", {}
			h.kernel.Bus:Subscribe("Ring.Over", function(_, what)
				news = what
			end)
			for _ = 1, 400 do
				local now = h:Client(p).global.Ring.fights[id]
				if not now or now.over then
					over = now and now.over or "gone"
					break
				end
				local side = now.sides["u" .. p.UserId]
				if now.beat ~= last and now.foe.body then
					last, beats = now.beat, beats + 1
					local best, value = nil, -2
					for body = 0, 3 do
						if bit32.band(side.may, 2 ^ body) ~= 0 and Clash(body, now.foe.body) > value then
							best, value = body, Clash(body, now.foe.body)
						end
					end
					h:Invoke(p, "Ring.Answer", { fight = id, beat = now.beat, size = best })
					table.insert(bodies, (best or 9) .. ">" .. now.foe.body)
				end
				h:Advance(0.25)
			end
			local long = h.kernel.Clock.Unix() - began
			h:Advance(8) -- the ending is seen to its end
			local held = (h:Client(p).session.Hold or {}).now
			if not held then
				error(
					string.format(
						"nothing in her hands: %s after %.0f s and %d beats (%s), told won %s, helped %s, kind %s",
						tostring(over),
						long,
						beats,
						table.concat(bodies, " "),
						tostring(news.won),
						tostring(news.helped),
						tostring(news.kind)
					)
				)
			end
			expect(held.line).toBe(LINES[land])
			local lights = held.lights
			h:Advance(6)
			h:Call(p, "Hold.Done", { share = 80 })
			h:Advance(2)
			h:Call(p, "Hold.Give", { back = true })
			local after = h:Client(p).session.Hold.now or held
			h:Advance(3)
			local line =
				"LADDER %s: %.0f s, %d beats (%s); %d of its lights in her hands; trust %s of %s; %d stars, %d %s; %d friends"
			fs.writeFile(
				"build/ladder_" .. land .. ".txt",
				string.format(
					line,
					land,
					long,
					beats,
					table.concat(bodies, " "),
					lights,
					tostring(after.hearts),
					tostring(after.need),
					Bag:Count(p, "star", "all"),
					Bag:Count(p, "stuff", Lands.ById[land].stuff),
					Lands.ById[land].stuff,
					#Friends:List(p)
				)
			)
			expect(Bag:Count(p, "star", "all") >= 90).toBe(true)
			expect(Mount:Busy(p)).toBeNil()
			expect(long < 90).toBe(true)
		end)
	end
end
