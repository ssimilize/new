"""The stage: the hero as a mannequin, the look of the drawings (flat colour, one shade, ink) and a soft-lit photo."""
import math

import bpy
import numpy as np
from mathutils import Matrix

import kit

YAW = {"front": 180, "quarter": 145, "side": 90, "back": 0}


def linear(c):
    c = np.asarray(c, float)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def rgb(word):
    if isinstance(word, str):
        word = int(word.lstrip("#"), 16)
    return linear([word // 65536 / 255, word // 256 % 256 / 255, word % 256 / 255])


def nodes(name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.node_tree.nodes.clear()
    return m, m.node_tree


class Look:
    """Materials of one channel each, drawn or lit."""

    def __init__(self, colours, drawn):
        self.colours, self.drawn, self.made = colours, drawn, {}

    def shade(self, c, deep=1.0):
        """Darker and a little warmer, as the sheets shade."""
        c = np.asarray(c)
        light = c @ [0.3, 0.59, 0.11]
        warm = np.array([0.84, 0.745, 0.675]) if light > 0.4 else np.array([0.6, 0.52, 0.68])
        return c * (1 - deep * (1 - warm))

    def of(self, channel, picture=None):
        key = (channel, picture)
        if key in self.made:
            return self.made[key]
        flat = channel.endswith("-flat")
        dark = channel.endswith("-")
        name = channel.removesuffix("-flat").rstrip("-")
        c = rgb(self.colours[name]) if name in self.colours else rgb(name)
        if dark:
            c = self.shade(c, 0.9)
        m, t = nodes(channel + (picture or ""))
        N, L = t.nodes, t.links
        out = N.new("ShaderNodeOutputMaterial")
        if picture:
            tex = N.new("ShaderNodeTexImage")
            tex.image = bpy.data.images.load(picture, check_existing=True)
            tex.interpolation = "Linear"
            base = tex.outputs["Color"]
        else:
            base = None
        if self.drawn:
            e = N.new("ShaderNodeEmission")
            L.new(e.outputs[0], out.inputs[0])
            if picture:
                L.new(base, e.inputs[0])
            elif flat:
                e.inputs[0].default_value = (*c, 1)
            else:
                d = N.new("ShaderNodeBsdfDiffuse")
                s = N.new("ShaderNodeShaderToRGB")
                ramp = N.new("ShaderNodeValToRGB")
                ramp.color_ramp.interpolation = "LINEAR"
                a, b = ramp.color_ramp.elements
                a.position, a.color = 0.285, (*self.shade(c), 1)
                b.position, b.color = 0.3, (*c, 1)
                L.new(d.outputs[0], s.inputs[0])
                L.new(s.outputs[0], ramp.inputs[0])
                L.new(ramp.outputs[0], e.inputs[0])
        else:
            p = N.new("ShaderNodeBsdfPrincipled")
            p.inputs["Roughness"].default_value = 0.42 if name in ("second", "hair", "accent") else 0.75
            if name in ("second",):
                p.inputs["Coat Weight"].default_value = 0.25
                p.inputs["Coat Roughness"].default_value = 0.25
            if name == "main":
                p.inputs["Sheen Weight"].default_value = 0.35
            if picture:
                L.new(base, p.inputs["Base Color"])
            else:
                p.inputs["Base Color"].default_value = (*c, 1)
            L.new(p.outputs[0], out.inputs[0])
        self.made[key] = m
        return m

    def ink(self):
        if "ink" not in self.made:
            m, t = nodes("ink")
            N, L = t.nodes, t.links
            out, e, clear, mix, geo = (N.new("ShaderNode" + k) for k in ("OutputMaterial", "Emission", "BsdfTransparent", "MixShader", "NewGeometry"))
            e.inputs[0].default_value = (*rgb(0x17100F), 1)
            L.new(geo.outputs["Backfacing"], mix.inputs[0])
            L.new(e.outputs[0], mix.inputs[1])
            L.new(clear.outputs[0], mix.inputs[2])
            L.new(mix.outputs[0], out.inputs[0])
            m.use_backface_culling = True
            m.use_backface_culling_shadow = True
            self.made["ink"] = m
        return self.made["ink"]


def mannequin(fit, look, shown, skip=()):
    """Her body with face and hair, as she stands in the sheet. shown(places) -> which of her is not under clothes."""
    neck = kit.loft("neck", kit.Form([[2.7, 0.24, 0.24, 0.24], [2.95, 0.265, 0.265, 0.265], [3.12, 0.262, 0.262, 0.262]]), "skin", caps=(False, False))
    neck.data.materials.append(look.of("skin"))
    made = [neck]
    n = fit.numbers
    for g in fit.body["meshes"]:
        if any(s in g["name"] for s in skip):
            continue
        v = n[g["stand"] : g["stand"] + g["count"] * 3].reshape(-1, 3)
        f = n[g["face"] : g["face"] + g["faces"] * 3].reshape(-1, 3).astype(int) - 1
        if g.get("picture") == "cloth":
            # Only skin: the shirt and shorts everybody has below are hidden by any outfit.
            pic = bpy.data.images.load(str(fit.home / "cloth.png"), check_existing=True)
            w = pic.size[0]
            px = np.empty(w * w * 4, np.float32)
            pic.pixels.foreach_get(px)
            at = n[g["uv"] : g["uv"] + g["faces"] * 6].reshape(-1, 3, 2).mean(1)
            c = px.reshape(w, w, 4)[np.clip(((1 - at[:, 1]) * w).astype(int), 0, w - 1), np.clip((at[:, 0] * w).astype(int), 0, w - 1), :3]
            seen = shown(v[f].mean(1)) & ~((v[f].mean(1)[:, 1] > 2.4) & (v[f].mean(1)[:, 1] < 3.12) & (np.abs(v[f].mean(1)[:, 0]) < 0.42)) & (c[:, 0] > c[:, 2] * 1.05) & (c[:, 0] > 0.6)
            whole = f
        else:
            seen, whole = np.ones(len(f), bool), f
        f = whole[seen]
        if not len(f):
            continue
        ob = kit.mesh("body " + g["name"], v, f, "skin")
        me = ob.data
        if g.get("picture"):
            uv = n[g["uv"] : g["uv"] + g["faces"] * 6].reshape(-1, 3, 2)[seen].reshape(-1, 2).copy()
            uv[:, 1] = 1 - uv[:, 1]
            # A face of the mesh that is not in the picture has all its corners in one point.
            layer = me.uv_layers.new(name="uv")
            layer.data.foreach_set("uv", uv.astype(np.float32).ravel())
            me.materials.append(look.of("body", str(fit.home / (g["picture"] + ".png"))) if "body" in look.colours else look.of("skin", str(fit.home / (g["picture"] + ".png"))))
            colours = n[g["colour"] : g["colour"] + g["faces"]].astype(int)[seen]
            lone = np.ptp(uv.reshape(-1, 3, 2), axis=1).max(1) < 1e-6
            slots = {}
            index = np.zeros(len(f), int)
            for i in np.where(lone)[0]:
                c = f"{colours[i]:06X}"
                if c not in slots:
                    me.materials.append(look.of("#" + c))
                    slots[c] = len(me.materials) - 1
                index[i] = slots[c]
            if len(me.polygons) == len(f):
                me.polygons.foreach_set("material_index", index)
        else:
            colours = n[g["colour"] : g["colour"] + g["faces"]].astype(int)[seen]
            index = np.zeros(len(f), int)
            for k, c in enumerate(np.unique(colours)):
                me.materials.append(look.of(f"#{c:06X}"))
                index[colours == c] = k
            me.polygons.foreach_set("material_index", index)
        made.append(ob)
    return made


def ink(ob, look, line):
    """A line around it: the same skin, a little larger, seen from behind only."""
    hull = ob.copy()
    hull.data = ob.data.copy()
    hull.name = "ink " + ob.name
    bpy.context.scene.collection.objects.link(hull)
    hull.data.materials.clear()
    hull.data.materials.append(look.ink())
    hull.data.polygons.foreach_set("material_index", np.zeros(len(hull.data.polygons), int))
    p, n, _ = kit.points(ob)
    v = np.empty(len(hull.data.vertices) * 3)
    hull.data.vertices.foreach_get("co", v)
    if len(p) == len(hull.data.vertices):
        hull.data.vertices.foreach_set("co", (v.reshape(-1, 3) + kit.into(n) * line).ravel())
    hull.data.flip_normals()
    hull.visible_shadow = False
    return hull


def lamp(name, kind, way, energy, **o):
    """way: from where it shines, in the space of the hero."""
    d = bpy.data.lights.new(name, kind)
    d.energy = energy
    for k, v in o.items():
        setattr(d, k, v)
    ob = bpy.data.objects.new(name, d)
    bpy.context.scene.collection.objects.link(ob)
    w = kit.into(np.array(way, float))
    w /= np.linalg.norm(w)
    z = w
    x = np.cross([0, 0, 1], z)
    x /= np.linalg.norm(x) + 1e-9
    y = np.cross(z, x)
    m = Matrix([[*r, 0] for r in np.stack([x, y, z], 1)] + [[0, 0, 0, 1]])
    m.translation = w * 8 + kit.into([0, 2, 0])
    ob.matrix_world = m
    return ob


def camera(yaw, up, middle, height, turn=0.0, fov=None):
    """One looks at her from this side: 180 = from the front. height = studs from below to above."""
    c = bpy.data.cameras.new("eye")
    c.sensor_fit = "VERTICAL"
    ob = bpy.data.objects.new("eye", c)
    bpy.context.scene.collection.objects.link(ob)
    a, b = math.radians(yaw), math.radians(up)
    right = np.array([math.cos(a), 0, -math.sin(a)])
    back = np.array([math.sin(a) * math.cos(b), math.sin(b), math.cos(a) * math.cos(b)])
    top = np.cross(back, right)
    m = Matrix([[*r, 0] for r in np.stack([kit.into(right), kit.into(top), kit.into(back)], 1)] + [[0, 0, 0, 1]])
    if fov:
        c.angle = math.radians(fov)
        far = height / 2 / math.tan(math.radians(fov) / 2)
    else:
        c.type = "ORTHO"
        c.ortho_scale = height
        far = 12
    m.translation = kit.into(np.array(middle) + back * far)
    ob.matrix_world = m
    return ob


def shoot(path, eye, wide, high, samples=16, clear=False):
    s = bpy.context.scene
    s.camera = eye
    s.render.engine = "BLENDER_EEVEE"
    s.eevee.taa_render_samples = samples
    s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = wide, high, 100
    s.render.image_settings.file_format = "PNG"
    s.render.filepath = str(path)
    s.render.film_transparent = clear
    bpy.ops.render.render(write_still=True)


def world(colour, strength=1.0):
    w = bpy.data.worlds.new("world")
    bpy.context.scene.world = w
    w.use_nodes = True
    b = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    b.inputs[0].default_value = (*colour, 1)
    b.inputs[1].default_value = strength
    return w
