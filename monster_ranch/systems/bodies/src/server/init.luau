--[[
	Bodies, server: hands out the packed shapes of the pets (README.md).

	Actions   Get
	Nothing is saved.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bodies = { Name = "Bodies" }

local PIECE = 32768

local hidden = false
local store -- a folder a line, StringValues in it
local packed: { [string]: buffer } = {}

-- Out of what every client gets at the door. Only an engine has a place to put it.
local function hide(from: any): any
	local fine, vault = pcall(function()
		local home = game:GetService("ServerStorage")
		local folder = Instance.new("Folder")
		folder.Name = "Bodies"
		for _, line in from:GetChildren() do
			local mine = Instance.new("Folder")
			mine.Name = line.Name
			for _, piece in line:GetChildren() do
				if piece:IsA("StringValue") then
					piece.Parent = mine
				end
			end
			mine.Parent = folder
		end
		folder.Parent = home
		return folder
	end)
	hidden = fine
	return if fine then vault else from
end

local function decode(text: string): buffer
	return (game:GetService("EncodingService") :: any):Base64Decode(buffer.fromstring(text))
end

-- All of one copy, decoded once.
local function get(line: string, copy: string): buffer?
	local key = line .. "/" .. copy
	local whole = packed[key]
	if whole then
		return whole
	end
	local folder = store and store:FindFirstChild(line)
	if not folder then
		return nil
	end
	local found = {}
	for _, piece in folder:GetChildren() do
		if string.match(piece.Name, "^(.+)%-%d+$") == copy then
			table.insert(found, piece)
		end
	end
	if #found == 0 then
		return nil
	end
	table.sort(found, function(a, b)
		return a.Name < b.Name
	end)
	local text = {}
	for i, piece in found do
		text[i] = piece.Value
	end
	whole = Bodies.Decode(table.concat(text))
	packed[key] = whole :: buffer
	if hidden then
		for _, piece in found do
			piece:Destroy() -- the text is a third longer, and it is never asked for again
		end
	end
	return whole
end

Bodies.Decode = decode -- specs have no engine

function Bodies.Init(ctx)
	local content = ReplicatedStorage:FindFirstChild("Content")
	local all = content and content:FindFirstChild("pets")
	store = all and hide(all)
	ctx.Net:Handle("Get", function(_, args)
		local whole = get(args.line, args.copy)
		if not whole then
			ctx:Fail("NoSuchBody")
		end
		local size = buffer.len(whole :: buffer)
		local of = math.ceil(size / PIECE)
		if args.from > of then
			ctx:Fail("NoSuchPiece")
		end
		local at = (args.from - 1) * PIECE
		local data = buffer.create(math.min(PIECE, size - at))
		buffer.copy(data, 0, whole :: buffer, at, buffer.len(data))
		return { data = data, of = of }
	end)
end

return Bodies
