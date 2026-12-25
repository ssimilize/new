--[[
	Ladder: four sizes of one monster on a bow around the thumb. No number, no word:

	  Each stands on a thread that is the ground, with the same tiny child beside it: so one sees that it is the height that differs.
	  a thread runs along the bow, with a place for every light the largest size costs. Those in her body are golden beads, sewn in;
	  those she could still use are fireflies in jars; an open, empty jar for each she has not.
	  the size she has   in full colour, a loop of gold thread around it
	  a size she can     in colour, it grows out of the one below      one she grew, but lights are missing     asleep
	  one she never was  chalk
	  one she only holds for a moment longer (Dizzy): a ring of small lights around it runs out, at the end it sways

		Kit.Ladder{ Line, Size = 0 to 3, Cap = 0 to 3, Free = lights, Loans = lights, Tap = fn(size), Centre?, Mirror?,
		            Dizzy? = fn() -> false | 1..0,
		            State? = fn(size) -> "now" | "can" | "no" | "chalk" | nil }      a fight has its own rules; nil: as above
	By itself: a tap on a grey one makes it shiver and shows the lights that are missing as dark holes. When lights come and a
	size is within reach, they run up the thread and it flares; when they go, it ducks. Kit.Lit(size): the great moment of a
	size that glows for the first time (Hud:Lit). A size whose lights are not there never glows: the holes show instead.
	When the next body wants exactly one light more than she has, that dark hole shows what would fill it (Kit.Fits).
	All Live. The frame stands in the lower right corner; Centre is the middle of the bow, from that corner.
]]

return function(Kit: any, Live: any, Make: any, Env: any, Big: any, Motion: any): any
	local Ladder = {}

	local read = Env.read
	local CENTRE = Vector2.new(0.5, 0.5)
	local SIZES = { 34, 46, 58, 70 } -- of the bodies: a kitten and a hill must not look like two kinds of monster
	local TURN = { -3, 24, 55, 92 } -- degrees from the left, upward
	local OUTER, INNER = 113, 71 -- radius of the outlines, and of the thread with the lights
	local GOLD = Color3.fromRGB(255, 200, 60)
	local MOST = Big.cost(3)

	local DARK = 1.7 -- seconds the missing lights are shown

	local QUIET = 8 -- seconds with nothing going on before it may fold
	local RUN = 0.07 -- seconds from light to light
	local SETTLE = 0.12 -- size and lights change one after the other: only what stays counts
	local LONG = 20 -- seconds a size that is lit for the first time glows, if nobody takes it

	local moment = Live.Value(nil :: any)
	function Ladder.lit(size: number)
		moment({ size = math.clamp(size, 0, 3) })
	end

	-- At home with nothing going on a ladder folds to the body she is (Kit.Fold says when that may be).
	local mayFold = Live.Value(false)
	local poked = Live.Value(0) -- a size was asked for, by any finger or key
	function Ladder.fold(on: boolean)
		mayFold(on)
	end
	function Ladder.poke()
		poked(Env.peek(poked) + 1)
	end

	-- what would fill the one missing light: { icon, pool }, the same for every ladder there is
	local fits = Live.Value(nil :: any)
	function Ladder.fits(one: any)
		fits(one)
	end

	-- the body in which the wild one would love to be beaten: it wears the heart, on every ladder there is
	local heart = Live.Value(nil :: number?)
	function Ladder.loved(size: number?)
		heart(if size then math.clamp(size, 0, 3) else nil)
	end

	-- where light number n sits: evenly between the two sizes it leads to
	local function turnOf(light: number): number
		for size = 1, 3 do
			local from, to = Big.cost(size - 1), Big.cost(size)
			if light <= to then
				return TURN[size] + (TURN[size + 1] - TURN[size]) * (light - from - 0.35) / (to - from)
			end
		end
		return TURN[4] + 9 * (light - MOST)
	end

	function Ladder.build(props: any): any
		local mirror = props.Mirror == true
		local centre = props.Centre or Vector2.new(60, 55)
		local wide, high = centre.X + OUTER + 24, centre.Y + OUTER + 36
		local function spot(turn: number, radius: number): Vector2
			local a = math.rad(turn)
			local x, y = centre.X + math.cos(a) * radius, centre.Y + math.sin(a) * radius
			return Vector2.new(if mirror then x else wide - x, high - y)
		end
		local function now(): number
			return math.clamp(read(props.Size) or 0, 0, 3)
		end
		local function free(): number
			return read(props.Free) or 0
		end
		local function reach(): number
			return free() + Big.cost(now())
		end
		local dark = Live.Value(0) -- up to this light the missing ones are shown
		local halo = Live.Value(nil :: any) -- { size, big }
		local jumps: { any }, swells: { any } = {}, {} -- a spring for each light, for each size
		local turn = 0
		local great = false -- the great moment is on its way or there: nothing small in between

		-- Eight quiet seconds, and it may fold. A change, a tap or a key opens it, and so does whatever makes a size matter.
		local awake = Live.Value(true)
		local watch = 0
		local function stir()
			watch += 1
			local mine = watch
			awake(true)
			Motion.after(QUIET, function()
				if mine == watch then
					awake(false)
				end
			end)
		end
		local folded = Live.Map(function()
			if not mayFold() or awake() or halo() or heart() then
				return false
			end
			return not (props.Wants and read(props.Wants)) and not (props.Dizzy and props.Dizzy())
		end)
		Live.Effect(function()
			now()
			reach()
			dark()
			fits()
			poked()
			halo()
			heart()
			if props.Wants then
				read(props.Wants)
			end
			Live.Untrack(function()
				stir()
				return nil
			end)
		end)
		local spread: { any } = {} -- the thread and the lights: gone while folded
		local faces: { any } = {}

		local function state(size: number): string
			local shines = halo()
			if shines and shines.size == size and size ~= now() and Big.cost(size) <= reach() then
				return "can"
			end
			local given = props.State and props.State(size)
			if given then
				return given
			end
			if size == now() then
				return "now"
			elseif size > (read(props.Cap) or 3) then
				return "chalk"
			end
			return if Big.cost(size) <= reach() then "can" else "no"
		end

		local children: any = {}
		-- the thread, from size to size
		for size = 1, 3 do
			local a, b = spot(TURN[size], INNER), spot(TURN[size + 1], INNER)
			local half = math.rad(TURN[size + 1] - TURN[size]) / 2
			table.insert(
				spread,
				Kit.Line({
					Name = "Thread" .. size,
					From = a,
					To = b,
					Bend = INNER * (1 - math.cos(half)) * (if mirror then -1 else 1),
					Pitch = 6,
					ZIndex = 1,
					Colour = GOLD,
					Sewn = function()
						return now() >= size
					end,
				})
			)
			table.insert(children, spread[#spread])
		end
		-- the lights on it
		for light = 1, MOST do
			local at = spot(turnOf(light), INNER)
			local bead = Kit.Jar({
				Name = "Light" .. light,
				Size = 14,
				AnchorPoint = CENTRE,
				Position = UDim2.fromOffset(at.X, at.Y),
				ZIndex = 3,
				State = function()
					if light > reach() then
						return if light <= dark() then "dark" else "empty"
					end
					return if light > Big.cost(now()) then "free" else "sewn"
				end,
			})
			local scale = Make("UIScale", { Parent = bead })
			jumps[light] = Motion.spring(1, 3.4, 0.4, function(k)
				scale.Scale = math.max(0.2, k)
			end)
			table.insert(children, bead)
			table.insert(spread, bead)
		end

		-- lights from here to there jump, one after the other
		local function run(from: number, to: number, kick: number)
			for light = from, math.min(to, MOST) do
				Motion.after((light - from) * RUN, function()
					jumps[light]:Kick(kick)
				end)
			end
			return math.max(0, math.min(to, MOST) - from + 1) * RUN
		end
		-- a grey one was asked: these are missing
		local function ask(size: number)
			local has, cost = Env.peek(reach), Big.cost(size)
			if cost <= has then
				return
			end
			if great then
				return
			end
			turn += 1
			local mine = turn
			dark(cost)
			run(has + 1, cost, 16)
			Motion.after(DARK, function()
				if mine == turn then
					dark(0)
				end
			end)
		end
		-- a size is within reach: the lights run to it, then it flares
		local function flare(size: number, big: boolean, from: number)
			turn += 1
			local mine = turn
			great = big
			dark(0)
			local long = run(from, Big.cost(size), if big then 20 else 12)
			Motion.after(long, function()
				if mine ~= turn then
					return
				end
				halo({ size = size, big = big })
				swells[size + 1]:Kick(if big then 11 else 5)
				Env.sound("open", { pitch = 1.5 - size * 0.12 })
				if big then
					Env.buzz("medium")
					for other = 0, 3 do
						if other ~= size then
							swells[other + 1]:To(0.84)
						end
					end
				end
				Motion.after(1.4, function()
					for other = 0, 3 do
						swells[other + 1]:To(1)
					end
				end)
				Motion.after(if big then LONG else 1.2, function()
					local shines = Env.peek(halo)
					if shines and mine == turn then
						great = false
						halo(nil)
					end
				end)
			end)
		end

		local before: number? = nil
		Live.Effect(function()
			local has = reach()
			Motion.after(SETTLE, function()
				local was = before
				before = has
				if not was or was == has then
					return
				end
				local shown = Env.peek(halo)
				if has > was then
					if great then
						return
					end
					for size = math.min(
						3,
						Live.Untrack(function()
							return read(props.Cap) or 3
						end)
					), 1, -1 do
						local cost = Big.cost(size)
						if cost > was and cost <= has and size ~= Env.peek(now) then
							flare(size, false, was + 1)
							return
						end
					end
					run(was + 1, has, 10)
				else
					for size = 1, 3 do
						local cost = Big.cost(size)
						if cost > has and cost <= was then -- it goes out
							swells[size + 1]:Kick(-7)
							if shown and shown.size == size then
								great = false
								halo(nil)
							end
						end
					end
				end
			end)
		end)
		local first = true
		Live.Effect(function()
			local one = moment()
			if not first and one then
				Live.Untrack(function()
					-- A size she cannot pay for does not shine, whoever asks: it shows what is missing.
					if Big.cost(one.size) <= reach() then
						flare(one.size, true, 1)
					else
						ask(one.size)
						swells[one.size + 1]:Kick(-4)
					end
					return nil
				end)
			end
			first = false
		end)
		-- the four sizes
		for size = 0, 3 do
			local own = SIZES[size + 1]
			local at = spot(TURN[size + 1], OUTER)
			local target = math.max(44, own)
			local how = Live.Map(function()
				return state(size)
			end)
			table.insert(
				children,
				Kit.Pressable({
					Heavy = true,
					Pitch = 1.3 - size * 0.2, -- the bigger, the deeper
					Wants = props.Wants and function()
						return read(props.Wants) == size
					end or nil,
					Off = function()
						local is = how()
						return is == "chalk" or is == "no"
					end,
					No = function()
						stir()
						ask(size)
					end,
					Do = function()
						local closed = Env.peek(folded)
						stir()
						if closed then
							return -- the first touch only opens it
						end
						local shines = Env.peek(halo)
						if shines and shines.size == size then
							turn += 1
							great = false
							halo(nil)
						end
						if props.Tap then
							props.Tap(size)
						end
					end,
				}, function(on)
					local art = Make("Frame", {
						Name = "Art",
						BackgroundTransparency = 1,
						AnchorPoint = CENTRE,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(own, own),
						Children = {
							Kit.Size({
								Line = props.Line,
								Form = size + 1,
								Size = own,
								State = how,
								Loop = GOLD,
								Mirror = mirror,
							}),
						},
					})
					local root = Make("TextButton", {
						Name = "Size" .. size,
						AnchorPoint = CENTRE,
						Position = UDim2.fromOffset(at.X, at.Y),
						Size = UDim2.fromOffset(target, target),
						ZIndex = 4,
						SelectionImageObject = Env.ClothRing,
						On = on,
						Children = {
							art,
							function()
								if heart() ~= size then
									return nil
								end
								local love = Kit.Heart({
									Size = 25,
									Still = true, -- it beats
									AnchorPoint = CENTRE,
									Position = UDim2.fromScale(if mirror then 0.92 else 0.08, 0.12),
									ZIndex = 8,
								})
								local beat =
									Make("UIScale", { Parent = love, Scale = if Env.calm() then 1 else 0 })
								local time = 0
								if not Env.calm() then
									Motion.run(function(dt)
										time += dt
										-- lub-dub, and a rest; it grows in from nothing
										local u = time % 0.95
										local bump = math.exp(-((u - 0.12) / 0.06) ^ 2)
											+ 0.7 * math.exp(-((u - 0.34) / 0.07) ^ 2)
										beat.Scale = math.min(1, time / 0.22) * (1 + 0.24 * bump)
										return true
									end)
								end
								return love
							end,
						},
					})
					local swell = Make("UIScale", { Parent = root })
					swells[size + 1] = Motion.spring(1, 2.6, 0.32, function(k)
						swell.Scale = math.clamp(k, 0.6, 1.6)
					end)
					faces[size + 1] = root
					return root, art
				end)
			)
		end
		-- the body she holds only a moment longer
		if props.Dizzy then
			local COUNT = 12
			local left = Live.Map(function()
				local share = props.Dizzy()
				return if share then math.clamp(math.ceil(share * COUNT), 1, COUNT) else 0
			end)
			table.insert(children, function()
				if left() == 0 then
					return nil
				end
				return Live.Untrack(function()
					local size = now()
					local at = spot(TURN[size + 1], OUTER)
					local radius = math.max(44, SIZES[size + 1]) / 2 + 4
					local beads = {}
					for n = 1, COUNT do
						local a = -math.pi / 2 - (n - 1) / COUNT * math.pi * 2
						beads[n] = Kit.Bead({
							Name = "Left" .. n,
							Size = 5, -- no lights one could use: much smaller than those
							Free = true,
							AnchorPoint = CENTRE,
							Position = UDim2.fromOffset(
								radius + math.cos(a) * radius,
								radius + math.sin(a) * radius
							),
							Hollow = function()
								return n > left()
							end,
						})
					end
					local ring = Make("Frame", {
						Name = "Dizzy",
						BackgroundTransparency = 1,
						AnchorPoint = CENTRE,
						Position = UDim2.fromOffset(at.X, at.Y),
						Size = UDim2.fromOffset(radius * 2, radius * 2),
						ZIndex = 6,
						Children = beads,
					})
					if not Env.calm() then
						local time = 0
						Motion.run(function(dt)
							time += dt
							ring.Rotation = if Env.peek(left) <= 3 then math.sin(time * 11) * 9 else 0
							return ring.Parent ~= nil or time < 0.2
						end)
					end
					return ring
				end)
			end)
		end
		-- the light behind the one that glows
		table.insert(children, function()
			local one = halo()
			if not one then
				return nil
			end
			local at = spot(TURN[one.size + 1], OUTER)
			local sun = Kit.Halo({
				Name = "Halo",
				Size = SIZES[one.size + 1] * 1.9,
				AnchorPoint = CENTRE,
				Position = UDim2.fromOffset(at.X, at.Y),
				ZIndex = 2,
			})
			local scale = Make("UIScale", { Parent = sun, Scale = if Env.calm() then 1 else 0.3 })
			local time = 0
			if not Env.calm() then
				Motion.run(function(dt)
					time += dt
					local open = 1 - (1 - math.min(1, time / 0.35)) ^ 3
					scale.Scale = 0.3 + 0.7 * open + 0.05 * math.sin(time * 5) * open
					sun.Rotation = time * 14
					Kit.Fade(sun, if one.big then 0 else math.clamp((time - 0.7) / 0.5, 0, 1))
					return true
				end)
			end
			return sun
		end)
		-- The one dark hole says, small and dim, what would fill it: only when the next body wants exactly one more light
		-- than she has, and not one that is merely out of the house for a while.
		table.insert(children, function()
			local one = fits()
			if not one or folded() then
				return nil
			end
			local has = reach()
			for size = 1, 3 do
				local cost = Big.cost(size)
				if cost > has then
					if cost - has ~= 1 or one.pool >= cost then
						return nil
					end
					local at = spot(turnOf(cost), INNER)
					return Kit.Icon(one.icon, {
						Name = "Fits",
						Size = 18,
						On = "page",
						State = "no", -- in the shade; in chalk alone the four were one white speckle
						AnchorPoint = CENTRE,
						Position = UDim2.fromOffset(at.X, at.Y),
						ZIndex = 5,
					})
				end
			end
			return nil
		end)
		-- more lights than the largest size needs: a number is honest here
		table.insert(children, function()
			local more = reach() - MOST
			if more <= 0 or folded() then
				return nil
			end
			local at = spot(TURN[4] - 4, INNER - 19)
			return Kit.Label({
				Name = "More",
				Text = "+" .. more,
				Raw = true,
				Tall = 11,
				AnchorPoint = CENTRE,
				Position = UDim2.fromOffset(at.X, at.Y - 6),
				ZIndex = 5,
			})
		end)
		Live.Effect(function()
			local closed, mine = folded(), now()
			for index, face in faces do
				face.Visible = not closed or index == mine + 1
				local seat = spot(TURN[if closed then 1 else index], OUTER) -- folded, it rests by the thumb, low
				face.Position = UDim2.fromOffset(seat.X, seat.Y)
			end
			for _, piece in spread do
				piece.Visible = not closed
			end
		end)
		return Make("Frame", {
			Name = "Ladder",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(if mirror then 0 else 1, 1),
			Position = props.Position or UDim2.fromScale(if mirror then 0 else 1, 1),
			Size = UDim2.fromOffset(wide, high),
			Children = children,
		})
	end

	return Ladder
end
