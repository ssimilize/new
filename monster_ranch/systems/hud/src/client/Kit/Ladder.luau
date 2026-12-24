--[[
	Ladder: four sizes of one monster on a bow around the thumb. No number, no word:

	  a thread runs along the bow, with a place for every light the largest size costs. As many golden beads are on it as
	  she could wear: those up to her own size are sewn in, those after it are free and shine.
	  the size she has   in full colour, a loop of gold thread around it
	  a size she can     in colour                 one she grew, but lights are missing     grey
	  one she never was  chalk

		Kit.Ladder{ Line, Size = 0 to 3, Cap = 0 to 3, Free = lights, Loans = lights, Tap = fn(size), Centre?, Mirror?,
		            State? = fn(size) -> "now" | "can" | "no" | "chalk" | nil }      a fight has its own rules; nil: as above
	All Live. The frame stands in the lower right corner; Centre is the middle of the bow, from that corner.
]]

return function(Kit: any, Live: any, Make: any, Env: any, Big: any): any
	local Ladder = {}

	local read = Env.read
	local CENTRE = Vector2.new(0.5, 0.5)
	local SIZES = { 42, 48, 56, 66 } -- of the outlines
	local TURN = { -3, 24, 55, 92 } -- degrees from the left, upward
	local OUTER, INNER = 113, 71 -- radius of the outlines, and of the thread with the lights
	local GOLD = Color3.fromRGB(255, 200, 60)
	local MOST = Big.cost(3)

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
		local function state(size: number): string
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
				children,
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
		end
		-- the lights on it
		for light = 1, MOST do
			local at = spot(turnOf(light), INNER)
			table.insert(
				children,
				Kit.Bead({
					Name = "Light" .. light,
					Size = 10,
					AnchorPoint = CENTRE,
					Position = UDim2.fromOffset(at.X, at.Y),
					ZIndex = 3,
					Hollow = function()
						return light > reach()
					end,
					Free = function()
						return light > Big.cost(now())
					end,
				})
			)
		end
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
					Do = function()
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
							Kit.Outline({
								Line = props.Line,
								Form = size + 1,
								Size = own,
								State = how,
								Loop = GOLD,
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
						Children = { art },
					})
					return root, art
				end)
			)
		end
		-- more lights than the largest size needs: a number is honest here
		table.insert(children, function()
			local more = reach() - MOST
			if more <= 0 then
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
