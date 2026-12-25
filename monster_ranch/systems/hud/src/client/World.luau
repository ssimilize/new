--[[
	World: what the hud hangs on places of the world: the one prompt and the three pins. Both are found on the glass
	every frame while there is one, and cost nothing otherwise.

	  The prompt is a button on a thread that ends at the thing itself. Among all offers in reach the one with the highest
	  order wins, then the nearest; the one that is there gives way only to one that is clearly nearer.
	  A mark is a scrap of cloth with a picture, pinned to its place. Out of sight it waits at the edge of the screen and
	  its needle shows the way.
	  There are three marks and never two of a kind (NUMBERS.md 21.5): now, today, this week. Within one of them the highest
	  order wins, then the newest.
	  The next goal is no mark: where she can see it the light on her shoulder is enough. Out of sight a little light waits
	  at the edge of the screen and its needle shows the way; it lies on no thumb, no face and nothing that can be pressed.
	  Neither lies on her: what would cover the monster one rides goes to its side. Nor does the prompt lie on
	  the face of whoever stands or sits at its place (a guest in the bowl, a friend, a wild one): it goes beside it.
	  And neither lies on what stands on the glass: under the flags and the map it hangs lower.
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big) :: any
local Keys = require(script.Parent.Keys) :: any

-- What a picture means on a pin; a bubble and a paw can be a wish there (plush/Mother).
local SIGNS: { [any]: string } = { ring = "fight", star = "secret", sound = "bell" }

return function(ctx: any, Kit: any, tools: any): any
	local Live, Make, Motion, Env = tools.Live, tools.Make, tools.Motion, tools.Env
	local World = { Prompted = Live.Value(nil :: string?), Reach = 14 }

	local offers: { [string]: any } = {}
	local marks: { [string]: any } = {}
	local quiet = tools.quiet -- () -> boolean
	-- What a mark is about, for those that do not say it themselves (when = "now" | "today" | "week").
	local WHEN: { [string]: string } = { wonder = "today", dusk = "today", wish = "week" }
	local V2 = Vector2.new

	local function ground(one: any): Vector3
		local x, z = one.x, one.z
		local y = one.y
		if type(one.at) == "function" then
			local at = one.at()
			if at then
				return at
			end
		end
		if not y then
			local Land = ctx:Get("Land")
			local ok, height = pcall(function()
				return Land and Land.Height and Land:Height(x, z)
			end)
			y = if ok and type(height) == "number" then height else 0
		end
		return Vector3.new(x, y, z)
	end

	local function me(): Vector3?
		local Mount = ctx:Get("Mount")
		if Mount and Mount.Place and Mount:Lead() then
			return Mount:Place().Position
		end
		local body = ctx.Player.Character
		local root = body and body:FindFirstChild("HumanoidRootPart")
		return root and root.Position
	end

	World.Me = me

	-- A place of the world on the layer: points, and whether it lies before the camera.
	local function onGlass(at: Vector3): (Vector2, boolean)
		local camera = workspace.CurrentCamera
		if not camera then
			return Vector2.zero, false
		end
		local p = camera:WorldToScreenPoint(at)
		local layer = tools.layer()
		return (V2(p.X, p.Y) - layer.AbsolutePosition) / tools.scale(), p.Z > 0
	end

	-- ─── The prompt ──────────────────────────────────────────────────────────────────

	local shown: any = nil -- { id, frame, button, destroy, spring }

	local function away(point: Vector3, one: any): number
		local dx, dz = point.X - one.x, point.Z - one.z
		return math.sqrt(dx * dx + dz * dz)
	end

	local function best(): string?
		local here = me()
		if not here or quiet() then
			return nil
		end
		local found, order, near = nil, -math.huge, math.huge
		for id, one in offers do
			local place = if type(one.at) == "function" then one.at() else nil
			if place then
				one.x, one.z = place.X, place.Z
			elseif one.at then
				continue -- it is nowhere now
			end
			local far = away(here, one)
			local own = one.order or 0
			local reach = (one.reach or World.Reach) * (if shown and shown.id == id then 1.1 else 1)
			if far <= reach then
				local felt = if shown and shown.id == id then far * 0.8 else far
				if own > order or own == order and (felt < near or felt == near and id < (found :: any)) then
					found, order, near = id, own, felt
				end
			end
		end
		return found
	end

	local LONG = 24 -- the thread below the button

	local function build(id: string, one: any): any
		local made: any = { id = id }
		made.destroy = Make.mount(tools.layer(), function()
			made.button = Kit.Button({
				Name = "Offer",
				-- a ring, a star and the like say nothing over a thing: there it is acted out (Kit/Acts.luau)
				Icon = if one.art or one.picture then nil else Kit.Means[one.icon] or one.icon,
				Tone = "main",
				Size = 54,
				Wants = true,
				New = one.new,
				Do = function()
					local now = offers[id]
					if now and now.fn then
						now.fn()
					end
				end,
				AnchorPoint = V2(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -LONG),
				ZIndex = 2,
			})
			made.frame = Make("Frame", {
				Name = "Prompt",
				BackgroundTransparency = 1,
				AnchorPoint = V2(0.5, 1),
				Size = UDim2.fromOffset(60, 54 + LONG),
				ZIndex = 3,
				Children = {
					Kit.Line({
						From = V2(30, 54 - 4),
						To = V2(30, 54 + LONG),
						Bend = 3,
						Sewn = true,
						Pitch = 6,
						ZIndex = 1,
					}),
					made.button,
					(one.art or one.picture)
							and Make("Frame", { -- lies on the button and lets the finger through
								Name = "Face",
								BackgroundTransparency = 1,
								Active = false,
								AnchorPoint = V2(0.5, 0.5),
								Position = UDim2.fromOffset(30, 27),
								Size = UDim2.fromOffset(40, 40),
								ZIndex = 3,
								Children = {
									if one.art
										then one.art(40)
										else Kit.Picture({
											Name = "Who",
											Bare = true,
											Size = 50,
											AnchorPoint = V2(0.5, 0.5),
											Position = UDim2.fromScale(0.5, 0.5),
											Line = one.picture.line,
											Form = one.picture.form,
											Coat = one.picture.coat,
											Stuff = one.picture.stuff,
										}),
								},
							})
						or nil,
					function()
						if not tools.keys() then
							return nil
						end
						return Kit.Label({
							Name = "Key",
							Text = if Env.Pad() and tools.pad() then "Y" else Keys.letter(Enum.KeyCode.E),
							Raw = true,
							Tall = 11,
							AnchorPoint = V2(0.5, 0.5),
							Position = UDim2.fromOffset(56, 44),
							ZIndex = 4,
						})
					end,
				},
			})
			made.scale = Make("UIScale", { Parent = made.frame })
			made.spring = Motion.spring(0.3, 3.6, 0.45, function(p)
				made.scale.Scale = math.max(0.01, p)
			end)
			made.spring:To(1)
			return made.frame
		end)
		return made
	end

	local function choose()
		local id = best()
		if (shown and shown.id) ~= id then
			if shown then
				shown.destroy()
				shown = nil
			end
			if id then
				shown = build(id, offers[id])
				Env.sound("tick")
			end
			World.Prompted(id)
			ctx.Cue:Publish("Prompted", id)
			World.follow()
		end
	end

	function World.Offer(id: string, offer: any): () -> ()
		assert(offer.icon and (offer.at or (offer.x and offer.z)), "Hud:Offer needs an icon and a place")
		offers[id] = offer
		if shown and shown.id == id then -- the same place offers something else now
			shown.destroy()
			shown = nil
			choose()
			if not shown and Env.peek(World.Prompted) ~= nil then
				World.Prompted(nil)
				ctx.Cue:Publish("Prompted", nil)
			end
		end
		return function()
			if offers[id] == offer then
				offers[id] = nil
				if shown and shown.id == id then
					choose()
				end
			end
		end
	end

	-- The key of the prompt: E, or Y on a pad.
	function World.Press(down: boolean): boolean
		if not shown then
			return false
		end
		Kit.Press(shown.button, down)
		return true
	end

	-- ─── The pins ────────────────────────────────────────────────────────────────────

	local pinned: { [string]: any } = {}
	local PIN = 62 -- it goes through the cloth: its head stands out above, its point below

	local function pin(id: string, one: any): any
		local made: any = { id = id, one = one }
		made.destroy = Make.mount(tools.layer(), function()
			local size = 34
			made.away = Live.Value(false)
			made.turn = Live.Value(0)
			made.frame = Make("Frame", {
				Name = "Mark_" .. id,
				BackgroundTransparency = 1,
				AnchorPoint = V2(0.5, 1),
				Size = UDim2.fromOffset(size, size + 28),
				ZIndex = 1,
				Children = {
					Kit.Patch({
						Tone = "page",
						Sewn = false, -- too small for a seam and a picture
						Round = 7,
						Seed = #id + 2,
						Size = UDim2.fromOffset(size, size),
						Position = UDim2.fromOffset(0, 12),
						Rotation = -5,
						ZIndex = 1,
						Children = {
							Kit.Icon(SIGNS[one.icon] or one.icon, {
								On = "page",
								Size = 27,
								AnchorPoint = V2(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.54),
								ZIndex = 2,
							}),
						},
					}),
					Kit.Pin({
						Size = PIN,
						Colour = one.colour,
						AnchorPoint = V2(0.5, 1),
						Position = UDim2.fromScale(0.5, 1),
						Visible = function()
							return not made.away()
						end,
						ZIndex = 0,
					}),
					Make("Frame", {
						Name = "Way",
						BackgroundTransparency = 1,
						AnchorPoint = V2(0.5, 0.5),
						Position = UDim2.fromOffset(size / 2, 12 + size / 2),
						Size = UDim2.fromOffset(size * 2 + 22, 6),
						Rotation = made.turn,
						ZIndex = 0,
						Visible = made.away,
						Children = {
							Kit.Needle({
								Size = 26,
								AnchorPoint = V2(1, 0.5),
								Position = UDim2.fromScale(1, 0.5),
							}),
						},
					}),
				},
			})
			local scale = Make("UIScale", { Parent = made.frame })
			Motion.spring(1.9, 3.4, 0.5, function(p)
				scale.Scale = math.max(0.01, p)
			end):To(1)
			return made.frame
		end)
		return made
	end

	-- The three that count: one for now, one for today, one for this week.
	-- A pin she runs to stays: seen in the first long play, where one was gone or somewhere else about every minute, before she
	-- was there. ways[id] = { x, z, best, since }: how near she has come to one that hangs, and when she last came nearer.
	local ways: { [string]: any } = {}
	local ON_THE_WAY = 10 -- seconds without coming nearer: then she has something else in mind
	local NEARER, MOVED = 2, 12 -- studs: a step towards it; a pin further from its old place is another one
	local AT_ONCE = 9 -- the order of what she has asked for herself, or what has to be done this moment

	local function walk()
		local here, clock = me(), os.clock()
		for id, way in ways do
			if not pinned[id] and not (way.since and clock - way.since < ON_THE_WAY) then
				ways[id] = nil
			end
		end
		for id, made in pinned do
			local at = ground(made.one)
			local place = { x = at.X, z = at.Z }
			local far = if here then away(here, place) else math.huge
			local way = ways[id]
			if not way or away(at, way) > MOVED then
				way = { best = far }
				ways[id] = way
			end
			way.x, way.z = place.x, place.z -- one that walks takes its way along
			if far < way.best - NEARER then
				way.best, way.since = far, clock
			end
		end
	end

	-- Seconds since she last came nearer to it; nil when she is not on her way there.
	local function onWay(id: string, one: any): number?
		local way = ways[id]
		local ago = if way and way.since then os.clock() - way.since else ON_THE_WAY
		-- taken down and hung up again at the same place is the same pin
		return if ago < ON_THE_WAY and away(ground(one), way) <= MOVED then ago else nil
	end

	local function sort()
		walk()
		local list = {}
		local now = ctx:Now()
		for id, one in marks do
			if one.till and one.till <= now then
				marks[id] = nil
			else
				local order = one.order or 0
				local ago = if order < AT_ONCE then onWay(id, one) else nil
				if ago then
					order = AT_ONCE - (1 + ago) / (2 + ON_THE_WAY) -- of two the one she followed last
				end
				table.insert(list, { id = id, order = order, born = one.born })
			end
		end
		table.sort(list, function(a, b)
			return if a.order ~= b.order then a.order > b.order else a.born > b.born
		end)
		local keep = {}
		local taken: { [string]: boolean } = {}
		for _, one in if quiet() then {} else list do
			local when = marks[one.id].when
			if not taken[when] then
				taken[when] = true
				keep[one.id] = true
			end
		end
		for id, made in pinned do
			if not keep[id] or made.one ~= marks[id] then
				made.destroy()
				pinned[id] = nil
			end
		end
		for id in keep do
			if not pinned[id] then
				pinned[id] = pin(id, marks[id])
			end
		end
		World.follow()
	end
	local born = 0

	function World.Mark(id: string, mark: any): () -> ()
		assert(mark.icon and (mark.at or (mark.x and mark.z)), "Hud:Mark needs an icon and a place")
		born += 1
		mark.born = born
		mark.when = mark.when or WHEN[id] or "now"
		marks[id] = mark
		sort()
		return function()
			if marks[id] == mark then
				marks[id] = nil
				sort()
			end
		end
	end

	function World.Shown(): { any }
		local list = {}
		for _, made in pinned do
			table.insert(list, made.one)
		end
		return list
	end

	-- ─── The way to the next goal ────────────────────────────────────────────────────

	local goal: any = nil -- { x, z, y? }
	local arrow: any = nil -- { frame, destroy, turn }, only while the goal is out of sight
	local HERE, SAME = 30, 40 -- studs: she is there; a pin so near the goal shows the way itself
	local since, KEEP = 0, 25 -- seconds
	local HALF = 26 -- of the pointer with its arrow

	local aim: any = Live.Value(nil) -- the picture of it
	local function make(): any
		local made: any = { time = 0 }
		made.destroy = Make.mount(tools.layer(), function()
			made.turn = Live.Value(0)
			made.frame = Make("Frame", {
				Name = "Goal",
				BackgroundTransparency = 1,
				AnchorPoint = V2(0.5, 0.5),
				Size = UDim2.fromOffset(40, 40),
				ZIndex = 2,
				Children = {
					Kit.Patch({
						Tone = "page",
						Sewn = false,
						Round = 16,
						Seed = 5,
						Size = UDim2.fromOffset(32, 32),
						AnchorPoint = V2(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						ZIndex = 1,
					}),
					function() -- what waits there, when the story says it; else the light that leads her
						local icon = aim()
						local middle =
							{ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2 }
						middle.Size = if icon then 26 else 18
						if icon then
							middle.On = "page"
							return Kit.Icon(SIGNS[icon] or icon, middle)
						end
						middle.Free = true
						return Kit.Bead(middle)
					end,
					Make("Frame", {
						Name = "Way",
						BackgroundTransparency = 1,
						AnchorPoint = V2(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(62, 22),
						Rotation = made.turn,
						ZIndex = 0,
						Children = {
							Kit.Icon("arrowRight", { -- a needle was too thin to say which way
								Size = 22,
								On = "page",
								AnchorPoint = V2(1, 0.5),
								Position = UDim2.fromScale(1, 0.5),
							}),
						},
					}),
				},
			})
			made.scale = Make("UIScale", { Parent = made.frame })
			Motion.spring(1.9, 3.4, 0.5, function(p)
				made.grown = p
				made.scale.Scale = math.max(0.01, p)
			end):To(1)
			return made.frame
		end)
		return made
	end

	-- Which way one has to turn, on the glass, for a place that is not in the picture.
	local function wayTo(p: Vector2, before: boolean, size: Vector2): Vector2
		local way = p - size / 2
		if not before then
			way = -way
			way = V2(way.X, math.abs(way.Y) + size.Y * 0.2)
		end
		return if way.Magnitude < 1 then V2(0, 1) else way
	end

	-- On the ring around the middle, as near to the true way as a free place allows; past a crowded edge a ring further in.
	local function seat(way: Vector2, size: Vector2): Vector2
		local taken = tools.glass()
		if shown and shown.frame.Visible then
			local x, y = shown.frame.Position.X.Offset, shown.frame.Position.Y.Offset
			table.insert(taken, Rect.new(x - 31, y - 80, x + 31, y))
		end
		for _, made in pinned do
			local x, y = made.frame.Position.X.Offset, made.frame.Position.Y.Offset
			table.insert(taken, Rect.new(x - 19, y - 64, x + 19, y))
		end
		local middle, room = size / 2, V2(size.X / 2 - 34, size.Y / 2 - 34)
		local true_ = math.atan2(way.Y, way.X)
		for step = 0, 71 do
			local turn = math.ceil(step / 2) * math.rad(5) * (if step % 2 == 1 then 1 else -1)
			local d = V2(math.cos(true_ + turn), math.sin(true_ + turn))
			local edge = d / math.max(math.abs(d.X) / room.X, math.abs(d.Y) / room.Y)
			for _, out in { 1, 0.78, 0.6 } do
				local p = middle + edge * out
				local free = true
				for _, box in taken do
					if
						p.X + HALF > box.Min.X
						and p.X - HALF < box.Max.X
						and p.Y + HALF > box.Min.Y
						and p.Y - HALF < box.Max.Y
					then
						free = false
						break
					end
				end
				if free then
					return p
				end
			end
		end
		return middle
	end

	local function lead(dt: number, size: Vector2)
		local wanted: Vector2? = nil
		if goal and not quiet() then
			local at, here = ground(goal), me()
			local p, before = onGlass(at + Vector3.new(0, 3, 0))
			-- once shown it goes only when the goal is well inside, so that it does not blink at the edge
			local in_ = if arrow then 48 else 20
			local inside = before and p.X > in_ and p.X < size.X - in_ and p.Y > in_ and p.Y < size.Y - 12
			local there = here and away(here, goal) < HERE
			local pinnedThere = false
			for _, made in pinned do
				local of = ground(made.one)
				pinnedThere = pinnedThere or away(of, goal) < SAME
			end
			if not inside and not there and not pinnedThere then
				wanted = wayTo(p, before, size)
			end
		end
		if not wanted then
			if arrow then
				arrow.destroy()
				arrow = nil
			end
			return
		end
		arrow = arrow or make()
		local p = seat(wanted, size)
		-- it slides to its seat, it does not jump
		local from = arrow.at or p
		arrow.at = from:Lerp(p, if dt > 0 then 1 - math.exp(-dt * 14) else 1)
		arrow.frame.Position = UDim2.fromOffset(arrow.at.X, arrow.at.Y)
		local d = wanted
		arrow.turn(math.floor(math.deg(math.atan2(d.Y, d.X)) + 0.5))
		if not Env.calm() and (arrow.grown or 0) > 0.95 then
			arrow.time += dt
			arrow.scale.Scale = 1 + 0.07 * math.sin(arrow.time * 4)
		end
	end

	-- The next thing of the story, or nil. The story changes its mind while she walks (a nearer one, an egg at home): she goes on
	-- being led to the same place until she is there, or it goes, or KEEP seconds are over.
	function World.Goal(next: any?)
		assert(next == nil or next.x and next.z, "Hud:Goal needs a place")
		local at, here = os.clock(), me()
		if goal and next then
			local same = away(ground(goal), next) < SAME
			local there = here and away(here, goal) < HERE
			if not same and not there and at - since < KEEP then
				return
			end
			if not same then
				since = at
			end
		else
			since = at
		end
		goal = next
		aim(next and next.icon or nil)
		World.follow()
	end

	-- ─── Every frame, while there is something to follow ─────────────────────────────

	local following = false

	-- Where the monster I ride is on the glass, a little smaller than it: ears and tufts may be touched.
	local function rider(): Rect?
		local Mount = ctx:Get("Mount")
		if not (Mount and Mount.Place and Mount.Size and Mount:Lead()) then
			return nil
		end
		local feet = Mount:Place().Position
		local tall = Big.SIZES[Mount:Size() + 1].studs
		local low, before = onGlass(feet)
		local high, above = onGlass(feet + Vector3.new(0, tall, 0))
		local long = low.Y - high.Y
		if not (before and above) or long < 8 then
			return nil
		end
		return Rect.new(low.X - long * 0.32, high.Y + long * 0.08, low.X + long * 0.32, low.Y)
	end

	-- Who stands at the place of the prompt, wild or somebody's friend. Looked for a few times a second, followed every frame.
	local function sitter(at: Vector3): any
		local Wild, Friends = ctx:Get("Wild"), ctx:Get("Friends")
		local found, least = nil, math.huge
		local function look(critter: any)
			local place = critter and critter.place
			if place and critter.height then
				local far = ((place.Position - at) * Vector3.new(1, 0, 1)).Magnitude
				if far < 4 + critter.height * 0.4 and far < least then
					found, least = critter, far
				end
			end
		end
		if Wild and Wild.Near and Wild.Body then
			for _, one in Wild:Near(at, 40) do
				look(Wild:Body(one.key))
			end
		end
		if Friends and Friends.Body then
			for key in ctx.Store:Get("global.Friends.out") or {} do
				look(Friends:Body(key))
			end
		end
		return found
	end

	-- Its head on the glass: the upper half of it.
	local function face(critter: any): Rect?
		local feet = critter.place.Position
		local low, before = onGlass(feet)
		local high, above = onGlass(feet + Vector3.new(0, critter.height, 0))
		local long = low.Y - high.Y
		if not (before and above) or long < 14 then
			return nil
		end
		return Rect.new(low.X - long * 0.36, high.Y + long * 0.04, low.X + long * 0.36, high.Y + long * 0.62)
	end

	-- How far a thing of this width has to go sideways so that she is free. It keeps its side, and never goes under the thumb.
	local function aside(one: any, body: Rect?, x: number, wide: number, top: number, low: number): number
		local hits = body
			and x + wide > body.Min.X
			and x - wide < body.Max.X
			and low > body.Min.Y
			and top < body.Max.Y
		if not hits or not body then
			one.side = nil
			return 0
		end
		local size, box = tools.size(), tools.thumb()
		local left, right = body.Min.X - wide - 4, body.Max.X + wide + 4
		local free = {
			[-1] = left > wide
				and not (box and box.Min.X < size.X / 2 and left - wide < box.Max.X and low > box.Min.Y),
			[1] = right < size.X - wide
				and not (box and box.Min.X > size.X / 2 and right + wide > box.Min.X and low > box.Min.Y),
		}
		local side = one.side or (if x < (body.Min.X + body.Max.X) / 2 then -1 else 1)
		if not free[side] then
			side = -side
		end
		if not free[side] then
			return 0 -- she fills the screen: there is no other place
		end
		one.side = side
		return (if side < 0 then left else right) - x
	end

	-- What lies above it on the glass: it hangs below that. tall = from its top to its point.
	local function below(x: number, y: number, wide: number, tall: number): number
		for _, box in tools.taken() do
			if x + wide > box.Min.X and x - wide < box.Max.X and y - tall < box.Max.Y and y > box.Min.Y then
				y = box.Max.Y + tall + 4
			end
		end
		return y
	end

	-- softly there and back
	local function slide(one: any, goal: number, dt: number): number
		one.slid = if one.slid then one.slid + (goal - one.slid) * (1 - math.exp(-dt * 12)) else goal
		return one.slid
	end

	local function frame(step: number?): boolean
		local size = tools.size()
		local dt = step or 0
		local body = rider()
		if shown then
			local one = offers[shown.id]
			if one then
				local at = ground(one)
				local p, before = onGlass(at + Vector3.new(0, one.up or 3, 0))
				-- never out of sight, never below the thumb
				local x = math.clamp(p.X, 40, size.X - 40)
				local y = math.clamp(p.Y, 92, size.Y - 14)
				local box = tools.thumb()
				-- with a keyboard the letter hangs at its right side, and the numbers of the sizes at their left side
				local near = if tools.keys() then 72 else 34
				if box and x > box.Min.X - near and x < box.Max.X + near and y > box.Min.Y then
					x = if box.Min.X > size.X / 2 then box.Min.X - near else box.Max.X + near
				end
				for _, held in tools.fingers() do -- a thumb that sets out to walk or to jump presses nothing
					if x + 34 > held.Min.X and x - 34 < held.Max.X and y - 18 > held.Min.Y then
						x = if held.Min.X < size.X / 2 then held.Max.X + 38 else math.min(x, held.Min.X - 38)
					end
				end
				shown.look = (shown.look or 0) - dt
				if shown.look <= 0 then
					shown.look = 0.3
					shown.who = sitter(at)
				end
				local head = if shown.who and shown.who.place then face(shown.who) else nil
				shown.head = shown.head or {}
				local way = aside(shown, body, x, 29, y - 78, y - 24)
				way += aside(shown.head, head, x + way, 29, y - 78, y - 24)
				x += slide(shown, way, dt)
				y = below(x, y, 31, 80)
				shown.frame.Visible = before
				shown.frame.Position = UDim2.fromOffset(x, y)
			end
		end
		for _, made in pinned do
			local at = ground(made.one)
			local p, before = onGlass(at + Vector3.new(0, made.one.up or 5, 0))
			local inside = before and p.X > 24 and p.X < size.X - 24 and p.Y > 60 and p.Y < size.Y - 12
			local x, y = p.X, p.Y
			if not inside then
				-- on a bow around the middle, in the direction one has to turn
				local middle = size / 2
				local way = wayTo(p, before, size)
				local room = V2(size.X / 2 - 52, size.Y / 2 - 52)
				local fit = 1 / math.max(math.abs(way.X) / room.X, math.abs(way.Y) / room.Y)
				local edge = middle + way * fit
				x, y = edge.X, edge.Y + 25
				local box = tools.thumb()
				if box and x > box.Min.X - 30 and x < box.Max.X + 30 and y > box.Min.Y - 6 then
					y = box.Min.Y - 6
				end
				for _, held in tools.fingers() do -- never under a thumb: beside it
					if
						x + 19 > held.Min.X
						and x - 19 < held.Max.X
						and y > held.Min.Y
						and y - 52 < held.Max.Y
					then
						x = if held.Min.X < size.X / 2 then held.Max.X + 23 else held.Min.X - 23
					end
				end
				x += slide(made, aside(made, body, x, 19, y - 50, y - 14), dt)
				made.turn(math.floor(math.deg(math.atan2(way.Y, way.X)) + 0.5))
			end
			local tall = if inside then 64 else 52 -- in the picture the head of the pin stands out above
			y = below(x, y, 19, tall)
			if shown and shown.frame.Visible then -- the prompt is what one can do now: the pin goes beside it
				local px, py = shown.frame.Position.X.Offset, shown.frame.Position.Y.Offset
				if math.abs(x - px) < 52 and y > py - 80 and y - tall < py then
					local side = if x < px then -1 else 1
					if px + side * 72 < 20 or px + side * 72 > size.X - 20 then
						side = -side
					end
					x = px + side * 52
					y = below(x, y, 19, tall)
				end
			end
			made.away(not inside)
			made.frame.Position = UDim2.fromOffset(x, y)
		end
		lead(dt, size)
		following = shown ~= nil or next(pinned) ~= nil or goal ~= nil
		return following
	end

	function World.follow()
		if (shown or next(pinned) or goal) and not following then
			following = true
			tools.free(function()
				Motion.run(frame)
			end)
		end
		if shown or next(pinned) or goal or arrow then
			frame()
		end
	end

	function World.step()
		choose()
		sort()
	end

	return World
end
