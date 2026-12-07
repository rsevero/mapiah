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

   [Files]
   Source: "C:\mapiah\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

   [Icons]
   Name: "{group}\Mapiah"; Filename: "{app}\mapiah.exe"
   Name: "{group}\Uninstall Mapiah"; Filename: "{uninstallexe}"

   [Run]
   Filename: "{app}\mapiah.exe"; Description: "Launch Mapiah"; Flags: nowait postinstall skipifsilent
