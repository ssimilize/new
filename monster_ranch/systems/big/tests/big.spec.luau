-- The ledger of lights: nothing is made, nothing is lost, and nobody gets a size by asking for it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Rng = t.Content("Big"), t.Package("Rng")

	-- Things t_1.., a wild one w_1, and three monsters a player: m_<user>_1..3.
	local holds = {} -- [key] = what it holds for good
	local function world()
		local h = t.TestKernel.new({ systems = { "big" } })
		local Big = h:System("Big")
		local natural = { t_1 = 0, t_2 = 1, t_3 = 2, t_4 = 3, t_5 = 2, t_6 = 2, w_1 = 2 }
		local function look(key)
			return natural[key]
				and { natural = natural[key], cap = 3, owner = false, may = key ~= "w_1", x = 0, z = 0 }
		end
		Big:RegisterKind("t", { Look = look })
		Big:RegisterKind("w", { Look = look })
		Big:RegisterKind("m", {
			Look = function(key, player)
				local user = tonumber(string.match(key, "^m_(%d+)_"))
				return {
					natural = 0,
					cap = 3,
					holds = holds[key],
					owner = user,
					purse = "hand",
					may = player == nil or player.UserId == user,
				}
			end,
		})
		return h, Big, natural
	end

	describe("Big", function()
		it("pulls lights out of a thing, and they fly home after 90 seconds", function()
			local h, Big = world()
			local p = h:Join()
			local mama = "m_" .. p.UserId .. "_1"
			expect(Big:Free(p)).toBe(1)
			expect(h:Call(p, "Big.Size", { key = "t_3", size = 0 }).free).toBe(4)
			h:Call(p, "Big.Size", { key = "t_5", size = 0 })
			expect(Big:Free(p)).toBe(7)
			h:Advance(1)
			expect(h:Reject(p, "Big.Size", { key = "t_6", size = 0 })).toBe("Your hands are full of light.")
			h:Call(p, "Big.Size", { key = "t_2", size = 0 })
			h:Call(p, "Big.Size", { key = mama, size = 3 }) -- a hill in the first hour
			expect(h:Client(p).global.Big.sizes[mama]).toBe(3)
			expect(h:Client(p).session.Big.free).toBe(0)
			h:Advance(91)
			expect(Big:Size(mama)).toBe(1) -- one light of her own
			expect(Big:Size("t_3")).toBe(2)
			expect(h:Client(p).global.Big.sizes).toEqual({ [mama] = 1 })
			expect(#h:Client(p).session.Big.loans).toBe(0)
		end)

		it("refuses what is not hers, too big, or in somebody else's hands", function()
			local h, Big = world()
			local a, b = h:Join(), h:Join()
			expect(h:Reject(a, "Big.Size", { key = "m_" .. b.UserId .. "_1", size = 1 })).toBe(
				"This one says no."
			)
			expect(h:Reject(a, "Big.Size", { key = "w_1", size = 0 })).toBe("This one says no.")
			expect(h:Reject(a, "Big.Size", { key = "x_9", size = 0 })).toBe("This one says no.")
			expect(h:Reject(a, "Big.Size", { key = "t_1", size = 2 })).toBe("You need more lights for that.")
			expect(h:Reject(a, "Big.Size", { key = "t_1", size = 4 })).toBe("BadRequest")
			h:Call(a, "Big.Size", { key = "t_1", size = 1 })
			expect(Big:Free(a)).toBe(0)
			expect(h:Reject(b, "Big.Size", { key = "t_1", size = 0 })).toBe("Somebody else is busy with it.")
			h:Advance(91)
			h:Call(b, "Big.Size", { key = "t_1", size = 1 })
		end)

		it(
			"what I put into a thing comes home when the thing leaves; what I took out of it keeps its clock",
			function()
				local h, Big = world()
				local p = h:Join()
				Big:Grant(p, "friend")
				expect(Big:Free(p)).toBe(3)
				h:Call(p, "Big.Size", { key = "t_1", size = 2 }) -- all three are in it
				expect(Big:Free(p)).toBe(0)
				Big:Forget("t_1") -- a riddle is solved, its pieces are cleared away
				expect(Big:Free(p)).toBe(3)
				h:Advance(1)
				expect(h:Client(p).session.Big.free).toBe(3)
				expect(#h:Client(p).session.Big.loans).toBe(0)
				h:Call(p, "Big.Size", { key = "t_3", size = 0 })
				expect(Big:Free(p)).toBe(6)
				Big:Forget("t_3")
				expect(Big:Free(p)).toBe(6)
				h:Advance(91)
				expect(Big:Free(p)).toBe(3)
			end
		)

		it("lights a friend has given make way for what I take myself, and are home at once", function()
			local h, Big = world()
			local p, friend = h:Join(), h:Join()
			for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil" } do
				Big:Grant(friend, reason)
			end
			local had = Big:Free(friend)
			expect(had >= 8).toBe(true)
			h:Call(friend, "Big.Lend", { user = p.UserId, n = 8 })
			expect(Big:Free(p)).toBe(9)
			expect(Big:Free(friend)).toBe(had - 8)
			h:Call(p, "Big.Size", { key = "t_3", size = 0 }) -- three out of a tree: three of the friend's fly home
			expect(Big:Free(p)).toBe(9)
			expect(Big:Free(friend)).toBe(had - 5)
			-- what is in use stays: a hill of nine lights, and the hands are full
			h:Advance(1)
			h:Call(p, "Big.Size", { key = "m_" .. p.UserId .. "_1", size = 3 })
			local free = Big:Free(p)
			h:Advance(1)
			expect(h:Reject(p, "Big.Size", { key = "t_4", size = 0 })).toBe("Your hands are full of light.")
			expect(Big:Free(p)).toBe(free)
			h:Advance(91)
			expect(Big:Free(friend)).toBe(had)
			h:Call(p, "Big.Size", { key = "m_" .. p.UserId .. "_1", size = 0 })
			-- who leaves takes her row along, also when she has lent something
			h:Call(friend, "Big.Lend", { user = p.UserId, n = 2 })
			h:Leave(friend)
			h:Advance(1)
			expect(h:Client(p).global.Big.hands["u" .. friend.UserId]).toBe(nil)
			expect(Big:Free(p)).toBe(Big:Pool(p))
		end)

		it("after a feast she stays what she has chosen, as far as her own lights carry it", function()
			local h, Big = world()
			local p = h:Join()
			Big:Grant(p, "friend") -- three lights: one house
			local first, second = "m_" .. p.UserId .. "_1", "m_" .. p.UserId .. "_2"
			h:Call(p, "Big.Size", { key = first, size = 2 })
			Big:Play(p, 12, "gong")
			h:Advance(1)
			h:Call(p, "Big.Size", { key = first, size = 0 }) -- a kitten, for a small door
			Big:Play(p, nil, "stay")
			expect(Big:Size(first)).toBe(0)
			Big:Play(p, 12, "gong")
			h:Advance(1)
			h:Call(p, "Big.Size", { key = second, size = 3 })
			Big:Play(p, nil, "stay")
			expect(Big:Size(second)).toBe(2)
			expect(Big:Free(p)).toBe(0)
		end)

		it(
			"two friends fill one thing: it follows the sum, and everybody's lights go their own way home",
			function()
				local h, Big = world()
				local a, b, c = h:Join(), h:Join(), h:Join()
				for _, p in { a, b } do
					for _, reason in { "friend", "toon" } do
						Big:Grant(p, reason)
					end
				end
				local met = {}
				h.kernel.Bus:Subscribe("Big.Together", function(_, what)
					table.insert(met, what)
				end)
				local function fill(p: any): any
					return h:Client(p).global.Big.fills.t_1
				end
				expect(h:Reject(a, "Big.Size", { key = "t_1", size = 3 })).toBe(
					"You need more lights for that."
				) -- alone
				h:Call(a, "Big.Size", { key = "t_1", size = 2 }) -- three of her four
				expect(fill(a)).toBe(nil)
				h:Advance(30)
				h:Call(b, "Big.Size", { key = "t_1", size = 3 }) -- eight it takes, and there are only his four
				expect(Big:Size("t_1")).toBe(2)
				expect(Big:In("t_1")).toBe(7)
				expect(Big:Free(b)).toBe(0)
				local shown = fill(c) -- everybody sees whose lights they are and that one is missing
				expect(shown.has).toBe(7)
				expect(shown.want).toBe(3)
				expect(shown.hands[1].user).toBe(a.UserId)
				expect(shown.hands[1].n).toBe(3)
				expect(shown.hands[2].n).toBe(4)
				expect(#met).toBe(0)
				h:Call(a, "Big.Size", { key = "t_1", size = 3 })
				expect(Big:Size("t_1")).toBe(3)
				expect(#met).toBe(1)
				expect(met[1].size).toBe(3)
				expect(#met[1].users).toBe(2)
				expect(fill(c).want).toBe(nil)
				-- nobody takes out what somebody else has put in
				expect(h:Reject(c, "Big.Size", { key = "t_1", size = 0 })).toBe(
					"Somebody else is busy with it."
				)
				h:Advance(1)
				h:Call(b, "Big.Size", { key = "t_1", size = 0 })
				expect(Big:Free(b)).toBe(4)
				expect(Big:Free(a)).toBe(0)
				expect(Big:Size("t_1")).toBe(2)
				h:Advance(1)
				h:Call(b, "Big.Size", { key = "t_1", size = 3 })
				expect(Big:Size("t_1")).toBe(3)
				-- the first one's ninety seconds are over: hers go home, his stay for as long as his own clock says
				h:Advance(60)
				expect(Big:Free(a)).toBe(4)
				expect(Big:Size("t_1")).toBe(2)
				expect(#fill(c).hands).toBe(1)
				h:Advance(1)
				h:Call(a, "Big.Size", { key = "t_1", size = 3 })
				h:Leave(b) -- and who leaves takes along what is hers
				expect(Big:In("t_1")).toBe(4)
				expect(Big:Size("t_1")).toBe(2)
				h:Advance(95)
				expect(Big:Size("t_1")).toBe(0)
				expect(Big:Free(a)).toBe(4)
				expect(fill(c)).toBe(nil)
			end
		)

		it(
			"the first hand may begin with too few lights when a friend stands there, else it is a no",
			function()
				local h, Big = world()
				local a, b = h:Join(), h:Join()
				for _, p in { a, b } do
					for _, reason in { "friend", "toon" } do
						Big:Grant(p, reason)
					end
				end
				h:Call(a, "Big.Size", { key = "t_1", size = 2 }) -- three, and by itself it is as large as that now
				h:Advance(1)
				h:Call(a, "Big.Size", { key = "t_1", size = 0 })
				expect(h:Reject(a, "Big.Size", { key = "t_1", size = 3 })).toBe(
					"You need more lights for that."
				)
				local there = true
				Big:RegisterHelp("spec", function(player, key)
					return there and player == a and key == "t_1"
				end)
				expect(h:Reject(b, "Big.Size", { key = "t_1", size = 3 })).toBe(
					"You need more lights for that."
				) -- his is far
				h:Advance(1)
				h:Call(a, "Big.Size", { key = "t_1", size = 3 })
				expect(Big:Free(a)).toBe(0)
				expect(Big:In("t_1")).toBe(4)
				expect(Big:Size("t_1")).toBe(2)
				local shown = h:Client(b).global.Big.fills.t_1 -- everybody sees whose they are, and that four are missing
				expect(#shown.hands).toBe(1)
				expect(shown.has).toBe(4)
				expect(shown.want).toBe(3)
				h:Call(b, "Big.Size", { key = "t_1", size = 3 })
				expect(Big:Size("t_1")).toBe(3)
				expect(Big:Free(b)).toBe(0)
				h:Advance(95)
				expect(Big:Size("t_1")).toBe(0)
				expect(Big:Free(a)).toBe(4)
				expect(h:Client(b).global.Big.fills.t_1).toBe(nil)
				-- nobody comes: her lights are home by themselves, and the pale ones are gone
				h:Call(a, "Big.Size", { key = "t_1", size = 3 })
				h:Advance(95)
				expect(Big:Free(a)).toBe(4)
				expect(h:Client(b).global.Big.fills.t_1).toBe(nil)
				-- what is poured is never too little: it is a no, or enough
				expect((Big:Pour(a, "t_2", "t_1", 3, true))).toBe(false)
				expect(t.warnings).toEqual({})
			end
		)

		it("grows the pool once for each reason, and saves it", function()
			local h, Big = world()
			local p = h:Join()
			expect(Big:Grant(p, "friend")).toBe(3)
			expect(Big:Grant(p, "friend")).toBe(3)
			expect(Big:Grant(p, "toon")).toBe(4)
			p = h:Rejoin(p, 60)
			expect(Big:Pool(p)).toBe(4)
			local stop = Big:RegisterLimit("Cup", function()
				return 3
			end)
			expect(Big:Free(p)).toBe(3)
			stop()
			expect(Big:Free(p)).toBe(4)
		end)

		it("shakes a wild one smaller for everybody who helped, and takes it back", function()
			local h, Big = world()
			local a, b = h:Join(), h:Join()
			expect(Big:Shake({ a, b }, "w_1")).toBe(2)
			expect(Big:Size("w_1")).toBe(1)
			expect(Big:Free(a) + Big:Free(b)).toBe(4)
			expect(Big:GiveBack(a, "w_1")).toBe(1)
			expect(Big:Size("w_1")).toBe(1) -- two of three lights are not yet a house
			Big:GiveBack(b, "w_1")
			expect(Big:Size("w_1")).toBe(2)
			h:Call(a, "Big.Lend", { user = b.UserId, n = 1 })
			expect(Big:Free(b)).toBe(2)
			h:Leave(a)
			expect(Big:Free(b)).toBe(1)
		end)

		it(
			"a toy that is a horse by nature costs its owner nothing as a horse, and can be a kitten",
			function()
				local h, Big = world()
				local p = h:Join()
				Big:RegisterKind("h", {
					Look = function(key, player)
						return {
							natural = 1,
							cap = 3,
							owner = tonumber(string.match(key, "^h_(%d+)_")),
							purse = "home",
							may = player ~= nil,
						}
					end,
				})
				Big:RegisterPurse("home", function()
					return 2
				end)
				local toy = "h_" .. p.UserId .. "_1"
				expect(Big:Size(toy)).toBe(1)
				expect(Big:Free(p, "home")).toBe(2)
				h:Call(p, "Big.Size", { key = toy, size = 2 }) -- three lights, one is its own
				expect(Big:Free(p, "home")).toBe(0)
				h:Call(p, "Big.Size", { key = toy, size = 0 })
				expect(Big:Size(toy)).toBe(0)
				expect(Big:Free(p, "home")).toBe(2)
				expect(h:Client(p).global.Big.sizes[toy]).toBe(0)
				h:Call(p, "Big.Size", { key = toy, size = 1 })
				expect(h:Client(p).global.Big.sizes[toy]).toBe(nil)
				expect(Big:Free(p)).toBe(1)
			end
		)

		it("a story thing has a size for each player: the story's stays, a player's flies home", function()
			local h, Big = world()
			Big:RegisterKind("y", {
				Look = function()
					return { natural = 3, cap = 3, owner = false, may = true, mine = true }
				end,
			})
			local a, b = h:Join(), h:Join()
			h:Call(a, "Big.Size", { key = "y_mill", size = 1 })
			expect(Big:Size("y_mill", a)).toBe(1)
			expect(Big:Size("y_mill", b)).toBe(3)
			expect(Big:Free(a)).toBe(8)
			expect(h:Client(a).session.Big.mine.y_mill).toBe(1)
			expect(h:Client(b).global.Big.sizes.y_mill).toBe(nil)
			h:Call(b, "Big.Size", { key = "y_mill", size = 2 }) -- a's lights are not in b's way
			h:Advance(91)
			expect(Big:Size("y_mill", a)).toBe(3)
			expect(Big:Free(a)).toBe(1)
			Big:SetSize(a, "y_mill", 0)
			expect(Big:Free(a)).toBe(1)
			a = h:Rejoin(a, 60)
			expect(Big:Size("y_mill", a)).toBe(0)
			expect(h:Client(a).session.Big.mine.y_mill).toBe(0)
			expect(Big:Size("y_mill", b)).toBe(3)
		end)

		it("a round has its own lights, and afterwards everything is as before", function()
			local h, Big = world()
			local p = h:Join()
			local mama = "m_" .. p.UserId .. "_1"
			h:Call(p, "Big.Size", { key = "t_3", size = 1 }) -- two lights on loan
			h:Call(p, "Big.Size", { key = mama, size = 1 })
			Big:Play(p, 8, "feast")
			expect(Big:Free(p)).toBe(7)
			expect(h:Client(p).session.Big.play).toBe("feast")
			h:Call(p, "Big.Size", { key = mama, size = 3 })
			expect(Big:Free(p)).toBe(0)
			h:Advance(1)
			expect(h:Reject(p, "Big.Size", { key = "t_3", size = 0 })).toBe("Somebody else is busy with it.")
			h:Call(p, "Big.Size", { key = "t_5", size = 0 })
			Big:Play(p, nil)
			expect(Big:Size("t_5")).toBe(2)
			expect(Big:Size(mama)).toBe(1)
			expect(Big:Free(p)).toBe(2)
			expect(h:Client(p).session.Big.play).toBe(false)
			Big:Play(p, 12, "cup")
			p = h:Rejoin(p, 100)
			expect(Big:Free(p)).toBe(1)
		end)

		it("keeps the sum of all lights through a thousand random wishes", function()
			local h, Big, natural = world()
			local players = { h:Join(), h:Join(), h:Join() }
			local rng = Rng.new(7)
			local keys = { "t_1", "t_2", "t_3", "t_4", "t_5", "t_6" }
			local function lights(): number
				local sum = 0
				for _, p in players do
					sum += Big:Free(p)
					for n = 1, 3 do
						sum += Rules.cost(Big:Size("m_" .. p.UserId .. "_" .. n))
					end
				end
				return sum
			end
			for round = 1, 1000 do
				local p = players[rng:Int(1, 3)]
				local key = if rng:Chance(0.4)
					then "m_" .. p.UserId .. "_" .. rng:Int(1, 3)
					else keys[rng:Int(1, 6)]
				local size = rng:Int(0, 3)
				Big:SetSize(p, key, size, rng:Chance(0.5)) -- by a wish friends fill one thing together
				if rng:Chance(0.1) then
					Big:Shake({ p, players[rng:Int(1, 3)] }, "w_1")
				elseif rng:Chance(0.1) then
					Big:Lend(p, players[rng:Int(1, 3)], 1)
				end
				if rng:Chance(0.05) then
					Big:Play(p, if rng:Chance(0.5) then rng:Int(1, 12) else nil, "round")
				end
				if rng:Chance(0.1) then
					h:Advance(rng:Int(1, 40))
				end
				for _, q in players do
					if Big:Free(q) < 0 then
						error("less than nothing in round " .. round)
					end
				end
			end
			for _, p in players do
				Big:Play(p, nil)
			end
			h:Advance(200)
			expect(lights()).toBe(3)
			for key, size in natural do
				expect(Big:Size(key)).toBe(size)
			end
			expect(t.warnings).toEqual({})
		end)
	end)

	-- The same with the home of the first one who joins: h_1..h_4, eight lights of their own, everybody may fill them.
	local function village(hand: number?): (any, any, any, any)
		local h, Big, natural = world()
		local owner, guest = h:Join(), h:Join()
		local home = { h_1 = 0, h_2 = 1, h_3 = 0, h_4 = 0 }
		local rules = { hand = hand or 3 }
		Big:RegisterPurse("home", function()
			return 8
		end)
		Big:RegisterKind("h", {
			Look = function(key, player)
				return home[key]
					and {
						natural = home[key],
						cap = 3,
						owner = owner.UserId,
						purse = "home",
						may = player == nil or player == owner,
						hand = rules.hand,
					}
			end,
		})
		return h, Big, owner, guest, rules, home, natural
	end

	describe("Big: from one into another", function()
		it(
			"every friend can be every body; what it has not lived for sinks back after twelve seconds",
			function()
				local h, Big = world()
				local p = h:Join()
				local one, two = "m_" .. p.UserId .. "_1", "m_" .. p.UserId .. "_2"
				holds[one], holds[two] = 1, 0
				local told = {}
				h.kernel.Bus:Subscribe("Big.Dizzy", function(_, what)
					table.insert(told, what.key .. " " .. what.left)
				end)
				for _, reason in
					{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff" }
				do
					Big:Grant(p, reason)
				end
				local all = Big:Free(p)
				h:Call(p, "Big.Size", { key = one, size = 1 })
				expect(told).toEqual({}) -- a horse it holds
				h:Advance(1)
				h:Call(p, "Big.Size", { key = one, size = 3 })
				expect(told).toEqual({ one .. " 12" })
				expect(h:Client(p).global.Big.dizzy[one] ~= nil).toBe(true)
				h:Advance(8)
				h:Call(p, "Big.Size", { key = one, size = 2 }) -- another body in between starts no new clock
				h:Advance(3)
				expect(Big:Size(one)).toBe(2)
				h:Advance(2)
				expect(Big:Size(one)).toBe(1)
				expect(Big:Free(p)).toBe(all - 1)
				expect(h:Client(p).global.Big.dizzy).toEqual({})
				-- a memory in time, and it stays
				h:Call(p, "Big.Size", { key = two, size = 1 })
				h:Advance(6)
				holds[two] = 1
				h:Advance(10)
				expect(Big:Size(two)).toBe(1)
				expect(h:Client(p).global.Big.dizzy).toEqual({})
				-- in a round nobody gets dizzy; after a feast that lets her stay she does
				Big:Play(p, 12, "ring")
				h:Advance(1)
				h:Call(p, "Big.Size", { key = one, size = 3 })
				h:Advance(20)
				expect(Big:Size(one)).toBe(3)
				Big:Play(p, nil, "stay")
				expect(Big:Size(one)).toBe(3)
				h:Advance(14)
				expect(Big:Size(one)).toBe(1)
				-- several at once
				Big:Sizes(p, { [one] = 2, [two] = 2 })
				expect(h:Client(p).global.Big.dizzy[one] ~= nil and h:Client(p).global.Big.dizzy[two] ~= nil).toBe(
					true
				)
				h:Advance(14)
				expect(Big:Size(one) + Big:Size(two)).toBe(2)
				expect(Big:Free(p)).toBe(all - 2)
				holds[one], holds[two] = nil, nil
			end
		)

		it(
			"the sky lends lights nobody has to give back: a weather until it ends, two noses for their time",
			function()
				local h, Big = world()
				local p, q = h:Join(), h:Join()
				local mama = "m_" .. p.UserId .. "_1"
				Big:Shine(p, 2, "ufo") -- a word with a u is no friend
				expect(Big:Free(p)).toBe(3)
				expect(h:Client(p).session.Big.loans).toEqual({
					{ key = "ufo", n = 2, back = false, sky = true },
				})
				Big:Shine(p, 2, "ufo") -- twice is once
				Big:Shine(p, 1, "nose", 90)
				expect(Big:Free(p)).toBe(4)
				h:Call(p, "Big.Size", { key = mama, size = 2 })
				h:Advance(1)
				h:Call(p, "Big.Size", { key = "t_4", size = 0 }) -- the hand can still borrow all it may
				expect(Big:Free(p)).toBe(1 + 2 + 1 + 8 - Rules.cost(2))
				h:Advance(1)
				h:Call(p, "Big.Size", { key = "t_4", size = 3 })
				Big:Play(p, 1, "ring") -- none of it in a round
				expect(Big:Free(p)).toBe(1 - 1)
				Big:Play(p, nil)
				h:Advance(1)
				expect(Big:Size(mama)).toBe(2)
				h:Advance(90) -- the noses' light goes: one is over, and it still fits
				expect(Big:Free(p)).toBe(3 - Rules.cost(2))
				Big:Shine(p, 0, "ufo")
				expect(Big:Size(mama)).toBe(1)
				expect(Big:Free(p)).toBe(0)
				-- lent on to a friend, and then the sky takes them back: they come home early, none is left over
				Big:SetSize(p, mama, 0)
				Big:Shine(p, 2, "ufo")
				expect((Big:Lend(p, q, 3))).toBe(true)
				Big:Shine(p, nil, "ufo")
				expect(Big:Free(p)).toBe(1)
				expect(Big:Free(q)).toBe(1)
				Big:Shine(q, 2, "ufo")
				h:Leave(q)
				expect(Big:Free(p)).toBe(1)
			end
		)

		it(
			"a light stays behind at a friend's gatepost until it is fetched; and who has lent me mine",
			function()
				local h, Big = world()
				local p, q = h:Join(), h:Join()
				local mama = "m_" .. p.UserId .. "_1"
				local all = Big:Free(p)
				Big:Leave(p, 1, "u" .. q.UserId)
				Big:Leave(p, 1, "u" .. q.UserId) -- twice is once
				expect(Big:Free(p)).toBe(all - 1)
				expect(Big:Free(q)).toBe(all) -- nobody else has it
				h:Advance(500)
				expect(Big:Free(p)).toBe(all - 1)
				-- it is no loan to him: what she lends him has its own clock
				expect(Big:Givers(q)).toEqual({})
				Big:Shine(p, 2, "ufo")
				expect((Big:Lend(p, q, 1))).toBe(true)
				expect(Big:Givers(q)).toEqual({ p.UserId })
				expect(Big:Givers(p)).toEqual({})
				Big:Play(q, 3, "ring")
				expect(Big:Givers(q)).toBe(nil)
				Big:Play(q, nil)
				h:Advance(Rules.BACK + 1)
				expect(Big:Givers(q)).toEqual({})
				expect(Big:Free(p)).toBe(all + 1)
				-- in a round it does not count
				Big:Play(p, 4, "ring")
				expect(Big:Free(p)).toBe(4)
				Big:Play(p, nil)
				-- her horse needs it: it pops smaller, and never is there less than nothing
				Big:Shine(p, 0, "ufo")
				Big:Leave(p, 0, "u" .. q.UserId)
				expect(Big:Free(p)).toBe(all)
				Big:SetSize(p, mama, 1)
				Big:Leave(p, 1, "u" .. q.UserId)
				expect(Big:Free(p) >= 0).toBe(true)
				expect(Big:Free(p) + Rules.cost(Big:Size(mama))).toBe(all - 1)
				expect(t.warnings).toEqual({})
			end
		)

		it("grants beyond twelve are not lost: they burn at home", function()
			local h, Big = world()
			local p = h:Join()
			local n = 0
			for reason in Rules.GRANTS do
				Big:Grant(p, reason)
				Big:Grant(p, reason) -- once only
				n += Rules.GRANTS[reason]
				expect(Big:Pool(p) + Big:Over(p)).toBe(1 + n)
				expect(Big:Pool(p) <= 12).toBe(true)
			end
			expect({ Big:Pool(p), Big:Over(p) }).toEqual({ 12, 11 })
			expect(Big:Free(p)).toBe(12)
		end)

		it("a hand holds up what the home cannot; after 90 seconds the home pays or it sinks", function()
			local h, Big, owner, guest = village()
			expect(Big:SetSize(owner, "h_1", 2, true)).toBe(true) -- 3 of the 8
			expect(Big:SetSize(owner, "h_3", 2, true)).toBe(true) -- 3 more
			expect(Big:Free(owner, "home")).toBe(2)
			expect(Big:Free(owner)).toBe(1)
			expect(Big:SetSize(owner, "h_4", 2, true)).toBe(true) -- 2 from the home, 1 from her hand
			expect(Big:Free(owner, "home")).toBe(0)
			expect(Big:Free(owner)).toBe(0)
			expect(#h:Client(owner).session.Big.loans).toBe(1)
			h:Advance(91)
			expect(Big:Free(owner)).toBe(1)
			expect(Big:Size("h_4")).toBe(1) -- the home had two, a house wants three
			expect(Big:Free(owner, "home")).toBe(1)
			-- the guest gives as much as somebody wished for, never takes, and takes nothing out of the home
			expect((Big:SetSize(guest, "h_4", 0, true))).toBe(false)
			expect(Big:SetSize(guest, "h_2", 2, true)).toBe(false) -- two are missing, a hand of one
			Big:Grant(guest, "friend")
			expect(Big:SetSize(guest, "h_2", 2, true)).toBe(true)
			expect(Big:Free(guest)).toBe(1)
			expect(Big:Free(owner, "home")).toBe(1)
			Big:SetSize(owner, "h_1", 0, true)
			h:Advance(91)
			expect(Big:Size("h_2")).toBe(2) -- now the home holds it
			expect(Big:Free(guest)).toBe(3)
			expect(Big:Free(owner, "home")).toBe(2)
			expect(t.warnings).toEqual({})
		end)

		it(
			"a wish at the gate opens the hand up to that size only, and shrinking gives hands back first",
			function()
				local _, Big, owner, guest, rules = village(1)
				Big:Grant(guest, "friend")
				expect((Big:SetSize(guest, "h_1", 2, true))).toBe(false)
				expect(Big:SetSize(guest, "h_1", 1, true)).toBe(true)
				expect(Big:Free(guest)).toBe(2)
				expect(Big:GiveBack(guest, "h_1")).toBe(1) -- the wish is met: at once, not after ninety seconds
				expect({ Big:Free(guest), Big:Size("h_1"), Big:Free(owner, "home") }).toEqual({ 3, 1, 7 })
				Big:SetSize(owner, "h_1", 0, true)
				expect(Big:SetSize(guest, "h_1", 1, true)).toBe(true)
				rules.hand = nil
				expect((Big:SetSize(guest, "h_3", 1, true))).toBe(false)
				Big:SetSize(owner, "h_1", 2, true)
				Big:SetSize(owner, "h_1", 1, true)
				expect(Big:Free(guest)).toBe(3)
				expect(Big:Free(owner, "home")).toBe(7)
				expect(t.warnings).toEqual({})
			end
		)

		it("pours from one into another in one step, or nothing has happened", function()
			local h, Big, owner = village()
			local mama = "m_" .. owner.UserId .. "_1"
			local bee = "m_" .. owner.UserId .. "_2"
			for _, land in { "friend", "toon", "jelly", "clay", "plush" } do
				Big:Grant(owner, land)
			end
			Big:SetSize(owner, mama, 2)
			Big:SetSize(owner, bee, 1)
			expect(Big:Free(owner)).toBe(3)
			local told = {}
			h.kernel.Bus:Subscribe("Big.Sized", function(_, what)
				table.insert(told, what.key .. " " .. what.was .. what.size)
			end)
			expect(Big:Pour(owner, mama, bee, 2)).toBe(true) -- as little as is enough
			expect({ Big:Size(mama), Big:Size(bee), Big:Free(owner) }).toEqual({ 1, 2, 3 })
			table.sort(told)
			expect(told).toEqual({ mama .. " 21", bee .. " 12" })
			expect((Big:Pour(owner, mama, bee, 3))).toBe(false)
			expect({ Big:Size(mama), Big:Size(bee), Big:Free(owner) }).toEqual({ 1, 2, 3 })
			expect(#told).toBe(2) -- what was only tried is not told
			expect((Big:Pour(owner, mama, mama, 1))).toBe(false)
			expect((Big:Pour(owner, "nobody", mama, 3))).toBe(false)
			-- out of a thing of the meadow into her: the loan is a loan
			expect(Big:Pour(owner, "t_4", mama, 3, true)).toBe(true)
			expect({ Big:Size("t_4"), Big:Free(owner) }).toEqual({ 2, 1 })
			h:Advance(91)
			expect({ Big:Size("t_4"), Big:Size(mama), Big:Free(owner) }).toEqual({ 3, 2, 1 })
			expect(t.warnings).toEqual({})
		end)

		it("sets many at once: the largest wish first, and says what became of the others", function()
			local _, Big, owner = village()
			Big:SetSize(owner, "h_3", 3, true) -- all eight
			local became = Big:Sizes(owner, { h_1 = 1, h_3 = 0, h_4 = 2, h_2 = 3 })
			-- h_2, a horse by nature, is a hill for seven; one is left: h_4 comes first, and no hand pays for a mood
			expect(became).toEqual({ h_1 = 0, h_2 = 3, h_3 = 0, h_4 = 1 })
			expect({ Big:Free(owner), Big:Free(owner, "home") }).toEqual({ 1, 0 })
		end)

		it("not one light more or fewer in a thousand calls, looked at after each of them", function()
			local h, Big, owner, guest, rules, home, natural = village()
			local third = h:Join()
			local players = { owner, guest, third }
			local rng = Rng.new(24)
			local keys = { "t_1", "t_2", "t_3", "t_4", "h_1", "h_2", "h_3", "h_4" }
			for _, p in players do
				table.insert(keys, "m_" .. p.UserId .. "_1")
				table.insert(keys, "m_" .. p.UserId .. "_2")
				Big:Grant(p, "friend")
			end
			local function all(): number
				local sum = Big:Free(owner, "home")
				for _, p in players do
					sum += Big:Free(p)
					for _, loan in h:Session(p, "Big").loans do
						sum -= if loan.sky then loan.n else 0 -- the sky has its own
					end
				end
				for _, key in keys do
					local by = home[key]
					sum += Big:In(key)
					if by then
						sum -= math.min(Rules.cost(Big:Size(key)), Rules.cost(by))
					end
				end
				return sum
			end
			for _, p in players do -- one of each two sinks back whenever it is larger than a kitten
				holds["m_" .. p.UserId .. "_1"], holds["m_" .. p.UserId .. "_2"] = 0, 3
			end
			local fainted = 0
			h.kernel.Bus:Subscribe("Big.Dizzy", function()
				fainted += 1
			end)
			local before = all()
			local poured = 0
			for round = 1, 1000 do
				local p = players[rng:Int(1, 3)]
				local key, other = keys[rng:Int(1, #keys)], keys[rng:Int(1, #keys)]
				local way = rng:Int(1, 12)
				rules.hand = rng:Int(0, 3)
				if way <= 4 then
					Big:SetSize(p, key, rng:Int(0, 3), rng:Chance(0.5))
				elseif way <= 7 then
					-- mostly into one of her own, or hardly anything would ever be allowed
					if rng:Chance(0.7) then
						other = "m_" .. p.UserId .. "_" .. rng:Int(1, 2)
					end
					poured += if Big:Pour(p, key, other, rng:Int(1, 3), rng:Chance(0.5)) then 1 else 0
				elseif way == 8 then
					Big:Sizes(p, { [key] = rng:Int(0, 3), [other] = rng:Int(0, 3) })
				elseif way == 9 then
					Big:Lend(p, players[rng:Int(1, 3)], 1)
				elseif way == 10 then
					Big:Shine(
						p,
						rng:Int(0, 2),
						if rng:Chance(0.5) then "comet" else "nose",
						if rng:Chance(0.5) then 30 else nil
					)
				elseif way == 11 then
					Big:Leave(p, rng:Int(0, 2), "u7")
				else
					h:Advance(rng:Int(1, 60))
				end
				-- and each thing by itself: what is in it and what is lent from it is what it cost
				for id = 1, 4 do
					local source = "t_" .. id
					local sum = Big:In(source)
					for _, q in players do
						for _, loan in h:Session(q, "Big").loans do
							sum += if loan.key == source then loan.n else 0
						end
					end
					if sum ~= Rules.cost(natural[source]) then
						error("round " .. round .. ": " .. source .. " has " .. sum)
					end
				end
				if all() ~= before then
					error(
						"round "
							.. round
							.. ": "
							.. before
							.. " lights are "
							.. all()
							.. " after way "
							.. way
							.. " "
							.. key
					)
				end
				for _, q in players do
					if Big:Free(q) < 0 or Big:Free(owner, "home") < 0 then
						error("less than nothing in round " .. round)
					end
				end
			end
			expect(poured > 20).toBe(true)
			expect(fainted > 20).toBe(true)
			for _, p in players do
				Big:Shine(p, 0, "comet")
				Big:Shine(p, 0, "nose")
				Big:Leave(p, 0, "u7")
				holds["m_" .. p.UserId .. "_1"], holds["m_" .. p.UserId .. "_2"] = nil, nil
			end
			h:Advance(200)
			for key, size in natural do
				expect(Big:Size(key)).toBe(size)
			end
			expect(t.warnings).toEqual({})
		end)
	end)

	it(
		"what the sky lends comes out of it, and goes up into it again; what she has when she comes is simply there",
		function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local Big = h:System("Big")
			local p = h:Join()
			Big:Shine(p, 2, "comet")
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			local mine, flights = c.kernel:Get("Big"), {}
			local lights = mine:Lights()
			local fly = lights.Fly
			lights.Fly = function(self, how)
				table.insert(flights, { how.count, if how.to == p.UserId then "to her" else "away" })
				return fly(self, how)
			end
			c:Advance(1)
			expect(flights).toEqual({})
			Big:Shine(p, 0, "comet")
			c:Advance(1)
			expect(flights).toEqual({ { 2, "away" } })
			Big:Shine(p, 2, "comet")
			Big:Shine(p, 1, "nose") -- mount shows that one itself, between the two noses
			c:Advance(1.5)
			expect(flights).toEqual({ { 2, "away" }, { 2, "to her" } })
			expect(lights.hands[p.UserId].coming).toBe(0)
			-- a round in which everybody has the same: what she gets for it comes down as well, and goes again with it
			local free = Big:Free(p)
			Big:Play(p, free + 2, "care")
			c:Advance(1.5)
			expect(flights[3]).toEqual({ 2, "to her" })
			Big:Play(p, nil, "stay")
			c:Advance(1.5)
			expect(flights[4]).toEqual({ 2, "away" })
			expect(#flights).toBe(4)
			expect(c:Problems()).toEqual({})
		end
	)

	it("the ladder shows a wish at once and takes a refused one back", function()
		local h = world()
		local p = h:Join()
		local c = t.ClientHarness.new(h, p)
		local Big = c.kernel:Get("Big")
		local seen = {}
		c.kernel:_cue("Big.Sized"):Connect(function(key, size)
			table.insert(seen, key .. " " .. tostring(size))
		end)
		c.world:Run(function()
			Big:Wish("t_2", 0)
			Big:Wish("t_1", 3)
		end)
		c:Advance(0.5)
		expect(seen).toEqual({ "t_2 0", "t_1 3", "t_1 nil" })
		expect(Big:Free()).toBe(2)
		expect(c:Problems()).toEqual({})
	end)
end
