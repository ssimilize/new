--!native
--!optimize 2
--[[
	Her face as it lives, moment by moment: Mood and Gaze as the game runs them, on her real head.

		lune run systems/hero_hair/tools/moods <out> <look words> <scene> [every seconds] [from] [cells]
		scenes: idle, fly, dive, say, or a row of Mood.FEEL (star bump gift love launch ...)       YAW=180 TALL=2.1 W=300 H=270
]]
local process = require("@lune/process")
local draw = require("./Draw")
local V3 = draw.V3
local Wear = draw.Wear
local env = process.env

local out, words, scene = process.args[1] or "hh_moods", process.args[2] or "storm", process.args[3] or "idle"
local every, from = tonumber(process.args[4]) or 0.2, tonumber(process.args[5]) or 0
local cells = tonumber(process.args[6]) or 12
local W, H = tonumber(env.W) or 300, tonumber(env.H) or 270
local SIDE = 512

-- A living face for a hero of Draw: what core/client/Hero/Alive does, into a buffer.
local function living(hero: any, seed: number?): any
	local self =
		{ mood = Wear.Mood.new(seed or 0), eyes = {}, rows = {}, pixels = buffer.create(SIDE * SIDE * 4) }
	function self.Step(_, dt: number, state: any)
		local eyes = self.shown and self.eyes[self.shown]
		state.pupil = eyes and eyes.pupil
		local face = self.mood:Step(dt, state)
		self.shown = face.look
		return face
	end
	function self.Paint(_): buffer
		local name, face = self.shown, self.mood.out
		self.rows[name] = self.rows[name] or Wear.Face.paint(hero.face, name, SIDE)
		if not self.eyes[name] then
			local own: any = {}
			for i = 1, 2 do
				own[i] = Wear.Gaze.new(hero.face, name, SIDE, i)
				own.pupil = own.pupil or own[i].pupil
			end
			self.eyes[name] = own
		end
		buffer.copy(self.pixels, 0, self.rows[name])
		for i = 1, 2 do
			local eye = self.eyes[name][i]
			if eye.moves then
				face.lid = face.blink[i]
				local pixels, x, y, wide, tall = eye:Write(face)
				for row = 0, tall - 1 do
					buffer.copy(self.pixels, ((y + row) * SIDE + x) * 4, pixels, row * wide * 4, wide * 4)
				end
			end
		end
		return self.pixels
	end
	return self
end

local hero = draw.hero(draw.look(words))
local pose = if scene == "fly" then "fly" elseif scene == "dive" then "dive" else "stand"
local actor = draw.actor(hero, { pose = pose })
local face = living(hero)
if scene == "say" then
	face.mood:Say(99)
elseif Wear.Mood.FEEL[scene] then
	face.mood:Feel(scene)
end
local pictures, time, nextAt = {}, 0, from
local wind = if pose == "stand" then nil else V3.new(0, if pose == "dive" then 40 else -20, 0)
while #pictures < cells do
	if time >= nextAt - 1e-6 then
		nextAt += every
		actor.pixels = face:Paint()
		local place = Wear.Figure.warp(actor.now, draw.CFrame.new(), Wear.Figure.INDEX.neck)
			* Wear.Figure.M.head
		table.insert(
			pictures,
			draw.frame(hero, {
				yaw = tonumber(env.YAW) or 180,
				up = if pose == "stand" then 2 else 0,
				at = place + V3.new(0, 0.12, 0),
				tall = tonumber(env.TALL) or 2.3,
				actor = actor,
				roll = nil,
			}, W, H)
		)
	end
	local dt = 1 / 60
	time += dt
	actor:Step(dt, { pose = pose, wind = wind })
	local s = face:Step(dt, {
		look = actor.mover.face or "neutral",
		air = pose ~= "stand",
		idle = pose == "stand",
		fall = if pose == "dive" then 110 elseif pose == "fly" then -40 else 0,
		speed = 0,
		turn = if pose == "fly" then 70 * math.sin(time * 1.4) else 0,
		awake = 0,
	})
	if env.TELL then
		print(string.format("%.2f %s %.2f %.2f lid %d", time, s.look, s.x, s.y, s.blink[1]))
	end
end
draw.page(pictures, tonumber(env.COLS) or 6, W, H, "build/shots/" .. out .. ".png")
