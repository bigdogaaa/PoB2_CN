# PoB2 简体中文插件

此包包含简体中文词库、界面、字体和 PoB2 接入补丁。0.1.9 版按 PathOfBuilding-PoE2 v0.25.0 发布后的开发分支提交 `76a451c47424c483ed5efb1e90d8ce1db524119a` 验证。独立汉化包沿用原程序的计算引擎和天赋数据。

## 安装

Windows 上需要 Git 和 Python 3.10 或更新版本。将插件解压，再提供干净的 PoB2 Windows 程序目录或 Windows 源码目录，并指定新的输出目录：

```powershell
python -B .\install.py 'C:\Apps\PoB2-upstream' 'C:\Apps\PoB2-CN'
```

安装器在新副本上核验接入补丁。遇到不兼容的上游版本时会报出未匹配的文件，原程序目录可继续使用。已有中文便携版的用户可直接解压新版便携包。独立汉化包适用于只需要中文界面、装备导入和中文搜索的用户，带 MCP 的版本在便携包中提供。

## 术语来源

- 游戏内名称、词缀、技能和天赋以国服客户端为准。匹配词缀时优先用词缀 ID、属性 ID 与数值模板。
- 1.0 天赋按节点 ID 核对。国服资料缺项时，参考流亡 2 编年史同一节点的繁中名称与英文机制。部分缺少可确认国服名称的专名会附英文，方便对照。天赋描述按整条文本优先匹配，以保留固定值、百分比和生效条件的区别。
- 社区资料用于核对同义词、版本差异和界面术语。此次使用流亡 2 编年史核对了 [奥辛之誓](https://poe2db.tw/cn/Ois%C3%ADns_Oath)、[莫丽根的洞察](https://poe2db.tw/cn/M%C3%B3rrigans_Insight)、[迅时沙漏](https://poe2db.tw/cn/Quicksand_Hourglass) 和 [解析](https://poe2db.tw/cn/Unravelling)。
- 中文名称与计算数据的版本分别管理。可参照[国服 1.0 更新说明](https://poe2db.tw/cn/Version_1.0.0)核对版本差异。

PoB2 原项目的许可证随包提供，字体的开放许可见 `Plugins/Chinese/Fonts/OFL.txt`。
