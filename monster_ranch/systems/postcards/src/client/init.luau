--[[
	Postcards, client: the photo mode. Opened from More; the page itself is Screens/Photo.

	Reads     profile.Postcards.stamps, profile.Worlds.open        Actions   Taken
	Borrows   pets from Pets, as "Postcards"; gives them back when the page closes
	API       Postcards:OpenMore()    Postcards:Stamp(place) -> boolean, Live-aware
	          Postcards.Shutter       takes a picture and asks whether it may be kept (also for the hero studio)
]]

local Postcards = { Name = "Postcards", Screens = { "Photo" }, Shutter = require(script.Shutter) } :: any

local ctx: any

function Postcards:Stamp(place: number): boolean
	return (ctx.Store:Get("profile.Postcards.stamps") or {})["p" .. place] ~= nil
end

function Postcards:OpenMore()
	local Flight = ctx:Get("Flight")
	if ctx.UI.Hud.Now() == "ranch" and not (Flight and Flight:Busy()) then
		ctx.Router:Open("Photo")
	end
end

function Postcards.Init(context)
	ctx = context
	-- The open page's own step; nil when it is closed.
	ctx:OnStep(function(dt)
		if Postcards.Step then
			Postcards.Step(dt)
		end
	end, { name = "Photo" })
end

return Postcards
