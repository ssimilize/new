--[[
	Roblox: what Roblox itself lays over our glass. Its list of players would lie on the map and on the way past the film: it is away for
	good (friends are found by who they are and what they ride). The chat stays, closed until somebody opens it; at a keyboard its
	window is in the lower left, where nothing of ours stands. While a film runs there is none.
		Roblox.start()      Roblox.film(on)      Roblox.blocks(fn(ids)): whom I have blocked, now and whenever it changes
]]

local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local Roblox = { Filming = false }
local TRIES, PAUSE = 12, 0.5 -- Roblox knows these calls only some moments after the start

local function surely(fn: () -> ())
	task.spawn(function()
		for _ = 1, TRIES do
			if pcall(fn) then
				return
			end
			task.wait(PAUSE)
		end
	end)
end

function Roblox.film(on: boolean)
	if on ~= Roblox.Filming then
		Roblox.Filming = on
		surely(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, not Roblox.Filming)
		end)
	end
end

function Roblox.blocks(tell: ({ number }) -> ())
	local function again()
		local ok, ids = pcall(function()
			return StarterGui:GetCore("GetBlockedUserIds")
		end)
		if ok and type(ids) == "table" then
			tell(ids)
		end
	end
	surely(function()
		for _, name in { "PlayerBlockedEvent", "PlayerUnblockedEvent" } do
			StarterGui:GetCore(name).Event:Connect(again)
		end
		again()
	end)
end

function Roblox.start()
	surely(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	end)
	surely(function()
		StarterGui:SetCore("ChatActive", false)
	end)
	if not UserInputService.TouchEnabled then
		surely(function()
			local window = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration") :: any
			if window then
				window.VerticalAlignment = Enum.VerticalAlignment.Bottom
			end
		end)
	end
end

return Roblox
