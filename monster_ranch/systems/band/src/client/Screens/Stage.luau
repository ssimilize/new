--[[
	Stage: who plays what, which song, and the recording. Eight places in a row; tap one, then a pet.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.Band
local Rules = require(shared.Rules)

local TABS = {
	{ id = "stage", icon = "friends", text = "Stage" },
	{ id = "songs", icon = "music", text = "Songs" },
	{ id = "tape", icon = "note", text = "Recording" },
}
local NAMES = {
	drum = "Drum",
	bass = "Bass",
	tune = "Tune",
	second = "Second",
	chop = "Chords",
	arp = "Sparkle",
	shake = "Rattles",
	choir = "Choir",
}
local ORDER = { "tune", "second", "choir", "arp", "chop", "bass", "drum", "shake" }

local function build(ctx: any): any
	local UI = ctx.UI
	local Band = ctx:Get("Band")
	local tab, chosen = Band.Tab, Band.Chosen
	local seats = ctx:Use("global.Band.seats")
	local song = ctx:Use("global.Band.song")
	local stick = ctx:Use("global.Band.stick")
	local tape = ctx:Use("profile.Band.tape")
	local on = ctx:Use("profile.Band.on")
	local pets = ctx:Use("profile.Pets.pets")
	local open = ctx:Use("profile.Worlds.open")
	local me = ctx.Player.UserId

	local function ask(action: string, args: any, done: ((any) -> ())?)
		task.spawn(function()
			local ok, answer = ctx.Net:Request(action, args)
			if not ok then
				UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "music", Kind = "bad" })
			elseif done then
				done(answer)
			end
		end)
	end

	local function words(text: any, x: number, y: number, wide: number, tall: number, more: any?): any
		local props = more or {}
		props.Text = text
		props.Align = props.Align or "left"
		props.Style = props.Style or "small"
		props.On = props.On or "paper"
		props.Position = UDim2.fromOffset(x, y)
		props.Size = UDim2.fromOffset(wide, tall)
		return UI.Text(props)
	end

	local function stage(): any
		local out = {}
		local rows = seats() or {}
		local here = {}
		for index, part in ORDER do
			local seat = rows[part]
			if seat and seat.user == me then
				here[seat.line] = part
			end
			table.insert(
				out,
				UI.Portrait({
					Name = "Seat_" .. part,
					Pet = seat and { line = seat.line, form = Laws.form(seat.kg) } or nil,
					Size = 48,
					Still = true,
					Text = NAMES[part],
					Position = UDim2.fromOffset((index - 1) * 53, if chosen() == part then 0 else 5),
					Do = function()
						if seat and seat.user == me then
							ask("Stand", { part = part })
						end
						chosen(part)
					end,
				})
			)
		end
		local wish = chosen()
		local count = 0
		for _, line in ctx:Get("Pets"):Lines() do
			local kg = ctx:Get("Pets"):Kg(line)
			local at = here[line]
			local x, y = count % 8 * 53, 88 + count // 8 * 62
			count += 1
			table.insert(
				out,
				UI.Portrait({
					Name = "Play_" .. line,
					Pet = { line = line, form = Laws.form(kg) },
					Size = 48,
					Still = true,
					Shadow = at ~= nil,
					Position = UDim2.fromOffset(x, y),
					Do = function()
						if at and (wish == nil or wish == at) then
							ask("Stand", { part = at })
						else
							ask("Sit", { line = line, part = wish }, function(answer)
								chosen(nil)
								Band.Last({ line = line, part = answer.part })
							end)
						end
					end,
				})
			)
		end
		-- Who came last and what she plays; or who sits on the place that was tapped.
		local last = Band.Last()
		local seat = wish and rows[wish]
		if seat then
			last = { line = seat.line, part = wish }
		end
		local says: any = "Who plays here?"
		if last and (seat or not wish) and rows[last.part] then
			says = { "%s: %s", Lines.ById[last.line].name, UI.Say(Rules.sound(last.line, last.part)) }
		end
		table.insert(out, words(says, 0, 65, 400, 20, { Style = "body", Wrap = false }))
		return out
	end

	local function songs(): any
		local out = { words("A song for every world you reach", 0, 0, 420, 20, { Style = "body" }) }
		for place, world in Worlds.List do
			local far = place > (open() or 1)
			table.insert(
				out,
				UI.Button({
					Name = "Song_" .. world.id,
					Text = world.name,
					Icon = if far then "lock" else "note",
					Kind = if song() == world.id then "main" else "soft",
					Big = "small",
					Width = 138,
					Off = far and "You learn this song when you get there." or nil,
					Position = UDim2.fromOffset((place - 1) % 3 * 144, 24 + (place - 1) // 3 * 45),
					Do = function()
						ask("Song", { world = world.id })
					end,
				})
			)
		end
		return out
	end

	local function recording(): any
		local now = tape()
		if not now then
			return {
				UI.Icon("note", { Size = 64, Position = UDim2.fromOffset(0, 10) }),
				words(
					"Conduct eight bars, and your ranch plays them for you.",
					76,
					14,
					330,
					60,
					{ Style = "body" }
				),
			}
		end
		local out = {
			words("My ranch plays my song", 0, 4, 250, 24, { Style = "body" }),
			UI.Toggle({
				Name = "TapeOn",
				Value = Band.Home,
				Position = UDim2.fromOffset(300, 0),
				Changed = function(value)
					ask("Play", { on = value })
				end,
			}),
			words(Worlds.ById[now.song].name, 0, 36, 300, 20),
		}
		local count = 0
		for _, part in ORDER do
			local seat = now.seats[part]
			if seat then
				table.insert(
					out,
					UI.Portrait({
						Pet = { line = seat.line, form = Laws.form(seat.kg) },
						Size = 48,
						Still = true,
						Text = NAMES[part],
						Position = UDim2.fromOffset(count * 53, 62),
					})
				)
				count += 1
			end
		end
		return out
	end

	Live.Effect(function()
		Band.Home(on() == true)
	end)

	return UI.Panel({
		Title = "Pet band",
		Icon = "music",
		Tabs = TABS,
		Tab = tab,
		Main = {
			function()
				if Band.New() then
					return UI.Button({
						Name = "Keep",
						Text = "Keep it",
						Icon = "gift",
						Kind = "good",
						Do = function()
							ask("Keep", {}, function()
								Band.New(false)
								tab("tape")
							end)
						end,
					})
				end
				local mine = false
				for _, seat in seats() or {} do
					mine = mine or seat.user == me
				end
				local far = not Band.Near()
				local held = stick()
				return UI.Button({
					Name = if far then "GoStage" else "Conduct",
					Text = if far then "Go there" else "Conduct",
					Icon = if far then "bubble" else "music",
					Kind = "main",
					Wants = mine and not held,
					Off = if far
						then nil
						elseif not mine then "Put a pet on the stage first."
						elseif held and held.user ~= me then "Somebody is conducting. You are next!"
						else nil,
					Do = function()
						if far then
							Band:Go()
						else
							Band:Conduct()
						end
					end,
				})
			end,
		},
		Children = function()
			-- What is read here is built again when it changes.
			local which = tab()
			local _ = pets()
			return if which == "stage" then stage() elseif which == "songs" then songs() else recording()
		end,
	})
end

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local root = UI.Make("Frame", {
			Name = "Stage",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil
		return {
			Root = root,
			Open = function()
				stop = stop or UI.Mount(root, function()
					return build(ctx)
				end)
			end,
			Close = function()
				if stop then
					stop()
					stop = nil
				end
				ctx:Get("Band").Chosen(nil)
			end,
		}
	end,
}
