[Setup]
AppId=SehyPX.ScrollRevive.StrictV3
AppName=ScrollRevive Strict V3
AppVersion=3.0.0
AppPublisher=SehyPX
AppPublisherURL=https://github.com/SehyPX/ScrollRevive
DefaultDirName={localappdata}\Programs\ScrollRevive Strict V3
DefaultGroupName=ScrollRevive Strict V3
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=strict-v3-dist
OutputBaseFilename=ScrollRevive-Strict-V3-Setup
SetupIconFile=assets\ScrollRevive-Strict-V3.ico
UninstallDisplayIcon={app}\ScrollRevive-Strict-V3.exe
LicenseFile=LICENSE
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked

[Files]
Source: "strict-v3-dist\ScrollRevive-Strict-V3.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\ScrollRevive Strict V3"; Filename: "{app}\ScrollRevive-Strict-V3.exe"
Name: "{userdesktop}\ScrollRevive Strict V3"; Filename: "{app}\ScrollRevive-Strict-V3.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\ScrollRevive-Strict-V3.exe"; Description: "Launch ScrollRevive Strict V3"; Flags: nowait postinstall skipifsilent
