--!strict
--[[
	Text: stars, weights, heights and times the way a player reads them: short, in the player's language, and
	rounded down, so nobody reads a price they cannot pay.

		Text.stars(950) "950"      1250 "1,250"      12400 "12.4K"     3.1e6 "3.1M"     2e33 "2aa"
		Text.weight(20) "20 kg"    1234 "1.2 t"      3.4e5 "340 t"     4.1e6 "4.1 kt"   7e9 "7 Mt"
		Text.height(120) "120 m"   2540 "2.5 km"     400000 "400 km"   3.2e8 "320K km"
		Text.time(45) "45s"        180 "3m"          7800 "2h 10m"     187200 "2d 4h"
		Text.clock(75) "1:15"      Text.percent(0.038) "3.8%"          Text.times(1.15) "x1.15"

	The language is a last argument ("en", "es", "pt"), or what Text.SetLanguage set; the interface kit sets it.
	Suffixes: K M B T Qa Qi Sx Sp Oc No, then aa, ab, ... az, ba, ... up to the largest number there is.
	How exact counting numbers look (money lists, tables) is Num's: Num.full(12345) "12,345".
]]

local Text = {}

local current = "en"

function Text.SetLanguage(language: string)
	local short = string.sub(string.lower(language), 1, 2)
	current = if short == "es" or short == "pt" then short else "en"
end

function Text.Language(): string
	return current
end

local SUFFIXES = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No" }

local function suffix(group: number): string
	local known = SUFFIXES[group]
	if known then
		return known
	end
	local index = group - #SUFFIXES - 1
	return string.char(97 + index // 26 % 26, 97 + index % 26)
end

local function localised(text: string, language: string?): string
	return if (language or current) == "en" then text else (string.gsub(text, "%.", ","))
end

-- At most `digits` decimals, rounded down, without a zero at the end.
local function cut(value: number, digits: number): string
	local scale = 10 ^ digits
	local whole = math.floor(value * scale + 1e-6)
	local text = string.format("%." .. digits .. "f", whole / scale)
	if digits > 0 then
		text = string.gsub(text, "%.?0+$", "")
	end
	return text
end

-- 1.2, 12.4, 340: one decimal while it says something.
local function brief(value: number): string
	return cut(value, if value < 100 then 1 else 0)
end

local function clean(value: number): number
	return if value ~= value then 0 else math.min(value, 1.7e308)
end

-- What stands before a thousandfold: the number between 1 and 1000 and how many thousands were taken out.
local function group(value: number): (number, number)
	local power = math.floor(math.log10(value) / 3 + 1e-9)
	local rest = value / 1000 ^ power
	if rest >= 1000 - 1e-6 then
		return rest / 1000, power + 1
	end
	return rest, power
end

function Text.stars(value: number, language: string?): string
	value = clean(value)
	if value < 0 then
		return "-" .. Text.stars(-value, language)
	elseif value < 1000 then
		return tostring(math.floor(value + 1e-6))
	elseif value < 10000 then
		local whole = math.floor(value + 1e-6)
		local comma = if (language or current) == "en" then "," else "."
		return string.format("%d%s%03d", whole // 1000, comma, whole % 1000)
	end
	local rest, power = group(value)
	return localised(brief(rest), language) .. suffix(power)
end

local function unit(value: number, name: string, language: string?): string
	return localised(brief(value), language) .. " " .. name
end

local WEIGHTS = { "t", "kt", "Mt", "Gt" }

function Text.weight(kg: number, language: string?): string
	kg = math.max(0, clean(kg))
	if kg < 1000 then
		return tostring(math.floor(kg + 1e-6)) .. " kg"
	end
	local rest, power = group(kg)
	local name = WEIGHTS[power]
	if name then
		return unit(rest, name, language)
	end
	return Text.stars(kg / 1e12, language) .. " Gt"
end

function Text.height(metres: number, language: string?): string
	metres = math.max(0, clean(metres))
	if metres < 1000 then
		return tostring(math.floor(metres + 1e-6)) .. " m"
	elseif metres < 1e6 then
		return unit(metres / 1000, "km", language)
	end
	return Text.stars(metres / 1000, language) .. " km"
end

local UNITS =
	{ en = { "s", "m", "h", "d" }, es = { " s", " min", " h", " d" }, pt = { " s", " min", " h", " d" } }

-- The two largest units that count. Rounds up: "1s" until it is really over.
function Text.time(seconds: number, language: string?): string
	local names = (UNITS :: any)[language or current] or UNITS.en
	local total = math.max(0, math.ceil(clean(seconds) - 1e-6))
	if total < 60 then
		return total .. names[1]
	end
	local minutes = math.ceil(total / 60)
	if minutes < 60 then
		return minutes .. names[2]
	end
	local hours = minutes // 60
	local big, small, first, second = hours, minutes % 60, names[3], names[2]
	if hours >= 24 then
		big, small, first, second = hours // 24, hours % 24, names[4], names[3]
	end
	return if small == 0 then big .. first else big .. first .. " " .. small .. second
end

-- For something that counts down in front of the player: 0:09, 1:15, 1:06:40.
function Text.clock(seconds: number): string
	local total = math.max(0, math.ceil(clean(seconds) - 1e-6))
	local h, m, s = total // 3600, total // 60 % 60, total % 60
	return if h > 0 then string.format("%d:%02d:%02d", h, m, s) else string.format("%d:%02d", m, s)
end

function Text.percent(share: number, language: string?): string
	local value = clean(share) * 100
	return localised(cut(value, if value < 10 then 1 else 0), language) .. "%"
end

function Text.times(factor: number, language: string?): string
	return "x"
		.. (if factor < 100 then localised(cut(clean(factor), 2), language) else Text.stars(factor, language))
end

return Text
