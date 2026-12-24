--[[
	Boo, client: while I am a kitten and somebody near shows me its back, the prompt says what a kitten could do now. A tap makes me as
	big as my lights allow; whoever does it with the ladder needs no prompt.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Boo = require(ReplicatedStorage.Systems.Tasks.Boo)

local Client = {}

local ctx: any
local shelf: any
local shown: any = nil -- { key, stop }

local function hide()
	if shown then
		shown.stop()
		shown = nil
	end
end

-- How big my lights and its growing up let it be.
local function most(): number
	local Big = ctx:Get("Big")
	local key = shelf.Mount:Lead()
	local id = key and string.match(key, "^m_%-?%d+_(.+)$")
	local holds = id and ctx:Get("Friends"):Holds(id) or 3
	for size = holds, 1, -1 do
		if Rules.cost(size) <= Big:Free() then
			return size
		end
	end
	return 0
end

local function look()
	local Wild = ctx:Get("Wild")
	local best = nil
	if Wild and shelf.Mount:Lead() and shelf.Size() == 0 and not shelf.Mount:Busy() then
		local size = most()
		local at = shelf.Mount:Place().Position
		for _, it in Wild:Near(at, 40) do
			if Boo.look({ x = at.X, z = at.Z }, it) == "boo" and it.size < size then
				best = it
				break
			end
		end
	end
	if not best then
		hide()
	elseif not shown or shown.key ~= best.key then
		hide()
		shown = {
			key = best.key,
			stop = ctx:Get("Hud"):Offer("task_boo", {
				icon = "jump",
				x = best.x,
				z = best.z,
				up = best.studs + 2,
				at = function()
					local now = Wild:At(best.key)
					return now and now.Position
				end,
				reach = Boo.reach(best),
				order = 20,
				fn = function()
					ctx:Get("Big"):Tap(most())
				end,
			}),
		}
	end
end

local function boo(news: any)
	local stage = ctx.Stage
	local at = Vector3.new(news.x, shelf.Ground(news.x, news.z) + news.studs, news.z)
	stage.Sound:Play("cheer", { at = at, pitch = 1.5 })
	stage.Fx:Burst("stars", at, { size = 0.6 + news.studs * 0.06 })
	stage.Buzz("medium")
	if news.stars >= Boo.STARS * 2 then
		stage.Moment("bullseye", at)
	end
end

function Client.Init(context: any, itsShelf: any)
	ctx, shelf = context, itsShelf
	ctx.Net:On("Boo", boo)
	local wait = 0
	ctx:OnStep(function(dt: number)
		wait -= dt
		if wait <= 0 then
			wait = 0.25
			look()
		end
	end, { name = "Boo" })
	ctx.Bin:Add(hide)
end

return Client
