--!strict
-- Numbers of the hero studio that are neither a piece nor a colour.
return {
	LOOKS = 8, -- outfits one can keep
	SPARK = 3, -- pieces of a set that give its glitter
	UNDO = 30,
	NEAR = 20, -- hearts one may still lack for a piece that counts as near
	-- Parcels. The first ones by throws, so that five are found within the first hour; then so many a day. A day one does not
	-- play is not lost: up to KEEP of them wait.
	FIRST = { 2, 5, 10, 17, 26 },
	DAILY = 2,
	KEEP = 6,
	RING = 3, -- the ring of a flight the parcel is tied to
	BAG = 12, -- unopened ones; more do not hang in the sky until some are opened
	THROWS = { jump = true, great = true, mama = true, along = true }, -- flights that carry parcels
}
