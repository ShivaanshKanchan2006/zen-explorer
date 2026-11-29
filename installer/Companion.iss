; Inno Setup 6. Precompiled host + existing transactional install script.
#ifndef AppVersion
  #error AppVersion must be defined by Build-Companion.ps1
#endif
#ifndef HostSha256
  #error HostSha256 must be defined by Build-Companion.ps1
#endif
[Setup]
AppId={{D16B947A-0F52-463B-918F-57A6ACB4BA81}
AppName=Zen Explorer Companion
AppVersion={#AppVersion}
AppPublisher=Zen Explorer (independent project)
DefaultDirName={localappdata}\ZenExplorer
UsePreviousAppDir=no
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
CloseApplications=no
RestartApplications=no
OutputDir=..\dist
OutputBaseFilename=ZenExplorer-Companion-v{#AppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName=Zen Explorer Companion
[Files]
Source: "..\LICENSE"; DestDir: "{app}\setup-tools"; DestName: "LICENSE.txt"; Flags: ignoreversion
Source: "..\THIRD_PARTY_NOTICES.md"; DestDir: "{app}\setup-tools"; Flags: ignoreversion
Source: "..\dist\ZenExplorerHost.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "..\Install.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "..\extension\manifest.json"; DestDir: "{tmp}\extension"; Flags: deleteafterinstall
Source: "..\Uninstall.ps1"; DestDir: "{app}\setup-tools"; Flags: ignoreversion
[UninstallRun]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -NonInteractive -ExecutionPolicy Bypass -File ""{app}\setup-tools\Uninstall.ps1"""; Flags: runhidden; RunOnceId: "RemoveZenExplorerCompanion"
[Code]
procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
  Args: String;
begin
  if CurStep = ssPostInstall then begin
    Args := '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File ' +
      AddQuotes(ExpandConstant('{tmp}\Install.ps1')) + ' -PrebuiltHost ' +
      AddQuotes(ExpandConstant('{tmp}\ZenExplorerHost.exe')) + ' -PrebuiltSha256 {#HostSha256}';
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), Args, '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      RaiseException('Could not start companion installation. Close Explorer tabs and retry.');
    if ResultCode <> 0 then
      RaiseException('Companion installation failed. Close Explorer tabs, check the setup log and retry.');
  end;
end;
