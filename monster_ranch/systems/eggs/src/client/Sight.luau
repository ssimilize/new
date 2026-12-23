--[[
	Sight: what the player may know about nests, read from the save and the clock. The server decides; these are the same
	rules on the same numbers.

		Sight.pets(ctx) -> { [line] = pet }       Live: whoever reads it in an effect is told of a change
		Sight.open(ctx) -> place                  the highest world that is open
		Sight.coat(ctx, place) -> coat id?        the weather this player finds there now
		Sight.misses(ctx) -> number
		Sight.prints(ctx) -> { [world] = count }  paw prints on the nests
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Text = require(ReplicatedStorage.Packages.Text)
local Rules = require(ReplicatedStorage.Systems.Eggs.Rules)
local Weather = require(ReplicatedStorage.Systems.Eggs.Weather)

type Any = any

local Sight = {}

function Sight.pets(ctx: Any): { [string]: Any }
	return ctx.Store:Get("profile.Pets.pets") or {}
end

function Sight.open(ctx: Any): number
	return ctx.Store:Get("profile.Worlds.open") or 1
end

function Sight.misses(ctx: Any): number
	return ctx.Store:Get("profile.Eggs.misses") or 0
end

function Sight.coat(ctx: Any, place: number): string?
	return Weather.over(place, ctx:Now(), {
		open = Sight.open(ctx),
		hatched = ctx.Store:Get("profile.Eggs.hatched") or 0,
		coats = Rules.book(Sight.pets(ctx)).coats,
	})
end

function Sight.prints(ctx: Any): { [string]: number }
	return ctx.Store:Get("profile.Eggs.prints") or {}
end

-- 0.1 stays 0.1 and 72 has no point; Spanish and Portuguese write 0,1.
function Sight.percent(value: number): string
	if value >= 9.95 then
		return string.format("%d", math.floor(value + 0.5))
	end
	local text = string.gsub(string.format("%.1f", value), "%.0$", "")
	return if Text.Language() == "en" then text else (string.gsub(text, "%.", ","))
end

-- The small picture of a coat.
Sight.ICONS = {
	thunder = "bolt",
	frost = "snow",
	rainbow = "rainbow",
	golden = "star",
	shadow = "moon",
	candy = "candy",
	comet = "comet",
	aurora = "aurora",
	ember = "flame",
	prism = "gem",
}

return Sight
