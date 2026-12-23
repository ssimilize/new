--[[
	Shutter: the picture itself. Roblox takes it from the screen and shows its own question before anything is kept, so nothing
	leaves the game without the player.

		Shutter.Take(fn)            fn(id?) when the picture is there; nil: this device cannot
		Shutter.Keep(id, fn)        asks to put it into the gallery; fn(kept)
]]

local Shutter = {}

local PATIENCE = 2

local function service(): any
	local ok, found = pcall(function()
		return game:GetService("CaptureService") :: any
	end)
	return ok and found or nil
end

function Shutter.Take(fn: (any?) -> ())
	local done = false
	local function finish(id: any?)
		if not done then
			done = true
			fn(id)
		end
	end
	local capture = service()
	local ok = capture and pcall(function()
		capture:CaptureScreenshot(finish)
	end)
	if not ok then
		finish(nil)
		return
	end
	task.delay(PATIENCE, finish)
end

function Shutter.Keep(id: any, fn: (boolean) -> ())
	local capture = service()
	local ok = capture
		and pcall(function()
			capture:PromptSaveCapturesToGallery({ id }, function(results)
				fn(type(results) == "table" and results[id] == true)
			end)
		end)
	if not ok then
		fn(false)
	end
end

return Shutter
