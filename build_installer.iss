; Inno Setup 安装程序脚本
; 用于打包 Windows 版本

#define MyAppName "浮生忆记"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Your Name"
#define MyAppURL "https://github.com/a15278512050-star/memory_app"
#define MyAppExeName "memory_app.exe"

[Setup]
; 安装程序基本信息
AppId={{8F3A9B2C-4D5E-6F7G-8H9I-0J1K2L3M4N5O}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}

; 安装程序文件名
OutputDir=installer
OutputBaseFilename=浮生忆记-Windows版-v1.0.0

; 安装程序图标
SetupIconFile=windows\runner\resources\app_icon.ico

; 压缩方式
Compression=lzma
SolidCompression=yes

; 安装权限
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

; 安装向导样式
WizardStyle=modern

; 安装目录
DefaultDirName={autopf}\{#MyAppName}
DisableProgramGroupPage=yes

; 卸载图标
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}

[Languages]
Name: "chinesesimplified"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "quicklaunchicon"; Description: "{cm:CreateQuickLaunchIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked; OnlyBelowVersion: 6.1; Check: not IsAdminInstallMode

[Files]
; 主程序文件
Source: "build\windows\x64\runner\Release\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\x64\runner\Release\*.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\x64\runner\Release\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs

; 文档文件
Source: "docs\小白安装指南.md"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "docs\用户手册.md"; DestDir: "{app}\docs"; Flags: ignoreversion

[Icons]
; 开始菜单快捷方式
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autoprograms}\{#MyAppName}\卸载"; Filename: "{uninstallexe}"
Name: "{autoprograms}\{#MyAppName}\使用指南"; Filename: "{app}\docs\小白安装指南.md"

; 桌面快捷方式
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
; 安装完成后可选运行
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; 卸载时删除的数据文件（可选）
Type: filesandordirs; Name: "{app}\data"
