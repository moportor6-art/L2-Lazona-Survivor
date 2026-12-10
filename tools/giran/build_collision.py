#!/usr/bin/env python3
"""Colisión por paredes reales (0.6.1): segmentos de los triángulos verticales entre 0,4 y 2,4 m sobre el suelo
+ celdas con techo (superficies cuyo material se llama *roof*) para ocultar techos al entrar.
Uso: build_collision.py <assets/giran>   (lee layout.json y mesh/*.gltf, escribe collision.bin)"""
import sys, json, struct, math
import numpy as np
D = sys.argv[1]
lay = json.load(open(D + "/layout.json", encoding="utf-8"))
GY = float(lay.get("ground", -34.0))
cache = {}
def load(key):
    if key in cache: return cache[key]
    g = json.load(open(f"{D}/mesh/{key}.gltf")); buf = open(f"{D}/mesh/{g['buffers'][0]['uri']}", "rb").read()
    def acc(i):
        a = g["accessors"][i]; bv = g["bufferViews"][a["bufferView"]]
        off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        ct = {5126: np.float32, 5123: np.uint16, 5125: np.uint32}[a["componentType"]]
        n = {"SCALAR": 1, "VEC3": 3, "VEC2": 2, "VEC4": 4}[a["type"]]
        return np.frombuffer(buf, dtype=ct, count=a["count"] * n, offset=off).reshape(-1, n) if n > 1 else np.frombuffer(buf, dtype=ct, count=a["count"], offset=off)
    prims = []
    for p in g["meshes"][0]["primitives"]:
        m = g["materials"][p["material"]] if "material" in p else {}
        prims.append((acc(p["attributes"]["POSITION"]).astype(np.float64), acc(p["indices"]).astype(np.int64).reshape(-1, 3),
                      "roof" in m.get("name", "").lower(), m.get("alphaMode") == "MASK" or "door" in m.get("name", "").lower() or "gate" in m.get("name", "").lower()))
    cache[key] = prims; return prims
def rot(rx, ry, rz):   # Godot EULER_ORDER_YXZ: R = Ry * Rx * Rz
    cx, sx, cy, sy, cz, sz = math.cos(rx), math.sin(rx), math.cos(ry), math.sin(ry), math.cos(rz), math.sin(rz)
    Rx = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]); Ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]); Rz = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Ry @ Rx @ Rz
segs = {}; roof = set(); doors = []; CX, CZ = lay.get('centro', [820, -1480])
gaps = []
for it in lay["items"]:
    key = it[0]
    kl = key.lower()
    is_door = "door" in kl or "gate" in kl
    try: prims = load(key)
    except Exception: continue
    M = rot(math.radians(it[5]), math.radians(it[4]), math.radians(it[6])) @ np.diag([it[7], it[8], it[9]])
    t = np.array([it[1], it[2], it[3]]); mine = {}
    if is_door and GY - 1 < it[2] < GY + 3: doors.append((it[1], it[3]))
    for V, T, is_roof, mask in prims:
        if len(T) == 0: continue
        W = V @ M.T + t
        A, B, C = W[T[:, 0]], W[T[:, 1]], W[T[:, 2]]
        n = np.cross(B - A, C - A); ln = np.linalg.norm(n, axis=1) + 1e-12; ny = np.abs(n[:, 1]) / ln
        ymin = np.minimum(np.minimum(A[:, 1], B[:, 1]), C[:, 1]); ymax = np.maximum(np.maximum(A[:, 1], B[:, 1]), C[:, 1])
        if is_roof:
            ok = (ymin > GY + 2.0) & (ny > 0.3)
            for tri in np.nonzero(ok)[0]:
                xs = [A[tri, 0], B[tri, 0], C[tri, 0]]; zs = [A[tri, 2], B[tri, 2], C[tri, 2]]
                for cx in range(int(math.floor(min(xs) / 2)), int(math.floor(max(xs) / 2)) + 1):
                    for cz in range(int(math.floor(min(zs) / 2)), int(math.floor(max(zs) / 2)) + 1): roof.add((cx, cz))
            continue
        if mask or is_door: continue
        wall = (ny < 0.35) & (ymax > GY + 0.4) & (ymin < GY + 2.4)
        for tri in np.nonzero(wall)[0]:
            P = np.array([A[tri], B[tri], C[tri]])[:, [0, 2]]
            best = None
            for i, j in ((0, 1), (1, 2), (2, 0)):
                d = np.linalg.norm(P[i] - P[j])
                if best is None or d > best[0]: best = (d, i, j)
            if best[0] < 0.15: continue
            a, b = P[best[1]], P[best[2]]
            k = tuple(int(v) for v in np.round(np.array([a[0], a[1], b[0], b[1]]) / 0.25))
            kk = k if (k[0], k[1]) <= (k[2], k[3]) else (k[2], k[3], k[0], k[1])
            segs[kk] = (a[0], a[1], b[0], b[1]); mine[kk] = segs[kk]
    # edificio cerrado (caja): abre una puerta de ~2,4 m en la pared mas cercana a la calle (centro de la ciudad)
    if len(mine) >= 4 and not is_door:
        pts = np.array([[v[0], v[1], v[2], v[3]] for v in mine.values()])
        xs = np.concatenate([pts[:, 0], pts[:, 2]]); zs = np.concatenate([pts[:, 1], pts[:, 3]])
        if 5 < xs.max() - xs.min() < 60 and 5 < zs.max() - zs.min() < 60 and "roof" not in kl:
            best = None
            for v in mine.values():
                if math.hypot(v[2] - v[0], v[3] - v[1]) < 2.0: continue
                mx, mz = (v[0] + v[2]) / 2, (v[1] + v[3]) / 2
                d = math.hypot(mx - CX, mz - CZ)
                if best is None or d < best[0]: best = (d, mx, mz)
            if best: gaps.append((best[1], best[2]))
doors += gaps
D2 = np.array(doors) if doors else np.zeros((0, 2))
keep = []
for v in segs.values():   # abre un hueco de 1,6 m alrededor de cada puerta
    mx, mz = (v[0] + v[2]) / 2, (v[1] + v[3]) / 2
    if len(D2) and np.min(np.hypot(D2[:, 0] - mx, D2[:, 1] - mz)) < 1.6: continue
    keep.append(v)
print(len(doors), "puertas")
S = np.array(keep, dtype=np.float32); R = sorted(roof)
with open(D + "/collision.bin", "wb") as f:
    f.write(struct.pack("<ii", len(S), len(R))); f.write(S.tobytes()); f.write(np.array(R, dtype=np.int32).tobytes())
print(len(S), "segmentos,", len(R), "celdas con techo,", (8 + S.nbytes + 8 * len(R)) / 1e6, "MB")
