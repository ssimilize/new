--[[
	Env: what every part of the kit shares. Filled by UI.Attach; nothing here is meant for systems.
	  kernel, Prefs, Steps, Player       from the client kernel
	  World                              Live: the id of the world whose craft is on screen
	  Skin()                             its row of Skins (Live-aware)
	  Layer                              { World, Hud, Screens, Top }: where things are drawn, lowest first
	  Pad                              Live: true while a gamepad or keys are used
]]

local GuiService = game:GetService("GuiService")
local Packages = game:GetService("ReplicatedStorage").Packages

local Live = require(Packages.Live)

local Skins = require(script.Parent.Skins)

local Env = {
	kernel = nil :: any,
	Prefs = nil :: any,
	World = Live.Value("toon"),
	Pad = Live.Value(false),
	Layer = {} :: any,
	Origin = nil :: any, -- the control pressed last: { gui, at }
}

function Env.Skin(): any
	return Skins.ById[Env.World()] or Skins.ById.toon
end

-- What a Live value or a function gives, without following it.
function Env.peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

-- The value itself when it is one, what it gives when it is Live or a function. Every option of a block may be.
function Env.read(value: any): any
	return if type(value) == "function" or (type(value) == "table" and getmetatable(value) ~= nil)
		then value()
		else value
end

-- Reduced motion: nothing flies or wobbles.
function Env.calm(): boolean
	return not (Env.Prefs and Env.peek(Env.Prefs.Motion))
end

-- The same, for what has to be built again when the player changes it (Live-aware).
function Env.moving(): boolean
	return Env.Prefs ~= nil and Env.Prefs.Motion() == true
end

function Env.stage(): any
	return Env.kernel and Env.kernel.Core.Stage
end

-- Beats since the start; its fraction is the place inside the beat.
function Env.beat(): number
	local stage = Env.stage()
	if stage and stage.Beat then
		local ok, beat = pcall(stage.Beat)
		if ok and type(beat) == "number" then
			return beat
		end
	end
	return os.clock() * 2
end

function Env.sound(name: string, options: any?)
	local stage = Env.stage()
	if stage and stage.Sound and stage.Sound.Play then
		pcall(stage.Sound.Play, stage.Sound, name, options)
	end
end

function Env.buzz(strength: string)
	local stage = Env.stage()
	if stage and stage.Buzz then
		pcall(stage.Buzz, strength)
	end
end

-- Where the free part of Roblox's own bar begins and ends, and how high it is.
function Env.topbar(): Rect
	local ok, rect = pcall(function()
		return GuiService.TopbarInset
	end)
	if ok and typeof(rect) == "Rect" and rect.Width > 0 then
		return rect
	end
	return Rect.new(116, 0, 116, 58)
end

return Env
