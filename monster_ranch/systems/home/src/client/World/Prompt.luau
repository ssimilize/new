--[[
	Prompt: a thing at home one can touch. A finger may do it from afar (UI.Touch); keys and a pad have the one prompt of the hud right before it
	(Hud:Offer), never a second button beside it in another style.

		local stop = Prompt(ctx, { At = fn, Size, Near, Far, Icon, Name, On = fn, Do = fn, Order? })      as UI.Touch, without Hold
]]
return function(ctx: any, touch: any): () -> ()
	local Hud = ctx:Get("Hud")
	if not Hud or not Hud.Offer then
		return ctx.UI.Touch(touch)
	end
	local icon, near = touch.Icon, touch.Near
	touch.Icon, touch.Near = nil, -1 -- the keys are the hud's
	local quit = ctx.UI.Touch(touch)
	local away = Hud:Offer("home." .. touch.Name, {
		icon = icon,
		at = function()
			return if touch.On() then touch.At() else nil -- nowhere, as long as it is not to be had
		end,
		x = 0,
		z = 0,
		reach = near,
		order = touch.Order or 1,
		fn = touch.Do,
	})
	return function()
		away()
		quit()
	end
end
