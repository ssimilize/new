--[[
	Finger: a finger of light. It shows what a thumb could do now, to somebody who does nothing: no word, no white glove.
	Where it slides it sews: golden stitches stay behind it for a moment. It is never in the way: it takes no tap, and it is
	gone in the frame a finger, a key or a stick moves, and comes back when nothing has moved for BACK seconds.

		local finger = Finger(env)
		local back = finger.Show(kind, where?, wait?)
			kind    "drag" | "tap"
			where   0 to 3: that silhouette of the ladder      fn() -> Vector2?: pixels, as AbsolutePosition counts; nil: not now
			        nothing: where the steering thumb lies
			wait    seconds until it comes
		back() takes it away. One at a time: the newest.
]]

local UserInputService = game:GetService("UserInputService")

local LONG = 62 -- points, from the tip to where the light ends
local LEAN = -24 -- degrees
local PAD = 9 -- points from its tip to what touches the glass
local BACK = 3
local STITCHES = 11
local ROUND = 3.2 -- seconds of one drag
local TAP = 1.25 -- seconds of one tap
local GOLD, INK = Color3.fromRGB(255, 205, 74), Color3.fromRGB(58, 28, 40)
local CENTRE = Vector2.new(0.5, 0.5)

return function(env: any): any
	local Make, Motion, Kit, Env = env.Make, env.Motion, env.Kit, env.Env
	local Finger = {}
	local root: any, tip: any, ring: any, ringScale: any
	local stitches: { any } = {}
	local now: any = nil -- { kind, where, wait, time, turn }
	local still = 0 -- seconds until it may come back
	local turn = 0

	-- one pull to the right and up, one to the left, as a thumb does it
	local function path(k: number): Vector2
		return Vector2.new(math.sin(k * 2 * math.pi) * 58, -30 * math.sin(k * math.pi))
	end

	local function build()
		local children: any = {}
		for i = 1, STITCHES do
			local one = Make("Frame", {
				Name = "Stitch" .. i,
				AnchorPoint = CENTRE,
				BackgroundColor3 = GOLD,
				Size = UDim2.fromOffset(9, 4),
				Visible = false,
				ZIndex = 1,
				Children = {
					Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
					Make("UIStroke", { Color = INK, Thickness = 1.2 }),
				},
			})
			stitches[i] = one
			table.insert(children, one)
		end
		ring = Kit.Halo({ Name = "Ring", Size = 46, AnchorPoint = CENTRE, ZIndex = 2 })
		ringScale = Make("UIScale", { Parent = ring })
		tip = Kit.Light({ Name = "Tip", Size = LONG, AnchorPoint = CENTRE, ZIndex = 3 })
		table.insert(children, ring)
		table.insert(children, tip)
		root = Make("Frame", {
			Name = "Finger",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 60,
			Visible = false,
			Active = false,
			Children = children,
			Parent = env.layer(),
		})
	end

	local function spot(where: any): Vector2?
		local layer = env.layer()
		if where == nil then
			local screen = env.size()
			return Vector2.new(screen.X * (if env.mirror() then 0.76 else 0.24), screen.Y * 0.68)
		end
		local at: Vector2? = nil
		if type(where) == "number" then
			local ladder = env.ladder()
			local gui = ladder and ladder:FindFirstChild("Size" .. where, true)
			at = gui and gui.AbsolutePosition + gui.AbsoluteSize * Vector2.new(0.5, 0.74) -- the face stays free
		else
			at = where()
		end
		return at and (at - layer.AbsolutePosition) / env.scale()
	end

	local function clear()
		root.Visible = false
	end

	-- lift: how far the finger is from the glass, 0 to 1
	local function place(at: Vector2, lift: number, seen: number)
		local side = if at.X > env.size().X / 2 then 1 else -1 -- each hand comes from its own side
		tip.Rotation = LEAN * side
		-- Roblox turns a thing about its middle: the middle goes where the pad of the finger comes to lie at the place
		local a, half = math.rad(LEAN * side), LONG / 2 - PAD
		tip.Position = UDim2.fromOffset(
			at.X - math.sin(a) * half + lift * 9 * side,
			at.Y + math.cos(a) * half + lift * 15
		)
		Kit.Fade(tip, 1 - seen)
	end

	local function step(dt: number)
		local one = now
		if still > 0 then
			still -= dt
			if still > 0 then
				return
			end
			one.time = 0
		end
		if one.wait > 0 then
			one.wait -= dt
			return
		end
		local at = spot(one.where)
		if not at then
			clear()
			return
		end
		one.time += dt
		root.Visible = true
		local time = one.time
		local calm = Env.calm()
		for _, stitch in stitches do
			stitch.Visible = false
		end
		if one.kind == "tap" then
			local u = if calm then 0.5 else time % TAP / TAP
			local lift = if u < 0.32
				then 1 - (u / 0.32) ^ 2
				elseif u < 0.5 then 0
				else 1 - (1 - (u - 0.5) / 0.5) ^ 3
			place(at, lift, math.min(1, time * 4))
			ring.Position = UDim2.fromOffset(at.X, at.Y)
			local open = if u < 0.32 then 0 else math.min(1, (u - 0.32) / 0.5)
			ringScale.Scale = 0.4 + 1.1 * (1 - (1 - open) ^ 2)
			Kit.Fade(ring, if open <= 0 then 1 else open ^ 2)
		else
			local u = if calm then 0.6 else time % ROUND
			local k = if calm then 0.25 else math.clamp((u - 0.4) / 2, 0, 1)
			local k2 = k * k * (3 - 2 * k)
			local lift = if u < 0.35
				then 1 - (u / 0.35) ^ 2
				elseif u < 2.5 then 0
				else math.min(1, (u - 2.5) / 0.4)
			local seen = math.min(1, u * 4) * (if u > 2.6 then math.clamp(1 - (u - 2.6) / 0.4, 0, 1) else 1)
			place(at + path(k2), lift, seen)
			ring.Position = UDim2.fromOffset(at.X, at.Y)
			ringScale.Scale = 0.75
			Kit.Fade(ring, if u < 0.35 then 1 else 1 - 0.8 * seen)
			for i, stitch in stitches do
				local mine = (i - 0.5) / STITCHES
				if mine < k2 - 0.02 then
					local here, there = path(mine), path(mine + 0.01)
					local way = there - here
					stitch.Position = UDim2.fromOffset(at.X + here.X, at.Y + here.Y)
					stitch.Rotation = math.deg(math.atan2(way.Y, way.X))
					local gone = math.clamp((k2 - mine) * 1.3 - 0.35, 0, 1)
					local dim = 1 - (1 - gone) * seen
					stitch.BackgroundTransparency = dim
					stitch.UIStroke.Transparency = dim
					stitch.Visible = dim < 0.97
				end
			end
		end
	end

	function Finger.Show(kind: string, where: any, wait: number?): () -> ()
		assert(kind == "drag" or kind == "tap", "Hud:Finger: drag or tap")
		if not root then
			env.free(function() -- it belongs to the hud, not to the effect that asks
				env.Live.Scope(build)
			end)
		end
		turn += 1
		local mine = turn
		local fresh = now == nil
		now = { kind = kind, where = where, wait = wait or 0, time = 0 }
		clear()
		if fresh then
			env.free(function()
				Motion.run(function(dt)
					if not now then
						clear()
						return false
					end
					step(dt)
					return true
				end)
			end)
		end
		return function()
			if mine == turn and now then
				now = nil
				clear()
			end
		end
	end

	function Finger.Shown(): string?
		return if now and root.Visible then now.kind else nil
	end

	local function moved()
		if now then
			still = BACK
			clear()
		end
	end
	UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Focus then
			moved()
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		local kind = input.UserInputType
		if
			kind == Enum.UserInputType.Touch
			or (kind == Enum.UserInputType.Gamepad1 and input.Position.Magnitude > 0.3)
		then
			moved()
		end
	end)
	return Finger
end
