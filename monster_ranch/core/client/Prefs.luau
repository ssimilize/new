--[[
	Prefs: what the player and the device prefer, as Live values. Every layer reads them; the settings system
	writes and saves them. Until it does, they hold what the device says.

		Prefs.Motion()      false = reduced motion: no shake, no camera kicks, short fades instead of flights
		Prefs.Quality()     1 low, 2 middle, 3 high; core/client/Stage measures and writes it while Auto is true
		Prefs.Auto()        may Stage change Quality by itself?
		Prefs.Least         and so far down it may go
		Prefs.Effects()     loudness of effects, 0 to 1        Prefs.Music()   of the music
		Prefs.Haptics()     may the phone buzz?
		Prefs.LeftHanded()  true puts the big buttons on the left
		Prefs.Language()    "en", "es" or "pt"
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Prefs = {}

local function language(): string
	local ok, id = pcall(function()
		return (Players.LocalPlayer :: any).LocaleId
	end)
	local short = string.sub(string.lower(if ok then id else "en"), 1, 2)
	return if short == "es" or short == "pt" then short else "en"
end

function Prefs.new()
	local ok, reduced = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	local phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	return {
		Motion = Live.Value(not (ok and reduced)),
		-- A phone begins low: the first seconds are the film, and it goes up by itself when frames are smooth. The attribute
		-- Quality of the workspace says another one, and with QualityStays it is never changed (films of labs/play).
		Quality = Live.Value(workspace:GetAttribute("Quality") or if phone then 1 else 2),
		Auto = Live.Value(workspace:GetAttribute("QualityStays") ~= true),
		Least = if phone then 1 else 2, -- a PC never loses its shadows by itself: at 1 there are none (who wants that chooses it)
		Effects = Live.Value(0.8),
		Music = Live.Value(0.6),
		Haptics = Live.Value(true),
		LeftHanded = Live.Value(false),
		Language = Live.Value(language()),
	}
end

return Prefs
