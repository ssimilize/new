--[[
	A whole visit on the true server with simple players (bots): for the specs of every giant.

		local Evening = require("./Evening")(t)
		Evening.play(giant, count, { leaves = n? }) -> { h, players, granted = { id }, thanked = { [player] = times }, seconds }
			leaves: this many of them go home in the middle of the second wish
			last(see, seconds) -> x, y, z      the last of them does no wish but is here, y studs over the ground (cheats)
			watch(h, players) -> (seconds) -> ()     somebody looks on (tests/Screen): what lets the time pass instead
]]
local SYSTEMS =
	{ "big", "bag", "land", "friends", "mount", "wild", "hold", "story", "home", "nests", "hills", "dusk" }

return function(t: any): any
	local Config, Wishes = t.Shared("Dusk", "Config"), t.Shared("Dusk", "Wishes")
	local Bots = require("./bots")(Wishes)
	local Evening = {}

	function Evening.play(giant: string, count: number, how: any?): any
		local h = t.TestKernel.new({ systems = SYSTEMS })
		local Dusk, Mount, Big = h:System("Dusk"), h:System("Mount"), h:System("Big")
		local Land, Friends = h:System("Land"), h:System("Friends")
		function Big:Pool()
			return 12
		end
		local players, pals, size = {}, {}, {}
		for i = 1, count do
			players[i] = h:Join()
			h:Advance(0.5)
		end
		local was = Friends.Out
		function Friends:Out(player: any)
			return pals[player] or was(Friends, player)
		end
		-- How large somebody is says the bot; that a body becomes so large has its own specs (systems/big).
		local key = {}
		local true_ = Big.Size
		function Big:Size(id: string, player: any?)
			return key[id] or true_(Big, id, player)
		end
		local thanked, granted, wished = {}, {}, {}
		local pass = how and how.watch and how.watch(h, players)
			or function(seconds: number)
				h:Advance(seconds)
			end
		h.kernel.Bus:Subscribe("Dusk.Gone", function(player: any)
			thanked[player] = (thanked[player] or 0) + 1
		end)
		local see = Dusk:Come("toon", nil, giant)
		local folk = Bots.new(see, count, 12)
		for _ = 1, Config.COMES do
			pass(1)
		end
		local seconds, left, step = 0, how and how.leaves or 0, -1
		while Dusk:Now() and seconds < Config.LONG do
			see = Dusk:Now()
			if see.mood == "wish" and see.step ~= step then
				step = see.step
				table.insert(wished, see.wish)
			elseif see.mood == "glad" and (see.share or 0) >= 1 and granted[#granted] ~= wished[#wished] then
				table.insert(granted, wished[#wished])
			end
			if see.step == 2 and see.share > 0.2 and left > 0 then
				for _ = 1, left do
					local n = #players
					h:Leave(players[n])
					players[n], folk[n] = nil, nil
				end
				left = 0
			end
			Bots.step(folk, see, h.kernel.Clock.Unix(), 0.25)
			for i, me in folk do
				local p = players[i]
				pals[p] = me.pals
				key[Mount:Lead(p)] = me.size
				size[p] = me.size
				if how and how.last and i == count then
					local x, y, z = how.last(see, seconds)
					key[Mount:Lead(p)] = 0
					Mount:Put(p, x, Land:Floor(x, z) + y, z, "test")
					continue
				end
				Mount:Put(p, me.x, Land:Floor(me.x, me.z) + me.up, me.z, "test")
			end
			pass(0.25)
			seconds += 0.25
		end
		return {
			h = h,
			players = players,
			granted = granted,
			wished = wished,
			thanked = thanked,
			seconds = seconds,
		}
	end

	-- What has to be true of every giant, whoever comes to see him.
	function Evening.all(giant: string)
		local it, expect = t.it, t.expect
		local gifts = Config.ById[giant].gifts
		for _, count in { 1, 2, 20 } do
			it("is made happy by " .. count .. " on the true server, and thanks everybody once", function()
				local one = Evening.play(giant, count)
				print(
					string.format(
						"%s on the server, %d players: %s of %s in %d s",
						giant,
						count,
						table.concat(one.granted, " "),
						table.concat(one.wished, " "),
						one.seconds
					)
				)
				expect(#one.granted >= (if count == 1 then 2 else 3)).toBe(true)
				expect(one.seconds < Config.LONG).toBe(true)
				local Bag = one.h:System("Bag")
				for i, player in one.players do
					if one.thanked[player] ~= 1 then
						print("not thanked once: player", i, one.thanked[player])
					end
					expect(one.thanked[player]).toBe(1)
					expect(Bag:Count(player, "thing", gifts[1])).toBe(1)
				end
			end)
		end
		it("goes on when somebody leaves in the middle, and thanks her for what she did", function()
			local one = Evening.play(giant, 3, { leaves = 1 })
			local n = 0
			for _, times in one.thanked do
				expect(times).toBe(1)
				n += 1
			end
			expect(n).toBe(3)
			expect(#one.granted >= 2).toBe(true)
		end)
	end

	return Evening
end
