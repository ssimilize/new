--[[
	Stage: everything the player sees, hears and feels that is not a thing. Get it as ctx.Stage. README.md has an example
	for each part; the header of the file named here has the details.

		Stage.Time()                          Live number: speed of the world (0 while the picture is held)    Time
		Stage.Freeze(seconds)                 holds the picture: 0.03 for a hazard, 0.05 a landing, 0.08 a giant's
		Stage.Slow(factor, seconds) -> cancel
		Stage.Camera                          :Take :Shake :Kick :Play .look                                  Camera
		Stage.Show({ { 0, fn }, { 0.4, fn }, hide = true }) -> handle   :Skip :Stop :Then .Done                 Show
		Stage.Beat() -> number                beats of 120 a minute since the start; its fraction is the place in the beat
		Stage.OnBeat(fn, every?) -> stop      fn(number) on every beat, or every 0.5, 2, 4 ...                  Beat
		Stage.ToBeat(every?) -> seconds       until the next beat (or eighth: 0.5, bar: 4)
		Stage.LandBeat() -> number            the same number for everybody in the land; on the server
		                                      workspace:GetServerTimeNow() * 2. The music on the ground keeps to its bar lines
		Stage.Fx                              :Burst :Wave :Loop :Trail                                       Fx, Effects
		                                      :Fly :Pop :Flash :Lines :Edge :Confetti                             Screen
		Stage.Ground                          :Add :Jolt :Print   everything small hops; footprints                Ground
		Stage.Light                           :Look :Push .deep .Now .Sky                                Light, Looks, Sky
		Stage.Moment(name, where, options)    sound, effect, lens, held picture and buzz in one: "land.giant",
		                                      "bang", "legendary" ...                                         Moments
		Stage.World(id, seconds?)             light, sky, dust and music of a world together
		Stage.Card(id, zone?, az, done) -> stop   a small picture of that sky for the interface
		Stage.Ahead(id, zone?)                paints that world's sky in the background, before the player gets there
		Stage.Sketch(id, zone?)               only a small draft of it, for all worlds somebody may race through
		Stage.Sound                           :Play :Note :Voice :Loop :Names                    Sound, Sounds, Voices
		Stage.Listen({ body = 0..3, dream? })   whose ears: music and air of the ground for a kitten, a horse, a house, a hill; nil
		Stage.AtHome(on)                      she is in a yard: the quiet pages of the song
		Stage.Works:Set({ { place, at } })    the workplaces as one rhythm                             Works
		Stage.Band                            :World :Energy :Drop :Hush :Bang :Resume :Section :Hit :Duck      Band
		                                      the air of every place follows by itself                          Rooms
		Stage.Buzz("light" | "medium" | "heavy")                                                                Buzz
		Stage.Quality.Rate                    frames a second, measured over 5 seconds                       Quality
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Cover = require(script.Parent.Cover)

local Release = require(game:GetService("ReplicatedStorage").Content.Release)
local Audio = require(script.Audio)
local Band = require(script.Band)
local Beat = require(script.Beat)
local Buzz = require(script.Buzz)
local Camera = require(script.Camera)
local Fx = require(script.Fx)
local Ground = require(script.Ground)
local Light = require(script.Light)
local Looks = require(script.Looks)
local Moments = require(script.Moments)
local Quality = require(script.Quality)
local Rooms = require(script.Rooms)
local Screen = require(script.Screen)
local Show = require(script.Show)
local Songs = require(script.Songs)
local Sound = require(script.Sound)
local Sprites = require(script.Sprites)
local Time = require(script.Time)
local Works = require(script.Works)

local LOUD = { effects = 0.8, music = 0.55 } -- of the busses when the player's slider is at 1

local Stage = {}

-- The interface leaves for a show and comes back as it was.
local function hudOf(kernel: any): (boolean) -> ()
	local before: any = nil
	return function(on: boolean)
		local hud = kernel.Core.UI and kernel.Core.UI.Hud
		if not hud then
			return
		end
		if on then
			hud:Mode(before or "ranch")
			before = nil
		elseif not before then
			before = Live.IsLive(hud.Current) and hud.Current() or "ranch"
			hud:Mode("show")
		end
	end
end

-- One row of Moments.luau, right now.
local function play(row: any, where: any, options: any, skipped: boolean)
	local band = Stage.Band
	-- What the rest of the game hangs on happens also when the show is skipped.
	if row.bang then
		band:Bang()
	elseif row.hush and not skipped then
		band:Hush(if row.hush == true then nil else row.hush)
	elseif row.resume then
		band:Resume()
	end
	local colour = options.colour
	if row.edge then
		Stage.Fx:Edge(colour or Color3.fromRGB(255, 207, 56), if skipped then 0 else row.edge)
	end
	if row.lines then
		Stage.Fx:Lines(if skipped then 0 else row.lines)
	end
	if skipped then
		return
	end
	if row.sound then
		Stage.Sound:Play(row.sound, {
			at = where,
			pitch = (row.pitch or 1) * (options.pitch or 1),
			volume = (row.volume or 1) * (options.volume or 1),
			body = options.body,
			was = options.was,
			other = options.other,
			stuff = options.stuff,
			soft = options.soft,
			line = options.line,
			loser = options.loser,
			count = options.count,
			force = options.force,
		})
	end
	if row.fx then
		-- "floor.*": the one of the world the player is in, or of options.craft
		Stage.Fx:Burst((string.gsub(row.fx, "%*", Stage.Fx:Craft(options.craft))), where, {
			craft = options.craft,
			colour = colour,
			size = (row.size or 1) * (options.size or 1),
			ride = options.ride,
			stream = options.stream,
			ground = options.ground,
			normal = options.normal,
		})
	end
	if row.duck then
		band:Duck(row.duck[1], row.duck[2])
	end
	if row.light then
		local push = Stage.Light:Push(row.light[1], nil, row.light[2])
		task.delay(row.light[3], function()
			push:Release(row.light[4])
		end)
	end
	if row.flash then
		Stage.Fx:Flash(
			(colour or Color3.new(1, 1, 1)):Lerp(Color3.new(1, 1, 1), 0.6),
			row.flash[1],
			row.flash[2]
		)
	end
	if row.confetti then
		Stage.Fx:Confetti()
	end
	if row.jolt then
		Stage.Ground:Jolt(where, row.jolt)
	end
	if row.shake then
		Stage.Camera:Shake(row.shake, where)
	end
	if row.kick then
		Stage.Camera:Kick(row.kick)
	end
	if row.freeze then
		Stage.Freeze(row.freeze)
	end
	if row.buzz then
		Stage.Buzz(row.buzz)
	end
end

function Stage.Moment(name: string, where: any, options: any?): any
	local rows = Moments[name]
	assert(rows, "Stage.Moment: there is no moment called " .. tostring(name))
	if type(rows) == "function" then -- not the same for a mouse and a mountain
		rows = rows(options or {}, Stage.Fx:Craft(options and options.craft))
	end
	local show = {}
	for index, row in rows do
		show[index] = {
			row[1],
			function(skipped)
				play(row, where, options or {}, skipped)
			end,
		}
	end
	return Stage.Show(show)
end

-- Whose ears: { body = 0..3, dream = id? }. On the ground, music and air follow the size of the body one is (Land.luau,
-- Rooms.luau) and the hour in the sky. nil: nobody's, as at the seesaw. Cheap: call it whenever the body changes.
local ears: any = nil
local yard = false
function Stage.Listen(who: { body: number?, dream: string? }?)
	ears = who and { body = who.body or 1, dream = who.dream or false, night = false }
	Stage.Rooms:Body(if who then who.body or 1 else nil)
	Stage.Band:Ground(ears)
end

-- She is in her own yard (or in a friend's): the quiet pages of the song.
function Stage.AtHome(on: boolean)
	yard = on
end

function Stage.World(id: string, seconds: number?)
	Stage.Light:Look(id, seconds)
	Stage.Fx:World(id)
	Stage.Band:World(id)
end

-- zone: of the Deep Sky
function Stage.Ahead(id: string, zone: number?)
	Stage.Light.Sky:Ahead(if zone then Stage.Light.deep(id, zone) else Looks[id])
end

function Stage.Sketch(id: string, zone: number?)
	Stage.Light.Sky:Sketch(if zone then Stage.Light.deep(id, zone) else Looks[id])
end

function Stage.Card(id: string, zone: number?, az: number, done: (any) -> ()): () -> ()
	return Stage.Light.Sky.Card(if zone then Stage.Light.deep(id, zone) else Looks[id], az, done)
end

function Stage.Attach(kernel: any)
	local prefs, steps = kernel.Prefs, kernel.Steps

	local time = Time.new()
	local audio = Audio.new()
	local beat = Beat.new(audio.Now)
	local band = Band.new(audio, beat, Songs)

	beat:Share(function()
		return workspace:GetServerTimeNow()
	end, function()
		return band:Give()
	end)

	local rooms = Rooms.new(audio, band)
	local quality = Quality.new(prefs)
	local held = time.Speed
	steps:Add(function(dt)
		quality:Frame(dt, Cover.Closed())
		time:Tick()
		beat:Step(dt, held() == 0)
		band:Step(dt)
		local now, camera = Stage.Light and Stage.Light.Now, workspace.CurrentCamera
		local hour = now and now.clock or 12
		if ears then
			ears.night = hour < 6 or hour >= 19.5
			ears.home = yard
			band:Ground(ears)
		end
		rooms:Step(dt, hour, camera and camera.CFrame.Position)
		if Stage.Works then
			Stage.Works:Step(audio.Now())
		end
	end, { name = "Stage.Clock" })

	-- Effects are drawn only while one sounds.
	local sound, sounding
	sound = Sound.new(audio, beat, band, function()
		if not sounding then
			sounding = steps:Add(function()
				if not sound:Step() then
					sounding:Disconnect()
					sounding = nil
				end
			end, { name = "Stage.Sound" })
		end
	end)

	local sprites = Sprites.new()
	local screen =
		Screen.new(steps, time.Speed, prefs, sprites, (Players.LocalPlayer :: any):WaitForChild("PlayerGui"))
	local fx: any = Fx.new(steps, time.Speed, sprites)
	for _, name in { "Fly", "Pop", "Flash", "Lines", "Edge", "Confetti" } do
		fx[name] = function(_, ...)
			return screen[name](screen, ...)
		end
	end
	fx.Calm = function(): boolean
		return not prefs.Motion()
	end
	local light = Light.new(steps, prefs, screen, beat)
	Stage.Fx = fx
	Stage.Light = light

	Stage.Time = time.Speed
	Stage.Camera = Camera.new(steps, time.Speed, prefs, function()
		if Release.Set == "sky" or not kernel.Core.Critters then
			return nil
		end
		return kernel.Core.Critters.Scene()
	end)
	Stage.Camera.Soften = function()
		screen:Flash(Color3.fromRGB(24, 20, 34), 0.35, 0.2)
	end
	Stage.Beat = function()
		return beat:Now()
	end
	function Stage.LandBeat(): number
		return beat:Shared()
	end
	Stage.Sound = sound
	Stage.Works = Works.new(beat, sound)
	Stage.Band = band
	Stage.Rooms = rooms
	Stage.Buzz = Buzz(prefs)
	Stage.Quality = quality
	Stage.Ground = Ground.new(steps, time.Speed, fx, sound)

	local hud = hudOf(kernel)
	function Stage.Freeze(seconds: number)
		time:Freeze(seconds)
	end
	function Stage.Slow(factor: number, seconds: number)
		return time:Slow(factor, seconds)
	end
	function Stage.Show(show: any)
		return Show.run(steps, time.Speed, hud, show)
	end
	function Stage.OnBeat(fn: (number) -> (), every: number?)
		return beat:On(fn, every)
	end
	function Stage.ToBeat(every: number?): number
		return beat:Until(every or 1)
	end

	Live.Effect(function()
		audio.Volume("effects", prefs.Effects() * LOUD.effects)
		band:Volume(prefs.Music() * LOUD.music)
	end)
	Live.Effect(function()
		local level = prefs.Quality()
		sound:Quality(level)
		band:Quality(level)
		rooms:Quality(level)
		fx:Quality(level)
		screen:Quality(level)
		Stage.Ground:Quality(level)
		light:Quality(level)
	end)

	-- Nearly everybody opens her eyes in Toon: its sky is painted behind the cover, before anybody asks for it.
	if Release.Set == "wild" and Cover.Closed() then
		light.Sky:Ahead(Looks.toon)
	end

	-- Without the window the music stops; it comes back on the grid.
	UserInputService.WindowFocusReleased:Connect(function()
		band:Pause(true)
	end)
	UserInputService.WindowFocused:Connect(function()
		band:Pause(false)
	end)

	-- Everything that will be heard is loaded in the background, two files a frame.
	task.spawn(function()
		for index, url in sound:Files() do
			audio.Warm(url)
			if index % 2 == 0 then
				task.wait()
			end
		end
	end)
end

return Stage
