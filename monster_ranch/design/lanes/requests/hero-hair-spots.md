# hero-hair to hero: Kit:Frame after a change of clothes (24 Dec)

**Fault.** She changes her look while a piece with `live` is on. `Hero:_wear` stops the old effects (`one:Stop()`), but `_live` goes
on stepping them for `one.ends` = 0.25 s. Their spots name bones of the old look; `Kit:Frame` finds no warp for them, calls
`Figure.warp(hero.CFrames, identity, <bone of a chain>)` and stops: "Expected CFrame or Vector3, got nil". The error leaves
`Hero:Step`, so nothing of her is stepped in those frames. Where the new look has a bone of the same number the flame jumps to it.
Found by `systems/hero_hair/tests/client_live.spec.luau` (dress 2).

**Change** in `core/client/Hero/Kit.luau`, two places, no other signature:

```lua
function Kit:Spots(name: string): { Any }
	local template = self.hero._template
	self._of = template -- the look these places belong to
	return template and template.spots[name] or {}
end

function Kit:Frame(spot: Any): CFrame
	local hero = self.hero
	-- She may have changed since: what still fades stays where it was on her head, its bone is gone.
	local warp = if self._of == nil or self._of == hero._template then hero._sway.warps[spot.bone] else nil
	local joint = if spot.bone <= #hero.CFrames then spot.bone else Wear.Figure.INDEX.neck
	return (warp or Wear.Figure.warp(hero.CFrames, CFrame.identity, joint)) * CFrame.new(spot.at)
end
```

Until then `client_live` is red at dress 2.
