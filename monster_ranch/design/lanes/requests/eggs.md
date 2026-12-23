# Requests of lane eggs

1. **`systems/flight/src/client/init.luau` (lane `effects`): one weather wreath, not two.** Since `Eggs:Cell` exists, the flight still
   draws the world pack's thing for an item of kind `cell` as well, so two wreaths lie in each other (`python tools/shot.py eggs_flight`).
   When `flight.cell` is there, please draw nothing yourself for that item. Until then both are seen; nothing breaks.
