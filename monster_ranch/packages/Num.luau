--!strict
--[[
	Num: numbers a player reads. Short, never a decimal more than helps, the same width while counting.

		Num.short(12345)        "12.3K"      up to "999Qi", then "1.2e24"
		Num.full(12345)         "12,345"
		Num.kg(39.4)            "39 kg"      Num.kg(1234) "1.23 t"     Num.kg(3.4e9) "3.4M t"
		Num.metres(720)         "720 m"      Num.metres(12400) "12.4 km"
		Num.percent(0.038)      "3.8%"
		Num.time(75)            "1:15"       Num.time(4000) "1:06:40"
		Num.SetLanguage("es")   Spanish and Portuguese write 12,3 and 12.345
]]

local Num = {}

local point, comma = ".", ","

function Num.SetLanguage(language: string)
	local lang = string.sub(string.lower(language), 1, 2)
	if lang == "es" or lang == "pt" then
		point, comma = ",", "."
	else
		point, comma = ".", ","
	end
end

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }

-- Three figures that count: 1.23, 12.3, 123. Rounds down, so nobody reads a price they cannot pay.
local function three(value: number): string
	local digits = if value < 10 then 100 elseif value < 100 then 10 else 1
	local text = string.format("%.2f", math.floor(value * digits + 1e-6) / digits)
	text = string.gsub(text, "%.?0+$", "")
	return (string.gsub(text, "%.", point))
end

function Num.short(value: number): string
	if value ~= value then
		return "0"
	elseif value < 0 then
		return "-" .. Num.short(-value)
	elseif value < 1000 then
		return if value % 1 == 0 then tostring(value // 1) else three(value)
	end
	local group = math.floor(math.log10(value) / 3 + 1e-9)
	if group >= #SUFFIXES then
		local power = math.floor(math.log10(value) + 1e-9)
		return three(value / 10 ^ power) .. "e" .. power
	end
	return three(value / 1000 ^ group) .. SUFFIXES[group + 1]
end

function Num.full(value: number): string
	local whole = string.format("%.0f", math.floor(math.abs(value) + 1e-6))
	local out = string.gsub(string.reverse(whole), "(%d%d%d)", "%1" .. comma)
	out = string.reverse(out)
	if string.sub(out, 1, 1) == comma then
		out = string.sub(out, 2)
	end
	return (if value <= -1 then "-" else "") .. out
end

function Num.kg(kg: number): string
	if kg < 1000 then
		return tostring(kg // 1) .. " kg"
	elseif kg < 1e6 then
		return three(kg / 1000) .. " t"
	end
	return Num.short(kg / 1000) .. " t"
end

function Num.metres(metres: number): string
	if metres < 1000 then
		return tostring(metres // 1) .. " m"
	elseif metres < 1e6 then
		return three(metres / 1000) .. " km"
	end
	return Num.short(metres / 1000) .. " km"
end

function Num.percent(share: number): string
	return three(share * 100) .. "%"
end

function Num.time(seconds: number): string
	seconds = math.max(0, math.ceil(seconds - 1e-6))
	local h, m, s = seconds // 3600, seconds // 60 % 60, seconds % 60
	return if h > 0 then string.format("%d:%02d:%02d", h, m, s) else string.format("%d:%02d", m, s)
end

return Num
