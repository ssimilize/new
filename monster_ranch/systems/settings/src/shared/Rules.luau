--[[
	Settings, rules: between the names of the save and the Live values of core/client/Prefs.

		Rules.read(prefs) -> all nine, as the save writes them       prefs.X() is read, so it is Live-aware
		Rules.apply(prefs, save)          what the save has goes into prefs; the rest stays what the device said
		Rules.changes(before, now) -> only what differs, nil when nothing does
		Rules.clean(changes) -> what the server keeps
]]

local Rules = {}

local PLAIN = {
	music = "Music",
	effects = "Effects",
	buzz = "Haptics",
	motion = "Motion",
	left = "LeftHanded",
	taps = "Taps",
	gentle = "Gentle",
	language = "Language",
}
local LOUD = { music = true, effects = true }

export type Save = { [string]: any }

function Rules.read(prefs: any): Save
	local all: Save = {}
	for key, name in PLAIN do
		if prefs[name] then
			all[key] = prefs[name]()
		end
	end
	-- While the game chooses the picture itself, the level it chose is nobody's wish.
	all.quality = if prefs.Auto() then 0 else prefs.Quality()
	return all
end

function Rules.apply(prefs: any, save: Save)
	for key, name in PLAIN do
		if save[key] ~= nil and prefs[name] then
			prefs[name](save[key])
		end
	end
	if save.quality == 0 then
		prefs.Auto(true)
	elseif save.quality then
		prefs.Auto(false)
		prefs.Quality(save.quality)
	end
end

local function round(key: string, value: any): any
	return if LOUD[key] then math.floor(value * 100 + 0.5) / 100 else value
end

function Rules.changes(before: Save, now: Save): Save?
	local found: Save = {}
	for key, value in now do
		if round(key, value) ~= (before[key] ~= nil and round(key, before[key])) or before[key] == nil then
			found[key] = round(key, value)
		end
	end
	return if next(found) then found else nil
end

function Rules.clean(changes: Save): Save
	local kept: Save = {}
	for key, value in changes do
		kept[key] = round(key, value)
	end
	return kept
end

return Rules
