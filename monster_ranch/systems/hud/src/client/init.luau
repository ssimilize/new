--[[
	Hud, client: a STUB, as on the server. Get it with ctx:Get("Hud"). Cues: shared/Contract.luau.

	API
	  Hud:Put(id, build: () -> any) -> () -> ()
	      a control into its place on ctx.UI.Hud, by the table PLACES; -> takes it away
	  Hud:Offer(id, offer) -> () -> ()
	      { icon, x, z, reach, order, fn }: one prompt is shown, highest order, then nearest
	  Hud:Mark(id, mark) -> () -> ()
	      { icon, x, z, till, order }: three at most
	  Hud:Quiet(why, on)
	      a film, a fight: only what PLACES says stays
]]

local Hud = { Name = "Hud" }

function Hud:Put(_id: string, _build: () -> any): () -> ()
	return function() end
end

function Hud:Offer(_id: string, _offer: any): () -> ()
	return function() end
end

function Hud:Mark(_id: string, _mark: any): () -> ()
	return function() end
end

function Hud:Quiet(_why: string, _on: boolean): () end

function Hud.Init(_ctx) end

return Hud
