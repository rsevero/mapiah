   ; ISCC /DMultiWindow /DBuildDir=<folder> builds the installer of the experimental
   ; Mapiah Multiwindow build (docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md):
   ; its own name, and so its own AppId, folder and Start menu group, so it installs
   ; next to Mapiah, and no file associations, which stay Mapiah's. Without them,
   ; this builds Mapiah's installer.
   ;
   ; ISCC /DArm64 builds the installer of the build for 64-bit ARM, regular or
   ; Multiwindow. It has the same AppId as the one for Intel and AMD, which also
   ; runs on Windows 11 on ARM, so each of them replaces the other. It also needs
   ; /DRuntimeMinor=<number>, the minor version of the Visual C++ tools that built
   ; Mapiah, such as 44 for 14.44: see [Code].
   #ifdef Arm64
     #define Arch "arm64"
     #define AllowedArchitectures "arm64"
     #ifndef RuntimeMinor
       #error Give the minor version of the Visual C++ tools with /DRuntimeMinor
     #endif
   #else
     #define Arch "x64"
     #define AllowedArchitectures "x64compatible"
   #endif
   #ifndef BuildDir
     #define BuildDir "C:\mapiah\build\windows\" + Arch + "\runner\Release"
   #endif
   #ifdef MultiWindow
     #define AppTitle "Mapiah Multiwindow"
     #define OutputPrefix "Mapiah-multiwindow"
   #else
     #define AppTitle "Mapiah"
     #define OutputPrefix "Mapiah"
   #endif
   #define AppVersion GetStringFileInfo(BuildDir + "\mapiah.exe", "ProductVersion")

   [Setup]
   AppName={#AppTitle}
   AppVersion={#AppVersion}
   AppPublisher=Mapiah developers
   AppPublisherURL=https://mapiah.org
   ; Mapiah is a 64-bit program. Until 1.7.0 its installer was a 32-bit one, which
   ; put it in "Program Files (x86)": see [Code].
   ArchitecturesAllowed={#AllowedArchitectures}
   ArchitecturesInstallIn64BitMode={#AllowedArchitectures}
   DefaultDirName={code:DefaultFolder}
   DefaultGroupName={#AppTitle}
   OutputDir=C:\mapiah\build\windows-installer
   OutputBaseFilename={#OutputPrefix}-v{#AppVersion}-windows-{#Arch}
   Compression=lzma
   SolidCompression=yes
   ; Relative to this file's folder: packaging\windows\ here, build\windows-installer\
   ; in the windows.yml workflow, both two levels below the repository root.
   SetupIconFile=..\..\windows\runner\resources\app_icon.ico
   #ifndef MultiWindow
   ; Refreshes Explorer after [Registry] changes the file associations.
   ChangesAssociations=yes
   #endif

   ; Deletes nothing itself: it is the first entry processed after the running Mapiah
   ; is closed, and before the new folder, files and file associations are written.
   [InstallDelete]
   Type: files; Name: "{tmp}\no-such-file"; BeforeInstall: RemoveInstallation32

   [Files]
   Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

   #ifndef MultiWindow
   [Registry]
   ; .th, .th2 and .thconfig open in Mapiah: see docs/plans/2026-12-13-file-associations.md,
   ; decision 6. HKA is HKLM for an admin install and HKCU otherwise. Windows keeps a
   ; default the user already chose (UserChoice); then Mapiah is one of the offered apps.
   Root: HKA; Subkey: "Software\Classes\.th"; ValueType: string; ValueName: ""; ValueData: "Mapiah.th"; Flags: uninsdeletevalue
   Root: HKA; Subkey: "Software\Classes\.th\OpenWithProgids"; ValueType: string; ValueName: "Mapiah.th"; ValueData: ""; Flags: uninsdeletevalue
   Root: HKA; Subkey: "Software\Classes\Mapiah.th"; ValueType: string; ValueName: ""; ValueData: "Therion data file"; Flags: uninsdeletekey
   Root: HKA; Subkey: "Software\Classes\Mapiah.th\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\mapiah.exe,0"
   Root: HKA; Subkey: "Software\Classes\Mapiah.th\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\mapiah.exe"" ""%1"""
   Root: HKA; Subkey: "Software\Classes\Applications\mapiah.exe\SupportedTypes"; ValueType: string; ValueName: ".th"; ValueData: ""; Flags: uninsdeletekey
   Root: HKA; Subkey: "Software\Classes\.th2"; ValueType: string; ValueName: ""; ValueData: "Mapiah.th2"; Flags: uninsdeletevalue
   Root: HKA; Subkey: "Software\Classes\.th2\OpenWithProgids"; ValueType: string; ValueName: "Mapiah.th2"; ValueData: ""; Flags: uninsdeletevalue
   Root: HKA; Subkey: "Software\Classes\Mapiah.th2"; ValueType: string; ValueName: ""; ValueData: "Therion scrap file"; Flags: uninsdeletekey
   Root: HKA; Subkey: "Software\Classes\Mapiah.th2\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\mapiah.exe,0"
   Root: HKA; Subkey: "Software\Classes\Mapiah.th2\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\mapiah.exe"" ""%1"""
   Root: HKA; Subkey: "Software\Classes\Applications\mapiah.exe\SupportedTypes"; ValueType: string; ValueName: ".th2"; ValueData: ""; Flags: uninsdeletekey
   Root: HKA; Subkey: "Software\Classes\.thconfig"; ValueType: string; ValueName: ""; ValueData: "Mapiah.thconfig"; Flags: uninsdeletevalue
   Root: HKA; Subkey: "Software\Classes\.thconfig\OpenWithProgids"; ValueType: string; ValueName: "Mapiah.thconfig"; ValueData: ""; Flags: uninsdeletevalue
   Root: HKA; Subkey: "Software\Classes\Mapiah.thconfig"; ValueType: string; ValueName: ""; ValueData: "Therion configuration file"; Flags: uninsdeletekey
   Root: HKA; Subkey: "Software\Classes\Mapiah.thconfig\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\mapiah.exe,0"
   Root: HKA; Subkey: "Software\Classes\Mapiah.thconfig\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\mapiah.exe"" ""%1"""
   Root: HKA; Subkey: "Software\Classes\Applications\mapiah.exe\SupportedTypes"; ValueType: string; ValueName: ".thconfig"; ValueData: ""; Flags: uninsdeletekey

   #endif

   [Icons]
   Name: "{group}\{#AppTitle}"; Filename: "{app}\mapiah.exe"
   Name: "{group}\Uninstall {#AppTitle}"; Filename: "{uninstallexe}"

   [Run]
   Filename: "{app}\mapiah.exe"; Description: "Launch {#AppTitle}"; Flags: nowait postinstall skipifsilent

   ; The installers up to 1.7.0 ran in 32-bit mode, and Setup looks for an earlier
   ; installation only among those of its own mode. Without this code, an update from
   ; one of them would leave two copies of Mapiah.
   [Code]
   const
     UninstallKey32 = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{#AppTitle}_is1';

   function InstallationFolder32: String;
   begin
     if not RegQueryStringValue(HKLM32, UninstallKey32, 'Inno Setup: App Path', Result) then
       Result := '';
   end;

   { A folder the user chose for the 32-bit installation is kept. }
   function DefaultFolder(Param: String): String;
   var
     OldFolder: String;
   begin
     OldFolder := InstallationFolder32;

     if (OldFolder = '') or
        (Pos(Lowercase(AddBackslash(ExpandConstant('{commonpf32}'))), Lowercase(OldFolder)) = 1) then
       Result := ExpandConstant('{commonpf64}\{#AppTitle}')
     else
       Result := OldFolder;
   end;

   { Setup asks to close the Mapiah of the 32-bit installation too. }
   procedure RegisterExtraCloseApplicationsResources;
   var
     OldFolder: String;
   begin
     OldFolder := InstallationFolder32;

     if OldFolder <> '' then
       RegisterExtraCloseApplicationsResource(False, AddBackslash(OldFolder) + 'mapiah.exe');
   end;

   { The settings and the backups are in the user's folders, which the uninstaller
     doesn't touch. }
   procedure RemoveInstallation32;
   var
     Uninstaller: String;
     ExitCode: Integer;
   begin
     if not RegQueryStringValue(HKLM32, UninstallKey32, 'UninstallString', Uninstaller) then
       Exit;

     Uninstaller := RemoveQuotes(Uninstaller);
     Log('Removing the 32-bit installation: ' + Uninstaller);

     if not Exec(Uninstaller, '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART', '', SW_HIDE,
                 ewWaitUntilTerminated, ExitCode) then
       Log('Its uninstaller did not start: ' + SysErrorMessage(ExitCode))
     else
       Log('Its uninstaller ended with the code ' + IntToStr(ExitCode));

     if RegKeyExists(HKLM32, UninstallKey32) then
       SuppressibleMsgBox('The older version of {#AppTitle} could not be removed. After the ' +
         'installation, remove it in the Windows settings, in the list of installed apps.',
         mbError, MB_OK, IDOK);
   end;

   #ifdef Arm64
   { Mapiah needs the Visual C++ runtime, which isn't part of Windows. The GPL
     doesn't allow Mapiah to bring its DLLs
     (https://www.gnu.org/licenses/gpl-faq.html#WindowsRuntimeAndGPL), so Setup
     gets Microsoft's installer of it from Microsoft, only when it is missing or
     older than the tools that built Mapiah. Uninstalling Mapiah leaves it, as
     other programs may use it. }
   const
     RuntimeKey = 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\arm64';
     RuntimeURL = 'https://aka.ms/vc14/vc_redist.arm64.exe';
     RuntimeFile = 'vc_redist.arm64.exe';
     RuntimeNewerInstalled = 1638;
     RuntimeNeedsRestart = 3010;

   var
     RuntimePage: TDownloadWizardPage;

   function IsRuntimeInstalled: Boolean;
   var
     Installed, Major, Minor: Cardinal;
   begin
     Result :=
       RegQueryDWordValue(HKLM64, RuntimeKey, 'Installed', Installed) and (Installed = 1) and
       RegQueryDWordValue(HKLM64, RuntimeKey, 'Major', Major) and (Major = 14) and
       RegQueryDWordValue(HKLM64, RuntimeKey, 'Minor', Minor) and (Minor >= {#RuntimeMinor});
   end;

   procedure InitializeWizard;
   begin
     RuntimePage := CreateDownloadPage('Microsoft Visual C++ runtime',
       'Downloading from Microsoft the runtime that {#AppTitle} needs.', nil);
   end;

   function InstallRuntime(var NeedsRestart: Boolean): Boolean;
   var
     ExitCode: Integer;
   begin
     Result := False;
     RuntimePage.Clear;
     RuntimePage.Add(RuntimeURL, RuntimeFile, '');
     RuntimePage.Show;

     try
       try
         RuntimePage.Download;
       except
         Log('The Visual C++ runtime was not downloaded: ' + GetExceptionMessage);
         Exit;
       end;
     finally
       RuntimePage.Hide;
     end;

     if not Exec(ExpandConstant('{tmp}\') + RuntimeFile, '/install /quiet /norestart', '',
                 SW_HIDE, ewWaitUntilTerminated, ExitCode) then
     begin
       Log('The installer of the Visual C++ runtime did not start: ' + SysErrorMessage(ExitCode));
       Exit;
     end;

     Log('The installer of the Visual C++ runtime ended with the code ' + IntToStr(ExitCode));

     if ExitCode = RuntimeNeedsRestart then
       NeedsRestart := True;

     Result := (ExitCode = 0) or (ExitCode = RuntimeNewerInstalled) or
               (ExitCode = RuntimeNeedsRestart);
   end;

   { Without the runtime, as on a computer without internet, Mapiah is installed
     anyway: the user can install the runtime later. }
   function PrepareToInstall(var NeedsRestart: Boolean): String;
   begin
     Result := '';

     if IsRuntimeInstalled then
       Log('The Visual C++ runtime is already installed')
     else if not InstallRuntime(NeedsRestart) then
       SuppressibleMsgBox('The Microsoft Visual C++ runtime could not be installed, and ' +
         '{#AppTitle} does not start without it. After this installation, download it from ' +
         RuntimeURL + ' and install it.', mbError, MB_OK, IDOK);
   end;
   #endif
