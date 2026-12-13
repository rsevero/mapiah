   #define AppVersion GetStringFileInfo("C:\mapiah\build\windows\x64\runner\Release\mapiah.exe", "ProductVersion")
   
   [Setup]
   AppName=Mapiah
   AppVersion={#AppVersion}
   AppPublisher=Mapiah developers
   AppPublisherURL=https://mapiah.org
   DefaultDirName={commonpf}\Mapiah
   DefaultGroupName=Mapiah
   OutputDir=C:\mapiah\build\windows-installer
   OutputBaseFilename=Mapiah-v{#AppVersion}-windows-x64
   Compression=lzma
   SolidCompression=yes
   ; Relative to this file's folder: packaging\windows\ here, build\windows-installer\
   ; in the windows.yml workflow, both two levels below the repository root.
   SetupIconFile=..\..\windows\runner\resources\app_icon.ico
   ; Refreshes Explorer after [Registry] changes the file associations.
   ChangesAssociations=yes

   [Files]
   Source: "C:\mapiah\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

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

   [Icons]
   Name: "{group}\Mapiah"; Filename: "{app}\mapiah.exe"
   Name: "{group}\Uninstall Mapiah"; Filename: "{uninstallexe}"

   [Run]
   Filename: "{app}\mapiah.exe"; Description: "Launch Mapiah"; Flags: nowait postinstall skipifsilent
