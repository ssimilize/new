--[[
	Trick: what one has learned about a stuff, in two to four pictures and no word (design/wild/NUMBERS.md 20.9, RING.md 5). The figures
	are cut from felt like those of the ladder and as different in height as the bodies are; mine wears the golden thread.

		Trick.Strip{ Stuff, High?, Line?, Mine? } -> Frame    Line: who does it; Mine: my own line (plush and paint play with my body)
		Trick.Card{ Stuff, Known, Wide?, High?, Line?, Mine? } -> Frame     one of the nine for the page: a question mark in chalk until it is known
		Trick.Show{ Stuff, Line, Mine?, Over = fn() -> Vector2?, Again = fn() -> number? } -> away   a thought bubble over its head (pixels) for two seconds, then
		                                                      small beside it as long as the fight lasts
]]

local BIG, SMALL = 34, 20 -- points: the highest figure in the bubble, and beside its stars
local STAYS = 2 -- seconds
local TOP, SIDE = 10, 8 -- from the edges
local CENTRE = Vector2.new(0.5, 0.5)

-- A number is a body (0 to 3), { my = n } the same of mine; a word is an icon. Two words are no picture, the two beside them act it out:
-- "same": they bump noses, and none gives way; "beats": the left one leans in, the right one tips over.
local ACTS = { same = -0.08, beats = 0.16 } -- how much room is between them, of the height
local TURN = 1.7 -- seconds
local LEAN = 0.8
local STRIPS: { [string]: { any } } = {
	jelly = { 0, 1, 2, 3 },
	foil = { 3, 0, 3 },
	film = { 3, 0, 2, "turn" },
	plush = { { my = 2 }, "same", 2 },
	paint = { { my = 1 }, "beats", 2 }, -- what beats mine
	ink = { "star", 3 },
	fluff = { "star", 0 },
	clay = { 1, "updown", 2 },
	moon = { "yawn", 0 },
}
local TALL = { 0.62, 0.76, 0.88, 1 } -- kitten, horse, house, hill

return function(env: any): any
	local Make, Motion, Kit, Env, Live = env.Make, env.Motion, env.Kit, env.Env, env.Live
	local Trick = { Strips = STRIPS }

	local function long(stuff: string, high: number): number
		local wide = 0
		for _, one in STRIPS[stuff] do
			wide += (if type(one) == "string"
				then ACTS[one] or 0.7
				else TALL[(if type(one) == "table" then one.my else one) + 1]) * high
		end
		return math.ceil(wide + (#STRIPS[stuff] - 1) * high * 0.08)
	end

	function Trick.Strip(props: any): any
		local strip = assert(STRIPS[props.Stuff], "Hud: no trick of " .. tostring(props.Stuff))
		local high = props.High or BIG
		local children, x = {}, 0
		local act: string?, spark: any, sign: any = nil, nil, nil
		for i, one in strip do
			local side
			if ACTS[one] then
				side = high * ACTS[one]
				act = one
				spark = Kit.Icon("spark", {
					Name = "Spark",
					Size = math.floor(high * 0.42),
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, x + side / 2, 0.3, 0),
					ZIndex = 3,
				})
				sign = Kit.Icon(
					if one == "same" then "equal" else "crown",
					{ -- what came of it: as strong as you; or this one won
						Name = "Sign",
						Size = math.floor(high * (if one == "same" then 0.4 else 0.36)),
						On = "page",
						AnchorPoint = CENTRE,
						Position = if one == "same"
							then UDim2.new(0, x + side / 2, 0.16, 0)
							else UDim2.new(0, x - high * 0.45, 0.12, 0),
						ZIndex = 3,
					}
				)
				children[i] = spark
			elseif type(one) == "string" then
				side = high * 0.7
				children[i] = Kit.Icon(one, {
					Name = one,
					Size = math.floor(side),
					On = "page",
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, x + side / 2, 0.5, 0),
				})
			else
				local mine = type(one) == "table"
				local body = if mine then one.my else one
				side = high * TALL[body + 1]
				children[i] = Kit.Outline({
					Name = (if mine then "My" else "Its") .. body,
					Line = if mine then props.Mine or "staticat" else props.Line or props.Mine or "staticat",
					Form = body + 1,
					Size = math.floor(side),
					State = "now",
					Loop = if mine then Color3.fromRGB(255, 200, 60) else nil,
					AnchorPoint = Vector2.new(0.5, 1), -- on one ground: so one sees who is the big one
					Position = UDim2.new(0, x + side / 2, 1, 0),
				})
			end
			x += side + high * 0.08
		end
		if act then
			table.insert(children, sign)
			local left, right = children[1], children[3]
			local a, b = left.Position, right.Position
			-- u: the way of one turn, 0 to 1. They draw back, meet, and then one sees who gives way.
			local function pose(u: number)
				local back = math.sin(math.clamp(u / 0.45, 0, 1) * math.pi) * 0.1
				local after = math.clamp((u - 0.45) / 0.2, 0, 1)
				local home = math.clamp((u - 0.9) / 0.1, 0, 1)
				local lean = after * (1 - home)
				spark.Visible = u > 0.43 and u < 0.66
				sign.Visible = not spark.Visible and u > 0.6
				if act == "same" then
					local bump = math.sin(math.clamp((u - 0.4) / 0.3, 0, 1) * math.pi) * 0.1
					left.Position = a + UDim2.fromOffset(high * (bump - back), 0)
					right.Position = b - UDim2.fromOffset(high * (bump - back), 0)
					left.Rotation, right.Rotation = (bump - back) * 70, (back - bump) * 70
				else
					left.Position = a + UDim2.fromOffset(high * (lean * 0.16 - back), 0)
					left.Rotation = lean * 14 - back * 70
					right.Position = b + UDim2.fromOffset(high * lean * 0.1, high * lean * 0.12)
					right.Rotation = lean * 74
				end
			end
			pose(0.8)
			Live.Effect(function()
				if Env.moving() then
					local time = 0
					Live.Cleanup(Motion.run(function(dt)
						time = (time + dt) % TURN
						pose(time / TURN)
						return true
					end))
				else
					pose(0.8)
				end
			end)
		end
		return Make("Frame", {
			Name = props.Name or "Trick",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(long(props.Stuff, high), high),
			AnchorPoint = props.AnchorPoint or Vector2.zero,
			Position = props.Position or UDim2.new(),
			ZIndex = props.ZIndex or 1,
			Children = children,
		})
	end

	function Trick.Card(props: any): any
		local wide, high = props.Wide or 162, props.High or 58
		return Make("Frame", {
			Name = "Trick_" .. props.Stuff,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(wide, high),
			Children = {
				function()
					local known = Env.read(props.Known) == true
					return Kit.Patch({
						Name = if known then "Known" else "Open",
						Stuff = props.Stuff,
						Tone = "page",
						Round = 10,
						Sewn = known,
						Seed = #props.Stuff,
						Size = UDim2.fromScale(1, 1),
						Children = {
							if known
								then Trick.Strip({
									Stuff = props.Stuff,
									High = high - 18,
									Line = props.Line,
									Mine = props.Mine,
									AnchorPoint = CENTRE,
									Position = UDim2.fromScale(0.5, 0.5),
									ZIndex = 2,
								})
								else Kit.Icon("question", {
									Size = 30,
									On = "page",
									Chalk = true,
									AnchorPoint = CENTRE,
									Position = UDim2.fromScale(0.5, 0.5),
									ZIndex = 2,
								}),
						},
					})
				end,
			},
		})
	end

	local turn = 0

	function Trick.Show(props: any): () -> ()
		turn += 1
		local mine = turn
		local alive, time = true, 0
		local at: Vector2? = nil
		local small = 0 -- 0 the bubble, 1 the small one
		local goal = 0
		local round: number?, lean = nil, 0 -- the question it was shown for, seconds it still leans in
		local big = Vector2.new(long(props.Stuff, BIG) + 30, BIG + 22)
		local destroy: (() -> ())? = nil
		local frame: any, scale: any, beads: { any } = nil, nil, {}
		local grow: any

		local function step(dt: number): boolean
			if not alive or mine ~= turn then
				if destroy then
					destroy()
					destroy = nil
				end
				return false
			end
			time += dt
			-- before each question it leans in once more: who has just seen it again wins (measured by ring: 82 of 100 fights, else 46)
			local count = if props.Again then props.Again() else nil
			if count ~= round then
				if round ~= nil and time > STAYS then
					lean = LEAN
				end
				round = count
			end
			lean = math.max(0, lean - dt)
			if time > STAYS then
				goal = if lean > 0 then 0.5 else 1
			end
			small += (goal - small) * (1 - math.exp(-dt * 9))
			local head = props.Over()
			frame.Visible = head ~= nil
			for _, bead in beads do
				bead.Visible = head ~= nil and small < 0.4
			end
			if not head then
				return true
			end
			local p = (head - env.layer().AbsolutePosition) / env.scale()
			local screen = env.size()
			local k = 1 + (SMALL / BIG - 1) * small
			local half = big * k / 2
			local inward = if p.X > screen.X / 2 then -1 else 1
			-- The bubble hangs over the head and to the middle of the picture, the small one beside the head: the hearts are above it.
			local want = Vector2.new(
				p.X + inward * (half.X * 0.7 + 14) + inward * small * (half.X * 0.3 + 34),
				p.Y - (half.Y + 50) * (1 - small) + 10 * small -- the hearts reach 40 points up
			)
			if want.Y - half.Y < TOP then -- no room above: quite beside it, never on its face
				want = Vector2.new(p.X + inward * (half.X + 46), TOP + half.Y)
			end
			want = Vector2.new(math.clamp(want.X, half.X + SIDE, screen.X - half.X - SIDE), want.Y)
			at = if at then at:Lerp(want, 1 - math.exp(-dt * 10)) else want
			local now = at :: Vector2
			frame.Position = UDim2.fromOffset(now.X, now.Y)
			frame.Rotation = if Env.calm()
				then 0
				else math.sin(time * 1.8) * 1.6 * (1 - small) + math.sin(lean / LEAN * math.pi * 2) * 5
			scale.Scale = math.max(0.01, k * grow.Now)
			local from = now + Vector2.new(-inward * half.X * 0.5, half.Y * 0.9)
			for i, bead in beads do
				local q = from:Lerp(p, i / 3)
				bead.Position = UDim2.fromOffset(q.X, q.Y)
			end
			return true
		end

		env.free(function()
			destroy = Make.mount(env.layer(), function()
				for i = 1, 2 do
					beads[i] = Kit.Disc({
						Name = "Thought" .. i,
						Size = 14 - i * 4,
						Tone = "page",
						AnchorPoint = CENTRE,
						ZIndex = 6,
						Parent = env.layer(),
					})
				end
				frame = Kit.Patch({
					Name = "Thought",
					Tone = "page",
					Round = math.floor(big.Y / 2),
					Sewn = false,
					Seed = 4,
					Size = UDim2.fromOffset(big.X, big.Y),
					AnchorPoint = CENTRE,
					ZIndex = 7,
					Children = {
						Trick.Strip({
							Stuff = props.Stuff,
							Line = props.Line,
							Mine = props.Mine,
							AnchorPoint = CENTRE,
							Position = UDim2.fromScale(0.5, 0.5),
							ZIndex = 2,
						}),
					},
				})
				scale = Make("UIScale", { Parent = frame })
				grow = { Now = 0.01 }
				Motion.spring(0.01, 3.4, 0.5, function(v)
					grow.Now = v
				end):To(1)
				return frame
			end)
			Env.sound("open")
			step(0)
			Motion.run(step)
		end)
		return function()
			alive = false
		end
	end

	return Trick
end
