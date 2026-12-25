--[[
	What is only there for a while, or only for her, as the bot plays it: somebody with the hiccups, whoever travels in her fur, the stranger
	in her photo, the lamp too many at home, a shadow, somebody on her back, the row through her yard. The bot knows of each only what her phone shows: how it looks, whether it hops, where the leaf is.

		local chances = Chances(bot, t)
		chances(add)        add(kind, id, x, z, run) of Free, for everything that waits for her now
]]

return function(bot, t)
	local function save(system: string): any
		return if bot.h:System(system) then bot.h:Section(bot.player, system) else nil
	end
	-- Whoever comes out of it lies in her hands a moment later.
	local function hug()
		if bot:Wait(6, function()
			return type(bot:Client("session.Hold.now")) == "table"
		end) then
			bot:Hold()
		end
	end

	-- As a kitten behind its back, still, until it has got used to nobody being there; and right after the next hop she is a house.
	local function hiccups(add: any)
		local Jelly, Wild = bot.h:System("Jelly"), bot:Sys("Wild")
		if not Jelly then
			return
		end
		local at, Hic = bot:At(), t.Shared("Jelly", "Hic")
		for _, one in Wild:Near(at.x, at.z, 900) do
			if one.way == Hic.WAY then
				add("the hiccups", "hiccups", one.x, one.z, function()
					local key = one.key
					for _ = 1, 5 do
						local now = Wild:Get(key)
						if not now then
							break
						end
						bot:Be(0)
						bot:Walk(now.x + 12 * math.sin(now.r), now.z + 12 * math.cos(now.r), 2)
						local began = bot:Now()
						bot:Wait(16, function()
							local here = bot:At()
							now = Wild:Get(key)
							return not now
								or not Hic.behind(here.x - now.x, here.z - now.z, now.r) -- it has turned to her: round it again
								or bot:Now() - began > Hic.CREEP + 1 and now.act == "boing"
						end)
						if now and now.act == "boing" then
							bot:Wait(1.3)
							bot:Be(2)
							bot:Wait(1.5)
						end
					end
					bot:Need(not Wild:Get(key), "jelly", "five times behind it, and it still has the hiccups")
					hug()
				end)
				return
			end
		end
	end

	-- The leaf runs from her tail to her ears and back. In the water, one size smaller whenever it sits on her head: three times.
	local function stowaway(add: any)
		local mine = save("Stowaway")
		if not mine or not mine.line then
			return
		end
		local Rules, Land, at = t.Shared("Stowaway", "Rules"), bot:Sys("Land"), bot:At()
		local x, z = Rules.water(at.x, at.z, function(px, pz)
			return Land:Floor(px, pz)
		end)
		if not x then
			return
		end
		local function row(): any
			local now = bot:Client("session.Stowaway.row")
			return if type(now) == "table" then now else nil
		end
		add("who travels in her fur", "stowaway", x, z, function()
			bot:Walk(x, z, 4)
			bot:Be(3, true)
			bot:Wait(6, function()
				return row() ~= nil
			end)
			bot:Need(row(), "stowaway", "she stands as a hill, and no leaf runs over her back")
			for _ = 1, 14 do
				local now = row()
				if not now then
					break
				elseif bot:Size() ~= now.level then
					bot:Be(now.level, now.level == 3)
					bot:Wait(0.5)
				end
				bot:Wait(12, function()
					now = row()
					return not now or Rules.dry(Rules.at(now, bot:Unix()))
				end)
				if now then
					bot:Be(now.level - 1)
					bot:Wait(0.8)
				end
			end
			bot:Need(
				row() == nil,
				"stowaway",
				"fourteen times she has sunk under it, and it still sits there"
			)
			hug()
		end)
	end

	-- Somebody stands in her picture who was not there. The same picture once more, and it stands beside her.
	local function photo(add: any)
		local mine = save("Odd")
		if not mine then
			return
		end
		local first, comes, at = mine.photo, bot:Client("session.Odd.photo"), bot:At()
		if first then
			at = first
		elseif type(comes) ~= "table" or not comes.comes then
			return
		end
		add("a photo", "photo", at.x, at.z, function()
			if not mine.photo then
				bot:Ask("Odd.Snap")
				bot:Wait(4) -- she looks at it, and there is somebody
			end
			for _ = 1, 4 do
				local old = mine.photo
				if not old then
					break
				end
				bot:Be(old.size, old.size == 3)
				bot:Walk(old.x, old.z, 3)
				bot:Ask("Odd.Snap")
				bot:Wait(3)
			end
			bot:Need(not mine.photo, "odd", "four times the same picture, and nobody stands beside her")
			hug()
		end)
	end

	-- As a house in the middle of her yard: everything hops, and one lamp holds on to the ground.
	local function lamp(add: any)
		local mine, site = save("Odd"), if bot.h:System("Home") then bot:Site() else nil
		if not mine or not mine.lamp or not site then
			return
		end
		add("a lamp too many", "extraLamp", site.x, site.z, function()
			local Home = bot:Sys("Home")
			local more = mine.lamp
			bot:Be(1)
			bot:Walk(site.x, site.z, 8)
			bot:Be(2)
			bot:Wait(1)
			local x, z = Home:Spot(bot.player, more.x, more.z)
			bot:Walk(x, z, 6)
			bot:Ask("Odd.Tap")
			hug()
		end)
	end

	-- A long shadow, and nobody who throws it: at its feet, as large as it is, until the two are one. Three times, each time elsewhere.
	local function shadow(add: any)
		local shades = bot:Client("global.Odd.shades")
		local at, key, least = bot:At(), nil, 260
		for id, one in if type(shades) == "table" then shades else {} do
			local far = if type(one) == "table" then bot:Far(one.x, one.z) else math.huge
			if far < least then
				key, least = id, far
			end
		end
		if not key then
			return
		end
		at = shades[key]
		add("a shadow without anybody", "shadow", at.x, at.z, function()
			for _ = 1, 8 do
				local now = bot:Client("global.Odd.shades." .. key)
				if type(now) ~= "table" then
					break
				end
				local step = now.step
				bot:Be(now.size, now.size == 3)
				bot:Walk(now.x, now.z, 2)
				bot:Wait(8, function()
					local later = bot:Client("global.Odd.shades." .. key)
					return type(later) ~= "table" or later.step ~= step or math.abs(later.x - now.x) > 1
				end)
			end
			bot:Need(
				type(bot:Client("global.Odd.shades." .. key)) ~= "table",
				"odd",
				"eight times at the feet of the shadow in its size, and it still lies there"
			)
			hug()
		end)
	end

	-- Somebody sits on her back: she sees it in the water, and falls out from under it.
	local function back(add: any)
		local mine = bot:Client("session.Odd.back")
		if type(mine) ~= "table" then
			return
		end
		local Rules, Land, at = t.Shared("Odd", "Rules"), bot:Sys("Land"), bot:At()
		local x, z = Rules.water(at.x, at.z, function(px, pz)
			return Land:Floor(px, pz)
		end)
		if not x then
			return
		end
		add("somebody on her back", "back", x, z, function()
			bot:Walk(x, z, 6)
			bot:Be(2)
			bot:Wait(3) -- there it is, behind her ears
			for _ = 1, 4 do
				bot:Be(2)
				bot:Be(0)
				if
					bot:Wait(5, function()
						return type(bot:Client("session.Odd.back")) ~= "table"
					end)
				then
					break
				end
			end
			bot:Need(
				type(bot:Client("session.Odd.back")) ~= "table",
				"odd",
				"four times small at once, and it still sits on her back"
			)
			hug()
		end)
	end

	-- One touch, and everything falls: only a row that goes through the whole yard, and once an evening.
	local function row(add: any)
		local site, Chain = if bot.h:System("Home") then bot:Site() else nil, bot.h:System("Chain")
		if not site or not Chain then
			return
		end
		local Row, pieces = t.Shared("Chain", "Chain"), bot:Sys("Home"):Pieces(bot.player)
		for slot in pieces do
			if Row.sum(pieces, Row.run(pieces, slot)).laugh > 0 then
				add("the row at home", "row", site.x, site.z, function()
					bot:Walk(site.x, site.z, 20)
					bot:Ask("Chain.Tickle", { site = bot:Sys("Home"):Site(bot.player).id, slot = slot })
					bot:Wait(6)
				end)
				return
			end
		end
	end

	return function(add: any)
		shadow(add)
		back(add)
		row(add)
		hiccups(add)
		stowaway(add)
		photo(add)
		lamp(add)
	end
end
