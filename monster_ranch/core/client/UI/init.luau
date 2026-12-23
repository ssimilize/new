--[[
	UI: the interface kit (ctx.UI). How to use every block, with an example: README.md in this folder.

	The look
	  UI.Skin                Live: the id of the world whose craft is on screen; UI.Skin("jelly") changes it
	  UI.Colours()           Live-aware: { paper, main, text, accent, ink, icons } of that craft
	Building
	  UI.Make(class, props)  an instance: Children, On, Live values followed; ends with the scope around it
	  UI.Mount(parent, build) -> destroy
	  UI.Say(english, ...)   a text in the player's language       UI.Gaps()   texts without a translation
	  UI.AddWords({ es = {}, pt = {} })   lines beside those of the systems (Text.luau of each is read by itself)
	  UI.Motion              springs and tweens on the kit's clock (Motion.luau)
	Words and pictures
	  UI.Text{}  UI.Count{}  UI.Icon(name, options)
	Pressed
	  UI.Button{}  UI.Round{}  UI.Thumb{}  UI.Trick{}  UI.Toggle{}  UI.Slider{}  UI.Tabs{}  UI.Badge{}
	  UI.Press(button, down)     presses it from a key of the keyboard
	Holding things
	  UI.Card{}  UI.Panel{}  UI.Row{}  UI.Column{}  UI.Grid{}  UI.List{}  UI.Bar{}  UI.Ring{}  UI.Stars{}
	  UI.Portrait{}  UI.Sticker{}
	Fingers on the world (Touch.luau)
	  UI.Touch{ At = pet, Do = fn, Hold = fn } -> stop    UI.Glass{ Down = fn, Move = fn, Up = fn } -> stop
	Over everything
	  UI.Ask{} -> id         UI.Toast(text or {})   UI.Tip(gui, text)   UI.Bubble{}   UI.Beside(gui, {})
	Playing
	  UI.Hud:Add{}  UI.Hud:Mode(mode)  UI.Hud:Find(id)  UI.Hud.Height{}  UI.Hud.Chain{}
]]

local Players = game:GetService("Players")

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Blocks = require(script.Blocks)
local Buttons = require(script.Buttons)
local Env = require(script.Env)
local Hud = require(script.Hud)
local Label = require(script.Label)
local Lists = require(script.Lists)
local Make = require(script.Make)
local Motion = require(script.Motion)
local Overlay = require(script.Overlay)
local Paint = require(script.Paint)
local Pictures = require(script.Pictures)
local Say = require(script.Say)
local Sticker = require(script.Sticker)
local Touch = require(script.Touch)

local UI = {
	Skin = Env.World,
	Make = Make,
	Mount = Make.mount,
	Motion = Motion,
	Say = Say.text,
	Gaps = Say.gaps,
	AddWords = Say.add,
	Text = Label.Text,
	Count = Label.Count,
	Icon = Label.Icon,
	Icons = Pictures,
	Button = Buttons.Button,
	Round = Buttons.Round,
	Thumb = Buttons.Thumb,
	Trick = Buttons.Trick,
	Toggle = Buttons.Toggle,
	Slider = Buttons.Slider,
	Tabs = Buttons.Tabs,
	Badge = Buttons.Badge,
	Press = Buttons.Press,
	Card = Blocks.Card,
	Panel = Blocks.Panel,
	Row = Blocks.Row,
	Column = Blocks.Column,
	Bar = Blocks.Bar,
	Ring = Blocks.Ring,
	Stars = Blocks.Stars,
	Portrait = Blocks.Portrait,
	Field = Blocks.Field,
	Grid = Lists.Grid,
	List = Lists.List,
	Sticker = Sticker,
	Ask = Overlay.Ask,
	Toast = Overlay.Toast,
	Tip = Overlay.Tip,
	Bubble = Overlay.Bubble,
	Beside = Overlay.Beside,
	Touch = Touch.Thing,
	Glass = Touch.Glass,
	Hud = Hud,
}

function UI.Colours(): any
	local skin = Env.Skin()
	return {
		paper = skin.tones.paper.top,
		main = skin.tones.main.top,
		text = skin.text,
		accent = skin.accent,
		ink = skin.ink,
		icons = skin.icons,
		tones = skin.tones,
	}
end

-- A ScreenGui whose content keeps the size of a thumb on every screen.
local function layer(parent: any, name: string, order: number): any
	local gui = Make("ScreenGui", {
		Name = name,
		DisplayOrder = order,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		Parent = parent,
	})
	local scale = Make("UIScale", { Name = "UIScale" })
	local frame = Make("Frame", {
		Name = "Layer",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Children = { scale },
	})
	local function fit()
		local size = gui.AbsoluteSize
		if size.X > 0 and size.Y > 0 then
			local s = Hud.scale(size)
			scale.Scale = s
			frame.Size = UDim2.fromScale(1 / s, 1 / s)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	frame.Parent = gui
	return frame
end

-- Runs once, before any system.
function UI.Attach(kernel: any)
	Env.kernel = kernel
	Env.Prefs = kernel.Prefs
	Env.Steps = kernel.Steps
	Env.Player = kernel.Player
	Say.collect()

	local gui = (kernel.Player or Players.LocalPlayer):WaitForChild("PlayerGui")
	Live.Scope(function()
		Live.Effect(function()
			Say.setLanguage(Env.Prefs.Language())
		end)
		Live.Effect(function()
			Motion.Fps = Env.Skin().fps
		end)
		local world = Make("Folder", { Name = "Bubbles", Parent = gui })
		local dim = Make("ScreenGui", {
			Name = "Dim",
			DisplayOrder = 15,
			ScreenInsets = Enum.ScreenInsets.None,
			Parent = gui,
		})
		-- Pixels of the glass itself, unscaled: what lies on it follows things of the world.
		local touch = Make("ScreenGui", {
			Name = "Touch",
			DisplayOrder = 5,
			ScreenInsets = Enum.ScreenInsets.None,
			Parent = gui,
		})
		Env.Layer = {
			World = world,
			Glass = dim, -- the whole screen, notch and all
			Hud = layer(gui, "Hud", 10),
			Screens = layer(gui, "Screens", 20),
			Top = layer(gui, "Top", 30),
		}
		Hud.attach(Env.Layer.Hud)
		Overlay.attach(dim)
		Touch.attach(touch)
	end)

	kernel.Router.Layer = Env.Layer.Screens
	kernel.Router.Presenter = Overlay.presenter
	kernel.Net:On("Kernel.Notify", function(note: any)
		Overlay.Toast({ Text = note.text, Kind = note.kind })
	end)
	kernel.Steps:Add(Motion.step, { name = "UI.Motion" })
	kernel.Steps:Add(Paint.step, { name = "UI.Paint" })
	kernel.Steps:Add(Touch.step, { name = "UI.Touch" })
end

return UI
