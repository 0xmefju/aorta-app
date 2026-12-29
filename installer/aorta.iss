; Aorta installer for Inno Setup 6.
; Build with installer\build.blood so the version comes from package.blood.

#ifndef AppVersion
  #error Build with installer\build.blood so AppVersion comes from package.blood.
#endif

#define AppName "Aorta"
#define AppExe "aorta.exe"

[Setup]
AppId={{13a9c91d-d678-41d1-803b-082b7602a815}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Aorta
VersionInfoCompany=Aorta
VersionInfoDescription=Aorta Setup
VersionInfoProductName=Aorta
VersionInfoVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\Aorta
DefaultGroupName=Aorta
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
DisableWelcomePage=yes
DisableReadyPage=yes
OutputDir=..\dist
OutputBaseFilename=AortaSetup
SetupIconFile=..\assets\aorta.ico
UninstallDisplayIcon={app}\{#AppExe}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Aorta hides on WM_CLOSE, so closing it is handled through --quit and the fallback in [Code].
CloseApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "startup"; Description: "Start Aorta when I sign in"; GroupDescription: "Options:"; Flags: checkedonce
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Options:"; Flags: unchecked

[Files]
Source: "..\dist\{#AppExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\OFL.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"; WorkingDir: "{app}"; IconFilename: "{app}\{#AppExe}"; Comment: "Aorta keyboard launcher"
Name: "{userdesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; WorkingDir: "{app}"; IconFilename: "{app}\{#AppExe}"; Comment: "Aorta keyboard launcher"; Tasks: desktopicon; Flags: uninsneveruninstall

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "{#AppName}"; ValueData: """{app}\{#AppExe}"" --hidden"; Flags: uninsdeletevalue; Tasks: startup
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: none; ValueName: "{#AppName}"; Flags: deletevalue; Tasks: not startup

[Run]
Filename: "{app}\{#AppExe}"; WorkingDir: "{app}"; Description: "Launch Aorta"; Flags: nowait postinstall skipifsilent

[Code]
const
  PROCESS_QUERY_LIMITED_INFORMATION = $1000;
  PROCESS_TERMINATE = $0001;
  UNINSTALL_KEY = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{13a9c91d-d678-41d1-803b-082b7602a815}_is1';

function FindWindowW(lpClassName, lpWindowName: String): Integer;
  external 'FindWindowW@user32.dll stdcall';
function GetWindowThreadProcessId(hWnd: Integer; var ProcessId: Cardinal): Cardinal;
  external 'GetWindowThreadProcessId@user32.dll stdcall';
function OpenProcess(dwDesiredAccess: Cardinal; bInheritHandle: Boolean; dwProcessId: Cardinal): THandle;
  external 'OpenProcess@kernel32.dll stdcall';
function QueryFullProcessImageNameW(hProcess: THandle; dwFlags: Cardinal; lpExeName: String; var lpdwSize: Cardinal): Boolean;
  external 'QueryFullProcessImageNameW@kernel32.dll stdcall';
function TerminateProcess(hProcess: THandle; uExitCode: Cardinal): Boolean;
  external 'TerminateProcess@kernel32.dll stdcall';
function WaitForSingleObject(hHandle: THandle; dwMilliseconds: Cardinal): Cardinal;
  external 'WaitForSingleObject@kernel32.dll stdcall';
function CloseHandle(hObject: THandle): Boolean;
  external 'CloseHandle@kernel32.dll stdcall';

{ Ask the installed copy to exit through --quit. Older copies treat --quit as a second launch
  and return immediately, so if the Aorta window is still there, stop only the process whose
  image is this installation's aorta.exe. }
procedure QuitAorta;
var
  ExePath, Name: String;
  ResultCode: Integer;
  Window: Integer;
  ProcessId: Cardinal;
  Process: THandle;
  Size: Cardinal;
begin
  ExePath := ExpandConstant('{app}\{#AppExe}');
  if not FileExists(ExePath) then
    Exit;
  Exec(ExePath, '--quit', ExpandConstant('{app}'), SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Window := FindWindowW('AortaLauncher', 'Aorta');
  if Window = 0 then
    Exit;
  GetWindowThreadProcessId(Window, ProcessId);
  if ProcessId = 0 then
    Exit;
  Process := OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION or PROCESS_TERMINATE, False, ProcessId);
  if Process = 0 then
    Exit;
  SetLength(Name, 4096);
  Size := 4096;
  if QueryFullProcessImageNameW(Process, 0, Name, Size) then begin
    Name := Copy(Name, 1, Size);
    if CompareText(Name, ExePath) = 0 then begin
      TerminateProcess(Process, 1);
      WaitForSingleObject(Process, 3000);
    end;
  end;
  CloseHandle(Process);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  QuitAorta;
  Result := '';
end;

function CommandLineHas(const Prefix: String): Boolean;
var
  I: Integer;
  Param: String;
begin
  Result := False;
  for I := 1 to ParamCount do begin
    Param := Uppercase(ParamStr(I));
    if Copy(Param, 1, Length(Prefix)) = Uppercase(Prefix) then begin
      Result := True;
      Exit;
    end;
  end;
end;

function ListHas(const List, Name: String): Boolean;
var
  I: Integer;
  Item: String;
begin
  Result := False;
  I := 1;
  while I <= Length(List) do begin
    Item := '';
    while (I <= Length(List)) and (List[I] <> ',') do begin
      if List[I] <> ' ' then
        Item := Item + List[I];
      I := I + 1;
    end;
    if SameText(Item, Name) then begin
      Result := True;
      Exit;
    end;
    I := I + 1;
  end;
end;

{ Inno restores previous tasks only for the wizard; keep silent upgrades on the same choices. }
procedure RestorePreviousTasks;
var
  Selected: String;
begin
  if not WizardSilent then
    Exit;
  if CommandLineHas('/TASKS=') or CommandLineHas('/MERGETASKS=') then
    Exit;
  if not RegQueryStringValue(HKEY_CURRENT_USER, UNINSTALL_KEY, 'Inno Setup: Selected Tasks', Selected) then
    Exit;
  WizardSelectTasks('!startup,!desktopicon');
  if ListHas(Selected, 'startup') then
    WizardSelectTasks('startup');
  if ListHas(Selected, 'desktopicon') then
    WizardSelectTasks('desktopicon');
end;

{ True when LinkPath exists and points at this installation's executable. }
function OwnedDesktopShortcut(const LinkPath: String): Boolean;
var
  Shell, Link: Variant;
  Target: String;
begin
  Result := False;
  if not FileExists(LinkPath) then
    Exit;
  Target := '';
  try
    Shell := CreateOleObject('WScript.Shell');
    Link := Shell.CreateShortcut(LinkPath);
    Target := RemoveQuotes(Link.TargetPath);
  except
    Target := '';
  end;
  if Target <> '' then
    Result := PathSame(ExpandFileName(Target), ExpandConstant('{app}\{#AppExe}'));
end;

procedure RemoveStaleDesktopShortcut;
var
  LinkPath: String;
begin
  if WizardIsTaskSelected('desktopicon') then
    Exit;
  LinkPath := ExpandConstant('{userdesktop}\{#AppName}.lnk');
  if OwnedDesktopShortcut(LinkPath) then
    DeleteFile(LinkPath);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  if CurPageID = wpSelectTasks then
    RestorePreviousTasks;
  Result := True;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    RemoveStaleDesktopShortcut;
end;

{ WizardSilent cannot be called from the uninstaller, so read the command line directly. }
function UninstallIsSilent: Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if (CompareText(ParamStr(I), '/SILENT') = 0) or (CompareText(ParamStr(I), '/VERYSILENT') = 0) then
      Result := True;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  DataDir, LinkPath: String;
begin
  if CurUninstallStep = usUninstall then begin
    QuitAorta;
    LinkPath := ExpandConstant('{userdesktop}\{#AppName}.lnk');
    if OwnedDesktopShortcut(LinkPath) then
      DeleteFile(LinkPath);
  end
  else if CurUninstallStep = usPostUninstall then begin
    if not UninstallIsSilent then begin
      DataDir := ExpandConstant('{localappdata}\Aorta');
      if DirExists(DataDir) then begin
        if MsgBox('Also delete Aorta settings and history in ' + DataDir + '?'#13#10#13#10 +
            'Choose No to keep them.', mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
          DelTree(DataDir, True, True, True);
      end;
    end;
  end;
end;
