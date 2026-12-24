# PoB2 CN · 流放之路 2

中文版 0.1.11，基于 Path of Building 2 v0.28.0，支持游戏 1.0 天赋树。可以用中文搜索技能、天赋和词缀，粘贴国服装备文本，并分别试算两套武器组。

**[下载 Windows 安装包](https://github.com/bigdogaaa/PoB2_CN/releases/latest)** · [另一代工具 PoB_CN](https://github.com/bigdogaaa/PoB_CN) · [参与贡献](CONTRIBUTING.md)

**[国内网盘下载渠道 · 夸克网盘](https://pan.quark.cn/s/a44769c2a678)**

如果 GitHub 下载较慢，建议使用夸克网盘。点击上方链接或扫描下方二维码，下载文件名以 `-Setup.exe` 结尾的安装包。

<a href="https://pan.quark.cn/s/a44769c2a678"><img src="docs/quark-download.png" width="168" alt="PoB2_CN 夸克网盘分享二维码"></a>

在 Releases 的 Assets 中选择 `PoB2_CN-0.1.11-Setup.exe`。升级前请关闭程序并备份构筑。用 PowerShell 执行 `Get-FileHash ./PoB2_CN-0.1.11-Setup.exe`，将结果与同名 `.sha256` 文件中的值核对。

安装包已包含 MCP 服务。普通桌面使用无需配置 Python。要连接 AI 客户端，请另装 64 位 Python 3.10+，再按下方示例配置。

安装后每 12 小时检查一次中文版正式更新，也可以按 Ctrl+U 手动检查。确认下载后，请保存构筑并退出程序。升级会保留本地构筑和设置。更新包包含计算引擎、汉化和 MCP。在安装根目录创建空文件 .cn-no-auto 可关闭自动检查。从 0.1.9 及更早版本升级，请手动安装。0.1.10 如果提示无法写入 DLL，请关闭程序后使用新版安装包升级。

## 从源码运行或打包

安装 Git，在 PowerShell 中克隆仓库。以下示例在 `C:/Apps` 下操作，也可以选择其他可写目录。

```powershell
git clone --depth 1 --single-branch --branch main https://github.com/bigdogaaa/PoB2_CN.git PoB2_CN
cd PoB2_CN
```

在项目根目录用 64 位 Python 3.11+ 生成带中文补丁的程序。保留 Git 仓库，脚本会读取当前提交并在相邻目录创建运行副本。

```powershell
python -B tools/build_pob2_release.py ../dist
# 生成安装包还需 NSIS 3 和 .NET Framework 4.x 编译器
python -B tools/build_pob2_installer.py ../dist/PoB2_CN-0.1.11-Portable.zip --makensis "C:/Program Files (x86)/NSIS/makensis.exe"
```

解压 `dist/PoB2_CN-0.1.11-Portable.zip` 到可写目录，打开 `Path of Building 2 CN.exe`。Portable 包含 MCP，Localization 包只提供汉化。详见[便携版说明](docs/pob2-cn.md)。

## 接入 MCP

使用 64 位 Python 3.10+ 和支持 stdio 的客户端。将以下服务加入客户端配置，默认安装位置为 `%LOCALAPPDATA%/PoB2_CN`，请将示例中的 C:/Apps/PoB2_CN 换成实际的绝对路径。两代服务可以同时注册。

```json
{
  "mcpServers": {
    "pob2-cn": {
      "command": "python",
      "args": [
        "-B",
        "C:/Apps/PoB2_CN/Plugins/McpServer.py"
      ]
    }
  }
}
```

连接后可以这样提问

> 导入我的构筑，分别计算武器组 1 和 2 对首领的伤害。搜索附近的生命天赋，预览需要的点数，先不要加点。

从源码启动 MCP 会自动应用补丁，需要 Git。安装版和便携版使用 `Plugins/McpServer.py`，源码版使用 `src/Plugins/McpServer.py`。

构筑内容会经过你选择的 AI 客户端。使用公开分享链接时，服务会访问分享站点。反馈问题前请移除账号、会话令牌和私人构筑信息。

[上游项目](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) · [许可证](LICENSE.md) · [字体许可](src/Plugins/Chinese/Fonts/OFL.txt) · [反馈问题](https://github.com/bigdogaaa/PoB2_CN/issues)
