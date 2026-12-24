--[[
	Jelly, server: says with the clients what one stands on in the lagoon, and how much of it Medusa holds in her lungs (Land:RegisterTide).
	What happens there by itself follows from the clock. Three things are its own:
	  the tune somebody has played on the piano, for the frog to hum: for all, until the next one (global.Jelly.tune)
	  the way Under the Bell and out again, and what lies in the bubble up there, once a day
	  whoever has the hiccups, in every land: way 7 (Hiccups)

	Save      day = the last day she has been in the bubble (Calendar.day); toe = the last day she made the toe in the sock laugh;
	          look = the last day she has looked from between the feathers
	          sugar = the last day she built the ants their castle; toes = which of the five, a bit each: all five are a foot, 50 stars, and it begins again
	Session   nothing; who is down there and since when is only known here
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Jelly
local Bell = require(Shared.Bell)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Clock = require(Shared.Clock)
local Piano = require(Shared.Piano)
local Lift = require(Shared.Lift)
local Place = require(Shared.Place)
local Sugar = require(Shared.Sugar)
local Toe = require(Shared.Toe)

local Hic = require(Shared.Hic)
local Hiccups = require(script.Hiccups)

local HEARS = 60 -- studs from his middle: whoever plays is inside the jar
local MOUTH = 40 -- she may be so far from the middle of the mouth, by the time we hear of it
local LATE = 1.5 -- beats
local BEACH = { x = Place.X + 30, z = Place.Z - 345, up = 40 } -- sneezed out: she comes down on the sugar

local Jelly = {
	Name = "Jelly",
	Dependencies = { "Bag", "Big", "Land", "Mount" },
	OptionalDependencies = { "Friends", "Wild" },
	Profile = {
		Version = 1,
		Default = function()
			return { day = 0, toe = 0, toes = 0, sugar = 0, look = 0 }
		end,
	},
}

local ctx: any

function Jelly.Init(context)
	ctx = context
	local Bag, Big = ctx:GetSystem("Bag"), ctx:GetSystem("Big")
	local Land, Mount = ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	local down: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any -- [player] = since

	Land:RegisterTop("jelly_bell", Place.face)
	Land:RegisterTop("jelly_bridge", Place.deck)
	Land:RegisterTide("lagoon", Clock.breath)

	ctx:Global().tune = Piano.FIRST
	ctx.Net:Handle("Tune", function(player, args)
		if not Mount:Near(player, Place.FROG.x, Place.FROG.z, HEARS) then
			ctx:Fail("He cannot hear you from here.")
		elseif not Piano.valid(args.notes) then
			ctx:Fail("He did not catch that.")
		end
		ctx:Global().tune = args.notes
		ctx:DirtyGlobal("tune")
		return {}
	end)

	ctx.Net:Handle("Toe", function(player)
		local lead = Mount:Lead(player)
		if not lead or Big:Size(lead) > 0 or not Mount:Near(player, Place.HIPPO.x, Place.HIPPO.z, HEARS) then
			ctx:Fail("Not now.")
		end
		local save, today, stars = ctx:Section(player), Calendar.day(ctx:Now()), 0
		if save.toe ~= today then
			save.toe = today
			save.toes = Toe.seen(save.toes, Toe.today(today))
			stars = Toe.STARS
			if Toe.whole(save.toes) then
				save.toes = 0
				stars += Toe.FOOT
			end
			ctx:Dirty(player, "toe")
			ctx:Dirty(player, "toes")
			Bag:Add(player, "star", "all", stars, "toe")
		end
		return { stars = stars, toes = save.toes }
	end)

	ctx.Net:Handle("Sugar", function(player)
		local lead = Mount:Lead(player)
		if
			not lead
			or Big:Size(lead) > 0
			or not Mount:Near(player, Place.X + Sugar.X, Place.Z + Sugar.Z, HEARS)
		then
			ctx:Fail("Not now.")
		end
		local save, today, stars = ctx:Section(player), Calendar.day(ctx:Now()), 0
		if save.sugar ~= today then
			save.sugar = today
			ctx:Dirty(player, "sugar")
			stars = Bag:Add(player, "star", "all", Sugar.STARS, "sugar")
		end
		return { stars = stars }
	end)

	ctx.Net:Handle("Look", function(player)
		local at, spot = Mount:Where(player), Place.AXOLOTL
		if
			not at
			or not Mount:Near(player, spot.x, spot.z, HEARS)
			or at.y < Land:Height(spot.x, spot.z) + Lift.HIGH
		then
			ctx:Fail("Not now.")
		end
		local save, today, stars = ctx:Section(player), Calendar.day(ctx:Now()), 0
		if save.look ~= today then
			save.look = today
			ctx:Dirty(player, "look")
			stars = Bag:Add(player, "star", "all", Lift.STARS, "look")
		end
		return { stars = stars }
	end)

	-- Is she in the hall? Somebody else may have taken her out of it.
	local function inside(player: any): any
		local at = Mount:Where(player)
		if not down[player] or not at or at.y > Bell.Y + Bell.HIGH then
			down[player] = nil
			ctx:Fail("Not now.")
		end
		return at
	end
	local function sneeze(player: any)
		down[player] = nil
		Mount:Put(player, BEACH.x, Land:Height(BEACH.x, BEACH.z) + BEACH.up, BEACH.z, "sneeze", math.pi)
	end

	ctx.Net:Handle("Swallow", function(player)
		local beat = ctx:Exact() * 2
		local at, lead = Mount:Where(player), Mount:Lead(player)
		if
			not at
			or not lead
			or at.y < Bell.Y + Bell.HIGH
			or not Mount:Near(player, Place.MOUTH.x, Place.MOUTH.z, MOUTH)
			or not (Clock.open(beat) or Clock.open(beat - LATE))
			or Big:Size(lead) > Bell.LARGEST
		then
			ctx:Fail("Her mouth is shut.")
		end
		down[player] = ctx:Exact()
		Mount:Put(player, Place.X, Bell.Y + Bell.IN, Place.Z, "bell")
		return {}
	end)
	ctx.Net:Handle("Out", function(player)
		inside(player)
		sneeze(player)
		return {}
	end)
	ctx.Net:Handle("Bubble", function(player)
		local at = inside(player)
		local top = Bell.BUBBLE
		if
			ctx:Exact() - down[player] < Bell.SOONEST
			or at.y < Bell.Y + top.y - 30
			or not Mount:Near(player, Place.X, Place.Z, 40)
		then
			ctx:Fail("Not now.")
		end
		local save, today, stars = ctx:Section(player), Calendar.day(ctx:Now()), 0
		if save.day ~= today then
			save.day = today
			ctx:Dirty(player, "day")
			stars = Bag:Add(player, "star", "all", Bell.STARS, "bell")
		end
		ctx.Bus:Publish("Bubble", player, { stars = stars })
		sneeze(player)
		return { stars = stars }
	end)
end

-- Way 7. Wild is optional and may begin after me: only now is it certain whether it is here.
function Jelly.Start()
	local Big, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	local Wild, Friends = ctx:GetSystem("Wild"), ctx:GetSystem("Friends")
	if Wild and Friends then
		local hiccups = Hiccups.new({ ctx = ctx, Wild = Wild, Big = Big, Mount = Mount, Friends = Friends })
		Wild:RegisterWay(Hic.WAY, function()
			hiccups:Look()
		end)
		ctx.Bus:Subscribe("Big.Sized", function(player, sized)
			if player then
				hiccups:Grew(player, sized.key, sized.was, sized.size)
			end
		end)
		ctx:Every(0.2, function()
			hiccups:Step(ctx:Exact(), 0.2)
		end)
		Jelly._hiccups = hiccups -- for specs
	end
end

return Jelly
