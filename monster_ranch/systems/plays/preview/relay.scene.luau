-- Relay of lights, from the mast to the finish.   python tools/shot.py plays/relay --size 568x320 --scale 2 --strip 3
return function(s)
	local Vector3 = s.Vector3 or Vector3 -- the rehearsal (tools/dry.spec) has its own
	local need = s.need or require
	local g = require("./Set")(s, { x = 40, z = 60 })
	local w = g.w
	local lawn = w.Plays:_lawn("toon")
	local Relay = need(s.game:GetService("ReplicatedStorage").Systems.Plays.Games.Relay)
	w.Plays:Wake("toon", "relay")
	g.Run(1)
	g.Look(Vector3.new(10, 26, 84), Vector3.new(0, 15, 0), 50)
	g.Shot("a flag that climbs")
	w.Go(g.p, 14, 30)
	g.Eyes()
	g.To("play", 30)
	local key = "u" .. g.p.UserId
	local function run()
		local state = w.Row().now
		local play = lawn.play
		if not state or not state.teams or play.done then
			return g.Thumb(0, 0)
		end
		local team = w.Row().who[key].team
		local one, p = state.teams[team], g.Mount:Place().Position
		local x, z = p.X - w.at.x, p.Z - w.at.z
		local angle, gx, gz = math.atan2(x, z), 0, 0
		if one.run == key or one.next == key and 2 * math.pi - play.race[team].far < 0.55 then
			gx, gz = Relay.at(angle + 0.3, Relay.R)
			local mate = one.back and one.run == key and one.next and lawn.bodies[one.next]
			if mate then
				gx, gz = mate.x - w.at.x, mate.z - w.at.z
			end
		else
			gx, gz = Relay.at(w.at.turn + Relay.gate(team) + 0.1, Relay.R)
		end
		return g.Thumb(gx - x, gz - z)
	end
	g.Run(3, run)
	g.Shot("thistles")
	g.Look(Vector3.new(0, 66, 92), Vector3.new(0, 2, 0), 54)
	g.Shot("the whole track")
	g.Eyes()
	local function lap(n)
		return function()
			local state = w.Row().now
			return state and state.teams and (state.teams[1].lap >= n or state.teams[2].lap >= n)
		end
	end
	g.Wait(30, lap(2), run)
	g.Run(3, run)
	g.Shot("a house over the hurdles")
	g.Wait(30, lap(3), run)
	g.Run(3, run)
	g.Look(Vector3.new(0, 66, 92), Vector3.new(0, 8, 0), 54)
	g.Shot("a horse over the puddles")
	g.Wait(30, lap(4), run)
	g.Run(4, run)
	g.Look(Vector3.new(0, 76, 150), Vector3.new(0, 26, 0), 54)
	g.Shot("a hill through the blocks")
end
