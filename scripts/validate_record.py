#!/usr/bin/env python3
"""校验抖音回复记录 md：标题组数和 == 条目数、分组连续、评论带作品行。"""
import re, sys, pathlib
path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "抖音回复记录.md")
text = path.read_text(encoding="utf-8")
groups = re.split(r"(?m)(?=^## )", text)
groups = [g for g in groups if g.startswith("## ")]
errors, total_head, total_entries = [], 0, 0
seen = set()
for g in groups:
    head = g.splitlines()[0]
    m = re.match(r"## (.+?)（(\d+) 组）", head)
    if not m:
        errors.append(f"标题格式不对: {head}"); continue
    name, n = m.group(1), int(m.group(2))
    if name in seen: errors.append(f"分组重复/不连续: {name}")
    seen.add(name); total_head += n
    entries = re.findall(r"(?m)^### .+? · (评论|私信)$", g)
    total_entries += len(entries)
    if len(entries) != n:
        errors.append(f"{name}: 标题 {n} 组，实际 {len(entries)} 条")
    for block in re.split(r"(?m)(?=^### )", g):
        if block.startswith("### ") and "· 评论" in block.splitlines()[0] and "**作品**" not in block:
            errors.append(f"{name}: 评论条目缺作品行: {block.splitlines()[0]}")
print(f"分组 {len(groups)} 个，标题合计 {total_head} 组，实际条目 {total_entries} 条")
if errors:
    print("\n".join("ERROR: " + e for e in errors)); sys.exit(1)
print("OK")
