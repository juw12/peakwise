; Peakwise for Windows - per-user installer (no admin rights). build.py compiles it with:
;   iscc /DAppVersion=1.0.0 /DSourceDir=<dist\Peakwise> /DOutputDir=<dist> /DIconFile=<build\peakwise.ico> peakwise.iss
; Installs to %LOCALAPPDATA%\Programs\Peakwise, adds Peakwise to the Start menu (and optionally the desktop) and lists it
; in Settings > Apps. The window keeps its data (what you saved in it) in %LOCALAPPDATA%\Peakwise, which
; uninstalling leaves in place so a reinstall finds it again.

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "dist\Peakwise"
#endif
#ifndef OutputDir
  #define OutputDir "dist"
#endif
#ifndef IconFile
  #define IconFile "build\peakwise.ico"
#endif

[Setup]
AppId={{AB591006-36C8-5A30-984D-A5F343F50126}
AppName=Peakwise
AppVersion={#AppVersion}
AppVerName=Peakwise {#AppVersion}
AppPublisher=Juwen Lie
AppPublisherURL=https://juw12.github.io/peakwise/
AppSupportURL=https://github.com/juw12/peakwise
DefaultDirName={autopf}\Peakwise
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir={#OutputDir}
OutputBaseFilename=Peakwise-Windows-Setup
SetupIconFile={#IconFile}
UninstallDisplayIcon={app}\Peakwise.exe
UninstallDisplayName=Peakwise
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=no
SetupLogging=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\Peakwise"; Filename: "{app}\Peakwise.exe"; Comment: "Free calculator for Taiwan factories: turn your Taipower bill into"
Name: "{userdesktop}\Peakwise"; Filename: "{app}\Peakwise.exe"; Comment: "Free calculator for Taiwan factories: turn your Taipower bill into"; Tasks: desktopicon

[Run]
Filename: "{app}\Peakwise.exe"; Description: "{cm:LaunchProgram,Peakwise}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{app}\Peakwise.exe"; Parameters: "--stop"; Flags: runhidden waituntilterminated; RunOnceId: "StopPeakwise"

[Code]
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  Result := '';
  { Updating: close an open Peakwise window first so its files can be replaced. }
  if FileExists(ExpandConstant('{app}\Peakwise.exe')) then
    Exec(ExpandConstant('{app}\Peakwise.exe'), '--stop', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Attempt: Integer;
  Folder: String;
begin
  { Peakwise.exe ran from this folder a moment ago (--stop above, or a window that was just closed). Windows can
    hold its runtime files for a second or two after it ends, and they would stay behind. Try again for up to
    ten seconds. Only the app's own _internal folder is removed this way, never anything else in the folder;
    what a person saved is kept outside this folder and stays. }
  if CurUninstallStep <> usPostUninstall then
    Exit;
  Folder := ExpandConstant('{app}');
  for Attempt := 1 to 20 do
  begin
    if not DirExists(Folder) then
      Break;
    Sleep(500);
    DelTree(Folder + '\_internal', True, True, True);
    RemoveDir(Folder);
  end;
end;
