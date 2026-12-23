--[[
	Visit: "Who are you?" in the first minute. The questions are the hero studio's own screen (HeroStudio:First); this is the way
	there and back. A soft white veil closes over the ranch, opens on the hero, and lies there for a blink when the player comes
	home: nobody sees a camera jump or a hero that is still being built. Never black.

		Visit.wanted(ctx) -> boolean        there is a hero studio, and this player has never said who they are
		Visit.ready(ctx)                    asks for the things of its stage, so that they stand when it begins
		local visit = Visit.new(ctx, done)  done() once, when the player is home again: chosen, skipped, or not to be shown
		visit:Step(dt, quiet)               every frame; quiet = seconds without a finger
		visit.Over                          nothing of it is left on the screen
		visit:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Config = require(ReplicatedStorage.Systems.Opening.Config)

local Visit = {}
Visit.__index = Visit

local SCREEN = "HeroStudio.First"
local SHUT, OPEN = 0.28, 0.45 -- seconds the veil takes
local STAND, MOST = 0.3, 2.5 -- it stays shut so long at least, and at most until the stage stands
local WHITE = Color3.fromRGB(255, 252, 245)

function Visit.wanted(ctx: any): boolean
	local own = ctx:Get("HeroStudio")
	return own ~= nil and own.First ~= nil and own:New()
end

function Visit.ready(ctx: any): boolean
	local own = ctx:Get("HeroStudio")
	return not own or not own.Ready or own:Ready()
end

function Visit.new(ctx: any, done: () -> ()): any
	local gui = Instance.new("ScreenGui")
	gui.Name = "OpeningVeil"
	gui.DisplayOrder = 40
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ResetOnSpawn = false
	local veil = Instance.new("Frame")
	veil.Name = "Veil"
	veil.Size = UDim2.fromScale(1, 1)
	veil.BorderSizePixel = 0
	veil.BackgroundColor3 = WHITE
	veil.BackgroundTransparency = 1
	veil.Parent = gui
	gui.Parent = ctx.Player:WaitForChild("PlayerGui")
	return setmetatable({
		ctx = ctx,
		done = done,
		gui = gui,
		veil = veil,
		state = "shut", -- shut, stand, there, home
		time = 0,
		Over = false,
	}, Visit) :: any
end

function Visit:_go(state: string)
	self.state, self.time = state, 0
end

-- The player is home: the ranch goes on under the veil while it opens.
function Visit:_home()
	if self.state ~= "home" then
		self:_go("home")
		self.veil.BackgroundTransparency = 0
		self.done()
	end
end

function Visit:_open(share: number)
	self.veil.BackgroundTransparency = Ease.inOutSine(math.clamp(share, 0, 1))
end

function Visit:Step(dt: number, quiet: number)
	if self.Over then
		return
	end
	self.time += dt
	local time, state = self.time, self.state
	local Router = self.ctx.Router
	if state == "shut" then
		self:_open(1 - time / SHUT)
		if time >= SHUT then
			self:_go("stand")
			self.ctx:Get("HeroStudio"):First(function()
				self:_home()
			end)
		end
	elseif state == "home" then
		self:_open(time / OPEN)
		if time >= OPEN then
			self:Destroy()
		end
	elseif not Router:IsOpen(SCREEN) then
		self:_home() -- it could not be shown, or it closed without a word
	elseif state == "stand" then
		if time >= STAND and Visit.ready(self.ctx) or time >= MOST then
			self:_go("there")
		end
	else
		self:_open(time / OPEN)
		if quiet >= Config.WHO then
			Router:Close(SCREEN) -- a hand that does nothing: whoever stands there is a good one
		end
	end
end

function Visit:Destroy()
	self.Over = true
	self.gui:Destroy()
end

return Visit
