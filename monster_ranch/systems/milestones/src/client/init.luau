--[[
	Milestones, client: the shelf on the ranch, what happens when something new comes to it, and the book behind it.

	Reads     profile.Milestones { got, now }, session.Ranch.plot, global.Ranch.plots.p<n>.cups
	Actions   Code
	Screens   Book (opened from the shelf and from More)
	API       Milestones:OpenMore()    Milestones:MoreNew() -> boolean, Live-aware

	A medal never interrupts: it waits until the player stands at home and nothing else goes on. Then the thing drops onto the
	shelf, and a line says what it was.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Sky = require(ReplicatedStorage.Content.Sky)
local shared = ReplicatedStorage.Systems.Milestones
local Config = require(shared.Config)
local Medals = require(shared.Medals)
local Rules = require(shared.Rules)

local Shelf = require(script.Shelf)
local Words = require(script.Words)

local Milestones = { Name = "Milestones", Screens = { "Book" } }

local LOOK = 0.7 -- seconds between looks at the neighbours
local PATIENCE = 3 -- seconds a new medal waits for its thing, at most

local ctx: any
local mine: any
local others: { [string]: any } = {}
local shown: { [string]: number }? = nil -- what lies on the shelf already
local fresh = Live.Value(false)
local calm, since, late = 0, 0, 0
local step5 = false -- a step after the opening is going on

local function got(): { [string]: number }
	return ctx.Store:Get("profile.Milestones.got") or {}
end

-- May something be shown now?
local function quiet(): boolean
	local opening = ctx.Store:Get("profile.Opening")
	local Flight = ctx:Get("Flight")
	return ctx.UI.Hud.Now() == "ranch"
		and ctx.Router:Current() == nil
		and not step5
		and not (opening and not opening.done)
		and not (Flight and Flight:Busy())
end

local function news(dt: number)
	local now = got()
	local before = shown :: any
	local list = {}
	local things = { "toon/mile_frame", "toon/mile_pennant" }
	for _, family in Medals.List do
		for _, ladder in family.ladders do
			for step = (before[ladder.stat] or 0) + 1, now[ladder.stat] or 0 do
				table.insert(list, { ladder = ladder, step = step })
				table.insert(things, "toon/mile_cup_" .. family.id)
			end
		end
	end
	if #list == 0 then
		return
	end
	-- What nobody has won yet is not on this phone: it is asked for now, and falls when it is here.
	late += dt
	if not ctx.World.Kit:Expect(things) and late < PATIENCE then
		return
	end
	late = 0
	shown = table.clone(now)
	mine:Cups(Rules.cups(now))
	mine:Got(now)
	fresh(true)
	ctx.Stage.Sound:Play("unlock")
	ctx.Stage.Buzz("medium")
	-- Of one ladder only the last step is named.
	local names = {}
	for index, medal in list do
		local after = list[index + 1]
		if not after or after.ladder ~= medal.ladder then
			table.insert(names, medal)
		end
	end
	if #names > Config.SHOW then
		ctx.UI.Toast({ Text = { "%d new medals!", #list }, Icon = "trophy", Kind = "good" })
		return
	end
	for _, medal in names do
		ctx.UI.Toast({
			Text = Words.long(ctx.UI, medal.ladder, medal.step),
			Icon = medal.ladder.icon,
			Kind = "good",
		})
	end
end

-- The shelves of whoever lives near.
local function neighbours()
	local own = "p" .. (ctx.Store:Get("session.Ranch.plot") or 1)
	local root = ctx.Player.Character and ctx.Player.Character.PrimaryPart
	local plots = ctx.Store:Get("global.Ranch.plots") or {}
	for index = 1, Sky.PLOTS do
		local key = "p" .. index
		local row = plots[key]
		local near = root and (root.Position - Sky.plot(index).Position).Magnitude < Config.NEAR
		local want = key ~= own and row and row.cups and near
		local other = others[key]
		if other and (not want or other.user ~= row.user) then
			other.shelf:Destroy()
			others[key] = nil
		elseif want then
			if not other then
				other = { shelf = Shelf.new(ctx, Sky.plot(index), false), user = row.user }
				others[key] = other
				other.shelf:Cups(row.cups, true)
				other.cups = row.cups
			elseif other.cups ~= row.cups then
				other.cups = row.cups
				other.shelf:Cups(row.cups)
			end
		end
	end
end

local function step(dt: number)
	mine:Step(dt)
	for _, other in others do
		other.shelf:Step(dt)
	end
	calm = if quiet() then calm + dt else 0
	if calm > Config.SETTLE and mine:Ready() then
		news(dt)
	end
	since += dt
	if since > LOOK then
		since = 0
		neighbours()
	end
end

function Milestones:OpenMore()
	fresh(false)
	ctx.Router:Open("Book")
end

function Milestones:MoreNew(): boolean
	return fresh()
end

function Milestones.Init(context)
	ctx = context
end

function Milestones.Start()
	ctx.Cue:Subscribe("Opening.Step", function(_, on)
		step5 = on == true
	end)
	ctx.Store:WhenReady(function()
		mine = Shelf.new(ctx, Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1), true)
		-- What was reached before this visit lies there already.
		shown = table.clone(got())
		mine:Cups(Rules.cups(shown :: any), true)
		mine:Got(shown, true)
		ctx.Bin:Add(ctx.UI.Touch({
			At = mine.Middle,
			Size = 15,
			Far = 130,
			Near = 16,
			Icon = "trophy",
			Name = "Medals",
			Do = function()
				ctx.Stage.Sound:Play("page")
				Milestones:OpenMore()
			end,
		}))
		ctx.Bin:Add(function()
			mine:Destroy()
			for _, other in others do
				other.shelf:Destroy()
			end
		end)
		ctx:OnStep(step, { name = "Milestones" })
	end)
end

return Milestones
