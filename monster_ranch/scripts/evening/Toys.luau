--[[
	The toys of a land as the bot plays them: what one feels is on the own phone there (Mount:Lend), so the bot goes the same ways in the
	same time and asks the server for the same things.

		local toys = Toys(bot, t)
		toys(here, add)        add(kind, id, x, z, run) of Free, for everything that stands in this land
]]

return function(bot, t)
	-- Along a line through the air: rise and fall are the phone's affair, the way over the ground is not.
	local function flies(x: number, z: number, seconds: number, high: (number) -> number)
		local from = bot:At()
		local steps = math.max(1, math.ceil(seconds / 0.2))
		for n = 1, steps do
			local k = n / steps
			local nx, nz = from.x + (x - from.x) * k, from.z + (z - from.z) * k
			bot:Try("Mount.Walk", {
				x = nx,
				y = bot:Sys("Land"):Height(nx, nz) + high(k),
				z = nz,
				r = math.atan2(x - from.x, z - from.z),
			})
			bot:Wait(seconds / steps)
		end
	end

	local function toon(add: any)
		local C = t.Shared("Toon", "Config")

		-- Thirteen leaves, one jump each, a look round from the cloud, and down again.
		local S = C.STALK
		add("the beanstalk", "stalk", S.x, S.z, function()
			bot:Be(1)
			bot:Walk(S.x, S.z, 10)
			local leaves = #S.notes
			for n = 1, leaves do
				bot:Try("Mount.Walk", { x = S.x, y = S.top * n / leaves, z = S.z, r = n % 6 })
				bot:Wait(1.6)
			end
			local got = bot:Ask("Toon.Top", {})
			bot:Need(
				type(got) == "table" and got.ok,
				"toon",
				"she stands on the cloud over the beanstalk, and Toon.Top says no"
			)
			bot:Wait(8)
			flies(S.x + 150, S.z + 40, 9, function(k)
				return (1 - k) * S.top
			end)
		end)

		-- In a basket round half of the land.
		local P = C.POST
		add("a balloon", "float", P.x, P.z, function()
			bot:Be(1)
			local got
			for _, basket in P.baskets do
				bot:Walk(P.x + basket[1], P.z + basket[2], 6)
				got = bot:Ask("Toon.Float", { on = true })
				if type(got) == "table" and got.ok then
					break
				end
			end
			bot:Need(type(got) == "table" and got.ok, "toon", "no basket lets her in")
			for n = 1, 4 do
				local to = P.way[n]
				flies(to[1], to[2], bot:Far(to[1], to[2]) / P.wind, function()
					return P.high[2]
				end)
			end
			bot:Ask("Toon.Float", { on = false })
			bot:Wait(4)
		end)

		-- As a kitten one flies furthest.
		local Gun = C.CANNON
		add("the cannon", "shot", Gun.x, Gun.z, function()
			bot:Be(0)
			bot:Walk(Gun.x, Gun.z, 12)
			local got = bot:Ask("Toon.Cannon", { shot = false })
			bot:Need(type(got) == "table" and got.ok, "toon", "the cannon does not let her in")
			bot:Wait(2.5)
			got = bot:Ask("Toon.Cannon", { shot = true })
			bot:Need(type(got) == "table" and got.ok, "toon", "she is in the cannon, and it does not go off")
			local shot = Gun.shots[1]
			flies(
				Gun.x + math.sin(Gun.turn) * shot.far,
				Gun.z + math.cos(Gun.turn) * shot.far,
				shot.seconds,
				function(k)
					return 4 * k * (1 - k) * shot.high
				end
			)
			bot:Wait(3)
		end)

		local G = C.GONG
		add("the gong", "gong", G.x, G.z, function()
			bot:Be(1)
			bot:Walk(G.x, G.z, G.reach - 4)
			bot:Ask("Toon.Gong", {})
			bot:Wait(3)
		end)
	end

	local LANDS: { [string]: (any) -> () } = { toon = toon }

	return function(here: string, add: any)
		if LANDS[here] then
			LANDS[here](add)
		end
		-- In every land: the fire of today with somebody at it, and a bath in which she becomes something else.
		local Folk = bot.h:System("Folk")
		local fire = Folk and Folk:Camp(here)
		if fire then
			add("a camp", "camp_" .. here, fire.x, fire.z, function()
				bot:Walk(fire.x, fire.z, 9)
				bot:Ask("Folk.Greet", { who = "camp_" .. here })
				bot:Fight()
			end, "fight")
		end
		local at = bot:At()
		local best, least = nil, math.huge
		for _, one in bot:Sys("Land"):Spots(here, "bath") do
			local far = (one.x - at.x) ^ 2 + (one.z - at.z) ^ 2
			if far < least then
				best, least = one, far
			end
		end
		if best then
			add("a bath", "bath " .. best.id, best.x, best.z, function()
				bot:Be(1)
				bot:Walk(best.x, best.z, 2)
				bot:Wait(6) -- she splashes about
			end)
		end
	end
end
