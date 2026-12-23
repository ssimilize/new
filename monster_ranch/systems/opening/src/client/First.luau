--[[
	First: the first picture. A closed eye behind glasses, as big as the screen; then back and down, until there is a sleeping
	face over the whole sky and the player's own back small in front of it. She sleeps; a tap wakes her, and from then on it is the show of the seesaw.

		local first = First.new(ctx, plot, mama)     mama: her body, lent or our own
		first:Step(dt)       first.Time              seconds since the first picture
		first:Release()      the camera goes on to whoever films next
		First.Curtain(ctx) -> lift()     her fur over the whole screen while the ranch is built; lift() lets it fade
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Config = require(ReplicatedStorage.Systems.Opening.Config)

local First = {}
First.__index = First
First.STUDS = 34 -- Big Mama
local SLEEPER = 90000 -- kg: how deep she snores
First.MAMA = Vector3.new(-6, 0, 2) -- she sits between the player and the hill
local FUR = Color3.fromRGB(236, 178, 34) -- her eyelid
local NEAR = 28 -- the player stands this near: her face is the sky

function First.stand(): Vector3
	local low = Ranch.ends(First.STUDS)
	local way = (low - First.MAMA) * Vector3.new(1, 0, 1)
	return First.MAMA + way.Unit * NEAR + Vector3.new(-way.Unit.Z, 0, way.Unit.X) * 2
end

function First.new(ctx: any, plot: CFrame, mama: any)
	local self = setmetatable({ ctx = ctx, plot = plot, mama = mama, Time = 0 }, First) :: any
	local stand = First.stand()
	mama:Stop()
	mama:Place(plot * CFrame.lookAt(First.MAMA, stand))
	mama:Do("sleep")
	self:Put()
	local way = (stand - First.MAMA).Unit
	local side = Vector3.new(way.Z, 0, -way.X)
	-- Behind the player and a step aside, low: everything looks bigger from below.
	local eye = stand + way * 9 + side * 3.6 + Vector3.new(0, 2.4, 0)
	local face = First.MAMA + way * 6 + Vector3.new(0, 12.5, 0)
	-- Where her eyes are now: every body she may have is built differently, and she sinks into her sleep.
	local eyes: Vector3?
	local function between(): Vector3
		local now = (plot:Inverse() * (mama.place * mama:Local("eyes"))).Position
		eyes = if eyes and self.Time > 0.2 then eyes:Lerp(now, 0.12) else now
		return eyes :: Vector3
	end
	local still = not ctx.Prefs.Motion()
	self.camera = ctx.Stage.Camera:Take({
		name = "Opening",
		priority = 90,
		blend = 0,
		step = function()
			local t = self.Time
			local u = if still
				then 1
				else Ease.inOutSine(math.clamp((t - Config.LID) / (Config.TILT - Config.LID), 0, 1))
			local breath = math.sin(t * 0.9) * 0.25
			local lids = between()
			local at = (lids + way * 10.5 + side * 4 - Vector3.new(0, 2.2, 0)):Lerp(eye, u)
			local look = (lids + side * 1.8):Lerp(face + Vector3.new(0, breath, 0), u)
			return plot * CFrame.lookAt(at, look), Ease.lerp(50, 66, u)
		end,
	})
	return self
end

function First.Curtain(ctx: any): () -> ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Curtain"
	gui.DisplayOrder = 27
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ResetOnSpawn = false
	local fur = Instance.new("Frame")
	fur.Name = "Fur"
	fur.Size = UDim2.fromScale(1, 1)
	fur.BorderSizePixel = 0
	fur.BackgroundColor3 = FUR
	fur.Parent = gui
	gui.Parent = ctx.Player:WaitForChild("PlayerGui")
	ctx.Bin:Add(gui)
	return function()
		ctx.UI.Motion.tween(0.4, function(u)
			fur.BackgroundTransparency = u
		end, function()
			gui:Destroy()
		end)
	end
end

-- The player stands beside the plank and looks up at her; also after a new body came.
function First:Put()
	local character = self.ctx.Player.Character
	local root = character and character.PrimaryPart
	if not root then
		return
	end
	local stand = First.stand()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local up = (if humanoid then humanoid.HipHeight else 0) + root.Size.Y / 2
	root.CFrame = self.plot * (CFrame.lookAt(stand, First.MAMA) + Vector3.new(0, math.max(up, 2.9), 0))
	root.Anchored = true -- nobody walks out of the first picture
	self.root = root
end

function First:Step(dt: number)
	self.Time += dt
	-- A new body, or the ranch has just put this one where bodies begin.
	local character = self.ctx.Player.Character
	local root = character and character.PrimaryPart
	local stand = self.plot * First.stand()
	if root and (root ~= self.root or ((root.Position - stand) * Vector3.new(1, 0, 1)).Magnitude > 1) then
		self:Put()
	end
	local sound = self.ctx.Stage.Sound
	local head = self.mama.place.Position + Vector3.new(0, self.mama.height * 0.7, 0)
	-- Ninety tonnes asleep: long breaths.
	if self.Time > (self.snore or 0.6) then
		self.snore = self.Time + 5
		sound:Voice("staticat", "snore", { kg = SLEEPER, at = head, volume = 0.8 })
	end
	-- Now and then she sniffs in her sleep: she is alive, and she could wake.
	if self.Time > (self.sniff or 4.2) then
		self.sniff = self.Time + 5
		sound:Play("sniff", { at = head })
		self.mama:Squash(0.06)
		self.ctx.Stage.Buzz("light")
	end
end

function First:Release()
	if self.root then
		self.root.Anchored = false
		self.root = nil
	end
	if self.camera then
		self.camera:Release(0.35)
		self.camera = nil
	end
end

return First
