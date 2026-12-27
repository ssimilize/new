--[[
	Hud, client: the edge of the screen, the one prompt, the marks, and the Kit: the cloth everything on the glass is sewn
	from. Get it with ctx:Get("Hud"). Cues: shared/Contract.luau. With pictures: README.md.

	API
	  Hud.Kit
	      the parts for every page and control (Kit/init.luau)
	  Hud:Put(id, build: (info) -> gui, { Back = fn }?) -> () -> ()
	      a control into its place (Places.luau); -> takes it away. info = { mirror, centre }: is the thumb on the left, and
	      where the middle of its bow is, in points from its corner. Built again when that changes.
	      A newer one in the same place covers the one there, which comes back (built anew) when the newer goes; four are kept.
	      Back: what B and Backspace do there. What waits for an answer is chosen by itself with a pad (Answer.luau)
	  Hud:Door(leave) -> () -> ()
	      the way out of something that holds her: the ribbon in the upper right. For activities it is there by itself
	  Hud:Offer(id, offer) -> () -> ()
	      { icon, art?, picture?, x, z, y?, at = fn() -> Vector3?, up?, reach?, order?, fn, new? }: on the button, instead of the
	      icon, art = fn(side) -> gui (somebody's face) or picture = { line, form, coat?, stuff? } (a monster looks out);
	      one prompt is shown, highest order, then nearest
	  Hud:Mark(id, mark) -> () -> ()
	      { icon, x, z, y?, at?, up?, till?, order?, colour?, when? }: three at most, one of each: when = "now" (nothing said),
	      "today", "week". Highest order, then the newest; but one she is running to stays until she is there or has not come
	      nearer for ten seconds. Only order 9 goes before it: what she has asked for herself, what has to be done this moment
	  Hud:Quiet(why, on)
	      a film, a fight, a page, "build": only what Places says stays. "fight", "film", "dream", "hold", "build", "task" have own rules,
	      "over" (a fight is: who has won, and Again) too. By itself: a page;
	      "task" while an activity has me, "game" the same for a play that keeps nothing in Mount:Busy(); "held" while Mount:Busy() has a reason that says nothing here
	  Hud:Find(id) -> gui?
	      the control in this place, for what flies into it
	  Hud:Where() -> Vector3?      where I am        Hud:Lead() -> { id, line, ... }?     whom I ride
	  Hud:Marks() -> { { x, z, icon, colour } }      the pins that are shown, for the map
	  Hud:Grow(size | nil)              the story would like her larger: a finger taps that silhouette once, for six
	                                    seconds, when it helps (shared/Grow says when not)
	  Hud:Goal({ x, z, y?, icon? } | nil)      the next thing of the story: nothing while she can see it, else a little light
	                                    (or the picture of what waits there) at the edge of the screen, with an arrow that shows
	                                    the way, never on a thumb or a face. It stays with one place until she is there
	  Hud:Hide(user)      somebody I do not want to see: no signs, asks, joining, boarding, gate, in both directions
	  Hud:Hidden(player, other) -> boolean      is it so between these two? One of them is me. The same call is on the server
	  Hud:Pal(user) -> Vector3?, why      where a friend on Roblox is, also far away; why: nobody can go there now (Pals.luau)
	  Hud:Pals() -> { { user, uid, why } }   Hud:Go(user)   Hud:Call()   Hud:Face{ User, Side, Friend }     her picture; to her; "come!"
	  Hud:Knows(land) -> boolean   have I been there, or found somebody who lives there?   Hud:Found(line) -> boolean
	  Hud:Lit(size)
	      the great moment of the ladder: this size glows for the first time (0 to 3). It glows until it is taken
	  Hud:Heart(size | nil, foe?)
	      a wild fight: this silhouette wears the small beating heart, so it would love to be beaten; nil: nobody does.
	      foe = { Left = fn() -> number, Got = fn() -> number, Over = fn() -> Vector2? }: over its head (pixels) hang as many
	      dark hearts as it has Bigs to lose, and those it has got (Wishes.luau)
	  Hud:Love(where: () -> Vector2?, done?)
	      a hit in that body: the heart jumps off the ladder and flies there (pixels, as AbsolutePosition), then done();
	      from there it hops into the first dark one over its head
	  Hud:Finger(kind, where?, wait?) -> () -> ()
	      a finger of light shows "drag" or "tap" to somebody who does nothing. where: 0 to 3 = that silhouette,
	      fn() -> Vector2? = pixels, nothing = where the steering thumb lies. Gone while anything moves (Finger.luau)
	  Hud:Trick{ Stuff, Line, Mine?, Over = fn() -> Vector2?, Again = fn() -> number } -> () -> ()
	      the habit of a stuff as a strip of silhouettes: a thought bubble over its head (pixels) for 2 s, then small beside it
	  Hud:TrickCard{ Stuff, Known, Wide?, High?, Line?, Mine? } -> gui      the same for the page of nine (162 by 58 points)
	  Hud:Gift{ Art = fn(side) -> gui, Text, Do, Icon?, Key? }
	      something she can put on: its picture, its name, one button; one after the other, when nothing else has the screen
	  Hud:Weather{ Made = fn() -> { [coat] = count }, Thanks = fn() -> number } -> gui, 510 by 194
	      the last page of the book: ten clouds, those one has made are dyed (Weather.luau)
	  Hud:Toast{ Text, Icon?, Seconds? }
	  Hud:Path({ Text, Icon } | nil)       what comes now, in words: it stays until the next one (story, while the beginning lasts)
	      a woven label comes down for a moment; the same words twice are one
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Live = require(ReplicatedStorage.Packages.Live)

local Kit = require(script.Kit) :: any
local Places = require(script.Places) :: any
local World = require(script.World) :: any
local Finger = require(script.Finger) :: any
local Wishes = require(script.Wishes) :: any
local Answer = require(script.Answer) :: any
local Ask = require(script.Ask) :: any
local Weather = require(script.Weather) :: any
local Keys = require(script.Keys) :: any
local Trick = require(script.Trick) :: any
local Gift = require(script.Gift) :: any
local Roblox = require(script.Roblox) :: any
local Pals = require(script.Pals) :: any
local Sides = require(script.Sides) :: any

local Lands = require(ReplicatedStorage.Content.Lands) :: any
local Fits = require(ReplicatedStorage.Systems.Hud.Fits) :: any
local Grow = require(ReplicatedStorage.Systems.Hud.Grow) :: any
local Sizes = require(ReplicatedStorage.Content.Big) :: any
local Stuffs = require(script.Kit.Stuffs) :: any

local Hud = { Name = "Hud", Kit = Kit, Roblox = Roblox, Screens = { "Map", "Settings", "Photo" } }

local ctx: any
local Env: any, Make: any, Motion: any
local layer: any
local world: any
local finger: any, wishes: any, answer: any, trick: any, gift: any, pals: any
local puts: { [string]: any } = {}
local quiet: { [string]: boolean } = {}
local ask: any = nil -- the question (Ask.luau)
local under: { [string]: { any } } = {} -- what a newer one in its place has covered, oldest first
local KEPT = 4
local info = Live.Value(nil :: any) -- { mirror, centre }

-- A piece of the hud belongs to the hud, not to the effect that happens to ask for it.
local function free(fn: () -> ())
	task.spawn(fn)
end

local function scaleOf(): number
	return layer.UIScale.Scale
end

local function sizeOf(): Vector2
	return layer.AbsoluteSize / scaleOf()
end

-- Nobody to ride and nobody who waits: then there are no sizes either. In a fight and in the first film the ladder is lent.
local function alone(): boolean
	local Friends, Mount = ctx:Get("Friends"), ctx:Get("Mount")
	if not Friends or quiet.fight or quiet.dream then
		return false
	end
	return #Friends:Team() == 0 and not (Mount and Mount:Lead())
end

local function hushed(id: string): boolean
	local place = Places[id]
	if place and place.friend and alone() then
		return true
	end
	for why in quiet do
		if not (place and place.stays and place.stays[why]) then
			return true
		end
	end
	return false
end

-- Where the middle of the thumb's bow is, from its corner: on Roblox's own jump button, when there is one.
local function centreOf(): Vector2
	local screen = layer.AbsoluteSize
	if not UserInputService.TouchEnabled then
		return Vector2.new(52, 46)
	elseif math.min(screen.X, screen.Y) <= 500 then
		return Vector2.new(60, 55) / scaleOf()
	end
	return Vector2.new(110, 150) / scaleOf()
end

local function thumb(): Rect?
	local put = puts.ladder
	if not put or put.out > 0.5 then
		return nil
	end
	local size, whole = put.root.Size, sizeOf()
	local wide, high = size.X.Offset, size.Y.Offset
	local power = puts.power
	if power and power.root and power.out < 0.5 then -- it sits on top
		high += power.root.Size.Y.Offset + 4
	end
	local x = if info().mirror then 0 else whole.X - wide
	return Rect.new(x, whole.Y - high, x + wide, whole.Y)
end

-- Where Roblox's own stick and jump button lie, in points; none without a touch screen.
local function fingers(): { Rect }
	if not UserInputService.TouchEnabled then
		return {}
	end
	local screen, scale, whole = layer.AbsoluteSize, scaleOf(), sizeOf()
	local small = math.min(screen.X, screen.Y) <= 500
	local stick = (if small then Vector2.new(130, 120) else Vector2.new(260, 260)) / scale
	local jump, half = whole - centreOf(), (if small then 40 else 65) / scale
	local left = Env.peek(ctx.Prefs.LeftHanded) == true -- then Sides has moved them to the other side
	if left then
		jump = Vector2.new(whole.X - jump.X, jump.Y)
	end
	local x = if left then whole.X - stick.X else 0
	return {
		Rect.new(x, whole.Y - stick.Y, x + stick.X, whole.Y),
		Rect.new(jump.X - half, jump.Y - half, jump.X + half, jump.Y + half),
	}
end

-- All that a pointer must leave free: the thumbs, every button that stands on the glass, the words at the top.
local function glass(): { Rect }
	local boxes = fingers()
	for id, put in puts do
		if put.root and put.out < 0.5 and id ~= "toast" then
			local function add(gui: any)
				if (gui:IsA("GuiButton") or id == "path" and gui == put.root) and gui.Visible then
					local at, size =
						(gui.AbsolutePosition - layer.AbsolutePosition) / scaleOf(),
						gui.AbsoluteSize / scaleOf()
					table.insert(boxes, Rect.new(at.X - 3, at.Y - 3, at.X + size.X + 3, at.Y + size.Y + 3))
				end
			end
			add(put.root)
			for _, one in put.root:GetDescendants() do
				add(one)
			end
		end
	end
	return boxes
end

local function arrange(put: any)
-- Where words of this width stand at the top: between the team and the map when there is room, else below them.
local function middle(wide: number, high: number): (number, number)
	local whole, team = sizeOf(), puts.team
	local from = if team
			and team.root
			and team.out < 0.5
		then team.root.Position.X.Offset + team.root.Size.X.Offset
		else 0
	local to = whole.X - 76
	if whole.X / 2 - wide / 2 >= from + 8 then
		return whole.X / 2, high
	elseif to - from >= wide + 16 then
		return (from + to) / 2, high
	end
	return whole.X / 2, 92
end

	local place = Places[put.id]
	local root = put.root
	if not root then
		return
	end
	elseif place.middle then
		local x, y = middle(root.Size.X.Offset, place.off.Y)
		root.AnchorPoint = Vector2.new(0.5, 0)
		root.Position = UDim2.fromOffset(x, y + place.hides.Y * put.out)
		root.Visible = put.out < 0.98 and not (gift and gift.Open()) -- a card comes down over it
		return
	local other = quiet.fight and place.fight or place
	local at, off, hides = other.at, other.off, place.hides
	if place.thumb and Env.peek(info).mirror then
		at, hides = Vector2.new(1 - at.X, at.Y), Vector2.new(-hides.X, hides.Y)
	end
	local inward = Vector2.new(if at.X > 0.5 then -1 else 1, if at.Y > 0.5 then -1 else 1)
	if place.over then
		local ladder = puts.ladder
		off += Vector2.new(0, if ladder and ladder.root then ladder.root.Size.Y.Offset - 4 else 8)
	end
	if other.bar then -- beside Roblox's own buttons
		off += Vector2.new((Env.topbar().Min.X - layer.AbsolutePosition.X) / scaleOf(), 0)
	end
	local p = off * inward + hides * put.out
	root.AnchorPoint = at
	root.Position = UDim2.new(at.X, p.X, at.Y, p.Y)
	root.Visible = put.out < 0.98
end

local function everything()
	for _, put in puts do
		arrange(put)
	end
end

local function fit()
	Kit.Fit(layer.AbsoluteSize, scaleOf())
	local mirror = ctx.Prefs.LeftHanded() == true
	local centre = centreOf()
	local now = Env.peek(info)
	if not now or now.mirror ~= mirror or (now.centre - centre).Magnitude > 0.5 then
		info({ mirror = mirror, centre = centre })
	end
	everything()
end

-- everything goes where it belongs now
local function settle()
	for id, put in puts do
		local out = if hushed(id) then 1 else 0
		if put.spring and put.goal ~= out then
			put.goal = out
			put.spring:To(out)
		end
	end
end

-- The letter of its key on a button, for who plays with a keyboard; X and the like for a pad.
local function tag(button: any, code: Enum.KeyCode, pad: string?, beside: boolean)
	Make.adopt(button, {
		function()
			local typing = Keys.typing(Env)
			if not typing and not (pad and Env.Pad()) then
				return nil
			end
			return Kit.Label({
				Name = "Key",
				Text = if typing then Keys.letter(code) else pad,
				Raw = true,
				Tall = if beside then 8 else 10,
				AnchorPoint = Vector2.new(if beside then 1 else 0.5, 0.5),
				Position = if beside then UDim2.new(0, 2, 0.5, 0) else UDim2.new(0, 6, 1, -8), -- a face stays free
				ZIndex = 8,
			})
		end,
	})
end

function Hud:Put(id: string, build: (any) -> any, how: any?): () -> ()
	if not Places[id] then
		local why = "Hud:Put: there is no place called "
			.. tostring(id)
			.. " (systems/hud/src/client/Places.luau)"
		task.spawn(error, why) -- heard also when the caller has wrapped it in a pcall: the wheel was silent for a day
		error(why, 2)
	end
	local put: any = { id = id, out = 1, back = how and how.Back }
	local destroy: (() -> ())?
	-- off the glass, for good or until the newer one goes
	local function down()
		answer.gone(put)
		if destroy then
			destroy()
			destroy = nil
		end
		if id == "skip" then
			Roblox.film(false)
		end
	end
	function put.up()
		puts[id] = put
		put.root, put.spring, put.goal, put.out = nil, nil, nil, 1
		if id == "skip" then
			Roblox.film(true)
		end
		free(function()
			destroy = Make.mount(nil, function()
				put.spring = Motion.spring(1, 2.4, 0.66, function(out)
					put.out = out
					arrange(put)
				end)
				Live.Effect(function()
					local now = info()
					Live.Untrack(function()
						put.root = build(now)
						put.root.ZIndex = 2
						for name, code in Places[id].keys or {} do
							local button = if name == ""
								then put.root
								else put.root:FindFirstChild(name, true)
							if button then
								tag(button, code, Places[id].pad, name ~= "")
							end
						end
						put.root.Parent = layer
						return nil
					end)
					put.root:GetPropertyChangedSignal("Size"):Connect(everything)
					arrange(put)
				end)
				return nil
			end)
			settle()
			everything()
		end)
	end
	function put.remove()
		local stack = under[id]
		if puts[id] ~= put then -- covered, or gone already
			local at = stack and table.find(stack, put)
			if at then
				table.remove(stack, at)
			end
			return
		end
		puts[id] = nil
		down()
		local last = stack and table.remove(stack)
		if last then
			last.up()
		else
			everything()
		end
	end
	local old = puts[id]
	if old then
		local stack = under[id] or {}
		under[id] = stack
		table.insert(stack, old)
		if #stack > KEPT then
			table.remove(stack, 1)
		end
		old.down()
	end
	put.down = down
	put.up()
	return put.remove
end

function Hud:Door(leave: () -> ()): () -> ()
	return Hud:Put("wake", function()
		return Kit.Ribbon({ Name = "Door", Do = leave })
	end, { Back = leave })
end

function Hud:Find(id: string): any
	return puts[id] and puts[id].root
end

function Hud:Offer(id: string, offer: any): () -> ()
	return world.Offer(id, offer)
end

function Hud:Mark(id: string, mark: any): () -> ()
	return world.Mark(id, mark)
end

function Hud:Goal(goal: any?)
	world.Goal(goal)
end

-- These begin by themselves while she looks at a map or takes a photo (a friend has said yes): then the page goes, for under it
-- she would see neither her sizes nor the way out.
local ENDS = { fight = true, film = true, hold = true }

function Hud:Quiet(why: string, on: boolean)
	if (quiet[why] or false) == (on == true) then
		return
	end
	quiet[why] = if on then true else nil
	if on and ENDS[why] then
		ctx.Router:Close() -- the page
		ctx.Router:Close("Hud.Photo") -- it lies beside the pages, for it has no veil
		ask.Cancel()
	end
	settle()
	everything() -- in a fight some stand elsewhere
	world.step()
end

-- Who has her in his hands. Those who say it here themselves have their own rules; for all others the edge of the screen steps
-- aside, for a tap there would do nothing. An activity gets a way out: its own system knows "Leave".
local SAID = {
	film = true,
	dream = true,
	ring = true,
	hold = true,
	home = true,
	nests = true,
	photo = true,
	studio = true,
	task = true,
	-- the plays of design/MORE.md: her size is the game there, and each has its own way out
	kites = true,
	plays = true,
	raft = true,
	train = true,
	warm = true,
	care = true,
}
local PLAY = { kites = true, plays = true, raft = true, train = true, warm = true, care = true }
local door: (() -> ())? = nil

local function hands()
	local Mount = ctx:Get("Mount")
	local why = Mount and Mount.Busy and Mount:Busy() or nil
	local doing = ctx.Store:Get("session.Tasks.now")
	-- on the rope of the cork she may still grow: that is what it asks for
	local grows = type(doing) == "table" and doing.kind == "cork"
	Hud:Quiet("held", why ~= nil and (not SAID[why] or why == "task" and not grows))
	local tasks = doing ~= nil and doing ~= false
	Hud:Quiet("task", tasks or why ~= nil and PLAY[why] == true)
	if tasks and not door then
		door = Hud:Door(function()
			task.spawn(function()
				Env.kernel.Net:Request("Tasks.Leave")
			end)
		end)
	elseif door and not tasks then
		door()
		door = nil
	end
end

function Hud:Lit(size: number)
	Kit.Lit(size)
end

local loved: number? = nil

function Hud:Heart(size: number?, foe: any?)
	loved = size
	Kit.Loved(size)
	if size == nil then
		wishes.Hide()
	elseif foe then
		wishes.Show(foe)
	end
end

function Hud:Love(where: () -> Vector2?, done: (() -> ())?)
	local size = loved
	local put = puts.ladder
	local from = size and put and put.root and put.root:FindFirstChild("Size" .. size, true)
	Kit.Loved(nil)
	if not from or Env.calm() then
		Kit.Loved(size)
		if done then
			done()
		end
		return
	end
	wishes.Fly(true)
	free(function()
		Live.Scope(function()
			local function points(at: Vector2): Vector2
				return (at - layer.AbsolutePosition) / scaleOf()
			end
			local start = points(from.AbsolutePosition + from.AbsoluteSize * 0.2)
			local goal = start - Vector2.new(0, 80)
			local love =
				Kit.Heart({ Name = "Love", Size = 34, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 55 })
			local grown = Make("UIScale", { Parent = love, Scale = 0.62 })
			love.Position = UDim2.fromOffset(start.X, start.Y)
			love.Parent = layer
			Env.buzz("light")
			local function over()
				love:Destroy()
				wishes.Fly(false)
			end
			Motion.tween(0.62, function(u)
				local at = where()
				goal = if at then points(at) else goal
				-- a hop off the ladder, a moment large and near, then into the chest
				local k = u * u * (3 - 2 * u)
				local p = start:Lerp(goal, k) - Vector2.new(0, math.sin(u * math.pi) * 46)
				love.Position = UDim2.fromOffset(p.X, p.Y)
				love.Rotation = math.sin(u * 9) * 14 * (1 - u)
				grown.Scale = 0.62 + math.sin(math.min(1, u * 1.15) * math.pi) * 0.75
			end, function()
				if loved == nil and size then -- the fight has ended meanwhile
					over()
				else
					if loved == size then -- a new one grows, unless somebody has said another body
						Kit.Loved(size)
					end
					-- and from the chest up into its hole
					local last = goal
					if wishes.Next() then
						Motion.tween(0.34, function(u)
							last = wishes.Next() or last
							local p = goal:Lerp(last, u * u * (3 - 2 * u))
								- Vector2.new(0, math.sin(u * math.pi) * 14)
							love.Position = UDim2.fromOffset(p.X, p.Y)
							grown.Scale = 0.62 + math.sin(u * math.pi) * 0.3 + 0.18 * u
						end, over)
					else
						over()
					end
				end
				if done then
					done()
				end
			end)
		end)
	end)
end

function Hud:Trick(props: any): () -> ()
	return trick.Show(props)
end

function Hud:TrickCard(props: any): any
	return trick.Card(props)
end

function Hud:Gift(props: any)
	gift.Show(props)
end

function Hud:Weather(props: any): any
	return Weather(Kit, Make, Live, props)
end

function Hud:Finger(kind: string, where: any, wait: number?): () -> ()
	return finger.Show(kind, where, wait)
end

-- ─── Who does not want to see whom ───────────────────────────────────────────────────

function Hud:Hide(user: number)
	task.spawn(function()
		local ok, why = ctx.Net:Request("Hide", { user = user })
		Hud:Toast({ Text = if ok then "Hidden" else tostring(why), Icon = "mute" })
	end)
end

function Hud:Hidden(player: any, other: any): boolean
	local who = if player == ctx.Player then other else player
	local hidden = ctx.Store:Get("session.Hud.hidden")
	return who ~= nil and hidden ~= nil and hidden["u" .. who.UserId] == true
end

local function blocks()
	local all: { number } = {}
	local last = ""
	local function send()
		local here = {}
		for _, player in Players:GetPlayers() do
			if table.find(all, player.UserId) then
				table.insert(here, player.UserId)
			end
		end
		table.sort(here)
		local now = table.concat(here, ",")
		if now ~= last then
			last = now
			task.spawn(function()
				if not ctx.Net:Request("Blocked", { users = here }) then
					last = "?" -- the next one who comes or goes sends it again
				end
			end)
		end
	end
	Roblox.blocks(function(ids)
		all = ids
		send()
	end)
	Players.PlayerAdded:Connect(send)
	Players.PlayerRemoving:Connect(function()
		task.defer(send)
	end)
end

-- ─── Friends on Roblox who are here ──────────────────────────────────────────────────

function Hud:Pal(user: number): (Vector3?, any)
	return pals.Where(user)
end

function Hud:Pals(): { any }
	return pals.List()
end

function Hud:Go(user: number)
	pals.Go(user)
end

function Hud:Call()
	pals.Call()
end

function Hud:Face(props: any): any
	return pals.Face(props)
end

-- ─── The map ─────────────────────────────────────────────────────────────────────────

local been: { [string]: boolean } = { toon = true }

function Hud:Where(): Vector3?
	return world.Me()
end

function Hud:Marks(): { any }
	return world.Shown()
end

function Hud:Lead(): any
	local Friends = ctx:Get("Friends")
	local id = Friends and Friends:Team()[1]
	return id and Friends:Get(id)
end

function Hud:Found(line: string): boolean
	local Friends = ctx:Get("Friends")
	for id in ctx.Store:Get("profile.Friends.book") or {} do
		if string.match(id, "^([^_]+)_") == line then
			return true
		end
	end
	for _, id in if Friends and Friends.List then Friends:List() else {} do
		local one = Friends:Get(id)
		if one and one.line == line then
			return true
		end
	end
	return false
end

function Hud:Knows(land: string): boolean
	if been[land] then
		return true
	end
	for _, line in Lands.ById[land].homes do
		if Hud:Found(line) then
			return true
		end
	end
	return false
end

-- What the one dark hole on the ladder shows (NUMBERS.md 22.7). A fight has its own lights: there nothing.
local fitted = ""
local function fitting()
	local Store = ctx.Store
	local icon, pool = nil :: string?, Store:Get("session.Big.pool") or 0
	if not quiet.fight then
		local pages = 0
		for _ in Store:Get("profile.Friends.book") or {} do
			pages += 1
		end
		icon = Fits.what({
			grants = Store:Get("profile.Big.grants"),
			pages = pages,
			step = Store:Get("profile.Home.step") or 1,
			wins = Store:Get("profile.Folk.wins") or 0,
			egg = next(Store:Get("profile.Nests.eggs") or {}) ~= nil,
		})
	end
	local now = if icon then icon .. pool else ""
	if now ~= fitted then
		fitted = now
		Kit.Fits(if icon then { icon = icon, pool = pool } else nil)
	end
end

-- Two savings in a row have failed (Kernel.Saves): a clock hangs on the map, and one label says so, until one goes through again.
local unsaved: any

local function saves()
	unsaved = Live.Value(false)
	ctx.Net:On("Kernel.Saves", function(one: any)
		local bad = one.ok == false
		if bad ~= Env.peek(unsaved) then
			unsaved(bad)
			Hud:Toast(
				if bad
					then { Text = "Saving is slow right now. One moment!", Icon = "clock", Seconds = 5 }
					else { Text = "Everything is saved", Icon = "check" }
			)
		end
	end)
end

local function map()
	local colours = {}
	for _, row in Lands.List do
		local colour = Stuffs.ById[row.stuff].main.base
		colours[(row.at[2] + 1) * 3 + row.at[1] + 2] = if Lands.open(row.id)
			then colour
			else colour:Lerp(Color3.fromRGB(233, 236, 246), 0.78) -- folded, under cloud
	end
	local at = Live.Value(Vector2.new(0.5, 0.5))
	local near, drawn = Live.Value({} :: { any }), ""
	local function share(x: number): number
		return math.floor(math.clamp((x / 1300 + 1.5) / 3, 0.08, 0.92) * 30) / 30
	end
	Hud:Put("map", function()
		return Kit.Pressable({
			Do = function()
				ctx.Router:Open("Hud.Map")
			end,
		}, function(on)
			local art = Make("Frame", {
				Name = "Art",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(52, 52),
				Rotation = 4,
				Children = {
					Kit.Quilt({ Size = 52, Colours = colours }),
					Kit.Pin({
						Size = 26,
						Position = function()
							return UDim2.fromScale(at().X, at().Y)
						end,
						ZIndex = 2,
					}),
				},
			})
			return Make("TextButton", {
				Name = "Map",
				Size = UDim2.fromOffset(56, 56),
				SelectionImageObject = Env.ClothRing,
				On = on,
				Children = {
					art,
					function() -- where my friends are: two at most, it is small
						local faces = {}
						for index, one in near() do
							faces[index] = pals.Face({
								User = one.user,
								Side = 20,
								Friend = true,
								Name = "Pal" .. index,
								Position = UDim2.fromScale(one.u, one.v),
								ZIndex = 3,
							})
						end
						return faces
					end,
					function()
						return if unsaved()
							then Kit.Icon("clock", {
								Name = "Unsaved",
								Size = 28,
								On = "page",
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromOffset(48, 46),
								Rotation = -8,
								ZIndex = 5,
							})
							else nil
					end,
					function()
						if not Keys.typing(Env) then
							return nil
						end
						return Kit.Label({
							Name = "Key",
							Text = Keys.letter(Enum.KeyCode.M),
							Raw = true,
							Tall = 10,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromOffset(6, 48),
							ZIndex = 4,
						})
					end,
				},
			}),
				art
		end)
	end)
	ctx:OnStep(function()
		local here = world.Me()
		if here then
			been[Lands.at(here.X, here.Z)] = true
			local u = math.clamp((here.X / 1300 + 1.5) / 3, 0.08, 0.92)
			local v = math.clamp((here.Z / 1300 + 1.5) / 3, 0.08, 0.92)
			at(Vector2.new(math.floor(u * 60) / 60, math.floor(v * 60) / 60))
		end
		local list, text = {}, ""
		for index, one in pals.List() do
			if index <= 2 then
				list[index] = { user = one.user, u = share(one.x), v = share(one.z) }
				text ..= string.format("%d %.2f %.2f ", one.user, list[index].u, list[index].v)
			end
		end
		if text ~= drawn then
			drawn = text
			near(list)
		end
	end, { name = "Map", hz = 2 })
end

-- ─── Toasts ──────────────────────────────────────────────────────────────────────────

local waiting: { any } = {}
local toast: any = nil
-- ctx.UI.Toast comes here, too: what it says with Kind instead of a picture
local KINDS = { good = "star", gift = "gift", bad = "cross" }

local function nextToast()
	local one = table.remove(waiting, 1)
	toast = one
	if not one then
		return
	end
	free(function()
		local destroy
		local spring
		-- over a page and over a question, too: there it often says why a button did nothing
		local over = ctx.Router:Current() ~= nil or ask.Open()
		destroy = Make.mount(if over then Env.Layer.Top else layer, function()
			local label = Kit.Label({
				Name = "Toast",
				Text = one.Text,
				Raw = one.Raw,
				Icon = if Kit.Has(one.Icon) then one.Icon else KINDS[one.Kind],
				Tall = 12,
				Most = sizeOf().X * 0.62,
				AnchorPoint = Vector2.new(0.5, 0),
				ZIndex = 12,
			})
			-- between the team and the map when there is room, else below them
			local x, y = sizeOf().X / 2, 6
			if not over then
				x, y = middle(label.Size.X.Offset, 16)
				local said = puts.path and puts.path.root
				if said and puts.path.out < 0.5 then -- what comes now stays; this one goes below it
					y = math.max(y, said.Position.Y.Offset + said.Size.Y.Offset + 5)
				end
			end
			spring = Motion.spring(0, 2.8, 0.5, function(p)
				label.Position = UDim2.fromOffset(x, -50 + p * (y + 50))
				label.Rotation = (1 - p) * -8
			end)
			return label
		end)
		Env.sound(if one.Kind == "bad" then "error" else "toast")
		spring:To(1)
		Motion.after(one.Seconds or 2.6, function()
			spring:To(-0.1)
			Motion.after(0.3, function()
				destroy()
				nextToast()
			end)
		end)
	end)
end

function Hud:Toast(one: any)
	local new = if type(one) == "string" then { Text = one } else one
	local words = Kit.Say(new)
	for _, old in { toast or false, table.unpack(waiting) } do
		if old and Kit.Say(old) == words then
			return
		end
	end
	if #waiting < 4 then
		table.insert(waiting, new)
	end
	if not toast then
		nextToast()
	end
end

-- ─── The team ────────────────────────────────────────────────────────────────────────
-- What comes now, in words: it stays until the next one, or nil. { Text, Icon }, Text as in Hud:Toast
local path: any = nil
function Hud:Path(row: any?)
	local words = row and tostring(row.Icon) .. Kit.Say(row)
	if words == (path and path.words) then
		return
	elseif path then
		path.off()
		path = nil
	end
	if row then
		path = { words = words }
		path.off = Hud:Put("path", function()
			return Kit.Label({
				Name = "Path",
				Text = row.Text,
				Icon = row.Icon,
				Tall = 14,
				Most = sizeOf().X * 0.6,
			})
		end)
	end
end


-- It stays where I stand, or comes back.
local function place(id: string)
	local ok, why = ctx:Get("Friends"):Place(id)
	if not ok and why then
		Hud:Toast({ Text = tostring(why) })
	end
end

-- The flags' own keys: the second and the third.
local FLAGS: { [string]: number } = { F2 = 2, F3 = 3, ButtonL1 = 2, ButtonR1 = 3 }

local function team()
	local tick = Live.Value(0)
	local function rows(): { any }
		tick()
		local list = {}
		local Friends, Sizes = ctx:Get("Friends"), ctx:Get("Big")
		for index, id in if Friends then Friends:Team() else {} do
			local one = Friends:Get(id)
			if one and index <= 3 then
				table.insert(list, {
					id = id,
					line = one.line,
					size = if Sizes then Sizes:Size(Friends:Key(id), 0) else 0,
					away = index > 1 and Friends.IsOut ~= nil and Friends:IsOut(id),
				})
			end
		end
		return list
	end
	local last = ""
	Hud:Put("team", function()
		return Kit.Team({
			Rows = rows,
			Do = function(id)
				if id == ctx:Get("Friends"):Team()[1] then
					ctx.Router:Open("Friends.Album", { id = id }) -- the one under you needs no whistle
				else
					place(id)
				end
			end,
			Hold = function(id)
				ctx.Router:Open("Friends.Album", { id = id })
			end,
			Letter = function(n)
				if n == 1 then
					return if Keys.typing(Env) then Keys.letter(Enum.KeyCode.T) else nil -- the one I ride: its page
				elseif Keys.typing(Env) then
					return "F" .. n
				end
				return if Env.Pad() then (if n == 2 then "LB" else "RB") else nil
			end,
		})
	end)
	ctx:OnStep(function()
		local text = {}
		for _, one in Live.Untrack(rows) do
			table.insert(text, one.id .. one.line .. one.size .. tostring(one.away))
		end
		local now = table.concat(text, ",")
		if now ~= last then
			last = now
			tick(Env.peek(tick) + 1)
		end
	end, { name = "Team", hz = 4 })
end

-- ─── Her body ────────────────────────────────────────────────────────────────────────

local HOME = 90 -- studs: at home
local function home(): boolean
	local Home = ctx:Get("Home")
	local at, here = Home and Home:Where(), world.Me()
	return at ~= nil and here ~= nil and (at.X - here.X) ^ 2 + (at.Z - here.Z) ^ 2 < HOME * HOME
end

local wanted: number? = nil
local grow: any = nil

-- The story would like her to be this large now (nil: it would not). Whether a finger says so is the hud's to say (Grow).
function Hud:Grow(size: number?)
	wanted = size
end

local function facts(size: number): any
	local Mount, Big = ctx:Get("Mount"), ctx:Get("Big")
	local now = if Mount then Mount:Size() else 0
	return {
		light = Big == nil or Big:Free() >= Sizes.cost(size) - Sizes.cost(now),
		home = home(),
		busy = now >= size or next(quiet) ~= nil or toast ~= nil or gift.Open() or pals.Open() or Env.peek(
			world.Prompted
		) ~= nil or (Mount ~= nil and Mount:Busy()),
		done = ctx.Store:Get("profile.Hud.grown") or 0,
	}
end

local function body(dt: number)
	grow(dt, wanted, if wanted then facts(wanted) else nil)
	Kit.Fold(next(quiet) == nil and finger.Shown() == nil and home())
end

function Hud.Init(context)
	ctx = context
	local Core = Players.LocalPlayer.PlayerScripts:WaitForChild("Core") :: any
	Env, Make, Motion = require(Core.UI.Env), require(Core.UI.Make), require(Core.UI.Motion)
	layer = Env.Layer.Hud
	-- systems/settings keeps them; a hud alone has them, too
	ctx.Prefs.Taps = ctx.Prefs.Taps or Live.Value(false)
	ctx.Prefs.Gentle = ctx.Prefs.Gentle or Live.Value(false)
	Kit.Attach(ctx)
	-- One look on the glass: who calls the kit of the old game for a word or a question gets ours. The server's words
	-- (Kernel.Notify) go through Overlay.
	local Overlay = require(Core.UI.Overlay) :: any
	ask = Ask({
		Kit = Kit,
		Env = Env,
		Make = Make,
		Motion = Motion,
		Live = Live,
		Overlay = Overlay,
		size = sizeOf,
	})
	Overlay.Ask, ctx.UI.Ask = ask.Ask, ask.Ask
	local function says(one: any)
		Hud:Toast(one)
	end
	Overlay.Toast, ctx.UI.Toast = says, says
	ctx.Bin:Add(Sides(Players.LocalPlayer:WaitForChild("PlayerGui"), ctx.Prefs.LeftHanded, Live))
	fit()
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	Live.Effect(function()
		ctx.Prefs.LeftHanded()
		Live.Untrack(function()
			fit()
			return nil
		end)
	end)

	-- What stands along the upper edge now, in points: only what is really there, not the whole room of the place.
	local boxes: { Rect }, told = {}, -1
	local function taken(): { Rect }
		if os.clock() - told < 0.25 then
			return boxes
		end
		boxes, told = {}, os.clock()
		for id, put in puts do
			if put.root and put.out < 0.5 and Places[id].at.Y == 0 and id ~= "toast" then
				local function add(gui: any)
					local at, size =
						(gui.AbsolutePosition - layer.AbsolutePosition) / scaleOf(),
						gui.AbsoluteSize / scaleOf()
					table.insert(boxes, Rect.new(at.X - 3, at.Y, at.X + size.X + 3, at.Y + size.Y + 4))
				end
				if put.root:IsA("GuiButton") or id == "path" then -- a button in the world hangs below the line
					add(put.root)
				end
				for _, one in put.root:GetDescendants() do
					if one:IsA("GuiButton") then
						add(one)
					end
				end
			end
		end
		return boxes
	end

	world = World(ctx, Kit, {
		taken = taken,
		Live = Live,
		Make = Make,
		Motion = Motion,
		Env = Env,
		free = free,
		scale = scaleOf,
		size = sizeOf,
		thumb = thumb,
		fingers = fingers,
		glass = glass,
		layer = function()
			return layer
		end,
		quiet = function()
			return next(quiet) ~= nil
		end,
		keys = function()
			return UserInputService.KeyboardEnabled or Env.Pad()
		end,
		pad = function()
			return UserInputService.GamepadEnabled
		end,
	})
	finger = Finger({
		Live = Live,
		Make = Make,
		Motion = Motion,
		Env = Env,
		Kit = Kit,
		free = free,
		scale = scaleOf,
		size = sizeOf,
		mirror = function()
			return ctx.Prefs.LeftHanded() == true
		end,
		ladder = function()
			local put = puts.ladder
			return put and put.out < 0.5 and put.root
		end,
		layer = function()
			return layer
		end,
	})
	local tools = {
		Live = Live,
		Make = Make,
		Motion = Motion,
		Env = Env,
		Kit = Kit,
		free = free,
		scale = scaleOf,
		size = sizeOf,
		layer = function()
			return layer
		end,
	}
	wishes, trick, gift = Wishes(tools), Trick(tools), Gift(tools)
	local friends: any = table.clone(tools)
	friends.ctx = ctx
	friends.toast = function(one)
		Hud:Toast(one)
	end
	friends.typing = function()
		return Keys.typing(Env)
	end
	friends.letter = function()
		return Keys.letter(Enum.KeyCode.E)
	end
	friends.wide = function()
		return sizeOf().X
	end
	-- What the flags of the team leave free at the top, from where to where, in points; and how far down the flags hang.
	friends.room = function(): (number, number, number)
		local from, to, low = 0, sizeOf().X, 0
		for _, id in { "team", "map" } do
			local root = puts[id] and puts[id].out < 0.5 and puts[id].root
			for _, one in if root then { root, table.unpack(root:GetDescendants()) } else {} do
				if one:IsA("GuiButton") and one.Visible then
					local at = (one.AbsolutePosition - layer.AbsolutePosition) / scaleOf()
					if id == "team" then
						local size = one.AbsoluteSize / scaleOf()
						from, low = math.max(from, at.X + size.X), math.max(low, at.Y + size.Y)
					else
						to = math.min(to, at.X)
					end
				end
			end
		end
		return from, to, low
	end
	friends.busy = function()
		return next(quiet) ~= nil
	end
	pals = Pals(friends)
	pals.start()
	answer = Answer({
		Env = Env,
		Kit = Kit,
		Places = Places,
		puts = puts,
		hushed = hushed,
		building = function()
			return quiet.build
		end,
		-- a page or a question has the keys, and in a fight the cross is for the sizes
		busy = function()
			return quiet.fight or ctx.Router:Current() ~= nil or Env.Layer.Top:FindFirstChild("Ask") ~= nil
		end,
	})
	Roblox.start()
	-- the key of the prompt is not also the key of the nearest thing one can touch
	local Touch = require(Core.UI.Touch)
	for _, name in { "E", "ButtonY" } do
		ctx.Bin:Add(Touch.Keep(name, function(): boolean
			return Env.peek(world.Prompted) ~= nil or pals.Open()
		end))
	end
	ctx:OnStep(function()
		hands()
		settle()
		world.step()
		answer.step()
		gift.step(1 / 8, next(quiet) ~= nil)
		pals.step(1 / 8, next(quiet) ~= nil or gift.Open())
		if puts.path then -- the team grows, a card comes
			arrange(puts.path)
		end
	end, { name = "World", hz = 8 })
	ctx:OnStep(fitting, { name = "Fits", hz = 1 })
	grow = Grow.new(function(size)
		return Hud:Finger("tap", size)
	end)
	ctx:OnStep(body, { name = "Body", hz = 4 })
	if ctx:Get("Big") then
		ctx.Cue:Subscribe("Big.Tapped", function()
			Kit.Stir()
		end)
	end

	-- M or right on the cross: the map. T or left: whom I ride. A question or a page that is open keeps its keys.
	local function key(code: Enum.KeyCode)
		if code == Enum.KeyCode.M or code == Enum.KeyCode.DPadRight then
			if ctx.Router:Current() == "Hud.Map" and code == Enum.KeyCode.M then
				ctx.Router:Close()
			elseif next(quiet) == nil then
				ctx.Router:Open("Hud.Map")
			end
		elseif (code == Enum.KeyCode.T or code == Enum.KeyCode.DPadLeft) and next(quiet) == nil then
			local Friends = ctx:Get("Friends")
			local lead = Friends and Friends:Team()[1]
			if lead then
				ctx.Router:Open("Friends.Album", { id = lead })
			end
		elseif FLAGS[code.Name] and next(quiet) == nil then
			local Friends = ctx:Get("Friends")
			local id = Friends and Friends:Team()[FLAGS[code.Name]]
			if id then
				task.spawn(place, id)
			end
		end
	end
	local ARROWS = { Left = true, Right = true, Return = true }
	UserInputService.InputBegan:Connect(function(input, taken)
		local code = input.KeyCode
		local built = taken and quiet.build -- while one builds the pad belongs to home
		if code == Enum.KeyCode.ButtonB and not built or code == Enum.KeyCode.Backspace and not taken then
			answer.back()
		elseif not taken and ARROWS[code.Name] then
			answer.arrow()
		end
		if not taken then
			key(input.KeyCode)
		end
		if not taken and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonY) then
			if not world.Press(true) then
				pals.Press() -- nothing here to do: to the friend who has called
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonY then
			world.Press(false)
		end
	end)
	ctx.Router.Opened:Connect(function()
		if ctx.Router:Current() then
			Hud:Quiet("page", true)
		end
	end)
	ctx.Router.Closed:Connect(function()
		if not ctx.Router:Current() then
			Hud:Quiet("page", false)
		end
	end)
end

function Hud.Start()
	team()
	saves()
	map()
	ctx.Store:WhenReady(blocks)
end

return Hud
