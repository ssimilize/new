--[[
	Thumb: the bot plays with the real client beside it. It no longer asks the server for anything: it does what a person would do on
	the glass and looks whether the client asks for the same. Walks with the thumb, changes her with the ladder, slides over a thing,
	presses the one prompt that is shown, strokes with a finger.

		Thumb.take(bot, t)       from now on; afterwards bot.touched = { { action, args, how, step } }
		                         how = "ladder" "slide" "prompt <id>" "finger" "thumb" | nil: nobody could have done that; `shown` = the prompt
		                         that was there instead. Then the server is asked directly, so that the evening goes on
		Thumb.report(bot) -> text

	One step takes one to three minutes of this PC, so it runs step by step from the saves of a run before (scripts/evening --phone).
]]

local roblox = require("@lune/roblox")

local RobloxMock = require("../runtime/RobloxMock")

local FRAME = 1 / 15
local SLIDE = 50 -- points for one size (systems/big, client/Touch)
local CLIENTS = {
	"big",
	"land",
	"friends",
	"mount",
	"bag",
	"wild",
	"hud",
	"story",
	"ring",
	"hold",
	"home",
	"nests",
	"work",
	"powers",
	"tasks",
	"folk",
	"hills",
	"leap",
	"caps",
	"clouds",
	"crumbs",
	"village",
	"dew",
	"toon",
	"chain",
}
-- Nobody asks for these: the client says them by itself, or they are a way out of something that is stuck.
local SELF = { ["Mount.Walk"] = true, ["Story.Seen"] = true, ["Tasks.Leave"] = true, ["Leap.Land"] = true }

local V2, V3 = roblox.Vector2.new, roblox.Vector3.new

local Thumb = {}

local function same(a: any, b: any): boolean
	for key, value in a or {} do
		if key ~= "off" and key ~= "share" and key ~= "x" and key ~= "z" and (b or {})[key] ~= value then
			return false
		end
	end
	return true
end

function Thumb.take(bot: any, t: any)
	local h, player = bot.h, bot.player
	local c = t.ClientHarness.new(h, player, { viewport = V2(844, 390), clients = CLIENTS })
	local world, touched = c.world, {}
	bot.touched, bot.client = touched, c

	-- Whatever this client asks, and what it is told.
	local log = {}
	local net = h.kernel.Net
	local invoke = net.Invoke
	net.Invoke = function(self, who, action, args)
		local answer = invoke(self, who, action, args)
		if who == player then
			table.insert(log, { action = action, args = args, answer = answer })
		end
		return answer
	end

	local function run(fn: () -> ())
		world:Run(fn)
		c:Settle()
	end
	local function asked(mark: number, action: string, args: any): any
		for i = mark + 1, #log do
			if log[i].action == action and same(args, log[i].args) then
				return log[i].answer
			end
		end
		return nil
	end
	local function wait(seconds: number, mark: number, action: string, args: any): any
		for _ = 1, math.ceil(seconds / FRAME) do
			local answer = asked(mark, action, args)
			if answer then
				return answer
			end
			c:Advance(FRAME, FRAME)
		end
		return asked(mark, action, args)
	end
	local now: string? = nil
	c.kernel:_cue("Hud.Prompted"):Connect(function(id)
		now = id or nil
	end)
	local function prompt(): string?
		return now
	end
	local function glass(at: any): (any, boolean)
		local seen = c.globals.workspace.CurrentCamera:WorldToScreenPoint(at)
		return V2(seen.X, seen.Y),
			seen.Z > 0 and seen.X > 20 and seen.X < 824 and seen.Y > 10 and seen.Y < 380
	end

	-- What the glass has under this point, for the report: her thumb's half, another thing, or nothing.
	local function under(point: any): string
		local found = "nothing"
		run(function()
			local Big, Mount = c.kernel:Get("Big"), c.kernel:Get("Mount")
			local eye = Mount and Mount:Eye()
			local camera = c.globals.workspace.CurrentCamera
			local ray = camera:ViewportPointToRay(point.X, point.Y)
			local thing = Big:Under(ray.Origin, ray.Direction)
			found = if eye
					and eye.Walks
					and eye.Walks(point)
				then "where her thumb walks"
				elseif thing then tostring(thing.key)
				else "nothing"
		end)
		return found
	end

	-- What stands so near that she cannot go on, for the report.
	local function around(): string
		local list = {}
		run(function()
			local Mount = c.kernel:Get("Mount")
			local at = Mount:Place().Position
			Mount:Solids():Near(at.X, at.Z, 30, function(thing)
				table.insert(
					list,
					string.format("%s x%.1f", tostring(thing.id or thing.recipe), thing.scale or 1)
				)
			end)
		end)
		return if #list > 0 then table.concat(list, ", ", 1, math.min(#list, 6)) else "nothing"
	end

	-- Somebody who sees a tree as wide as a hill before her does not run into it: a point beside it on the shorter side, or where she wants to go.
	local wide = "nothing"
	local function past(x: number, z: number): (number, number)
		local toX, toZ = x, z
		run(function()
			local at = c.kernel:Get("Mount"):Place().Position
			local far = math.sqrt((x - at.X) ^ 2 + (z - at.Z) ^ 2)
			local dx, dz = (x - at.X) / math.max(far, 1), (z - at.Z) / math.max(far, 1)
			c.kernel:Get("Mount"):Solids():Near(at.X, at.Z, 60, function(thing)
				local along = (thing.x - at.X) * dx + (thing.z - at.Z) * dz
				local side = (at.X + dx * along - thing.x) * -dz + (at.Z + dz * along - thing.z) * dx
				local room = thing.wide + 12
				local there = math.sqrt((x - thing.x) ^ 2 + (z - thing.z) ^ 2)
				if
					thing.wide > 34
					and thing.wide < 90
					and along > 0
					and along < far
					and math.abs(side) < room
					and there > room
				then
					local way = if side >= 0 then room + 14 else -room - 14
					toX, toZ = thing.x - dz * way, thing.z + dx * way
					wide = string.format(
						"%s at %.0f %.0f, %.0f wide",
						tostring(thing.id or thing.recipe),
						thing.x,
						thing.z,
						thing.wide
					)
				end
			end)
		end)
		return toX, toZ
	end

	-- A finger on a thing, up or down by so many sizes. blind = why it came to nothing.
	local blind: string? = nil
	local aimed: any = nil -- where it is, or was looked for: she goes round it when nothing comes of it
	local function slide(key: string, size: number, mark: number, args: any): any
		local Big = c.kernel:Get("Big")
		local thing
		run(function()
			thing = Big:Find(key)
		end)
		blind = nil
		-- What a task or the bits of a scene put up is found by a ray, by the mark on its part. The mock has no rays: this one hits it.
		local part = nil
		if not thing then
			for _, one in c.globals.workspace:GetDescendants() do
				if one:GetAttribute("Body") == key then
					part = one
					thing = { x = one.Position.X, y = one.Position.Y - one.Size.Y / 2, z = one.Position.Z }
					break
				end
			end
		end
		if not thing then
			blind, aimed = "her machine does not know this thing", nil
			return nil
		end
		-- Where it is drawn: a sheep grazes, a weight goes up and down with its scale.
		local root = nil
		if not part then
			run(function()
				root = Big:Root(thing)
			end)
		end
		if root then
			local where = if root:IsA("Model") then root:GetPivot().Position else root.Position
			thing = { x = where.X, y = where.Y, z = where.Z, recipe = thing.recipe }
		elseif not thing.x then
			blind = "it is not drawn"
			return nil
		end
		aimed = thing
		local at = bot:At()
		local r = math.atan2(at.x - thing.x, at.z - thing.z)
		h:System("Mount"):Put(player, at.x, at.y, at.z, "looks at it", r)
		c:Advance(1, FRAME)
		local y = thing.y or c.kernel:Get("Land"):Height(thing.x, thing.z)
		local was = h:System("Big"):Size(key)
		local tries = 0
		blind = string.format(
			"not on the glass, %.0f studs away",
			math.sqrt((at.x - thing.x) ^ 2 + (at.z - thing.z) ^ 2)
		)
		for _, up in { 1, 3, 6, 0.4, 12 } do
			local point, seen = glass(V3(thing.x, y + up, thing.z))
			if seen then
				tries += 1
				blind = string.format(
					"%d slides from %d to %d on %s at %.0f %.0f %.0f, and nobody asked for anything; she is %d at %.0f %.0f %.0f, %.0f studs away, under the finger %s",
					tries,
					was,
					size,
					tostring(thing.recipe or thing.name or "it"),
					thing.x,
					y,
					thing.z,
					bot:Size(),
					at.x,
					at.y,
					at.z,
					math.sqrt((at.x - thing.x) ^ 2 + (at.z - thing.z) ^ 2),
					under(point)
				)
				world.raycastResult = if part then { Instance = part, Position = part.Position } else nil
				world.raycast = function() -- only the finger's ray hits it: nothing stands in the way of the eye (Spherecast)
					return nil
				end
				local finger = c:Finger(point)
				c:Advance(0.25, FRAME)
				world.raycastResult, world.raycast = nil, nil
				for n = 1, 4 do
					finger:Move(V2(point.X, point.Y - (size - was) * SLIDE * n / 4))
					c:Advance(0.1, FRAME)
				end
				finger:Up()
				local answer = wait(0.6, mark, "Big.Size", args)
				if answer then
					return answer
				end
			end
		end
		return nil
	end

	-- One short tap on a place in the world, a little higher or lower until something answers.
	local function tap(
		x: number,
		y: number,
		z: number,
		heights: { number },
		mark: number,
		action: string,
		args: any
	): any
		for _, up in heights do
			local point, seen = glass(V3(x, y + up, z))
			if seen then
				local finger = c:Finger(point)
				c:Advance(0.1, FRAME)
				finger:Up()
				local answer = wait(0.6, mark, action, args)
				if answer then
					return answer
				end
			end
		end
		return nil
	end

	-- A button that is on the glass and has this name.
	local function button(name: string): any
		for _, one in c:Buttons() do
			if one.Name == name then
				return one
			end
		end
		return nil
	end

	-- Round and round on what sits in her lap, as long as it takes.
	local function strokes(mark: number): any
		local Hold = c.kernel:Get("Hold")
		local Touch = t.Shared("Hold", "Touch")
		local finger
		for _ = 1, 25 / FRAME do
			local lap = Hold:Lap()
			local answer = asked(mark, "Hold.Done", nil)
			if answer or not lap then
				break
			end
			if lap.phase == "play" then
				local want = Touch.auto(lap.touch)
				local point = c.globals.workspace.CurrentCamera:WorldToViewportPoint(
					lap.base * (lap.MIDDLE + V3(want.x, want.y, 0))
				)
				local place = V2(point.X, point.Y - 58)
				if want.down and not finger then
					finger = c:Finger(place)
				elseif want.down then
					finger:Move(place)
				elseif finger then
					finger:Up()
					finger = nil
				end
			end
			c:Advance(FRAME, FRAME)
		end
		if finger then
			finger:Up()
		end
		return asked(mark, "Hold.Done", nil)
	end

	local function by(action: string, args: any, mark: number): (any, string?)
		local Big, Hud = c.kernel:Get("Big"), c.kernel:Get("Hud")
		if action == "Big.Size" and args.key ~= bot:Key() then
			local answer = slide(args.key, args.size, mark, args)
			-- Something else stands before it: she goes a third of the way round it and tries again, as one does.
			for _, turn in { 1.8, -1.8 } do
				if answer or not aimed then
					break
				end
				local at = bot:At()
				local dx, dz = at.x - aimed.x, at.z - aimed.z
				bot:Walk(
					aimed.x + dx * math.cos(turn) - dz * math.sin(turn),
					aimed.z + dx * math.sin(turn) + dz * math.cos(turn),
					5
				)
				answer = slide(args.key, args.size, mark, args)
			end
			return answer, "slide"
		elseif action == "Big.Size" or action == "Ring.Answer" then
			-- While the last clash is still on the glass, or she has just let go of somebody, the ladder says no: a child taps again.
			for _ = 1, if action == "Ring.Answer" then 12 else 4 do
				run(function()
					Big:Tap(args.size)
				end)
				local answer = wait(0.5, mark, action, args)
				if answer then
					return answer, "ladder"
				end
			end
			return nil, nil
		elseif action == "Hold.Done" then
			return strokes(mark), "finger"
		elseif action == "Hold.Give" or action == "Hold.Treat" then
			local root = Hud:Find("ring")
			local button = root and root:FindFirstChild(if action == "Hold.Treat" then "Treat" else "Back")
			if button and c:IsShown(button) then
				c:Click(button)
				return wait(1, mark, action, args), "finger"
			end
			return nil, nil
		elseif action == "Story.Pour" then
			-- Its finger shows when Mama has been a house for a moment; a tap on the small one that has just come along.
			local Friends = c.kernel:Get("Friends")
			c:Advance(3.4, FRAME)
			local pal = Friends:Body(Friends:Key(Friends:Team()[2]))
			local point, seen = nil, false
			if pal and pal.place then
				point, seen = glass(pal.place.Position + V3(0, 1, 0))
			end
			if seen then
				local finger = c:Finger(point)
				c:Advance(0.1, FRAME)
				finger:Up()
				if wait(0.6, mark, action, nil) then
					return asked(mark, action, nil), "finger"
				end
			end
			return wait(11, mark, action, nil), "by itself"
		elseif action == "Ring.Shove" then
			local finger = c:Finger(V2(420, 200))
			c:Advance(FRAME, FRAME)
			finger:Up()
			return wait(0.4, mark, action, nil), "finger"
		elseif action == "Powers.Cast" then
			-- She aims by herself, at what she looks at: the bot may have meant the thing beside it.
			local power = button("Power")
			if power then
				c:Click(power)
				return wait(1, mark, action, nil), "button Power"
			end
			return nil, nil
		elseif action == "Hills.Itch" or action == "Hills.Pull" then
			local finger = c:Finger(V2(420, 200)) -- anywhere on the meadow, and hold
			local answer = wait(0.9, mark, action, nil)
			finger:Up()
			c:Advance(FRAME, FRAME)
			return answer, "finger"
		elseif action == "Clouds.Bat" then
			local at = c.kernel:Get("Clouds"):Where(args.id)
			if at then
				return tap(at.X, at.Y, at.Z, { 0, -8, 8 }, mark, action, { id = args.id }), "finger"
			end
			return nil, nil
		elseif action == "Chain.Tickle" then
			local piece = h:Section(player, "Home").pieces[args.slot]
			local x, z
			if piece then
				x, z = h:System("Home"):Spot(player, piece.x, piece.z)
			end
			if x then
				local y = c.kernel:Get("Land"):Height(x, z)
				return tap(x, y, z, { 1, 2.5, 0.4, 5 }, mark, action, { slot = args.slot }), "finger"
			end
			return nil, nil
		end
		local shown = prompt()
		if not shown then -- it may need a moment to come
			c:Advance(0.8, FRAME)
			shown = prompt()
		end
		if not shown then
			return nil, nil
		end
		c:KeyDown("E")
		c:Advance(0.1, FRAME)
		c:KeyUp("E")
		return wait(2.2, mark, action, { task = args and args.task, key = args and args.key }),
			"prompt " .. shown
	end

	local function invoked(_, who: any, action: string, args: any): any
		if who ~= player or SELF[action] then
			return invoke(net, who, action, args)
		end
		local mark, shown = #log, prompt()
		-- Hands, or somebody before her, may have done it with the tap before.
		local answer, how = by(action, args, mark)
		if not answer then
			answer, how = invoke(net, who, action, args), nil
			c:Advance(0.2, FRAME)
		end
		if answer.ok or how then
			table.insert(touched, {
				step = bot.step,
				action = action,
				args = args,
				how = how,
				shown = if action == "Big.Size" and not how and blind then blind else shown,
				fine = answer.ok,
				why = answer.err,
			})
		end
		return answer
	end

	bot.h = setmetatable({}, {
		__newindex = h,
		__index = function(_, key)
			if key == "Advance" then
				return function(_, seconds)
					c:Advance(seconds, FRAME)
				end
			elseif key == "Invoke" then
				return invoked
			elseif key == "LastEvent" then
				return function(_, _, name)
					for i = #c.events, 1, -1 do
						if c.events[i].name == name then
							return c.events[i]
						end
					end
					return nil
				end
			end
			return h[key]
		end,
	}) :: any

	function bot:Client(path: string): any
		return c:Store(path)
	end

	-- The thumb: she runs through the real world, with everything that stands in it.
	local function push(x: number, z: number)
		local character = c.localPlayer.Character
		local human = character and character:FindFirstChildOfClass("Humanoid")
		if human then
			RobloxMock.rawSet(human, "MoveDirection", V3(x, 0, z))
		end
	end
	local function toward(x: number, z: number, seconds: number)
		local at, far = bot:At(), bot:Far(x, z)
		if far > 0.5 then
			push((x - at.x) / far, (z - at.z) / far)
		end
		c:Advance(seconds, FRAME)
		push(0, 0)
	end
	function bot:Toward(x: number, z: number): number
		toward(x, z, 0.2)
		return self:Far(x, z)
	end
	function bot:Walk(x: number, z: number, near: number?, till: (() -> boolean)?)
		local goal, best, since, side, round = near or 6, math.huge, self:Now(), 1, 0
		while self:Far(x, z) > goal and not (till and till()) do
			self:_long()
			local toX, toZ = x, z
			if round < 50 then
				toX, toZ = past(x, z)
			end
			toward(toX, toZ, if self:Far(x, z) > 60 then 0.4 else 0.13)
			local far = self:Far(x, z)
			if toX ~= x or toZ ~= z then
				round += 1 -- on her way round it is no nearer for a while, but not for ever
			end
			if far < best - 1 or round > 0 and round < 50 and (toX ~= x or toZ ~= z) then
				best, since = far, self:Now()
			elseif self:Now() - since > 9 then
				table.insert(touched, {
					step = self.step,
					action = "walk",
					args = { x = math.floor(x), z = math.floor(z) },
					shown = string.format(
						"stuck at %s, %.0f studs before it, as large as %d, beside %s; %d steps round %s",
						self:Place(),
						far,
						self:Size(),
						around(),
						round,
						wide
					),
				})
				h:System("Mount"):Put(player, x, h:System("Land"):Height(x, z), z, "carried")
				c:Advance(0.6, FRAME)
				return
			elseif self:Now() - since > 1.2 then -- something stands there: past it, on one side, then on the other
				local at = self:At()
				local dx, dz = (x - at.x) / far, (z - at.z) / far
				side = if (self:Now() - since) % 5 < 2.5 then 1 else -1
				toward(at.x - dz * side * 30 + dx * 8, at.z + dx * side * 30 + dz * 8, 0.6)
			end
		end
		table.insert(touched, { step = self.step, action = "walk", how = "thumb", fine = true })
	end
end

local function words(args: any): string
	local list = {}
	for key, value in args or {} do
		table.insert(list, key .. " " .. tostring(value))
	end
	table.sort(list)
	return table.concat(list, ", ")
end

function Thumb.report(bot: any): string
	local out, by = {}, {}
	for _, one in bot.touched do
		if one.how then
			local name = one.action .. " by " .. one.how
			by[name] = (by[name] or 0) + 1
		else
			table.insert(
				out,
				string.format(
					"- %s: %s (%s): nobody could have done that; shown: %s",
					tostring(one.step),
					one.action,
					words(one.args),
					tostring(one.shown or "no prompt")
				)
			)
		end
	end
	local done = {}
	for name, n in by do
		table.insert(done, string.format("- %s: %d", name, n))
	end
	table.sort(done)
	local problems = {}
	for _, one in bot.client:Problems() do
		table.insert(problems, "- " .. string.sub(one, 1, 300))
	end
	return table.concat({
		"## Done with fingers",
		"",
		table.concat(done, "\n"),
		"",
		"## What only the bot could do",
		"",
		if #out > 0 then table.concat(out, "\n") else "Nothing.",
		"",
		"## What the client complains of",
		"",
		if #problems > 0 then table.concat(problems, "\n") else "Nothing.",
		"",
	}, "\n")
end

return Thumb
