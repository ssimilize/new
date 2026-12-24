--[[
	Insides: who lives in a mouse hole (Config, `inside`), what stands there, and one joke each. The rules of the rooms are the same everywhere
	(shared/Kinds/Hole); what is stuck in the way and what wants a light are things of the house. Shapes: system burrow.

		dig      a mole who digs: up he comes, beside her, looks, and it is the wrong place again
		parlour  a mouse: the eyes of her grandmother on the wall go along with whoever walks by
		library  a worm: he looks out of a book; come nearer, and he looks out of another one
		socks    whoever takes the left ones: a tower of rolled socks that is built up again as soon as one looks away

		Insides.LOOK[inside] = { room, wall, veil, things = { cork = { recipe, high } ... } }
		local joke = Insides.new(shelf, inside, base, rooms)     joke:Step(dt)     joke:Destroy()
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Hole = require(Shared.Kinds.Hole)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local L, W = Hole.LONG, Hole.WIDE

local CORK, CANDLE = { recipe = "toon/task_in_cork", high = 8 }, { recipe = "toon/task_in_candle", high = 8 }

local Insides = {}

Insides.LOOK = {
	dig = { room = "toon/task_burrow", wall = "toon/task_burrow_wall", veil = "toon/task_roots", things = {} },
	parlour = {
		room = "toon/task_in_parlour",
		wall = "toon/task_in_parlour_wall",
		veil = "toon/task_in_curtain",
		things = { cork = CORK, lamp = CANDLE },
	},
	library = {
		room = "toon/task_in_library",
		wall = "toon/task_in_library_wall",
		veil = "toon/task_in_curtain",
		things = { lamp = CANDLE },
	},
	socks = {
		room = "toon/task_in_socks",
		wall = "toon/task_in_socks_wall",
		veil = "toon/task_in_curtain",
		things = { cork = { recipe = "toon/task_in_roll1", high = 2.6 } },
	},
} :: { [string]: any }

-- Room n; every other one stands the other way round.
function Insides.at(base: CFrame, n: number): CFrame
	local at = base * CF(0, 0, (n - 1) * L)
	return if n % 2 == 0 then at * CF(0, 0, L) * TURN(0, math.pi, 0) else at
end

type Joke = { Step: (any, number, Vector3) -> (), Drop: (any) -> () }
local Jokes: { [string]: (any, CFrame, number) -> any } = {}

function Jokes.dig(shelf: any, base: CFrame, _rooms: number)
	local mole, time, since, at = nil, 0, -2, base
	local joke = {}
	function joke.Step(_, dt: number, me: Vector3)
		time += dt
		local t = time - since
		if not mole and t > 5 then
			local z = base:PointToObjectSpace(me).Z
			local side = if math.floor(time) % 2 == 0 then 1 else -1
			since = time
			at = base * CF(side * 7.4, 0, math.clamp(z + 11, 6, L * 3 - 6)) * TURN(0, math.pi - side * 0.5, 0)
			mole = shelf.Kit:Put("toon/mole", at * CF(0, -5, 0), { scale = 0.42 })
			shelf.Stage.Fx:Burst("dust", at.Position, { size = 1 })
			shelf.Stage.Sound:Play("pop", { at = at.Position, pitch = 1.2 })
		elseif mole then
			-- up, left, right, oh, and down again
			local up = if t < 0.3 then t / 0.3 elseif t < 2.2 then 1 else math.max(0, 1 - (t - 2.2) / 0.25)
			local look = if t > 0.6 and t < 1.7 then math.sin((t - 0.6) / 1.1 * math.pi * 2) * 0.8 else 0
			mole:PivotTo(at * CF(0, -4.2 + 3.6 * up, 0) * TURN(0, look, 0))
			if t > 1.7 and not joke.said then
				joke.said = true
				shelf.Stage.Sound:Play("surprised", { at = at.Position, pitch = 1.3 })
			elseif t > 2.5 then
				shelf.Kit:Drop(mole)
				mole, joke.said = nil, nil
			end
		end
	end
	function joke.Drop()
		if mole then
			shelf.Kit:Drop(mole)
		end
	end
	return joke
end

function Jokes.parlour(shelf: any, base: CFrame, rooms: number)
	local list, time = {}, 0
	for n = 1, rooms do
		-- the middle of her eyes in the picture (burrow Kit/inside)
		list[n] = { at = Insides.at(base, n) * CF(-W / 2 + 1.86, 9.5, 20) }
		list[n].eyes = shelf.Kit:Put("toon/task_in_eyes", list[n].at)
	end
	return {
		Step = function(_, dt: number, me: Vector3)
			time += dt
			for n, one in list do
				local to = one.at:PointToObjectSpace(me + V(0, 1, 0))
				local far = math.max(1, to.Magnitude)
				local shut = (time + n * 1.7) % 5.3 < 0.14
				one.eyes:PivotTo(
					one.at
						* CF(
							if shut then -0.4 else 0,
							math.clamp(to.Y / far, -1, 1) * 0.22,
							math.clamp(to.Z / far, -1, 1) * 0.2
						)
				)
			end
		end,
		Drop = function()
			for _, one in list do
				shelf.Kit:Drop(one.eyes)
			end
		end,
	}
end

-- Where he can look out: right, up, ahead in a room.
local BOOKS = { { -1, 5.6, 14 }, { 1, 5.6, 22 }, { -1, 1.2, 31 }, { 1, 10, 35 } }

function Jokes.library(shelf: any, base: CFrame, rooms: number)
	local slots = {}
	for n = 1, rooms do
		for _, slot in BOOKS do
			local side = slot[1]
			table.insert(
				slots,
				base
					* CF(side * (W / 2 - 3.2), slot[2], (n - 1) * L + slot[3])
					* TURN(0, if side < 0 then 0 else math.pi, 0)
			)
		end
	end
	local model = shelf.Kit:Put("toon/task_in_worm", slots[1])
	local now, out, time = 1, 0, 0
	return {
		Step = function(_, dt: number, me: Vector3)
			time += dt
			local far = (slots[now].Position - me).Magnitude
			local shy = far < 8.5
			if shy and out > 0.9 then
				shelf.Stage.Sound:Play("squeak", { at = slots[now].Position, pitch = 1.4 })
			end
			out = math.clamp(out + (if shy or far > 34 then -5 else 2.4) * dt, 0, 1)
			if out == 0 and (shy or far > 34) then
				-- the next one ahead of her that is not too near
				local z = base:PointToObjectSpace(me).Z
				for n, slot in slots do
					local ahead = base:PointToObjectSpace(slot.Position).Z - z
					if n ~= now and ahead > 7 and ahead < 24 then
						now = n
						shelf.Stage.Sound:Play("pop", { at = slot.Position, pitch = 1.6, volume = 0.6 })
						break
					end
				end
			end
			local s = out * out * (3 - 2 * out)
			model:PivotTo(
				slots[now]
					* CF(-5.4 * (1 - s), math.sin(time * 2) * 0.12, 0)
					* TURN(0, math.sin(time * 1.3) * 0.25, 0)
			)
		end,
		Drop = function()
			shelf.Kit:Drop(model)
		end,
	}
end

local TOWER = { { 1.5, 0 }, { -1.5, 0 }, { 0, 0 } } -- the lowest three; two more on them and one on top

function Jokes.socks(shelf: any, base: CFrame, rooms: number)
	local towers = {}
	for n = 1, rooms do
		local side = if n % 2 == 0 then -1 else 1
		local tower = { at = base * CF(side * 8, 0, (n - 1) * L + 15), t = 0, down = false, balls = {} }
		for i = 1, 5 do
			local stand = if i <= 3
				then V(TOWER[i][1], 0, if i == 3 then 2.3 else 0)
				elseif i == 4 then V(0, 2.1, 0.8)
				else V(0.2, 4.2, 0.8)
			local a = i * 1.35
			tower.balls[i] = {
				stand = stand,
				lie = V(math.sin(a) * (3 + i * 0.6) - side * 2.4, 0, math.cos(a) * (3 + i * 0.8)),
				model = shelf.Kit:Put(`toon/task_in_roll{i % 3 + 1}`, tower.at * CF(stand)),
			}
		end
		towers[n] = tower
	end
	return {
		Step = function(_, dt: number, me: Vector3)
			for _, tower in towers do
				local far = (tower.at.Position - me).Magnitude
				if not tower.down and far < 7.5 then
					tower.down = true
					shelf.Stage.Sound:Play("wobble", { at = tower.at.Position })
					shelf.Stage.Buzz("light")
				elseif tower.down and far > 15 and tower.t >= 1 then
					tower.down = false
					shelf.Stage.Sound:Play("giggle", { at = tower.at.Position, pitch = 1.3, volume = 0.7 })
				end
				tower.t = math.clamp(tower.t + (if tower.down then dt / 0.9 else -dt / 1.4), 0, 1)
				for i, ball in tower.balls do
					local t = math.clamp(tower.t * 1.5 - (5 - i) * 0.1, 0, 1)
					local at = ball.stand:Lerp(ball.lie, t)
					local hop = math.abs(math.sin(t * math.pi * 2)) * (1 - t) * 3.5
					local sway = if tower.t == 0 then math.sin(far * 0.5 + i) * 0.03 else 0
					ball.model:PivotTo(tower.at * CF(at.X + sway, at.Y + hop, at.Z) * TURN(t * 7, i, 0))
				end
			end
		end,
		Drop = function()
			for _, tower in towers do
				for _, ball in tower.balls do
					shelf.Kit:Drop(ball.model)
				end
			end
		end,
	}
end

local Joke = {}
Joke.__index = Joke

function Insides.new(shelf: any, inside: string, base: CFrame, rooms: number): any
	return setmetatable({ shelf = shelf, made = Jokes[inside](shelf, base, rooms) }, Joke)
end

function Joke:Step(dt: number)
	self.made:Step(dt, self.shelf.Mount:Place().Position)
end

function Joke:Destroy()
	self.made:Drop()
end

return Insides
