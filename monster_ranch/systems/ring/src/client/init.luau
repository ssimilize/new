--[[
	Ring, client: a fight on the screen. The server decides; here my thumb is answered in the same frame, and everything else is
	played on the beat (Show). Without a fight nothing of it exists. Cues: shared/Contract.luau.

	  Show      the beats of one fight, from the row and the clashes      Fighter   a monster in all its bodies
	  Clashes   the ten meetings as functions of time                     Ribbon    the lights that fly
	  Lens      the camera      Stand   the picture's space in the land   Spot      the ring of chalk that closes

	API
	  Ring:Fight() -> row | nil         my fight: a row of `fights`
	  Ring:Show() -> Show | nil         what one sees of it (hold takes the picture over from it)
	  Ring:Bows() -> row | nil          a wild one has bowed to her and waits
	  Ring:Help()                       I hold up the paw: from now on everybody may walk into my fight
	  Ring:Ask(user, cup) -> ok, why     another player: shall we? 3 or 8 Big for both. When she has asked me: yes. Who may invite me whom, and
	                                    the picture over a head, is folk's

	Begins with a prompt over the wild one that has bowed (Wild.Bowed), joins with one over a fight near me. Out: the button at
	the upper right, or Escape and B.
	Cues   Begins (row): before anything of it is seen, whoever has a page open closes it   Began (row)   Changed ()   Ended (won | nil)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Bar = require(script.Bar)
local Config = require(ReplicatedStorage.Systems.Ring.Config)
local Doors = require(script.Doors)
local Mirror = require(ReplicatedStorage.Systems.Ring.Mirror)
local Pour = require(script.Pour)
local Show = require(script.Show)
local Verdict = require(script.Verdict)

local Ring = {
	Name = "Ring",
	Dependencies = { "Big" },
	OptionalDependencies = { "Mount", "Land", "Wild", "Hud", "Powers", "Dew" },
}

local ctx: any
local show: any = nil
local bar: any = nil
local leaving: any = nil -- the stand of the last fight, while the plants hop home
local uid: string
local whole: any = nil -- the row as the server has it; the show sees it from my side (Mirror)
local early: { any } = {} -- clashes that came before the row
local pulled = -9 -- when B has pulled at the ribbon: the second time leaves
local doors: any = nil -- the prompts
local asks = false -- she has pressed "Again" while the last picture stood there
local hush = nil :: (() -> ())? -- takes the words of the end away
local pour: any = nil -- my lights for the monster of a friend, once mine has sat down
local backs: { () -> () } = {} -- what this fight has lent

function Ring:Fight(): any
	return show and show.row
end

function Ring:Show(): any
	return show
end

function Ring:Bows(): any
	return doors and doors.bowed or nil
end

local function answer(asks)
	local fight = show.row.id
	local mine = show
	task.spawn(function()
		local ok = ctx.Net:Request("Answer", { fight = fight, beat = asks.beat, size = asks.size })
		if not ok and show == mine and mine.answer and mine.answer.body == asks.size then
			mine:Back(asks.beat)
		end
	end)
end

-- A silhouette of the ladder, while a fight is on.
local function tap(size: number): boolean
	if not show then
		return false
	elseif show:Nosing() then
		return true -- a tie: every tap is a shove, wherever it lands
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

-- A tie: any tap, anywhere, on anything one plays with.
-- A letter for the chat is no shove.
local KEYS = { Keyboard = true }
local function writes(): boolean
	return UserInputService:GetFocusedTextBox() ~= nil
end

local TAPS = { Touch = true, MouseButton1 = true, Keyboard = true, Gamepad1 = true }

local function shove()
	local asks = show and show:Shove()
	if asks then
		local fight = show.row.id
		task.spawn(function()
			ctx.Net:Request("Shove", { fight = fight, beat = asks.beat, off = asks.off })
		end)
	end
end

-- A fight that waits for her: after a while a finger of light taps the right silhouette, twice, and then leaves her alone. Asked in every
-- frame, for a body may fall asleep under it: it never points at what she cannot take in this moment.
local pointing: number?, pointed, unpoint = nil, 0, nil :: (() -> ())?
local function point(size: number?, dt: number?)
	if size ~= pointing then
		pointing, pointed = size, 0
		if unpoint then
			unpoint()
			unpoint = nil
		end
	end
	local Hud = ctx:Get("Hud")
	if not size or not dt or not (Hud and Hud.Finger) then
		return
	end
	pointed += dt
	local turn = Config.POINT + Config.POINTS
	local up = pointed < 2 * turn and pointed % turn >= Config.POINT
	if up and not unpoint then
		unpoint = Hud:Finger("tap", size)
	elseif not up and unpoint then
		unpoint()
		unpoint = nil
	end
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
			local ok = ctx.Net:Request("Swap", { fight = mine.row.id, id = id })
			mine:Swapped(beat, index, ok)
			if
				ok
				and mine == show
				and mine.beat == beat
				and mine.named == index
				and mine:Side().stands > 0
			then
				tap(0) -- she hops in as a kitten, and that is the answer
			end
		end)
	end
end

-- Mine has sat down: a light of mine for the monster of a friend. It flies at once; if her hands are full it comes back.
local function lend(to: string)
	local mine = show
	local other = mine and mine.row.sides[to]
	if not other then
		return
	elseif ctx:Get("Big"):Free() < 1 then
		ctx.Stage.Sound:Play("size.no", { body = 0 })
		return
	end
	ctx.Stage.Sound:Play("light.fly", { count = 1 })
	ctx.Stage.Buzz("light")
	mine:Lent(uid, to)
	task.spawn(function()
		if not ctx.Net:Request("Lend", { fight = mine.row.id, user = other.user }) and show == mine then
			mine:Lent(uid, to, true)
			ctx.Stage.Sound:Play("size.no", { body = 0 })
		end
	end)
end

-- One of my silhouettes wears a small heart: that is how this one would love to be beaten. When it pops in that body the heart
-- flies into its chest. One heart a fight: every heart that flies counts (D165). Read well a second time it only dances: it will leave
-- a treat behind when she holds it.
local function love(size: any, Hud: any)
	local mine = show
	if not (Hud and Hud.Heart) or not size or mine.max == 0 then
		return
	end
	Hud:Heart(size)
	table.insert(backs, function()
		Hud:Heart(nil)
	end)
	local flown = false
	mine.Loves = function(hearts: number?)
		if not hearts then
			if mine.max == 0 then -- a kitten: there is nothing left to win with it
				Hud:Heart(nil)
			end
			return
		elseif flown then
			ctx.Stage.Sound:Voice(mine.row.foe.line, "happy", { body = mine.its, at = mine:Chest() })
			mine.it:Act("dance", 1.2)
			return
		end
		flown = true
		Hud:Love(function(): Vector2?
			local camera = Workspace.CurrentCamera
			local at = camera and show == mine and camera:WorldToScreenPoint(mine:Chest())
			return if at and at.Z > 0 then Vector2.new(at.X, at.Y) else nil
		end, function()
			if show ~= mine then
				return
			end
			Hud:Heart(nil)
			local it, stage = mine.it, ctx.Stage
			stage.Fx:Burst("hearts", mine:Chest(), { size = math.max(0.5, it.tall / 8) })
			stage.Sound:Play("heart")
			stage.Sound:Voice(mine.row.foe.line, "happy", { body = mine.its, at = mine:Chest() })
			it:Act("shy", 0.8)
		end)
	end
end

-- What this stuff does, as a strip of small bodies over its head: when she has just learnt it, and at the start of every later fight.
local PICTURES = { ink = 2, fluff = 2, moon = 2, jelly = 4, film = 4 } -- of the strip (hud, Trick.luau); all others three
local function strip(new: boolean)
	local mine, Hud = show, ctx:Get("Hud")
	if not (Hud and Hud.Trick) then
		return
	end
	local foe, me = mine.row.foe, mine:_me()
	table.insert(
		backs,
		Hud:Trick({
			Stuff = foe.stuff,
			Line = foe.line,
			Mine = me and me.fighter.line or nil,
			Again = function(): number -- another one: a new question begins, now is when it helps to know
				return mine.beat
			end,
			Over = function(): Vector2?
				local camera = Workspace.CurrentCamera
				local at = camera
					and show == mine
					and camera:WorldToScreenPoint(mine.stand:World(mine.it:Head()))
				return if at and at.Z > 0 then Vector2.new(at.X, at.Y) else nil
			end,
		})
	)
	ctx.Stage.Sound:Play(if new then "learnt" else "learnt.again", { count = PICTURES[foe.stuff] or 3 })
end

local function begin(row)
	if leaving then
		leaving:Destroy()
		leaving = nil
	end
	local Hud, Mount = ctx:Get("Hud"), ctx:Get("Mount")
	ctx.Cue:Publish("Begins", row)
	if Hud then
		Hud:Quiet("fight", true)
	end
	show = Show.new(ctx, uid, row)
	bar = Bar.new(ctx, show, {
		Power = power,
		Swap = swap,
		Leave = function()
			Ring:Pull()
		end,
	})
	show.Changed = function()
		bar:Refresh()
		ctx.Cue:Publish("Changed")
	end
	local most = show:Side().most
	show.Landed = function(lent)
		-- The first lights of her life, or those of a friend: a house glows on the ladder until she takes it.
		local now = show:Side().most
		if (lent or show:First()) and Hud and Hud.Lit and now > most then
			bar:Refresh()
			Hud:Lit(now)
			ctx.Stage.Sound:Play("shape.lit", { body = now, first = true })
		end
		most = now
	end
	love(show:Side().love, Hud)
	asks, hush = false, nil
	show.Verdict = function(how)
		local mine = show
		local off
		off, hush = Verdict.show(ctx, Verdict.says(how, Verdict.name(mine.row), mine.row), function()
			asks = true
			ctx.Stage.Sound:Play("ring.pick", { body = 0 })
		end)
		table.insert(backs, off)
		if Hud then -- nothing is chosen any more: the ladder, the power and the bench step aside
			Hud:Quiet("held", true)
			table.insert(backs, function()
				Hud:Quiet("held", false)
			end)
		end
	end
	-- One thing at a time: first who has won, and when that has been read, what this stuff does.
	show.Learnt = function()
		local mine = show
		task.delay(Config.READ, function()
			if show == mine then
				if hush then
					hush()
				end
				strip(true)
			end
		end)
	end
	local known = ctx.Store:Get("profile.Ring.tricks")
	if row.foe.trick and known and known[row.foe.stuff] then
		strip(false)
	end

	for _, event in early do
		if event.fight == row.id then
			show:Beat(Mirror.beat(event, whole, uid))
		end
	end
	table.clear(early)
	if Mount then
		Mount:Take("ring")
	end
	if Mount and Mount.Veil then -- whoever fights here is in my picture already
		Mount:Veil("ring", function(user)
			return show ~= nil and show.row.sides["u" .. user] ~= nil
		end)
	end
	if Mount and Mount.Stand then
		Mount:Stand(show:Hero())
	end
	local Wild = ctx:Get("Wild")
	if Wild and Wild.Veil then -- no giant behind two kittens
		Wild:Veil("ring", function(row)
			return show ~= nil and show:Looms(row)
		end)
	end

	-- The ladder says what may be taken in this beat, and the first time what wins.
	local Big = ctx:Get("Big")
	if Big.LendLadder then
		local live = bar.live
		table.insert(
			backs,
			Big:LendLadder({
				Line = live.line,
				Size = live.size,
				Free = live.free,
				State = function(size)
					return live.states[size + 1]()
				end,
				Wants = live.hint,
			})
		)
	end
	pour = Pour.new(ctx, show, lend)
	ctx.Cue:Publish("Began", row)
end

function Ring:Ask(user: number, cup: number): (boolean, any)
	return ctx.Net:Request("Duel", { user = user, cup = cup })
end

-- The paw of the wheel. Anywhere else than in a fight of mine it is just a sign, and nobody is asked.
function Ring:Help()
	if show and not show.over then
		task.spawn(function()
			ctx.Net:Request("Help")
		end)
	end
end

-- Out of it: her monster is with her again, the wild one runs off. Nothing is lost but the fight.
function Ring:Leave()
	local mine = show
	if mine and not mine.over then
		task.spawn(function()
			ctx.Net:Request("Flee", { fight = mine.row.id })
		end)
	end
end

-- The way out is asked for twice, by a thumb as by a key: the first time the ribbon only comes down.
function Ring:Pull()
	local now = os.clock()
	if now - pulled < Config.TWICE then
		Ring:Leave()
	end
	pulled = now
	bar:Pull(Config.TWICE)
end

-- Is a body still an egg on this phone? Then the bow waits for it (server: Config.STAY at most), and begins as soon as it is there.
local function stay(mine)
	if mine.here or mine.row.beat > 1 or mine.over then
		return
	elseif mine:Ready() then
		mine.here = true
		if not mine.stays then
			return
		end
	elseif mine.stays then
		return
	end
	mine.stays = true
	local here = mine.here == true
	task.spawn(function()
		ctx.Net:Request("Stay", { fight = mine.row.id, here = here })
	end)
end

local function finish()
	local old = show

	show = nil
	pour:Destroy()
	pour = nil
	point(nil)
	bar:Destroy()
	bar = nil
	for _, back in backs do
		back()
	end
	table.clear(backs)
	local Hud, Mount, Wild = ctx:Get("Hud"), ctx:Get("Mount"), ctx:Get("Wild")
	if Hud then
		Hud:Quiet("fight", false)
	end
	if Wild and Wild.Veil then
		Wild:Veil("ring", nil)
	end

	if Mount then
		if Mount.Veil then
			Mount:Veil("ring", nil)
		end
		if Mount.Stand then
			Mount:Stand(nil)
		end
		Mount:Give("ring")
	end
	old:Destroy(0.35)
	leaving = old.stand
	if old.row.again and old.how then
		doors:Again(old.row.foe.key, old.row.foe.body, asks)
	end
	ctx.Cue:Publish("Ended", if old.over and old.over ~= "both" then old.over == "us" else nil)
end

local function watch(fights)
	local mine = nil
	for _, row in fights or {} do
		if row.sides[uid] then
			if show and row.gone and row.id == show.row.id then
				-- Of whoever has left there is nothing in the row any more: they are seen as they stood there.
				mine = table.clone(show.row)
				mine.away, mine.gone, mine.over, mine.again = true, row.gone, "left", false
			else
				mine = Mirror.row(row, uid)
				whole = row
			end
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
	doors:Fights(fights or {}, uid)
end

function Ring.Init(context)
	ctx = context
	uid = "u" .. ctx.Player.UserId
	ctx.Net:On("Sees", function(event)
		if show and event.fight == show.row.id then
			show:Sees(event)
		end
	end)
	ctx.Net:On("Lent", function(event)
		if show and event.fight == show.row.id and event.from ~= uid then
			show:Lent(event.from, event.to)
		end
	end)
	ctx.Net:On("Nose", function(event)
		if show and event.fight == show.row.id then
			show:Nose(Mirror.nose(event, whole, uid))
		end
	end)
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
	Big:Fingers("Ring", function(input, by)
		return pour ~= nil and pour:Take(input, by)
	end)
	doors = Doors.new(ctx, Config)
	ctx.Store:Watch("global.Ring.fights", watch)

	ctx.Bin:Add(UserInputService.InputBegan:Connect(function(input, taken)
		if
			show
			and not taken
			and (input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Backspace)
			and not show:Nosing()
		then
			Ring:Pull()
		elseif
			show
			and TAPS[input.UserInputType.Name]
			and not (KEYS[input.UserInputType.Name] and (taken or writes()))
		then
			shove()
		end
	end))
	ctx:OnStep(function(dt)
		if show then
			hide()
			stay(show)
			show:Step(dt * ctx.Stage.Time(), ctx:Now())
			point(show:Wants(), dt)
			pour:Step(dt)
		elseif leaving and not leaving:Step(dt) then
			leaving:Destroy()
			leaving = nil
		end
	end, { name = "Ring" })
end

return Ring
