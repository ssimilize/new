--[[
	Ring, client: a fight on the screen. The server decides; here my thumb is answered in the same frame, and everything else is
	played on the beat (Show). Without a fight nothing of it exists. Cues: shared/Contract.luau.

	  Show      the beats of one fight, from the row and the clashes      Fighter   a monster in all its bodies
	  Clashes   the ten meetings as functions of time                     Ribbon    the lights that fly
	  Lens      the camera      Stand   the picture's space in the land   Spot      the ring of chalk that closes

	API
	  Ring:Fight() -> row | nil         my fight: a row of `fights`
	  Ring:Show() -> Show | nil         what one sees of it (hold takes the picture over from it)
	Cues   Began (row)   Changed ()   Ended (won | nil)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bar = require(script.Bar)
local Mirror = require(ReplicatedStorage.Systems.Ring.Mirror)
local Show = require(script.Show)

local Ring = {
	Name = "Ring",
	Dependencies = { "Big" },
	OptionalDependencies = { "Mount", "Land", "Wild", "Hud", "Powers" },
}

local ctx: any
local show: any = nil
local bar: any = nil
local uid: string
local whole: any = nil -- the row as the server has it; the show sees it from my side (Mirror)
local early: { any } = {} -- clashes that came before the row

function Ring:Fight(): any
	return show and show.row
end

function Ring:Show(): any
	return show
end

local function answer(asks)
	local fight = show.row.id
	local mine = show
	task.spawn(function()
		local ok =
			ctx.Net:Request("Answer", { fight = fight, beat = asks.beat, size = asks.size, off = asks.off })
		if not ok and show == mine and asks.off ~= Show.ITSELF then
			mine:Back(asks.beat)
		end
	end)
end

-- A silhouette of the ladder, while a fight is on.
local function tap(size: number): boolean
	if not show then
		return false
	end
	local asks = show:Tap(size)
	if asks then
		asks.size = size
		ctx.Stage.Sound:Play("ring.pick", { body = size })
		answer(asks)
	else
		ctx.Stage.Sound:Play("size.no", { volume = 0.5 })
	end
	return true
end

-- Her power, before the answer: the server hears it first.
local function power()
	local mine, beat = show, show and show:Power()
	if beat then
		ctx.Stage.Band:RingPower()
		task.spawn(function()
			if not ctx.Net:Request("Power", { fight = mine.row.id, beat = beat }) then
				mine:PowerBack(beat)
			end
		end)
	end
end

local function swap(index: number)
	local mine, beat = show, show and show:Swap(index)
	if beat then
		local id = mine:Team()[index].id
		task.spawn(function()
			ctx.Net:Request("Swap", { fight = mine.row.id, id = id })
			if mine == show and mine:Side().stands then
				tap(0) -- she hops in as a kitten, and that is the answer
			end
		end)
	end
end

local function begin(row)
	show = Show.new(ctx, uid, row)
	bar = Bar.new(ctx, show, { Power = power, Swap = swap })
	show.Changed = function()
		bar:Refresh()
		ctx.Cue:Publish("Changed")
	end
	for _, event in early do
		if event.fight == row.id then
			show:Beat(Mirror.beat(event, whole, uid))
		end
	end
	table.clear(early)
	local Hud, Mount = ctx:Get("Hud"), ctx:Get("Mount")
	if Hud then
		Hud:Quiet("fight", true)
	end
	if Mount then
		Mount:Take("ring")
	end
	ctx.Cue:Publish("Began", row)
end

local function finish()
	local old = show
	show = nil
	bar:Destroy()
	bar = nil
	local Hud, Mount = ctx:Get("Hud"), ctx:Get("Mount")
	if Hud then
		Hud:Quiet("fight", false)
	end
	if Mount then
		Mount:Give("ring")
	end
	old:Destroy(0.35)
	ctx.Cue:Publish("Ended", if old.over then old.over == "us" else nil)
end

local function watch(fights)
	local mine = nil
	for _, row in fights or {} do
		if row.sides[uid] then
			mine = Mirror.row(row, uid)
			whole = row
		end
	end
	if show and (not mine or mine.id ~= show.row.id) then
		finish()
	end
	if mine and not show then
		begin(mine)
	elseif mine then
		show:Row(mine)
	end
end

function Ring.Init(context)
	ctx = context
	uid = "u" .. ctx.Player.UserId
	ctx.Net:On("Beat", function(event)
		if show and event.fight == show.row.id then
			show:Beat(Mirror.beat(event, whole, uid))
		else
			table.insert(early, event)
			if #early > 4 then
				table.remove(early, 1)
			end
		end
	end)
end

-- The bodies the world has of us two: they stand in the picture now, so not in the meadow as well.
local function hide()
	local key = show.row.foe.key
	local Wild, Mount = ctx:Get("Wild"), ctx:Get("Mount")
	local far = CFrame.new(0, -9000, 0)
	local wild = Wild and key and Wild:Body(key)
	if wild then
		wild:Place(far)
	end
	local mine = Mount and Mount:Body()
	if mine then
		mine:Place(far)
	end
end

function Ring.Start()
	local Big = ctx:Get("Big")
	Big:OnTap("Ring", tap)
	ctx.Store:Watch("global.Ring.fights", watch)
	ctx:OnStep(function(dt)
		if show then
			hide()
			local asks = show:Step(dt * ctx.Stage.Time(), ctx:Now())
			if asks then
				answer(asks)
			end
		end
	end, { name = "Ring" })
end

return Ring
