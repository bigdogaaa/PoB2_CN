# PoB2 CN 0.1.10

《流放之路 2》Windows 便携版。解压后打开 `Path of Building 2 CN.exe`。构筑和设置写入解压目录，请选择可写的文件夹。此版本基于 PoB2 v0.28.0，包含上游截至 `e149e23ac` 的修复，支持游戏 1.0 天赋树。

本版同步了触发技能计算、装备固有技能和盾牌符文修复，补充了招架、架盾、破片陷阱等词缀的中文显示和粘贴识别。

在构筑列表输入 `夏乌拉` 即可按升华职业搜索，也可以输入 `class:夏乌拉 冰射` 同时筛选职业和构筑名称。自定义的构筑名、技能组名和稀有装备名会保留原文。

国服装备可从游戏或查价器复制文本，在装备页粘贴。技能选择器、天赋树和装备库支持已收录的中文名称或词缀检索。装备词缀和技能名称优先使用客户端的简体中文文本，流亡 2 编年史可用来核对物品与技能，查价器提供国服装备样本和补充别名。

## 接入 MCP

使用 64 位 Python 3.10 或以上版本。在 MCP 客户端添加独立服务 `pob2-cn`，将下例的路径换成实际解压路径。源码目录使用 `src/Plugins/McpServer.py`。

```json
{
  "mcpServers": {
    "pob2-cn": {
      "command": "python",
      "args": ["-B", "C:/Apps/PoB2 CN/Plugins/McpServer.py"]
    }
  }
}
```

1. 用 `load_build` 导入 PoB2 代码、XML 或 pobb.in 链接。用 `calculate_build` 读取 DPS、防御、敌人设置与天赋树版本，可临时切换武器组 1／2 和普通敌人／首领／巅峰首领／终极巅峰首领。
2. 用 `search_passives` 按中文名称或词缀查节点，再用 `plan_passive_path` 预览。`allocate_passive_path` 和 `refund_passive` 会返回实际节点和点数变化。武器组 0 表示共用天赋。
3. 用 `search_gems` 查中文技能与辅助，结果含宝石 ID、技能效果 ID 和层级。用 `list_equipment_slots` 获取当前武器组的槽位 ID，再用 `compare_equipment` 试算国服装备。工具返回原值、替换值及差异，原构筑仍可继续比较其他装备。
4. 看装备的 `untranslated` 和词缀 `supported` 字段。前者列出没有可靠翻译的行，后者标记 PoB 解析器是否支持该词缀。配置中的首领类型、武器组与技能选择会影响试算结果。
5. 用 `export_build` 导出本次会话的构筑 XML。

原版许可证随包保留。上游可在 [PathOfBuildingCommunity/PathOfBuilding-PoE2](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) 查看。
