# PoB2 CN · 流放之路 2

中文版 0.1.9，基于 Path of Building 2 v0.25.0，支持游戏 1.0 天赋树。可以用中文搜索技能、天赋和词缀，粘贴国服装备文本，并分别试算两套武器组。

当前分支为 `pob2`。[切换到流放之路 1](https://github.com/bigdogaaa/PoB_CN/tree/pob)

## 在 Windows 上运行

安装 Git，在 PowerShell 中克隆本分支。以下示例在 `C:/Apps` 下操作，也可以选择其他可写目录。

```powershell
git clone --depth 1 --single-branch --branch pob2 https://github.com/bigdogaaa/PoB_CN.git PoB2_CN
cd PoB2_CN
```

在项目根目录用 64 位 Python 3.11+ 生成带中文补丁的程序。保留 Git 仓库，脚本会读取当前提交并在相邻目录创建运行副本。

```powershell
python -B tools/build_pob2_release.py ../dist
```

解压 `dist/PoB2_CN-0.1.9-Portable.zip` 到可写目录，打开 `Path of Building 2 CN.exe`。Portable 包含 MCP，Localization 包只提供汉化。详见[便携版说明](docs/pob2-cn.md)。

## 接入 MCP

使用 64 位 Python 3.10+ 和支持 stdio 的客户端。将以下服务加入客户端配置，脚本路径改成实际位置。两代服务可以同时注册。

```json
{
  "mcpServers": {
    "pob2-cn": {
      "command": "python",
      "args": [
        "-B",
        "C:/Apps/PoB2_CN/src/Plugins/McpServer.py"
      ]
    }
  }
}
```

连接后可以这样提问

> 导入我的构筑，分别计算武器组 1 和 2 对首领的伤害。搜索附近的生命天赋，预览需要的点数，先不要加点。

从源码启动 MCP 会自动应用补丁，需要 Git。使用便携版时，把脚本路径改为解压目录下的 `Plugins/McpServer.py`。

构筑内容会经过你选择的 AI 客户端。使用公开分享链接时，服务会访问分享站点。反馈问题前请移除账号、会话令牌和私人构筑信息。

[上游项目](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) · [许可证](LICENSE.md) · [字体许可](src/Plugins/Chinese/Fonts/OFL.txt) · [反馈问题](https://github.com/bigdogaaa/PoB_CN/issues)
