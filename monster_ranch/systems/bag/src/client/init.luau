--[[
	Bag, client: what came in is seen for a moment over one's head, a picture and a number for each kind, and drops into the pocket.
	There is no page with a list: things are on the hammer shelf at home, treats in the hand, stuffs in what they are for.

	  Bag:Count(kind, id?) -> n
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Text = require(replicated.Packages.Text)

local Bag = { Name = "Bag" }

local ctx: any
local fresh: { [string]: number } = {} -- [kind] = n, not shown yet
local wait, shown, free = 0, 0, nil :: (() -> ())?

local KINDS = { "star", "stuff", "treat", "thing", "dye", "dream" } -- from left to right
local ICONS =
	{ star = "star", stuff = "drop", treat = "bowl", thing = "gift", dye = "rainbow", dream = "moon" }
local GATHER, SHOW = 0.3, 1.7 -- seconds: what comes together is shown together
-- Whoever gives these shows it himself: it flew into the bag from where it stood, or it lies on the shelf.
local SILENT = { pocket = true, home = true, made = true, guest = true, test = true }

function Bag:Count(kind: string, id: string?): number
	local sum = 0
	for key, n in ctx.Store:Get("profile.Bag." .. kind) or {} do
		sum += if id == nil or id == key then n else 0
	end
	return sum
end

local function close()
	if free then
		free()
		free = nil
	end
end

local function open()
	close()
	local character = ctx.Player.Character
	local root = character and character.PrimaryPart
	if not root then
		return
	end
	local UI, list = ctx.UI, {}
	for _, kind in KINDS do
		if fresh[kind] then
			table.insert(list, { kind = kind, n = fresh[kind] })
		end
	end
	local _, stop = Live.Scope(function()
		local cells = {}
		for index, one in list do
			local left = 6 + (index - 1) * 62
			table.insert(
				cells,
				UI.Icon(ICONS[one.kind], {
					Name = "Got_" .. one.kind,
					Size = 30,
					Position = UDim2.fromOffset(left, 8),
				})
			)
			table.insert(
				cells,
				UI.Text({
					Text = Text.stars(one.n),
					Raw = true,
					Style = "body",
					On = "paper",
					Position = UDim2.fromOffset(left + 31, 8),
					Size = UDim2.fromOffset(30, 30),
				})
			)
		end
		return UI.Bubble({
			At = root,
			Up = 4,
			Kind = "paper",
			Size = Vector2.new(12 + 62 * #list, 46),
			Children = cells,
		})
	end)
	free = stop
end

function Bag.Init(context)
	ctx = context
end

function Bag.Start()
	ctx.Net:On("Got", function(got)
		if ICONS[got.kind] and not SILENT[got.why] then
			fresh[got.kind] = (fresh[got.kind] or 0) + got.n
			wait = if wait > 0 then wait else GATHER
		end
	end)
	ctx.Net:On("Hem", function(gone)
		ctx.Stage.Sound:Play("light.fly", { count = math.min(gone.n, 8) })
	end)
	ctx:OnStep(function(dt)
		if wait > 0 then
			wait -= dt
			if wait <= 0 then
				open()
				table.clear(fresh)
				shown = SHOW
				ctx.Stage.Sound:Play("pick", { volume = 0.6 })
			end
		elseif shown > 0 then
			shown -= dt
			if shown <= 0 then
				close()
			end
		end
	end, { name = "Bag", hz = 20 })
	ctx.Bin:Add(close)
end

return Bag
