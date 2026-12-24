-- For systems/hero_studio/preview only (wild = true: in the open world, sewn). What the scenes of the studio share: a player at home with the studio open, and fingers.
local Gallery = {}

-- A scene has few frames, so heroes are made at once in it and not a slice in every frame.
function Gallery.quick(c)
	local Hero = c:require(c.localPlayer.PlayerScripts.Core.Hero)
	local look, get = Hero.Look, Hero.Make.get
	function Hero:Look(to)
		return look(self, to, true)
	end
	function Hero.Make.warm(to, far, side, done)
		local template = get(
			to,
			function() end,
			{ far = far, side = side or (if far then 256 else 1024), live = true }
		)
		if done then
			done(template)
		end
	end
end

-- She comes in a whole set and what else is named, and owns it: { set = "laurel", first = 2, more = { friend = "tome" } }.
function Gallery.wear(server, player, save, wish)
	local Look, Rows = require(script.Parent.Look), require(script.Parent.Rows)
	local look = Look.first(wish.first)
	for _, row in (wish.set and Rows.Set[wish.set]) or {} do
		look.wear[row.slot] = row.id
	end
	for slot, id in wish.more or {} do
		look.wear[slot] = id
	end
	for slot, id in look.wear do
		server:System("HeroStudio"):Give(player, slot .. "/" .. id, "test")
	end
	save.looks[1] = Look.code(look)
end

function Gallery.open(s, options)
	local o = options or {}
	local c, h = s:Play({
		systems = if o.wild
			then { "bag", "hero_studio" }
			else { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
		clients = if o.wild
			then { "bag", "hud", "hero_studio" }
			else { "pets", "flight", "seesaw", "ranch", "hero_studio" },
		startTime = 86400 * 20000 + 3600,
		save = function(server, player)
			local save = server:Section(player, "HeroStudio")
			save.first = o.first ~= true
			save.bag = { o.unpack }
			if not o.wild then
				server:System("Pets"):AddHearts(player, "staticat", 60)
			end
			if o.save then
				o.save(server, player, save)
			end
		end,
	})
	Gallery.quick(c)
	s:Step(0.3)
	local own = c.kernel:Get("HeroStudio")
	local room = own.Portrait.Parent.Room
	for _ = 1, 60 do
		if c:require(room).ready(own.Context) then
			break
		end
		s:Step(0.1)
	end
	c:require(own.Portrait).Budget = 0.5 -- a full PC draws a frame in seconds
	-- slow: no portrait is drawn before play.draw(), as on a phone that has much to do
	local Drawer, held = c:require(own.Portrait), {}
	local into = Drawer.into
	if o.slow then
		Drawer.into = function(...)
			table.insert(held, { ... })
		end
	end
	if o.unpack then
		c.kernel.Router:Open("HeroStudio.Unpack")
	elseif o.tailor then
		own:Tailor(o.tailor)
	elseif o.first then
		own:First()
	else
		own:Open(o.page)
	end
	local Portrait = c:require(own.Portrait)
	local play = { c = c, h = h, own = own }
	function play.draw()
		Drawer.into = into
		for _, one in held do
			into(table.unpack(one))
		end
	end
	-- Until every photo hangs there.
	function play.wait(seconds)
		s:Step(seconds or 1)
		for _ = 1, 100 do
			if Portrait.waiting() == 0 then
				break
			end
			s:Step(0.1)
		end
		s:Step(0.4)
	end
	function play.click(name, seconds)
		local line = c.playerGui:FindFirstChild("Line", true)
		for at = 0, if line then line.CanvasSize.X.Offset else 0, 90 do
			if c.playerGui:FindFirstChild(name, true) then
				break
			end
			line.CanvasPosition = Vector2.new(at, 0)
		end
		c:Click(c.playerGui:FindFirstChild(name, true))
		s:Step(seconds or 0.6)
	end
	-- A kind of pieces; on a phone some of them hang behind the arrow.
	function play.slot(id, seconds)
		for _ = 1, 6 do
			if c.playerGui:FindFirstChild("Slot_" .. id, true) then
				break
			end
			play.click("MoreSlots", 0.3)
		end
		play.click("Slot_" .. id, seconds)
	end
	return play
end

return setmetatable(Gallery, {
	__call = function(_, s, options)
		return Gallery.open(s, options)
	end,
})
