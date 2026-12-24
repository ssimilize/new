--[[
	Firsts: first times nobody else has an eye for (content/Memories): what one does by simply being out there. Four times a second it
	looks where everybody is; the rest it hears. What a body does belongs to the lead, what they see together to the whole team.

		Firsts.start({ ctx, Friends, Big, Land, Mount })
	Notices  bridge jump swim view grass bath land rain night pour borrow
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)

local Firsts = {}

local BEAT = 0.25
local DEEP = 1 -- studs of water: less is a puddle
local AIR = 1.2 -- studs over the ground: it flies
local GAP, OVER = 3, 8 -- studs: so deep and so wide is a gap
local LONG = { bridge = 0.75, swim = 0.75, view = 3, grass = 1.5, rain = 3, night = 5 } -- seconds it must last
local NIGHT = { 21, 5 }

function Firsts.start(env: any)
	local ctx, Friends, Big, Land, Mount = env.ctx, env.Friends, env.Big, env.Land, env.Mount
	local Ground = require(ReplicatedStorage.Systems.Land.Ground) :: any
	local seen: { [any]: any } = {} -- [player] = { x, y, z, home = the last ground, low, since = { [kind] = seconds } }

	local function lead(player: any, kind: string)
		Friends:Remember(player, kind, Friends:Lead(player))
	end

	local function look(player: any, night: boolean)
		local at = Mount:Where(player)
		if not at or not at.y or Mount:Busy(player) then -- without a height nobody swims or leaps
			seen[player] = nil
			return
		end
		local was = seen[player]
		if not was or (at.x - was.x) ^ 2 + (at.z - was.z) ^ 2 > 60 ^ 2 then
			seen[player] = { x = at.x, y = at.y, z = at.z, since = {} } -- new here, or put somewhere else
			return
		end
		local since = was.since
		-- true once it has been so for long enough
		local function lasts(kind: string, on: boolean): boolean
			since[kind] = if on then (since[kind] or 0) + BEAT else nil
			return on and since[kind] >= LONG[kind]
		end
		local size = Big:Size(Friends:Key(player, Friends:Lead(player)))
		local studs = Rules.SIZES[size + 1].studs
		local floor, water = Ground.Floor(at.x, at.z), Land:Water(at.x, at.z)
		local deep = water - floor
		local level = math.abs(at.y - was.y) < 0.6
		local moves = (at.x - was.x) ^ 2 + (at.z - was.z) ^ 2 > 0.5
		if lasts("bridge", deep > DEEP and level and moves and at.y > water + 0.8) then
			Friends:Remember(player, "bridge")
		end
		if lasts("swim", deep > math.max(DEEP, 0.35 * studs) and at.y < water + 0.5) then
			lead(player, "swim")
		end
		if lasts("view", size == 3) then
			lead(player, "view")
		end
		if lasts("grass", size == 0 and moves and Ground.Field(at.x, at.z) > 0.1) then
			lead(player, "grass")
		end
		if lasts("rain", Land:WeatherAt(at.x, at.z) ~= "clear") then
			Friends:Remember(player, "rain")
		end
		if lasts("night", night) then
			Friends:Remember(player, "night")
		end
		-- A leap: off the ground, over something deep, and on firm ground again.
		if at.y > Ground.Height(at.x, at.z, at.y) + AIR then
			was.low = math.min(was.low or math.huge, floor)
		else
			local home = was.home
			if
				home
				and was.low
				and math.min(home.y, at.y) - was.low >= GAP
				and at.y > water
				and (at.x - home.x) ^ 2 + (at.z - home.z) ^ 2 > OVER ^ 2
			then
				lead(player, "jump")
			end
			was.low = nil
			was.home = { x = at.x, y = at.y, z = at.z }
		end
		was.x, was.y, was.z = at.x, at.y, at.z
	end

	ctx:Every(BEAT, function()
		local hour = Land:Hour()
		local night = hour >= NIGHT[1] or hour < NIGHT[2]
		for _, player in ctx:Players() do
			look(player, night)
		end
		for player in seen do
			if not ctx:Section(player) then
				seen[player] = nil
			end
		end
	end)
	ctx.Bus:Subscribe("Mount.Dipped", function(player)
		lead(player, "bath")
	end)
	ctx.Bus:Subscribe("Mount.Crossed", function(player)
		Friends:Remember(player, "land")
	end)
	-- Lights go into a thing, or out of it: larger or smaller than it is by itself.
	ctx.Bus:Subscribe("Big.Sized", function(player, sized)
		if not player or string.sub(sized.key, 1, 2) == "m_" then
			return
		end
		local thing = Big:Look(sized.key, player)
		local natural = thing and thing.natural or 0
		if sized.size > sized.was and sized.size > natural then
			Friends:Remember(player, "pour")
		elseif sized.size < sized.was and sized.size < natural then
			Friends:Remember(player, "borrow")
		end
	end)
end

return Firsts
