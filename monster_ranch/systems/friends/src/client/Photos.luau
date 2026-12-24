--[[
	Photos: a real picture of the screen at the moment of a first time. The engine keeps such a picture as long as this visit lasts;
	the newest KEEP stay, in the album the place of the others is taken by their drawing.

		Photos.Take(kind, id)          a breath later, when the thing has happened. All who see it at once share one picture
		Photos.Of(kind, id) -> content id | nil          Photos.Taken       signal (kind, content)
]]

local Signal = require(game:GetService("ReplicatedStorage").Packages.Signal)

local KEEP = 12
local BREATH = 0.35
local TOGETHER = 2 -- seconds

local Photos = { Taken = Signal.new() }

type Photo = { kind: string, ids: { [string]: boolean }, at: number, content: string? }
local list: { Photo } = {}

function Photos.Of(kind: string, id: string): string?
	for i = #list, 1, -1 do
		if list[i].kind == kind and list[i].ids[id] then
			return list[i].content
		end
	end
	return nil
end

function Photos.Take(kind: string, id: string)
	local now = os.clock()
	local last = list[#list]
	if last and last.kind == kind and now - last.at < TOGETHER then
		last.ids[id] = true
		return
	end
	local photo: Photo = { kind = kind, ids = { [id] = true }, at = now }
	table.insert(list, photo)
	if #list > KEEP then
		table.remove(list, 1)
	end
	task.delay(BREATH, function()
		pcall(function()
			local Capture = game:GetService("CaptureService") :: any
			Capture:CaptureScreenshot(function(content: string)
				photo.content = content
				Photos.Taken:Fire(kind, content)
			end)
		end)
	end)
end

function Photos.Clear()
	table.clear(list)
end

return Photos
