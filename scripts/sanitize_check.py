#!/usr/bin/env python3
"""提交前粗扫：疑似凭据/真实记录文件混入仓库时报错。不能替代人工看 diff。"""
import pathlib, re, sys
root = pathlib.Path(__file__).resolve().parent.parent
bad_names = {"设置.ini", "error.log", "config.local.yaml", "config.local.yml", ".env"}
patterns = [r"(?i)(password|passwd|api[_-]?key|secret|token)\s*[:=]\s*\S+",
            r"\b\d{17}[\dXx]\b", r"\b1[3-9]\d{9}\b"]
errors = []
for p in root.rglob("*"):
    if ".git" in p.parts or not p.is_file(): continue
    if p.name in bad_names: errors.append(f"不应提交的文件: {p.relative_to(root)}")
    if p.name == "抖音回复记录.md": errors.append(f"真实记录不应提交: {p.relative_to(root)}")
    if p.suffix.lower() in {".md", ".txt", ".yaml", ".yml", ".py", ".ps1", ".bat"}:
        t = p.read_text(encoding="utf-8", errors="ignore")
        for pat in patterns:
            if re.search(pat, t): errors.append(f"疑似敏感内容 {pat}: {p.relative_to(root)}")
if errors:
    print("\n".join("ERROR: " + e for e in errors)); sys.exit(1)
print("OK（仍需人工检查 diff 有无真实账号/姓名/背景）")
