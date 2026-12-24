--[[
	Jelly, server: says with the clients what one stands on in the lagoon, and how much of it Medusa holds in her lungs (Land:RegisterTide).
	What happens there by itself follows from the clock. Two things are its own:
	  the tune somebody has played on the piano, for the frog to hum: for all, until the next one (global.Jelly.tune)
	  the way Under the Bell and out again, and what lies in the bubble up there, once a day

	Save      day = the last day she has been in the bubble (Calendar.day)
	Session   nothing; who is down there and since when is only known here
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Jelly
local Bell = require(Shared.Bell)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Clock = require(Shared.Clock)
local Piano = require(Shared.Piano)
local Place = require(Shared.Place)

local HEARS = 60 -- studs from his middle: whoever plays is inside the jar
local MOUTH = 40 -- she may be so far from the middle of the mouth, by the time we hear of it
local LATE = 1.5 -- beats
local BEACH = { x = Place.X + 30, z = Place.Z - 345, up = 40 } -- sneezed out: she comes down on the sugar

local Jelly = {
	Name = "Jelly",
	Dependencies = { "Bag", "Big", "Land", "Mount" },
	Profile = {
		Version = 1,
		Default = function()
			return { day = 0 }
		end,
	},
}

function Jelly.Init(ctx)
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

return Jelly
