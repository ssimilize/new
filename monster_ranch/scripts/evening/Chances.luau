--[[
	What is only there for a while, or only for her, as the bot plays it: somebody with the hiccups, whoever travels in her fur, the stranger
	in her photo, the lamp too many at home. The bot knows of each only what her phone shows: how it looks, whether it hops, where the leaf is.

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

	return function(add: any)
		hiccups(add)
		stowaway(add)
		photo(add)
		lamp(add)
	end
end
