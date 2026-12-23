--!strict
--[[
	Weather: which worlds have a storm now and which coat it carries. It comes from the clock of the servers alone,
	so it is the same everywhere and nobody changes the server to look for it.

		Weather.at(5, now)           coat over world 5, or nil
		Weather.over(5, now, who)    the same for one player: closed worlds, the first storm, Storm Season
		Weather.forecast(now, 3)     this slot and the next three
]]

local replicated = game:GetService("ReplicatedStorage")
local Coats = require(replicated.Content.Coats)
local Worlds = require(replicated.Content.Worlds)
local Rng = require(replicated.Packages.Rng)
local Config = require(script.Parent.Config)

export type Sky = { [number]: string } -- place -> coat
export type Slot = { from: number, to: number, sky: Sky }
export type Who = {
	open: number, -- highest open place
	hatched: number, -- eggs so far
	coats: number, -- coats on all pets
	storm: boolean?, -- this climb ended under Storm Season
}

local Weather = {}

local LAST = "prism"
local DAY = 86400
local usual: { string } = {}
for _, coat in Coats.List do
	if coat.id ~= LAST then
		table.insert(usual, coat.id)
	end
end

local function skyOf(slot: number): Sky
	local rounds = math.ceil(#Worlds.List / Config.STORMS)
	local order: { number } = {}
	for place = 1, #Worlds.List do
		order[place] = place
	end
	Rng.new(Rng.seed("weather", slot // rounds)):Shuffle(order)

	local prism = slot * Config.SLOT % DAY >= DAY - Config.PRISM_SECONDS
	local sky: Sky = {}
	local first = slot % rounds * Config.STORMS
	for index = first + 1, math.min(first + Config.STORMS, #order) do
		local place = order[index]
		sky[place] = if prism then LAST else Rng.new(Rng.seed("coat", slot, place)):Pick(usual)
	end
	return table.freeze(sky)
end

local known: { [number]: Sky } = {} -- the slot a client asks for sixty times a second
local newest = -1

-- All storms of this moment.
function Weather.sky(now: number): Sky
	local slot = now // Config.SLOT
	local sky = known[slot]
	if not sky then
		if slot > newest then -- keeps a few, forgets the rest
			newest = slot
			table.clear(known)
		end
		sky = skyOf(slot)
		known[slot] = sky
	end
	return sky
end

function Weather.at(place: number, now: number): string?
	return Weather.sky(now)[place]
end

-- Unix second of the next change.
function Weather.changesAt(now: number): number
	return (now // Config.SLOT + 1) * Config.SLOT
end

function Weather.forecast(now: number, slots: number): { Slot }
	local list = {}
	for index = 0, slots do
		local from = (now // Config.SLOT + index) * Config.SLOT
		table.insert(list, { from = from, to = from + Config.SLOT, sky = skyOf(from // Config.SLOT) })
	end
	return list
end

-- The weather one player finds over a nest.
function Weather.over(place: number, now: number, who: Who): string?
	if who.storm then
		return Weather.at(place, now) or Config.FIRST_COAT
	elseif who.open < Config.WEATHER_FROM then
		return nil
	end
	local coat = Weather.at(place, now)
	if not coat and who.coats == 0 and who.hatched + 1 >= Config.FIRST_COAT_EGG then
		return Config.FIRST_COAT -- the first storm waits for you
	end
	return coat
end

return Weather
