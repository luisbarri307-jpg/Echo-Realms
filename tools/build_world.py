"""Generate the editable Sylvara model used by Rojo."""

from itertools import count
from math import cos, radians, sin, tau
from pathlib import Path
from random import Random
import xml.etree.ElementTree as xml

ROOT = Path(__file__).resolve().parents[1]
ids = count()
GRASS, WOOD, SLATE, NEON, GLASS = 1280, 512, 800, 288, 1568
TERRAIN_PROFILE = {
    "pradera": (53, 93, 68),
    "sendas": (103, 125, 100),
    "ruinas": (72, 106, 101),
    "agua": (40, 141, 142),
}


def cinematic_foliage(parent, rng):
    for index in range(42):
        angle = tau * (index / 42)
        radius = 24 + rng.uniform(8, 58)
        px = radius * cos(angle)
        pz = -4 + radius * sin(angle)
        if abs(px) < 10 and abs(pz + 42) < 24:
            continue
        height = rng.uniform(2.2, 4.8)
        part(parent, "Arbusto encantado", (px, height * 0.28, pz),
             (rng.uniform(2.0, 4.2), height * 0.56, rng.uniform(2.0, 4.2)),
             rng.choice([(36, 89, 67), (53, 126, 88), (82, 143, 101)]),
             GRASS, shape=0, collide=False)


def document():
    root = xml.Element("roblox", version="4")
    for value in ("null", "nil"):
        xml.SubElement(root, "External").text = value
    return root


def prop(parent, tag, name, value):
    xml.SubElement(parent, tag, name=name).text = str(value)


def item(parent, kind, name):
    node = xml.SubElement(parent, "Item", {"class": kind, "referent": f"RBX{next(ids)}"})
    properties = xml.SubElement(node, "Properties")
    prop(properties, "string", "Name", name)
    return node, properties


def vector(parent, tag, name, keys, values):
    node = xml.SubElement(parent, tag, name=name)
    for key, value in zip(keys, values, strict=True):
        xml.SubElement(node, key).text = f"{value:.6f}"


def color32(color):
    red, green, blue = color
    return (255 << 24) | (red << 16) | (green << 8) | blue


def part(parent, name, position, size, color, material, *, kind="Part", shape=1,
         yaw=0, tilt=0, collide=True, transparency=0):
    node, properties = item(parent, kind, name)
    for key, value in (("Anchored", True), ("CanCollide", collide), ("CanTouch", False)):
        prop(properties, "bool", key, str(value).lower())
    prop(properties, "float", "Transparency", transparency)
    prop(properties, "token", "Material", material)
    prop(properties, "Color3uint8", "Color3uint8", color32(color))
    if kind == "Part":
        prop(properties, "token", "shape", shape)
    for side in ("Top", "Bottom", "Front", "Back", "Left", "Right"):
        prop(properties, "token", side + "Surface", 0)
    c, s = cos(radians(yaw)), sin(radians(yaw))
    ct, st = cos(radians(tilt)), sin(radians(tilt))
    rotation = (c * ct, -c * st, s, st, ct, 0, -s * ct, s * st, c)
    vector(properties, "CoordinateFrame", "CFrame",
           ("X", "Y", "Z", *(f"R{a}{b}" for a in range(3) for b in range(3))),
           (*position, *rotation))
    vector(properties, "Vector3", "size", ("X", "Y", "Z"), size)
    return node, properties


def light(parent, color, brightness, reach):
    _, properties = item(parent, "PointLight", "Resplandor")
    vector(properties, "Color3", "Color", ("R", "G", "B"), [channel / 255 for channel in color])
    prop(properties, "float", "Brightness", brightness)
    prop(properties, "float", "Range", reach)


def build_world():
    root = document()
    world = item(root, "Model", "Sylvara")[0]
    ground = item(world, "Folder", "Claro")[0]
    forest = item(world, "Folder", "Bosque")[0]
    trail = item(world, "Folder", "Sendero")[0]
    temple = item(world, "Folder", "Santuario")[0]
    echoes = item(world, "Folder", "EchoBridge")[0]

    mint = (40, 224, 210)
    stone = (72, 106, 101)
    violet = (134, 93, 255)
    gold = (244, 198, 106)
    forest_color = (46, 116, 88)
    part(ground, "Pradera", (0, -2, -4), (170, 4, 164), (53, 93, 68), GRASS)
    for index in range(16):
        angle = tau * index / 16
        radius = 18 + (index % 4) * 4
        px = radius * cos(angle)
        pz = -4 + radius * sin(angle)
        part(ground, "Camino natural", (px, -1.82, pz),
             (5.8, 0.36, 3.8), TERRAIN_PROFILE["sendas"], SLATE,
             yaw=index * 22.5, collide=True)
    for index in range(18):
        px = -68 + index * 8
        pz = -4 + sin(index * 0.8) * 11
        part(ground, "Raiz natural", (px, 0.15, pz),
             (7.5, 0.8, 1.2), (70, 61, 49), WOOD,
             yaw=index * 17, collide=False)
    part(ground, "Islote del santuario", (0, -0.65, -38), (49, 1.5, 45), (74, 116, 88), GRASS, shape=0)
    part(ground, "Manantial", (35, 0.06, -35), (30, 0.15, 37), (40, 141, 142), GLASS,
         shape=0, collide=False, transparency=0.23)

    rng = Random(4812)
    cinematic_foliage(forest, rng)
    for lane in range(7):
        x = 29 + lane * 2.0
        part(ground, "Cascada de Sylvara", (x, 10.5 - lane % 2 * 0.25, -43),
             (1.7, 21, 1.0), (104, 211, 224), GLASS,
             tilt=-5, collide=False, transparency=0.18)
        if lane % 2 == 0:
            part(ground, "Roca de cascada", (x, 3.8, -42.5),
                 (2.4, 7.6, 2.4), stone, SLATE, shape=0)
    for mist in range(8):
        part(ground, "Niebla del santuario", (28 + mist * 1.4, 0.8, -36 + (mist % 3) * 2),
             (4.5, 1.1, 2.8), (220, 236, 227), GLASS,
             collide=False, transparency=0.72)
    part(ground, "Entrada de gruta", (-54, 5.5, -58), (18, 11, 1), (38, 61, 57), SLATE,
         shape=0)
    part(ground, "Marco de gruta", (-54, 8.5, -57), (20, 2.2, 2.2), stone, SLATE)
    part(ground, "Apertura de gruta", (-54, 4.8, -56.8), (9.5, 8.5, 1.2), (12, 24, 29), SLATE,
         shape=0)
    for index in range(5):
        part(ground, "Cristal de gruta", (-58 + index * 2.1, 2.2 + index % 2 * 0.7, -55),
             (1.2, 4.2 + index % 3, 1.2), violet if index % 2 else mint,
             NEON, tilt=12 + index * 5, yaw=index * 31, collide=False)
    _, spawn = part(world, "Llegada a Sylvara", (0, 0.3, 59), (9, 0.6, 8), mint, SLATE,
                    kind="SpawnLocation", transparency=1, collide=False)
    prop(spawn, "bool", "Neutral", "true")
    prop(spawn, "int", "Duration", 0)

    for x in range(-75, 76, 13):
        for z in range(-77, 74, 12):
            px, pz = x + rng.uniform(-4, 4), z + rng.uniform(-4, 4)
            if abs(px) < 16 or (pz < -19 and -28 < px < 54) or rng.random() < 0.16:
                continue
            height = rng.uniform(8, 16)
            trunk_width = height * 0.22
            part(forest, "Tronco", (px, height / 2, pz), (trunk_width, height, trunk_width),
                 rng.choice([(69, 61, 49), (83, 66, 51)]), WOOD, yaw=rng.uniform(0, 180))
            for level in range(3):
                width = height * (1.13 - level * 0.22)
                part(forest, "Copa", (px + level * 0.55, height + level * 2.3, pz),
                     (width, height * 0.58, width * 0.91),
                     rng.choice([(38, 97, 70), (46, 117, 83), (70, 131, 93)]),
                     GRASS, shape=0, collide=False)
            if rng.random() < 0.46:
                part(forest, "Brote luminoso", (px + 3, 0.55, pz + 2), (1.8, 1.1, 1.8),
                     mint, NEON, shape=0, collide=False)

    for index, z in enumerate(range(50, -28, -6)):
        x = 4 * sin(index * 0.5)
        part(trail, "Losa", (x, 0.14, z), (7, 0.28, 5.5), (103, 125, 100), SLATE,
             yaw=rng.uniform(-16, 16))
        if index % 2 == 0:
            marker, _ = part(trail, "Farol de musgo", (x + (4.6 if index % 4 == 0 else -4.6), 1.2, z),
                             (1.2, 2.4, 1.2), mint, NEON, shape=0, collide=False)
            light(marker, mint, 0.45, 10)

    for index in range(3):
        diameter = 24 - 5 * index
        # A Roblox cylinder runs along its local X axis.
        part(temple, "Basamento", (0, 0.4 + 0.65 * index, -42), (0.9, diameter, diameter),
             stone, SLATE, shape=2, tilt=90)
    for index in range(12):
        angle = tau * index / 12
        px = 20 * cos(angle)
        pz = -42 + 20 * sin(angle)
        part(temple, "Arco de ruina", (px, 1.4, pz),
             (2.1, 2.8, 3.8), stone, SLATE,
             yaw=index * 30, collide=True)

    for index in range(10):
        angle = tau * index / 10
        x, z = 16 * cos(angle), -42 + 16 * sin(angle)
        if abs(x) < 6:
            continue
        height = 5.4 + index % 3 * 1.1
        part(temple, "Pilar antiguo", (x, height / 2, z), (2.3, height, 2.3), stone, SLATE, yaw=index * 29)
        part(temple, "Runas", (x, height + 0.1, z), (2.45, 0.32, 2.45), mint, NEON,
             yaw=index * 29, collide=False)

    crystal, _ = part(world, "ResonanceCrystal", (0, 6, -42), (3.6, 6.7, 3.6),
                      mint, NEON, yaw=31, tilt=28, collide=False)
    for side in (-1, 1):
        part(temple, "Faceta del cristal", (side * 1.35, 6.2, -42), (1.8, 5.8, 1.8),
             mint, NEON, kind="WedgePart", tilt=28, yaw=31 + side * 18, collide=False)
        part(temple, "Guardia del altar", (side * 7.5, 2.6, -42), (2.4, 5.2, 2.4),
             stone, SLATE, yaw=side * 38)
        part(temple, "Inscripcion violeta", (side * 7.5, 5.35, -42), (2.55, 0.22, 2.55),
             violet, NEON, yaw=side * 38, collide=False)
    light(crystal, mint, 2, 23)
    for x, z in ((-3, -42), (3, -42), (0, -45), (0, -39)):
        part(temple, "Fragmento del altar", (x, 3.15, z), (0.9, 2.3, 0.9), (86, 188, 164),
             NEON, tilt=19, yaw=x * 30, collide=False)

    for index in range(7):
        x, z = index * 1.75, -52 - index * 3.4
        part(trail, "Piedra del eco", (x, 0.2, z), (4.5, 0.4, 3.1), stone, SLATE, yaw=-15)
        part(echoes, "Runas del sendero", (x, 0.43, z), (2.6, 0.08, 0.48),
             (250, 208, 132), NEON, yaw=-15, transparency=1, collide=False)
        part(echoes, "Puente antiguo", (x, 0.28, z), (4.5, 0.56, 3.1),
             stone, SLATE, yaw=-15, transparency=1, collide=False)
    part(temple, "Monolito del mirador", (11, 3.5, -76), (3, 7, 3), stone, SLATE, yaw=45)
    part(temple, "Corona del mirador", (11, 7.35, -76), (3.2, 0.8, 3.2), mint, NEON, yaw=45)
    for x, name, count_marks in ((-23, "SelloSimple", 1), (23, "SelloDoble", 2)):
        part(world, name, (x, 2, -51), (5, 4, 3), stone, SLATE)
        for i in range(count_marks):
            dx = (i - (count_marks - 1) / 2) * 1.7
            part(world, "Aguja", (x + dx, 5.2, -51), (0.8, 3.6, 0.8),
                 (134, 93, 255), NEON, tilt=12, collide=False)
    for i in range(7):
        part(ground, "Risco del salto", (48+i*0.8, 3+i*0.7, -48+i*2),
             (8, 8+i, 8), stone, SLATE, shape=0)
    for i in range(4):
        part(ground, "Velo de agua", (44+i*0.3, 4, -46+i*1.4), (0.7, 8, 1.7),
             (83, 206, 210), GLASS, tilt=-9, collide=False, transparency=0.32)
    # The open ribs of the observatory frame the constellation beyond the overlook.
    for side in (-1, 1):
        for i in range(4):
            part(temple, "Costilla del observatorio",
                 (11 + side * (8 - i * 1.15), 2 + i * 2.2, -76),
                 (1.6, 3.2, 2.5), stone, SLATE, tilt=side * (10 + i * 9))
    for i, (x, y) in enumerate(((-4, 12), (0, 15), (4, 12))):
        part(temple, "Estrella del archivo", (11 + x, y, -79), (0.6, 0.6, 0.6),
             (244, 198, 106), NEON, shape=0, collide=False)

    # Original moth with leaf-shaped wings, resting by the first waystone.
    moth = item(world, "Model", "PolillaFaro")[0]
    part(moth, "Abdomen", (2, 4.3, 46), (0.42, 0.48, 1.6), (244, 198, 106), NEON,
         shape=0, collide=False)
    for side in (-1, 1):
        for z, length in ((45.8, 1.9), (46.6, 1.25)):
            part(moth, "Ala de hoja", (2 + side * length / 2, 4.6, z),
                 (length, 0.16, length * 0.65), (40, 224, 210), GLASS,
                 shape=0, yaw=side*20, tilt=side*22, collide=False)

    kael = item(world, "Model", "Kael")[0]
    kael_parts = (
        ("Torso", (0, 3.4, 54), (2.4, 3.2, 1.3), (62, 66, 82), SLATE),
        ("Cabeza", (0, 6.1, 54), (1.6, 1.6, 1.6), (171, 142, 112), 256),
        ("Pierna izquierda", (-0.72, 1.1, 54), (0.78, 2.4, 0.9), (52, 55, 70), SLATE),
        ("Pierna derecha", (0.72, 1.1, 54), (0.78, 2.4, 0.9), (52, 55, 70), SLATE),
    )
    for name, position, size, color, material in kael_parts:
        part(kael, name, position, size, color, material)
    for side in (-1, 1):
        part(kael, "Brazo", (side * 1.55, 3.55, 54), (0.68, 2.8, 0.78),
             (171, 142, 112), 256)
        part(kael, "Hombrera", (side * 1.28, 4.75, 54), (1.15, 0.48, 1.15),
             gold if side < 0 else (62, 66, 82), SLATE)
    part(kael, "Nucleo de explorador", (0, 3.5, 53.28), (0.42, 0.42, 0.18),
         mint, NEON, shape=0, collide=False)

    for index, (name, position) in enumerate((
        ("Lumen guardian", (8, 1.2, 32)),
        ("Lumen guardian", (-10, 1.2, 18)),
        ("Moth echo", (18, 1.3, 5)),
    )):
        creature = item(world, "Model", name)[0]
        part(creature, "Cuerpo", position, (1.4, 1.1, 2.2),
             mint if index < 2 else gold, NEON, shape=0, collide=False)
        for side in (-1, 1):
            part(creature, "Oreja" if index < 2 else "Ala",
                 (position[0] + side * 0.82, position[1] + 0.5, position[2]),
                 (0.42, 0.9, 0.18), mint if index < 2 else gold,
                 NEON, shape=0, yaw=side * 18, collide=False)
    return root


if __name__ == "__main__":
    model = build_world()
    xml.indent(model)
    xml.ElementTree(model).write(ROOT / "world/Sylvara.rbxmx", encoding="utf-8", xml_declaration=True)
