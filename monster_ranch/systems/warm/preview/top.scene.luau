-- Over the clouds: the crown, the slide, the shoal, and how everybody comes down.
-- python tools/shot.py warm/top --size 568x320 --scale 2 --strip 3 --limit 1200
return function(s)
	local w = require("../tests/Film")(s, { warm = 1, others = 5, hour = 14 })
	local RS = game:GetService("ReplicatedStorage")
	local Ride = require(RS.Systems.Warm.Ride)
	local V = Vector3.new
	w.Until("up")
	w.Live(4)
	local function floor(x, z)
		return w.Land:Floor(x, z)
	end
	local function head()
		return Ride.head(w.see(), w.h.kernel.Clock.Unix(), floor)
	end
	local function go(x, z, turn)
		local at = head() * V(x, Ride.back(x, z) + 0.5, z)
		w.Mount:Put(w.p, at.X, at.Y, at.Z, "scene", turn)
	end
	local function shot(label, from, to, fov)
		s:Camera(CFrame.lookAt(head() * from, head() * to), fov or 60)
		s:Shot(label)
	end
	go(0, 40, math.pi)
	w.Live(2)
	w.Eye("on her brow")
	shot("her crown", V(60, 210, 260), V(0, 90, 0), 60)
	shot("her face over the clouds", V(-120, 40, 520), V(0, 30, 0), 60)
	local tuft = Ride.TUFTS[2]
	go(tuft.x, tuft.z)
	w.Live(3.2)
	w.Eye("down the ear")
	w.Live(2.6)
	w.Eye("off her cheek")
	w.Live(6)
	w.Eye("on the clouds")
	w.Until("down")
	w.Live(3)
	w.Eye("down, each on his star")
	w.Live(4)
	w.Eye("lower")
	w.Until("nap")
	w.Live(3)
	w.Eye("home")
	w.Shot("she sleeps", V(-5, 4, 15), V(0, 2.6, 0), 46)
	w.Shot("the star over the land", V(20, 8, 300), V(0, 330, 0), 75)
end
