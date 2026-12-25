--[[
	Loom: where cloth is made. Every picture of the kit is painted once on the device, a few milliseconds a frame, and
	shared by all who want the same one. (EditableImage: the owner switches on "Mesh / Image APIs" for the place.)

		Loom.get(key, paint) -> piece       paint(pause) -> pixels, width, height, pixels a point; the same key is the same piece
		    piece.ready()   Live: painted   piece.content   piece.size (pixels)   piece.k (pixels a point)
		Loom.hold(piece, label?), Loom.drop(piece, label?)  as long as somebody holds a piece it stays; after that while there is
		                                    room. What a label on the glass waits for is painted before what nobody can see yet.
		Loom.seen(label) -> boolean         all around it is visible and it lies on the screen (the label itself may be hidden)
		Loom.step()                         one frame's share, out of the purse of all who load (core/client/Cover)
		Loom.On                             false when this device gives no pictures: then everything is plain colour
		Loom.waiting() -> number            Loom.bytes() -> number
]]

local AssetService = game:GetService("AssetService")
local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Cover = require(
	game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild("Core"):WaitForChild("Cover")
) :: any

local Loom = { On = true, Room = 6 * 1024 * 1024, Share = 0.0025 }

local pieces: { [string]: any } = {}
local queue: { any } = {}
local now: any = nil
local thread: thread? = nil
local bytes, clock = 0, 0
local more: () -> boolean

local function forget(piece: any)
	pieces[piece.key] = nil
	bytes -= piece.bytes
	if piece.image then
		piece.image:Destroy()
		piece.image, piece.content = nil, nil
	end
end

-- What nobody holds goes when there is more of it than Room, the oldest first.
local function tidy()
	local loose, sum = {}, 0
	for _, piece in pieces do
		if piece.held == 0 and piece.image then
			table.insert(loose, piece)
			sum += piece.bytes
		end
	end
	if sum <= Loom.Room then
		return
	end
	table.sort(loose, function(a, b)
		return a.last < b.last
	end)
	for _, piece in loose do
		if sum <= Loom.Room then
			break
		end
		sum -= piece.bytes
		forget(piece)
	end
end

function Loom.get(key: string, paint: any): any
	local piece = pieces[key]
	if not piece then
		piece = {
			key = key,
			paint = paint,
			held = 0,
			last = 0,
			bytes = 0,
			ready = Live.Value(false),
			labels = {},
		}
		piece.quick = string.find(key, "^word") ~= nil
			or string.find(key, "^ribbon") ~= nil
			or string.find(key, "^cross") ~= nil
		pieces[key] = piece
		table.insert(queue, piece)
	end
	return piece
end

function Loom.hold(piece: any, label: any?)
	piece.held += 1
	if label then
		piece.labels[label] = true
	end
end

function Loom.drop(piece: any, label: any?)
	if label then
		piece.labels[label] = nil
	end
	clock += 1
	piece.held -= 1
	piece.last = clock
end

-- What is hidden only because its own cloth is not painted yet: that must not keep it from being painted, or from giving up.
Loom.waits = setmetatable({}, { __mode = "k" }) :: { [any]: boolean? }

function Loom.seen(label: any): boolean
	local around = label.Parent
	local first = around
	while around do
		if around:IsA("LayerCollector") then
			if not around.Enabled then
				return false
			end
			if not first:IsA("GuiObject") then
				return true
			end
			local at, size, all = first.AbsolutePosition, first.AbsoluteSize, around.AbsoluteSize
			return at.X < all.X and at.Y < all.Y and at.X + size.X > 0 and at.Y + size.Y > 0
		elseif around:IsA("GuiObject") and not around.Visible and not Loom.waits[around] then
			return false
		end
		around = around.Parent
	end
	return false
end

-- What is on the glass comes first, and there a word, a cross or an icon before the cloth of a page.
local function choose(): number
	local best, most = 1, -1
	for i, piece in queue do
		local worth = if piece.quick then 1 else 0
		for label in piece.labels do
			if Loom.seen(label) then
				worth += 2
				break
			end
		end
		if worth > most then
			best, most = i, worth
			if worth == 3 then
				break
			end
		end
	end
	return best
end

local function finish(piece: any, pixels: buffer, width: number, height: number, density: number)
	local ok, image = pcall(function()
		local made = (AssetService :: any):CreateEditableImage({ Size = Vector2.new(width, height) })
		made:WritePixelsBuffer(Vector2.zero, Vector2.new(width, height), pixels)
		return made
	end)
	if not ok or not image then
		Loom.On = false -- switched off for this place, or no memory left: once is enough to know
		return
	end
	piece.image = image
	piece.content = (Content :: any).fromObject(image)
	piece.size, piece.k = Vector2.new(width, height), density
	piece.bytes = width * height * 4
	bytes += piece.bytes
	piece.ready(true)
	tidy()
end

function Loom.step()
	if not now and #queue == 0 then
		return
	end
	if Loom.Share > 1 then -- scenes and specs: everything at once
		local began = os.clock()
		more = function()
			return os.clock() - began <= Loom.Share
		end
	else
		more = Cover.Work(Loom.Share, 0.004)
	end
	repeat
		if not now then
			now = table.remove(queue, choose())
			local piece = now
			if piece and Loom.On and piece.held > 0 then
				thread = coroutine.create(function()
					finish(
						piece,
						piece.paint(function()
							if not more() then
								coroutine.yield()
							end
						end)
					)
				end)
			else
				if piece then
					pieces[piece.key] = nil -- nobody waits for it any more
				end
				now = nil
			end
		end
		if now then
			local ok, err = coroutine.resume(thread :: thread)
			if not ok then
				warn("[Kit] a piece could not be painted: " .. tostring(err))
				pieces[now.key] = nil
			end
			if coroutine.status(thread :: thread) == "dead" then
				now, thread = nil, nil
			end
		end
	until (not now and #queue == 0) or not more()
end

function Loom.waiting(): number
	return #queue + (if now then 1 else 0)
end

function Loom.bytes(): number
	return bytes
end

return Loom
