--[[
	Preview: puts a ranch with some pets into a scene and lands an egg on it. Only for pictures (preview/*.scene.luau).

		local film = Preview(s, c, h, player, { crew = { { "budling", 14 } }, book = { "staticat", ... } })
		film:Egg{ nest, size, line, coat, new, twins, up, bullseye, ending, late, prints, called, gift }      flies in, as after a flight
		film:Tap()   film:On(seconds, label?)   film:Until("love")
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)
local Worlds = require(ReplicatedStorage.Content.Worlds)

local Runs = require(script.Parent.World.Runs)

type Any = any

return function(Eggs: Any, s: Any, c: Any, h: Any, player: Any, options: Any): Any
	local plot = Sky.plot(1)
	local save = h:Section(player, "Pets")
	local film: Any = { Plot = plot }

	local function welcome(line: string, kg: number?, coat: string?)
		local result = h:System("Pets"):Welcome(player, line, coat)
		if kg then
			save.pets[line].eaten = Laws.eatenFor(kg, 0)
			save.pets[line].shown = Laws.form(kg)
		end
		return result
	end
	local function send()
		for _, path in
			{
				{ "Pets", "pets" },
				{ "Pets", "team" },
				{ "Eggs", "shell" },
				{ "Eggs", "misses" },
				{ "Eggs", "prints" },
			}
		do
			h.kernel.State:Dirty(player, { "profile", path[1], path[2] })
		end
		h.kernel.State:FlushAll()
	end
	for _, row in options.crew or {} do
		welcome(row[1], row[2], row[3])
	end
	send()
	c:Advance(0.1)

	c.character:PivotTo(plot * CFrame.new(Ranch.PAD + Vector3.new(0, 3, 0)))
	s:Avatar(plot * CFrame.new(Ranch.PAD) * CFrame.Angles(0, 1.9, 0))

	function film:On(seconds: number, label: string?)
		s:Step(seconds)
		if label then
			s:Shot(label)
		end
	end
	function film:Show(): Any
		return Eggs.Show().Now
	end
	function film:Until(state: string)
		for _ = 1, 900 do
			local show = self:Show()
			if not show or show.state == state then
				return
			end
			s:Step(1 / 60)
		end
	end
	function film:Tap()
		local size = workspace.CurrentCamera.ViewportSize
		local finger = c:Finger(Vector2.new(size.X * 0.5, size.Y * 0.45))
		finger:Up()
	end
	function film:Egg(egg: Any): Any
		local line = egg.line or "staticat"
		local row = Lines.ById[line]
		local nest = table.find(Worlds.List, Worlds.ById[row.world]) or 1
		local size = egg.size or 2
		local result = welcome(line, nil, egg.coat)
		local shell = {
			line = line,
			rarity = row.rarity,
			new = result.new,
			twins = result.twins,
			family = result.family,
			up = result.up,
			coat = egg.coat or false,
			newCoat = result.newCoat,
			size = size,
			nest = nest,
			prints = egg.prints or false,
			called = egg.called or false,
			gift = egg.gift or false,
		}
		h:Section(player, "Eggs").prints[row.world] = egg.prints or 0
		h:Section(player, "Eggs").shell = shell
		send()
		Eggs.Show().Ending = egg.ending or "plain"
		Eggs.Show().Whim = egg.whim
		local made = Eggs:Make(nest, size)
		made:Odds(egg.glow or 3)
		if egg.coat and not egg.gift then
			made:Charge(egg.coat)
		end
		local tell = Eggs:Land({
			egg = made,
			at = plot * CFrame.new(Ranch.PAD + Vector3.new(-3.4, 2.4, -0.6)),
			bullseye = egg.bullseye,
		})
		if not egg.late then
			tell(shell)
		end
		film.Tell = function()
			tell(shell)
		end
		return shell
	end
	-- One coat runs over one body, for a picture of all ten.
	function film.Run(body: Any, coat: string): Any
		return Runs.new(Eggs.Show()._ctx, body, coat)
	end
	return film
end
