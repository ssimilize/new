--[[
	Touch: a finger on a cloud. Tap = bat it, or wring out the one she holds; hold = take it, or let it float. Only a hill has that long an arm.

		local touch = Touch.new(host)      host = { at = fn(origin, direction) -> id | nil     which cloud lies under this ray, in reach
		                                            tap = fn(id), hold = fn(id), eye = fn() -> Mount:Eye() | nil }
		touch:Step(dt)      touch:Destroy()
]]

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Touch = {}
Touch.__index = Touch

local LONG = 0.35 -- seconds
local FAR = 22 -- pixels: then she looks around

local function counts(input: any): boolean
	return input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1
end

function Touch.new(host: any): any
	local self = setmetatable({ host = host, now = nil, links = {} }, Touch)
	table.insert(
		self.links,
		UserInputService.InputBegan:Connect(function(input, taken)
			local camera = Workspace.CurrentCamera
			if taken or self.now or not camera or not counts(input) then
				return
			end
			local inset = GuiService:GetGuiInset()
			local ray = camera:ViewportPointToRay(input.Position.X + inset.X, input.Position.Y + inset.Y)
			local id = host.at(ray.Origin, ray.Direction)
			if id then
				self.now = { input = input, id = id, t = 0, x = input.Position.X, y = input.Position.Y }
			end
		end)
	)
	table.insert(
		self.links,
		UserInputService.InputChanged:Connect(function(input)
			local now = self.now
			if now and (input == now.input or input.UserInputType == Enum.UserInputType.MouseMovement) then
				local dx, dy = input.Position.X - now.x, input.Position.Y - now.y
				if dx * dx + dy * dy > FAR * FAR then
					self.now = nil
				end
			end
		end)
	)
	table.insert(
		self.links,
		UserInputService.InputEnded:Connect(function(input)
			local now = self.now
			if
				now
				and (input == now.input or counts(input) and input.UserInputType == now.input.UserInputType)
			then
				self.now = nil
				host.tap(now.id)
			end
		end)
	)
	return self
end

function Touch:Step(dt: number)
	local now = self.now
	if now then
		now.t += dt
		if now.t >= LONG then
			self.now = nil
			self.host.hold(now.id)
		end
	end
end

function Touch:Destroy()
	for _, link in self.links do
		link:Disconnect()
	end
end

return Touch
