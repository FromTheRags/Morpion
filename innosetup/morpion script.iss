; Inno Setup Script for Morpion
; SEE THE DOCUMENTATION FOR DETAILS ON CREATING INNO SETUP SCRIPT FILES!

#define MyAppName "Morpion"
#define MyAppPublisher "FromTheRags"
#define MyAppURL "https://github.com/FromTheRags/morpion"
#define MyAppExeName "morpion.exe"

; Version de l'application : tag git sans le "v" initial, passe par la CI
; (ISCC /DMyAppVersion=1.0). Valeur par defaut pour une compilation locale.
#ifndef MyAppVersion
  #define MyAppVersion "dev"
#endif

; Version de SDL : la CI passe la version reelle (ISCC /DSdlVersion=1.2.78).
; Valeur par defaut (ou si la CI n'a rien trouve) : la branche majeure.
#ifndef SdlVersion
  #define SdlVersion "1.2"
#endif
#if SdlVersion == ""
  #undef SdlVersion
  #define SdlVersion "1.2"
#endif

; Libelle affiche dans les menus, ex. "Morpion v1.0 (SDL 1.2.78)"
#define MyAppDisplayName MyAppName + " v" + MyAppVersion + " (SDL " + SdlVersion + ")"

[Setup]
; NOTE: The value of AppId uniquely identifies this application.
AppId={{1BED98C0-355F-470E-BE61-D18DE3169719}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppDisplayName}
UninstallDisplayName={#MyAppDisplayName}
; Installation pour l'utilisateur courant uniquement : aucune elevation UAC.
; {autopf} -> %LOCALAPPDATA%\Programs, {group}/{autodesktop} -> profil utilisateur.
PrivilegesRequired=lowest
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
OutputDir=..\dist
OutputBaseFilename=morpion-setup-v{#MyAppVersion}-sdl{#SdlVersion}
SetupIconFile=..\assets\morpion.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\dist\morpion-windows\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\morpion-windows\assets\*"; DestDir: "{app}\assets"; Flags: ignoreversion recursesubdirs
Source: "..\dist\morpion-windows\assets\*"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\morpion-windows\*.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\morpion-windows\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\morpion-windows\OFL.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\morpion-windows\README.md"; DestDir: "{app}"; Flags: ignoreversion

[InstallDelete]
; Supprime le raccourci d'une version precedente (son nom contient l'ancienne version)
Type: files; Name: "{group}\{#MyAppName}.lnk"
Type: files; Name: "{group}\{#MyAppName} v*.lnk"

[UninstallDelete]
; Fichiers crees par le jeu au lancement (redirection stdout/stderr de SDL)
Type: files; Name: "{app}\stdout.txt"
Type: files; Name: "{app}\stderr.txt"

[Icons]
Name: "{group}\{#MyAppDisplayName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
