"""Waits until the PC has memory for one more light program (a view: 0.3 GB, 15 s), by the limits of tools/slot.py.
Its queue is for programs of up to 2 GB; views of the hero only need its rule: nothing starts without room."""
import os, sys, time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "tools"))
import slot

told = False
while True:
    free, left = slot.memory()
    if free >= 3.0 and left >= slot.LEFT:
        break
    if not told:
        print(f"waiting for memory ({free:.1f} GB free)", flush=True)
        told = True
    time.sleep(3)
