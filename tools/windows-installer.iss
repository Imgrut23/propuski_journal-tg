; Установщик «Журнал пропусков» для Windows (Inno Setup 6.3+).
; Сборка: ISCC.exe /DAppVersion=27.3.1 tools\windows-installer.iss
; (сначала должен отработать flutter build windows --release)

#ifndef AppVersion
  #define AppVersion "27.3.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\app\build\windows\x64\runner\Release"
#endif
#ifndef IconFile
  #define IconFile "..\app\windows\runner\resources\app_icon.ico"
#endif

#define AppName "Журнал пропусков"
#define AppExe "zhurnal.exe"

[Setup]
; AppId не менять: по нему новая версия ставится поверх старой.
AppId={{7B0E4C52-9D3A-4F6B-A1C8-2E5F90D4B731}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppName}
AppPublisherURL=https://github.com/Imgrut23/propuski_journal-tg
; Ставится для текущего пользователя, права администратора не нужны.
PrivilegesRequired=lowest
DefaultDirName={autopf}\Zhurnal
DisableProgramGroupPage=yes
DisableDirPage=auto
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir=..\dist
OutputBaseFilename=zhurnal-setup-{#AppVersion}
SetupIconFile={#IconFile}
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
; После тихого обновления (из самого приложения) запускаем новую версию.
Filename: "{app}\{#AppExe}"; Flags: nowait runasoriginaluser; Check: WizardSilent
