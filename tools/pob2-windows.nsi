Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!define APP "PoB2 CN"
!define EXE "Path of Building 2 CN.exe"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\PoB2_CN"
Name "${APP}"
OutFile "${WORK}\PoB2Installer.exe"
InstallDir "$LOCALAPPDATA\PoB2_CN"
InstallDirRegKey HKCU "${KEY}" "InstallLocation"
RequestExecutionLevel user
SetCompressor zlib
VIProductVersion "${VER}.0"
VIAddVersionKey "ProductName" "${APP}"
VIAddVersionKey "ProductVersion" "${VER}"
VIAddVersionKey "FileDescription" "PoB2 CN Setup"
VIAddVersionKey "FileVersion" "${VER}"
VIAddVersionKey "LegalCopyright" "See LICENSE.md"

!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "SimpChinese"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "PoB2 CN 需要 64 位 Windows。" /SD IDOK
    Abort
  ${EndIf}
FunctionEnd

Section
  SetShellVarContext current
  IfFileExists "$INSTDIR\${EXE}" checkVersion
  FindFirst $0 $1 "$INSTDIR\*"
  checkDir:
    StrCmp $1 "" dirOk
    StrCmp $1 "." nextFile
    StrCmp $1 ".." nextFile
    StrCmp $1 "Builds" nextFile
    StrCmp $1 "Settings.xml" nextFile
    StrCmp $1 "imgui.ini" nextFile
    StrCmp $1 "SimpleGraphic" nextFile
    StrCmp $1 "Plugins" nextFile
    FindClose $0
    Goto badDir
  nextFile:
    FindNext $0 $1
    Goto checkDir
  dirOk:
    FindClose $0
    Goto install
  checkVersion:
    IfFileExists "$INSTDIR\VERSION.pob-cn.json" install
  badDir:
    MessageBox MB_OK|MB_ICONSTOP "请选择空文件夹或已有的 PoB2 CN 安装目录。" /SD IDOK
    SetErrorLevel 2
    Abort
  install:
  InitPluginsDir
  SetOutPath "$PLUGINSDIR"
  File "${WORK}\InstallPoB2.exe"
  SetCompress off
  File "${WORK}\app.zip"
  SetCompress auto
  AddSize ${SIZE_KB}
  ClearErrors
  ExecWait '"$PLUGINSDIR\InstallPoB2.exe" "$INSTDIR"' $0
  IfErrors failed
  StrCmp $0 0 0 failed
  SetOutPath "$INSTDIR"
  ClearErrors
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  IfErrors failed
  WriteRegStr HKCU "${KEY}" "DisplayName" "${APP}"
  WriteRegStr HKCU "${KEY}" "DisplayVersion" "${VER}"
  WriteRegStr HKCU "${KEY}" "DisplayIcon" '"$INSTDIR\${EXE}",0'
  WriteRegStr HKCU "${KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${KEY}" "EstimatedSize" ${SIZE_KB}
  WriteRegDWORD HKCU "${KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${KEY}" "NoRepair" 1
  IfErrors failed
  Goto done
  failed:
    MessageBox MB_OK|MB_ICONSTOP "安装失败。请关闭运行中的 PoB2 CN，检查安装目录写入权限和可用空间后重试。" /SD IDOK
    SetErrorLevel 3
    Abort
  done:
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  !include "${WORK}\remove.nsh"
  ReadRegStr $0 HKCU "${KEY}" "InstallLocation"
  StrCmp $0 "$INSTDIR" 0 keepRegistration
  Delete "$SMPROGRAMS\${APP}.lnk"
  DeleteRegKey HKCU "${KEY}"
  keepRegistration:
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR\Builds"
  RMDir "$INSTDIR"
SectionEnd
