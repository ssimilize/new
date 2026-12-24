--[[
	Wishes: over the wild one, in a small bow: a heart-shaped hole for every light it can still lose, at most three. When it pops
	smaller by a hit in the body it loves, the heart from the ladder is sewn into one of them. A pop in another body closes one: that
	wish is gone. They fill up and never empty, so nobody takes them for lives.

		wishes.Show({ Left = fn() -> number, Got = fn() -> number, Over = fn() -> Vector2? })      Over: the top of its head, in pixels
		wishes.Hide()                  the ones that are won stay a moment longer
		wishes.Fly(true | false)       a heart has left the ladder | it is sewn in: until then its hole stays dark
		wishes.Next() -> Vector2?      in points: the hole it goes to
]]

local MOST = 3
local SIZE, STEP = 24, 30 -- points
local ABOVE = 27 -- over the head: the stars go round between
local TOP, SIDE = 18, 84 -- from the edges; the ribbon hangs at the right
local LAST = 1.7 -- seconds
local CENTRE = Vector2.new(0.5, 0.5)

return function(env: any): any
	local Make, Motion, Kit, Env = env.Make, env.Motion, env.Kit, env.Env
	local Wishes = {}
	local root: any
	local slots: { any } = {}
	local now: any = nil -- { left, got, over, flying, time, last?, won?, all? }
	local middle: Vector2? = nil

	local function build()
		local children: any = {}
		for n = 1, MOST do
			local hole = Kit.Heart({
				Name = "Hole",
				Dark = true,
				Size = SIZE,
				AnchorPoint = CENTRE,
				Position = UDim2.fromScale(0.5, 0.5),
			})
			local full = Kit.Heart({
				Name = "Full",
				Size = SIZE + 3,
				AnchorPoint = CENTRE,
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 2,
			})
			full.Visible = false
			local slot = Make("Frame", {
				Name = "Wish" .. n,
				BackgroundTransparency = 1,
				AnchorPoint = CENTRE,
				Size = UDim2.fromOffset(SIZE, SIZE),
				Visible = false,
				Children = { hole, full },
			})
			local scale = Make("UIScale", { Parent = slot, Scale = 0 })
			slots[n] = {
				gui = slot,
				hole = hole,
				full = full,
				lit = false,
				goal = 0,
				spring = Motion.spring(0, 3, 0.5, function(k)
					scale.Scale = math.max(0, k)
					slot.Visible = k > 0.03
				end),
			}
			table.insert(children, slot)
		end
		root = Make("Frame", {
			Name = "Wishes",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 6,
			Active = false,
			Children = children,
			Parent = env.layer(),
		})
	end

	local function count(): (number, number)
		if now.last then
			return now.all, math.min(now.all, math.max(0, now.won - now.flying))
		end
		local got = math.max(0, now.got())
		return math.min(MOST, got + math.max(0, now.left())), math.min(MOST, math.max(0, got - now.flying))
	end

	local function spot(n: number, all: number): Vector2?
		if not middle then
			return nil
		end
		local off = n - (all + 1) / 2
		return middle + Vector2.new(off * STEP, math.abs(off) * 5)
	end

	local function step(dt: number)
		now.time += dt
		if now.last then
			now.last -= dt
			if now.last <= 0 then
				now.all = 0
			end
		end
		local all, lit = count()
		local at = now.over()
		if at then
			local screen = env.size()
			local p = (at - env.layer().AbsolutePosition) / env.scale()
			local half = (all - 1) / 2 * STEP + SIZE / 2 + 4
			local want = Vector2.new(
				math.clamp(p.X, half, math.max(half, screen.X - SIDE - half)),
				math.clamp(p.Y - ABOVE, TOP, screen.Y - TOP)
			)
			-- it follows the head softly: a monster that breathes or hops does not shake them
			middle = if middle then middle:Lerp(want, 1 - math.exp(-dt * 9)) else want
		end
		root.Visible = at ~= nil
		for n, slot in slots do
			local goal = if n <= all then 1 else 0
			if goal ~= slot.goal then
				slot.goal = goal
				slot.spring:To(goal)
			end
			local place = spot(n, all)
			if place then
				local sway = if Env.calm() then 0 else math.sin(now.time * 2.4 + n * 0.9)
				slot.gui.Position = UDim2.fromOffset(place.X, place.Y + sway * 1.6)
				slot.gui.Rotation = (n - (all + 1) / 2) * 9 + sway * 3
			end
			local is = n <= lit
			if is ~= slot.lit then
				slot.lit = is
				slot.full.Visible, slot.hole.Visible = is, not is
				if is then
					slot.spring:Kick(14)
				end
			end
		end
	end

	function Wishes.Show(foe: any)
		if not root then
			env.free(function()
				env.Live.Scope(build)
			end)
		end
		local fresh = now == nil
		now = { left = foe.Left, got = foe.Got, over = foe.Over, flying = 0, time = 0 }
		middle = nil
		if fresh then
			env.free(function()
				Motion.run(function(dt)
					if now then
						step(dt)
						if now.last and now.last < -0.5 then
							now = nil
							root.Visible = false
						end
					end
					return now ~= nil
				end)
			end)
		end
	end

	function Wishes.Hide()
		if now and not now.last then
			local all = count()
			local won = math.min(MOST, math.max(0, now.got()))
			now.last, now.won, now.all = if won > 0 then LAST else 0, won, if won > 0 then won else all
		end
	end

	function Wishes.Next(): Vector2?
		if not now then
			return nil
		end
		local all, lit = count()
		return spot(math.min(lit + 1, math.max(1, all)), all)
	end

	function Wishes.Fly(on: boolean)
		if now then
			now.flying = math.max(0, now.flying + (if on then 1 else -1))
		end
	end

	return Wishes
end
