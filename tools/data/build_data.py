#!/usr/bin/env python3
"""Convierte el datapack de L2J Mobius (Interlude) a JSON compacto para el juego.
Uso: build_data.py <ruta a game/data/stats> <carpeta de salida>
Genera: classes, items, armorsets, npcs, raids, skills (sin comentarios XML)."""
import sys, json, glob, os
import xml.etree.ElementTree as ET

def num(v):
    try:
        f = float(v); return int(f) if f == int(f) else f
    except (TypeError, ValueError): return v

def parse(path):
    return ET.parse(path).getroot()

def classes(src):
    out = {}
    for c in parse(f"{src}/players/classList.xml"):
        out[c.get("classId")] = {"id": int(c.get("classId")), "name": c.get("name"),
                                 "parent": num(c.get("parentClassId")) if c.get("parentClassId") else None}
    for p in glob.glob(f"{src}/players/templates/**/*.xml", recursive=True):
        r = parse(p); cid = r.findtext("classId")
        if cid in out:
            sd = r.find("staticData")
            if sd is not None:
                out[cid]["base"] = {t.tag: num(t.text) for t in sd if t.text and t.text.strip() and len(t) == 0}
    return list(out.values())

def items(src):
    out = []
    for p in sorted(glob.glob(f"{src}/items/*.xml")):
        for it in parse(p).findall("item"):
            d = {"id": int(it.get("id")), "name": it.get("name"), "type": it.get("type")}
            for s in it.findall("set"):
                if s.get("name") in ("icon","weapon_type","armor_type","bodypart","crystal_type","weight","price","damage_range","reuse_delay","etcitem_type","handler"):
                    d[s.get("name")] = num(s.get("val"))
            st = {x.get("type"): num(x.text) for x in it.findall("stats/stat")}
            if st: d["stats"] = st
            if it.find("conditions/player[@isHero]") is not None: d["hero"] = True
            sk = [{"id": int(s.get("id")), "level": int(s.get("level"))} for s in it.findall("skills/skill")]
            if sk: d["skills"] = sk
            out.append(d)
    return out

def armorsets(src):
    out = []
    for p in sorted(glob.glob(f"{src}/armorsets/*.xml")):
        for s in parse(p).findall("set"):
            d = {"id": int(s.get("id")), "file": os.path.basename(p)[:-4]}
            for t in s:
                if t.tag in ("chest","legs","head","gloves","feet","shield","cloak"): d[t.tag] = int(t.get("id"))
                elif t.get("val") is not None: d.setdefault("bonus", {})[t.tag] = num(t.get("val"))
            out.append(d)
    return out

def npcs(src):
    out = []
    for p in sorted(glob.glob(f"{src}/npcs/*.xml")):
        for n in parse(p).findall("npc"):
            d = {"id": int(n.get("id")), "name": n.get("name"), "level": num(n.get("level")), "type": n.get("type")}
            for k in ("race","sex"):
                if n.findtext(k): d[k] = n.findtext(k)
            ac = n.find("acquire")
            if ac is not None: d["exp"] = num(ac.get("exp")); d["sp"] = num(ac.get("sp"))
            v = n.find("stats/vitals")
            if v is not None: d["hp"] = num(v.get("hp")); d["mp"] = num(v.get("mp"))
            at = n.find("stats/attack")
            if at is not None: d["atk"] = {k: num(x) for k, x in at.attrib.items() if k in ("physical","magical","critical","attackSpeed","range")}
            df = n.find("stats/defence")
            if df is not None: d["def"] = {k: num(x) for k, x in df.attrib.items()}
            rn = n.find("stats/speed/run/[@ground]")
            if rn is not None: d["run"] = num(rn.get("ground"))
            sk = [{"id": int(s.get("id")), "level": int(s.get("level"))} for s in n.findall("skillList/skill")]
            if sk: d["skills"] = sk
            mn = [{"id": int(m.get("id")), "count": int(m.get("count"))} for m in n.findall("parameters/minions/npc")]
            if mn: d["minions"] = mn
            drops = []
            for g in n.findall("dropLists/*/group"):
                for i in g.findall("item"):
                    drops.append([int(i.get("id")), num(i.get("min")), num(i.get("max")), num(i.get("chance")), num(g.get("chance"))])
            if drops: d["drops"] = drops
            out.append(d)
    return out

def skills(src):
    out = []
    for p in sorted(glob.glob(f"{src}/skills/*.xml")):
        for s in parse(p).findall("skill"):
            d = {"id": int(s.get("id")), "name": s.get("name"), "levels": int(s.get("levels"))}
            for t in ("operateType","targetType","affectScope","isMagic","magicLevel","trait"):
                v = s.findtext(t) if s.find(t) is not None else None
                if v: d[t] = v
            for t in ("mpConsume","hpConsume","castRange","effectRange","coolTime","hitTime","reuseDelay","power","abnormalTime"):
                x = s.find(t)
                if x is not None:
                    if x.get("fixed") is not None: d[t] = num(x.get("fixed"))
                    elif x.text and x.text.strip(): d[t] = num(x.text)
                    elif len(x): d[t] = [num(e.text) for e in x]
            out.append(d)
    return out

def main(src, dst):
    os.makedirs(dst, exist_ok=True)
    data = {"classes": classes(src), "items": items(src), "armorsets": armorsets(src),
            "npcs": npcs(src), "skills": skills(src)}
    raids = [n for n in data["npcs"] if n["type"] in ("RaidBoss", "GrandBoss")]
    data["raids"] = raids
    for k, v in data.items():
        with open(f"{dst}/{k}.json", "w", encoding="utf-8") as f:
            json.dump(v, f, ensure_ascii=False, separators=(",", ":"))
        print(k, len(v), os.path.getsize(f"{dst}/{k}.json") // 1024, "KB")

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
