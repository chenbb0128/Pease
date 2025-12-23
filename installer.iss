; Pease 安装脚本 - Inno Setup
; 使用方法: 用 Inno Setup 编译此文件生成安装程序

#define MyAppName "Pease"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Pease Team"
#define MyAppExeName "pease.exe"

[Setup]
AppId={{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
AllowNoIcons=yes
OutputDir=installer
OutputBaseFilename=Pease_Setup_{#MyAppVersion}
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
; 简体中文自定义消息（通过覆盖英文消息实现中文化）
english.CreateDesktopIcon=创建桌面快捷方式
english.AdditionalIcons=附加图标:
english.LaunchProgram=启动 %1
english.UninstallProgram=卸载 %1
english.SelectDirLabel=请选择 [name] 的安装位置
english.SelectDirBrowseLabel=点击"下一步"继续，或点击"浏览"选择其他文件夹。
english.DiskSpaceGBLabel=至少需要 [gb] GB 的可用磁盘空间。
english.DiskSpaceMBLabel=至少需要 [mb] MB 的可用磁盘空间。
english.CannotContinue=安装程序无法继续，请点击"取消"退出。
english.WelcomeLabel1=欢迎使用 [name] 安装向导
english.WelcomeLabel2=这将在您的计算机上安装 [name/ver]。%n%n建议您在继续之前关闭所有其他应用程序。
english.WizardSelectDir=选择安装位置
english.SelectStartMenuFolderLabel=请选择开始菜单文件夹
english.SelectStartMenuFolderDesc=安装程序将在哪里创建程序的快捷方式？
english.SelectStartMenuFolderBrowseLabel=点击"下一步"继续。如果您想选择其他文件夹，请点击"浏览"。
english.ReadyLabel1=安装程序现在准备开始在您的计算机上安装 [name]。
english.ReadyLabel2a=点击"安装"继续安装，如果您想要查看或更改设置，请点击"上一步"。
english.ReadyLabel2b=点击"安装"继续安装。
english.NeedRestart=您必须重新启动计算机才能完成安装。%n%n您想现在重新启动吗？
english.NeedRestartLabel=安装程序需要重新启动您的计算机才能完成安装。
english.ClickFinish=点击"完成"退出安装程序。
english.FinishedHeadingLabel=正在完成 [name] 安装向导
english.FinishedLabelNoIcons=安装程序已在您的计算机上安装了 [name]。
english.FinishedLabel=安装程序已在您的计算机上安装了 [name]。可以通过选择安装的图标来运行此应用程序。
english.ClickFinish=点击"完成"退出安装向导。
english.FinishedRestartLabel=要完成 [name] 的安装，安装程序必须重新启动您的计算机。您想现在重新启动吗？
english.FinishedRestartMessage=要完成 [name] 的安装，安装程序必须重新启动您的计算机。%n%n您想现在重新启动吗？
english.ShowReadmeCheck=是，我想查看自述文件
english.YesRadio=是，现在重新启动计算机(&Y)
english.NoRadio=否，我稍后重新启动计算机(&N)
english.UninstallAppFullTitle=%1 卸载
english.UninstallAppTitle=卸载 %1
english.UninstallStatusLabel=正在从您的计算机中删除 %1，请稍候...
english.UninstalledAll=%1 已成功从您的计算机中删除。
english.UninstalledMost=%1 卸载完成。%n%n有些内容无法被删除。您可以手动删除它们。
english.UninstalledAndNeedsRestart=要完成 %1 的卸载，您的计算机必须重新启动。%n%n您想现在重新启动吗？
english.ButtonInstall=安装(&I)
english.ButtonOK=确定
english.ButtonCancel=取消
english.ButtonYes=是(&Y)
english.ButtonYesToAll=全是(&A)
english.ButtonNo=否(&N)
english.ButtonNoToAll=全否(&O)
english.ButtonFinish=完成(&F)
english.ButtonBrowse=浏览(&B)...
english.ButtonWizardBrowse=浏览(&R)...
english.ButtonNewFolder=新建文件夹(&M)
english.ButtonNext=下一步(&N) >
english.ButtonBack=< 上一步(&B)

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "附加图标:"; Flags: unchecked
Name: "startmenu"; Description: "在开始菜单创建快捷方式"; GroupDescription: "附加图标:"

[Files]
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: startmenu
Name: "{group}\卸载 {#MyAppName}"; Filename: "{uninstallexe}"; Tasks: startmenu
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "启动 {#MyAppName}"; Flags: nowait postinstall skipifsilent

