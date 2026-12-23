-- Home from the Moon, for somebody who does nothing: the egg, the kitten, the meal, the button.
return function(s)
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" },
		clients = { "pets", "eggs", "flight", "seesaw", "ranch", "opening" },
	})
	-- The throw without its show, asked by this client: she has flown before the first picture.
	local function ask(action: string, payload: any): any
		local ok, answer = c:Request(action, payload)
		assert(ok, answer)
		return answer
	end
	local launch = ask("Opening.Throw", { id = c:Store("session.Flight.next").id })
	s:Step(launch.last + 0.1, 0.1)
	local plan = ask("Seesaw.Taps", { id = launch.id, taps = { 999 } }).flight
	s:Step(plan.climb, 0.25)
	ask("Flight.Top", { id = plan.id, t = plan.climb * 100, way = {}, caught = {} })
	s:Step(ask("Flight.Pick", { id = plan.id, nest = 9 }).seconds, 0.25)
	local pad = s.Content.Sky.plot(1) * CFrame.new(s.Content.Ranch.PAD + Vector3.new(0, 3, 0))
	c.character:PivotTo(pad)
	ask("Flight.Land", { id = plan.id, way = {}, caught = {} })
	s:Step(0.1)
	s:Avatar(pad * CFrame.lookAt(Vector3.new(0, -2.6, 0), Vector3.new(-12, -2.6, 8)))
	local opening = c.kernel:Get("Opening")
	local function to(name: string, most: number)
		local waited = 0
		while opening:_now() ~= name and waited < most do
			s:Step(0.1)
			waited += 0.1
		end
	end
	s:Step(2.6)
	s:Shot("the egg")
	s:Step(1.4)
	s:Shot("the egg waits")
	while c:Store("profile.Eggs.shell") do
		s:Step(0.1)
	end
	s:Step(1)
	s:Shot("she is out")
	to("feed", 30)
	s:Step(2)
	s:Shot("feed")
	s:Step(8)
	s:Shot("she eats")
	to("jump", 40)
	s:Step(2)
	s:Shot("jump")
	to("fly", 20)
	s:Step(3)
	s:Shot("her own jump")
end
