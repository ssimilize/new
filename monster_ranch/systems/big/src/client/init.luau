--[[
	Big, client: the size ladder, and the picture of a size before the server has answered.

	  Big:Size(key, natural?) -> size        Big:Free() -> lights      Big:Pool() -> lights
	  Big:Wish(key, size)                    shown at once; taken back when the server says no
	  Big:OnTap(name, fn(size) -> boolean)   who answers a tap on the ladder first, true = done (ring, while it fights)
	  Cues  Sized (key, size | nil, was | nil)      Tapped (size)
	Still to come: lights that circle, the golden rim, touch and slide.
]]

local Big = { Name = "Big" }

local ctx: any
local known: { [string]: number } = {} -- what the server says
local wished: { [string]: number } = {} -- what this player has just asked for
local shown: { [string]: number } = {} -- what the last cue said
local taps: { [string]: (number) -> boolean } = {}

function Big:Size(key: string, natural: number?): number
	return wished[key] or known[key] or natural or 0
end

function Big:Free(): number
	return ctx.Store:Get("session.Big.free") or 0
end

function Big:Pool(): number
	return ctx.Store:Get("session.Big.pool") or 1
end

local function tell(key: string)
	local size, was = wished[key] or known[key], shown[key]
	if size ~= was then
		shown[key] = size
		ctx.Cue:Publish("Sized", key, size, was)
	end
end

function Big:OnTap(name: string, fn: (number) -> boolean)
	taps[name] = fn
end

function Big:Wish(key: string, size: number)
	wished[key] = size
	tell(key)
	local ok = ctx.Net:Request("Size", { key = key, size = size })
	if wished[key] == size then
		wished[key] = nil
		if ok then
			known[key] = size -- the state that says so is on its way
		end
		tell(key)
	end
end

-- A silhouette of the ladder was touched.
function Big:Tap(size: number)
	ctx.Cue:Publish("Tapped", size)
	for _, fn in taps do
		if fn(size) then
			return
		end
	end
	local Mount = ctx:Get("Mount")
	local key = Mount and Mount:Lead()
	if key then
		Big:Wish(key, size)
	end
end

function Big.Init(context)
	ctx = context
	ctx.Store:Watch("global.Big.sizes", function(sizes)
		known = table.clone(sizes or {})
		for key in known do
			tell(key)
		end
		for key in table.clone(shown) do
			tell(key)
		end
	end)
end

function Big.Start()
	local Hud = ctx:Get("Hud")
	if Hud then
		Hud:Put("ladder", function()
			local steps = {}
			for size = 3, 0, -1 do
				table.insert(
					steps,
					ctx.UI.Round({
						Name = "Size" .. size,
						Icon = "paw",
						Do = function()
							Big:Tap(size)
						end,
					})
				)
			end
			return ctx.UI.Column({ Gap = 4, Children = steps })
		end)
	end
end

return Big
