"""Runs in Blender: models an outfit and takes its pictures. See sew.py."""
import argparse
import importlib
import json
import sys
import time
from pathlib import Path

import bpy
import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "outfits")]
import kit  # noqa: E402
import paint  # noqa: E402
import stage  # noqa: E402

LINE = 0.034


def clean():
    for ob in list(bpy.data.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    s = bpy.context.scene
    s.view_settings.view_transform = "Standard"
    s.render.film_transparent = False


def dress(made, look):
    for name, garment in made.items():
        for ob in garment:
            mats = ob.data.materials
            index = np.empty(len(ob.data.polygons), int)
            ob.data.polygons.foreach_get("material_index", index)
            mats.clear()
            mats.append(look.of(ob["channel"] if ob["channel"] != "ink" else "#17100F-flat"))
            if ob.get("inside"):
                mats.append(look.of(ob["inside"]))
            ob.data.polygons.foreach_set("material_index", index)


def sheet(fit, o, tag):
    """The four views of the drawn sheet."""
    for v in fit.views:
        wide = (v["x1"] - v["x0"]) * v["studs"]
        high = 5.8
        # The middle of the picture, in studs from the middle of her.
        across = ((v["x1"] - v["x0"]) / 2 - v["middle"]) * v["studs"]
        yaw = np.radians(stage.YAW[v["view"]])
        middle = np.array([across * np.cos(yaw), v["ground"] * v["studs"] - high / 2, -across * np.sin(yaw)])
        eye = stage.camera(stage.YAW[v["view"]], 0, middle, high)
        stage.shoot(fit.home / f"{tag}_{v['view']}{o.out}.png", eye, int(round(wide / 0.005)), int(round(high / 0.005)), 8, True)


def hulled(p, k, f):
    """The faces of the line around it: not where it lies flat on others."""
    return f[p["line"][f].max(1) > 0.01][:, ::-1]


def game(fit, outfit, made, shown, o, began):
    """Few triangles and small pictures, and how she looks in them."""
    look = stage.Look(fit.colours, True)
    parts, paints, darks = {}, outfit.painted(fit), outfit.shaded(fit)
    kit.FINE = False
    light = outfit.make(fit)
    kit.FINE = True
    for slot, plan in outfit.SLOTS.items():
        garments = []
        for name in plan["garments"]:
            if name in made:
                ob = made[name][0]
                pair = name in outfit.PAIRS
                garments.append(dict(name=name, ob=ob, low=light[name][0], other=made[name][1] if pair else None, pair=pair, channel=ob["channel"], inside=ob.get("inside"), line=name not in outfit.NO_LINE, paint=paints.get(name, []), dark=darks.get(name), map=fit.maps.get(ob.get("map"))))
        if garments:
            parts[slot] = paint.paint(garments, plan["size"], lambda s, slot=slot: print(slot, s, f"{time.time() - began:.1f} s"))
            parts[slot]["pairs"] = [g["pair"] for g in garments]
            parts[slot]["parts"] = [g["name"] for g in garments]
    covers = {}
    for slot in parts:
        covers[slot] = []
        for space, rows in outfit.COVERS.get(slot, []):
            covers[slot].append(dict(space=space, rows=[(r + [0, 0])[:6] for r in rows]))
    (fit.home / "game.json").write_text(json.dumps(dict(slots=list(parts), bind=outfit.BIND, covers=covers, skin=[n for n, g in made.items() if g[0]["channel"] == "skin"])), encoding="utf8")
    for name, g in light.items():
        for ob in g[1:]:
            bpy.data.objects.remove(ob)
    made_low = []
    for slot, p in parts.items():
        pic = paint.coloured(p, fit.colours, look.shade)
        size = p["size"]
        image = bpy.data.images.new("painted " + slot, size, size, float_buffer=False)
        image.colorspace_settings.name = "sRGB"
        srgb = np.where(pic <= 0.0031308, pic * 12.92, 1.055 * np.maximum(pic, 1e-9) ** (1 / 2.4) - 0.055)
        srgb[..., 3] = 1
        image.pixels.foreach_set(srgb[::-1].astype(np.float32).ravel())
        image.filepath_raw = str(fit.home / f"painted_{slot}.png")
        image.file_format = "PNG"
        image.save()
        np.savez_compressed(fit.home / f"game_{slot}.npz", **{k: v for k, v in p.items() if isinstance(v, np.ndarray)}, names=np.array(p["names"]), pairs=np.array(p["pairs"]), parts=np.array(p["parts"]))
        p["ob"].hide_render = True
        twice = np.array(p["pairs"])[p["garment"]]
        for left in (False, True):
            k = twice if left else np.ones(len(p["faces"]), bool)
            if not k.any():
                continue
            side = np.array([-1.0, 1, 1]) if left else np.ones(3)
            f = p["faces"][k][:, ::-1] if left else p["faces"][k]
            uv = p["uvs"][k][:, ::-1] if left else p["uvs"][k]
            ob = kit.mesh(f"game {slot} {left}", p["places"] * side, f, "main")
            layer = ob.data.uv_layers.new(name="uv")
            layer.data.foreach_set("uv", uv.astype(np.float32).ravel())
            ob.data.materials.append(picture(look, slot, image))
            made_low.append(ob)
            # The line around it.
            n = p["normals"] * side
            hull = kit.mesh(f"line {slot} {left}", p["places"] * side + n * LINE * p["line"][:, None], hulled(p, k, f), "ink")
            hull.data.materials.append(look.ink())
            hull.visible_shadow = False
            made_low.append(hull)
    for g in made.values():
        for ob in g:
            ob.hide_render = True
            if ob.get("rim"):
                bpy.data.objects[ob["rim"]].hide_render = True
    body = stage.mannequin(fit, look, shown)
    lines = [stage.ink(ob, look, 0.028) for ob in body if "face" not in ob.name]
    stage.world((0, 0, 0), 0)
    sun = stage.lamp("sun", "SUN", (-0.2, 0.9, -0.62), 5.0, angle=0.0)
    sun.data.use_shadow = False
    sheet(fit, o, "game")
    print(f"game {sum(len(p['faces']) for p in parts.values())} triangles before pairs and ink, {time.time() - began:.1f} s")
    for ob in [*lines, *body, sun, *made_low]:
        bpy.data.objects.remove(ob, do_unlink=True)
    for g in made.values():
        for ob in g:
            ob.hide_render = False


def picture(look, slot, image):
    m, t = stage.nodes("picture " + slot)
    out, e, tex = (t.nodes.new("ShaderNode" + k) for k in ("OutputMaterial", "Emission", "TexImage"))
    tex.image = image
    t.links.new(tex.outputs[0], e.inputs[0])
    t.links.new(e.outputs[0], out.inputs[0])
    return m


def main():
    q = argparse.ArgumentParser()
    q.add_argument("set")
    q.add_argument("shots")
    q.add_argument("--only")
    q.add_argument("--save", action="store_true")
    q.add_argument("--out", default="")
    q.add_argument("--fine", action="store_true", help="photos with bounced light")
    o = q.parse_args(sys.argv[sys.argv.index("--") + 1 :])
    began = time.time()
    clean()
    fit = kit.Fit(o.set)
    outfit = importlib.import_module(o.set)
    made = outfit.make(fit)
    shown = lambda p: outfit.shown(fit, p)  # noqa: E731
    if o.only:
        keep = o.only.split(",")
        for name in list(made):
            if name not in keep:
                for ob in made.pop(name):
                    if ob.get("rim"):
                        bpy.data.objects.remove(bpy.data.objects[ob["rim"]])
                    bpy.data.objects.remove(ob)
    rims = [bpy.data.objects[ob["rim"]] for g in made.values() for ob in g if ob.get("rim")]
    faces = sum(len(ob.data.polygons) for g in made.values() for ob in g)
    print(f"modelled: {len(made)} garments, {faces} faces, {time.time() - began:.1f} s")
    shots = o.shots.split(",")
    if "game" in shots:
        game(fit, outfit, made, shown, o, began)
    if "sheet" in shots:
        look = stage.Look(fit.colours, True)
        dress(made, look)
        body = stage.mannequin(fit, look, shown)
        lines = [stage.ink(ob, look, LINE) for g in made.values() for ob in g if ob["channel"] != "ink"] + [stage.ink(ob, look, 0.028) for ob in body if "face" not in ob.name]
        for ob in rims:
            ob.data.materials.clear()
            ob.data.materials.append(look.of("#17100F-flat"))
            ob.visible_shadow = False
        sun = stage.lamp("sun", "SUN", (-0.4, 0.9, -0.62), 3.0, angle=0.0)
        stage.world((0, 0, 0), 0)
        sun.data.use_shadow = True
        sheet(fit, o, "model")
        for ob in [*lines, *body, sun]:
            bpy.data.objects.remove(ob, do_unlink=True)
        print(f"sheet {time.time() - began:.1f} s")
    if "photo" in shots:
        for ob in rims:
            ob.hide_render = True
        look = stage.Look(fit.colours, False)
        dress(made, look)
        for ob in [ob for g in made.values() for ob in g]:
            m = ob.modifiers.new("fine", "SUBSURF")
            m.levels = m.render_levels = 1
        stage.mannequin(fit, look, shown)
        s = bpy.context.scene
        s.eevee.use_shadows = True
        s.eevee.use_raytracing = o.fine
        stage.world(stage.linear([0.80, 0.82, 0.88]), 0.55)
        stage.lamp("key", "AREA", (-0.7, 0.9, -1), 420, size=4)
        stage.lamp("rim", "AREA", (0.9, 0.7, 0.9), 380, size=3, color=(1, 0.86, 0.7))
        stage.lamp("fill", "AREA", (1, 0.2, -0.7), 90, size=5, color=(0.8, 0.88, 1))
        for i, (yaw, up, middle, high) in enumerate(((180, 6, (0, 1.62, 0), 3.5), (138, 10, (0, 1.62, 0), 3.5), (60, 10, (0, 1.62, 0), 3.5), (0, 6, (0, 1.62, 0), 3.5))):
            stage.shoot(fit.home / f"photo_{i}{o.out}.png", stage.camera(yaw, up, middle, high, fov=22), 760, 950, 32 if o.fine else 12)
    if o.save:
        bpy.ops.wm.save_as_mainfile(filepath=str(fit.home / "outfit.blend"))
    print(f"done in {time.time() - began:.1f} s")


main()
