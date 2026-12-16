# 本仓库给 AI 的维护约定

- 本项目主要给 AI（Muse）安装执行；人只看 README 的三步说明。
- 策略本体是 `docs/PLAYBOOK.template.md`；改策略必须同步改它，并考虑 `INSTALL_FOR_MUSE.md`、`docs/ACCEPTANCE_TESTS.md` 是否要跟改。
- 仓库内禁止出现任何真实账号、真实姓名、真实回复记录、背景资料、凭据、IP、设备信息；示例一律用「示例用户」等虚构占位。
- 提交前跑 `python3 scripts/sanitize_check.py` 与 `python3 scripts/validate_record.py templates/抖音回复记录.template.md`。
- 所有 git 提交信息格式：`YYMMDD：变更内容`（两位年+月+日，中文冒号），例如 `261216：初始化抖音自动回复复刻项目`。一个提交只做一件事，变更内容写清改了什么。
