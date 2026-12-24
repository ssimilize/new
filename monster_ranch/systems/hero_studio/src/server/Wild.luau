--[[
	Wild: where pieces come from in the open world. The table is content/Wardrobe; here is only who says that something happened.

	Hears     Story.Heart (a piece of a land's patch), Hills.Over, Dreams.Began and Woke, Friends.Joined, Clouds.Made and Thanked. The wonders of the
	          week are not built yet: whoever builds them calls HeroStudio:Earn(player, "wonder/toon")
	Buy       a tailor's piece: one stands in his land, it is one of those he shows, and the bag has the stuff; or one of the six
	          the shop shows, for stars. All tailors together sew one a day for her, the shop sells her one a week, up to three wait (Rules.hands)
	What the saves of the others remember (patch, friends) is looked through when somebody comes: a piece that was given a place
	later, or was lost on the way, is there the next time she plays.
	The laziest cheats: buying what is not shown, from another land, without paying: refused. A dream one leaves at once: only
	floors that are done count.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Wardrobe = require(ReplicatedStorage.Content.Wardrobe)
local shared = ReplicatedStorage.Systems.HeroStudio
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

return function(ctx: any, Server: any): any
	local Wild = {}
	local dreams: { [any]: string } = {} -- where she dreams

	function Wild.earn(player: any, id: string): boolean
		local from, save = Wardrobe.ById[id], ctx:Section(player)
		local path = from and save and Rules.from(save, id)
		return path ~= nil and path ~= false and Server:Give(player, path, from.kind)
	end

	-- A patch is sewn once: all it holds comes with it.
	local function sewn(player: any, id: string)
		for _ = 1, #(Rows.From[id] or {}) do
			Wild.earn(player, id)
		end
	end

	function Wild.buy(player: any, path: string): any
		local Bag, Mount = ctx:GetSystem("Bag"), ctx:GetSystem("Mount")
		local way = Rows.ById[path].way
		local from = way.from and Wardrobe.ById[way.from]
		if Server:Has(player, path) then
			return { left = 0 }
		elseif not from or not way.n then
			ctx:Fail("This one cannot be bought. Somebody out there has it.")
		elseif not table.find(Rules.offer(ctx:Section(player), from.id, Calendar.day(ctx:Now())), path) then
			ctx:Fail("Another one comes first.")
		end
		local own, now = ctx:Section(player), ctx:Now()
		local kind, id = "star", "all"
		if from.kind == "tailor" then
			kind, id = "stuff", Lands.ById[from.land].stuff
			local at = Mount and Mount:Where(player)
			if not at or at.land ~= from.land then
				ctx:Fail("The tailor sews it in his land.")
			end
		end
		if Rules.hands(own, from.id, now) < 1 then
			ctx:Fail(
				if from.kind == "tailor"
					then "One a day. Tomorrow again!"
					else "One a week. The next on Saturday!"
			)
		end
		if not Bag:Take(player, kind, id, way.n, from.kind) then
			ctx:Fail(if kind == "star" then "You need more stars." else "He needs more of it.")
		end
		ctx:Dirty(player, "hands", Rules.sewn(own, from.id, now))
		Server:Give(player, path, from.kind)
		return { left = Bag:Count(player, kind, id) }
	end

	function Wild.unpack()
		ctx:Fail("There is no parcel.")
	end

	-- At every join, and once more when she has met Gulp.
	function Wild.come(player: any, own: any)
		if own.since == 0 then
			own.since = ctx:Now()
			ctx:Dirty(player, "since")
		end
		if not own.looks[1] and not own.first then
			own.looks[1] = Look.code(Look.born(player.UserId))
			ctx:Dirty(player, "looks")
		end
		local Story, Friends = ctx:GetSystem("Story"), ctx:GetSystem("Friends")
		local Clouds = ctx:HasSystem("Clouds") and ctx:GetSystem("Clouds")
		local made = Clouds and Clouds.Made and Clouds:Made(player) or {}
		local lines = {}
		for _, id in if Friends then Friends:List(player) else {} do
			lines[Friends:Get(player, id).line] = true
		end
		for _, from in Wardrobe.List do
			local been = from.kind == "friend" and lines[from.line]
				or from.kind == "sewn" and Story and Story:Sewn(player, from.land, from.key)
				or from.kind == "sky" and from.key and made[from.key]
			if been and from.kind == "sewn" then
				sewn(player, from.id)
			elseif been then
				Wild.earn(player, from.id)
			end
		end
	end

	function Wild.leave(player: any)
		dreams[player] = nil
	end

	local function on(topic: string, fn: (any, any) -> ())
		ctx.Bus:Subscribe(topic, function(player: any, what: any)
			if player and ctx:Section(player) then
				fn(player, what)
			end
		end)
	end
	on("Story.Heart", function(player, what)
		sewn(player, "sewn/" .. what.land .. "/" .. what.piece)
	end)
	on("Hills.Over", function(player, what)
		Wild.earn(player, "hill/" .. what.key)
	end)
	on("Friends.Joined", function(player, what)
		Wild.earn(player, "friend/" .. what.line)
	end)
	-- Every time, not only the first: whoever made a weather before its scarf was sewn gets it with the next one.
	if ctx:HasSystem("Clouds") then
		on("Clouds.Made", function(player, what)
			Wild.earn(player, "sky/" .. what.coat)
		end)
		on("Clouds.Thanked", function(player, what)
			for _, from in Wardrobe.List do
				if from.kind == "sky" and from.n and what.n >= from.n then
					Wild.earn(player, from.id)
				end
			end
		end)
	end
	-- Every time as well: whoever won at a fire before has it with the next one.
	if ctx:HasSystem("Folk") then
		on("Folk.Camp", function(player)
			Wild.earn(player, "camp")
		end)
	end
	on("Dreams.Began", function(player, what)
		dreams[player] = what.place
	end)
	on("Dreams.Woke", function(player, what)
		local place = dreams[player]
		dreams[player] = nil
		for _ = 1, if place then what.floors // Wardrobe.EVERY else 0 do
			Wild.earn(player, "dream/" .. place)
		end
	end)
	return Wild
end
