"
I am the extract of MITRE ATT&CK Enterprise given with the application (J76): the numbers, names and tactics of its techniques, without their descriptions. Written by outils/extraire-attack.py: do not change me by hand. EbiosRMAttack reads me.

© 2026 The MITRE Corporation. This work is reproduced and distributed with the permission of The MITRE Corporation.
"
Class {
	#name : 'EbiosRMAttackDonnees',
	#superclass : 'Object',
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'data' }
EbiosRMAttackDonnees class >> mention [

	^ '© 2026 The MITRE Corporation. This work is reproduced and distributed with the permission of The MITRE Corporation.'
]

{ #category : 'data' }
EbiosRMAttackDonnees class >> tactiques [
	"In the order of the matrix."

	^ #( 'Reconnaissance' 'Resource Development' 'Initial Access' 'Execution' 'Persistence' 'Privilege Escalation' 'Stealth' 'Defense Impairment' 'Credential Access' 'Discovery' 'Lateral Movement' 'Collection' 'Command and Control' 'Exfiltration' 'Impact' )
]

{ #category : 'data' }
EbiosRMAttackDonnees class >> techniques [
	"One on a line: number, name, ranks of its tactics."

	^ 'T1001|Data Obfuscation|13
T1001.001|Data Obfuscation: Junk Data|13
T1001.002|Data Obfuscation: Steganography|13
T1001.003|Data Obfuscation: Protocol or Service Impersonation|13
T1003|OS Credential Dumping|9
T1003.001|OS Credential Dumping: LSASS Memory|9
T1003.002|OS Credential Dumping: Security Account Manager|9
T1003.003|OS Credential Dumping: NTDS|9
T1003.004|OS Credential Dumping: LSA Secrets|9
T1003.005|OS Credential Dumping: Cached Domain Credentials|9
T1003.006|OS Credential Dumping: DCSync|9
T1003.007|OS Credential Dumping: Proc Filesystem|9
T1003.008|OS Credential Dumping: /etc/passwd and /etc/shadow|9
T1005|Data from Local System|12
T1006|Direct Volume Access|7
T1007|System Service Discovery|10
T1008|Fallback Channels|13
T1010|Application Window Discovery|10
T1011|Exfiltration Over Other Network Medium|14
T1011.001|Exfiltration Over Other Network Medium: Exfiltration Over Bluetooth|14
T1012|Query Registry|10
T1014|Rootkit|7
T1016|System Network Configuration Discovery|10
T1016.001|System Network Configuration Discovery: Internet Connection Discovery|10
T1016.002|System Network Configuration Discovery: Wi-Fi Discovery|10
T1018|Remote System Discovery|10
T1020|Automated Exfiltration|14
T1020.001|Automated Exfiltration: Traffic Duplication|14
T1021|Remote Services|11
T1021.001|Remote Services: Remote Desktop Protocol|11
T1021.002|Remote Services: SMB/Windows Admin Shares|11
T1021.003|Remote Services: Distributed Component Object Model|11
T1021.004|Remote Services: SSH|11
T1021.005|Remote Services: VNC|11
T1021.006|Remote Services: Windows Remote Management|11
T1021.007|Remote Services: Cloud Services|11
T1021.008|Remote Services: Direct Cloud VM Connections|11
T1025|Data from Removable Media|12
T1027|Obfuscated Files or Information|7
T1027.001|Obfuscated Files or Information: Binary Padding|7
T1027.002|Obfuscated Files or Information: Software Packing|7
T1027.003|Obfuscated Files or Information: Steganography|7
T1027.004|Obfuscated Files or Information: Compile After Delivery|7
T1027.005|Obfuscated Files or Information: Indicator Removal from Tools|7
T1027.006|Obfuscated Files or Information: HTML Smuggling|7
T1027.007|Obfuscated Files or Information: Dynamic API Resolution|7
T1027.008|Obfuscated Files or Information: Stripped Payloads|7
T1027.009|Obfuscated Files or Information: Embedded Payloads|7
T1027.010|Obfuscated Files or Information: Command Obfuscation|7
T1027.011|Obfuscated Files or Information: Fileless Storage|7
T1027.012|Obfuscated Files or Information: LNK Icon Smuggling|7
T1027.013|Obfuscated Files or Information: Encrypted/Encoded File|7
T1027.014|Obfuscated Files or Information: Polymorphic Code|7
T1027.015|Obfuscated Files or Information: Compression|7
T1027.016|Obfuscated Files or Information: Junk Code Insertion|7
T1027.017|Obfuscated Files or Information: SVG Smuggling|7
T1027.018|Obfuscated Files or Information: Invisible Unicode|7
T1029|Scheduled Transfer|14
T1030|Data Transfer Size Limits|14
T1033|System Owner/User Discovery|10
T1036|Masquerading|7
T1036.001|Masquerading: Invalid Code Signature|7
T1036.002|Masquerading: Right-to-Left Override|7
T1036.003|Masquerading: Rename Legitimate Utilities|7
T1036.004|Masquerading: Masquerade Task or Service|7
T1036.005|Masquerading: Match Legitimate Resource Name or Location|7
T1036.006|Masquerading: Space after Filename|7
T1036.007|Masquerading: Double File Extension|7
T1036.008|Masquerading: Masquerade File Type|7
T1036.009|Masquerading: Break Process Trees|7
T1036.010|Masquerading: Masquerade Account Name|7
T1036.011|Masquerading: Overwrite Process Arguments|7
T1036.012|Masquerading: Browser Fingerprint|7
T1037|Boot or Logon Initialization Scripts|5,6
T1037.001|Boot or Logon Initialization Scripts: Logon Script (Windows)|5,6
T1037.002|Boot or Logon Initialization Scripts: Login Hook|5,6
T1037.003|Boot or Logon Initialization Scripts: Network Logon Script|5,6
T1037.004|Boot or Logon Initialization Scripts: RC Scripts|5,6
T1037.005|Boot or Logon Initialization Scripts: Startup Items|5,6
T1039|Data from Network Shared Drive|12
T1040|Network Sniffing|9,10
T1041|Exfiltration Over C2 Channel|14
T1046|Network Service Discovery|10
T1047|Windows Management Instrumentation|4
T1048|Exfiltration Over Alternative Protocol|14
T1048.001|Exfiltration Over Alternative Protocol: Exfiltration Over Symmetric Encrypted Non-C2 Protocol|14
T1048.002|Exfiltration Over Alternative Protocol: Exfiltration Over Asymmetric Encrypted Non-C2 Protocol|14
T1048.003|Exfiltration Over Alternative Protocol: Exfiltration Over Unencrypted Non-C2 Protocol|14
T1049|System Network Connections Discovery|10
T1052|Exfiltration Over Physical Medium|14
T1052.001|Exfiltration Over Physical Medium: Exfiltration over USB|14
T1053|Scheduled Task/Job|4,5,6
T1053.002|Scheduled Task/Job: At|4,5,6
T1053.003|Scheduled Task/Job: Cron|4,5,6
T1053.005|Scheduled Task/Job: Scheduled Task|4,5,6
T1053.006|Scheduled Task/Job: Systemd Timers|4,5,6
T1053.007|Scheduled Task/Job: Container Orchestration Job|4,5,6
T1055|Process Injection|6,7
T1055.001|Process Injection: Dynamic-link Library Injection|6,7
T1055.002|Process Injection: Portable Executable Injection|6,7
T1055.003|Process Injection: Thread Execution Hijacking|6,7
T1055.004|Process Injection: Asynchronous Procedure Call|6,7
T1055.005|Process Injection: Thread Local Storage|6,7
T1055.008|Process Injection: Ptrace System Calls|6,7
T1055.009|Process Injection: Proc Memory|6,7
T1055.011|Process Injection: Extra Window Memory Injection|6,7
T1055.012|Process Injection: Process Hollowing|6,7
T1055.013|Process Injection: Process Doppelgänging|6,7
T1055.014|Process Injection: VDSO Hijacking|6,7
T1055.015|Process Injection: ListPlanting|6,7
T1056|Input Capture|9,12
T1056.001|Input Capture: Keylogging|9,12
T1056.002|Input Capture: GUI Input Capture|9,12
T1056.003|Input Capture: Web Portal Capture|9,12
T1056.004|Input Capture: Credential API Hooking|9,12
T1057|Process Discovery|10
T1059|Command and Scripting Interpreter|4
T1059.001|Command and Scripting Interpreter: PowerShell|4
T1059.002|Command and Scripting Interpreter: AppleScript|4
T1059.003|Command and Scripting Interpreter: Windows Command Shell|4
T1059.004|Command and Scripting Interpreter: Unix Shell|4
T1059.005|Command and Scripting Interpreter: Visual Basic|4
T1059.006|Command and Scripting Interpreter: Python|4
T1059.007|Command and Scripting Interpreter: JavaScript|4
T1059.008|Command and Scripting Interpreter: Network Device CLI|4
T1059.009|Command and Scripting Interpreter: Cloud API|4
T1059.010|Command and Scripting Interpreter: AutoHotKey & AutoIT|4
T1059.011|Command and Scripting Interpreter: Lua|4
T1059.012|Command and Scripting Interpreter: Hypervisor CLI|4
T1059.013|Command and Scripting Interpreter: Container CLI/API|4
T1068|Exploitation for Privilege Escalation|6
T1069|Permission Groups Discovery|10
T1069.001|Permission Groups Discovery: Local Groups|10
T1069.002|Permission Groups Discovery: Domain Groups|10
T1069.003|Permission Groups Discovery: Cloud Groups|10
T1070|Indicator Removal|7
T1070.003|Indicator Removal: Clear Command History|7
T1070.004|Indicator Removal: File Deletion|7
T1070.005|Indicator Removal: Network Share Connection Removal|7
T1070.006|Indicator Removal: Timestomp|7
T1070.007|Indicator Removal: Clear Network Connection History and Configurations|7
T1070.008|Indicator Removal: Clear Mailbox Data|7
T1070.009|Indicator Removal: Clear Persistence|7
T1070.010|Indicator Removal: Relocate Malware|7
T1071|Application Layer Protocol|13
T1071.001|Application Layer Protocol: Web Protocols|13
T1071.002|Application Layer Protocol: File Transfer Protocols|13
T1071.003|Application Layer Protocol: Mail Protocols|13
T1071.004|Application Layer Protocol: DNS|13
T1071.005|Application Layer Protocol: Publish/Subscribe Protocols|13
T1072|Software Deployment Tools|4,11
T1074|Data Staged|12
T1074.001|Data Staged: Local Data Staging|12
T1074.002|Data Staged: Remote Data Staging|12
T1078|Valid Accounts|3,5,6,7
T1078.001|Valid Accounts: Default Accounts|3,5,6,7
T1078.002|Valid Accounts: Domain Accounts|3,5,6,7
T1078.003|Valid Accounts: Local Accounts|3,5,6,7
T1078.004|Valid Accounts: Cloud Accounts|3,5,6,7
T1080|Taint Shared Content|11
T1082|System Information Discovery|10
T1083|File and Directory Discovery|10
T1087|Account Discovery|10
T1087.001|Account Discovery: Local Account|10
T1087.002|Account Discovery: Domain Account|10
T1087.003|Account Discovery: Email Account|10
T1087.004|Account Discovery: Cloud Account|10
T1090|Proxy|13
T1090.001|Proxy: Internal Proxy|13
T1090.002|Proxy: External Proxy|13
T1090.003|Proxy: Multi-hop Proxy|13
T1090.004|Proxy: Domain Fronting|13
T1091|Replication Through Removable Media|3,11
T1092|Communication Through Removable Media|13
T1095|Non-Application Layer Protocol|13
T1098|Account Manipulation|5,6
T1098.001|Account Manipulation: Additional Cloud Credentials|5,6
T1098.002|Account Manipulation: Additional Email Delegate Permissions|5,6
T1098.003|Account Manipulation: Additional Cloud Roles|5,6
T1098.004|Account Manipulation: SSH Authorized Keys|5,6
T1098.005|Account Manipulation: Device Registration|5,6
T1098.006|Account Manipulation: Additional Container Cluster Roles|5,6
T1098.007|Account Manipulation: Additional Local or Domain Groups|5,6
T1102|Web Service|13
T1102.001|Web Service: Dead Drop Resolver|13
T1102.002|Web Service: Bidirectional Communication|13
T1102.003|Web Service: One-Way Communication|13
T1104|Multi-Stage Channels|13
T1105|Ingress Tool Transfer|13
T1106|Native API|4
T1110|Brute Force|9
T1110.001|Brute Force: Password Guessing|9
T1110.002|Brute Force: Password Cracking|9
T1110.003|Brute Force: Password Spraying|9
T1110.004|Brute Force: Credential Stuffing|9
T1111|Multi-Factor Authentication Interception|9
T1112|Modify Registry|5,8
T1113|Screen Capture|12
T1114|Email Collection|12
T1114.001|Email Collection: Local Email Collection|12
T1114.002|Email Collection: Remote Email Collection|12
T1114.003|Email Collection: Email Forwarding Rule|12
T1115|Clipboard Data|12
T1119|Automated Collection|12
T1120|Peripheral Device Discovery|10
T1123|Audio Capture|12
T1124|System Time Discovery|10
T1125|Video Capture|12
T1127|Trusted Developer Utilities Proxy Execution|4,7
T1127.001|Trusted Developer Utilities Proxy Execution: MSBuild|4,7
T1127.002|Trusted Developer Utilities Proxy Execution: ClickOnce|4,7
T1127.003|Trusted Developer Utilities Proxy Execution: JamPlus|4,7
T1129|Shared Modules|4
T1132|Data Encoding|13
T1132.001|Data Encoding: Standard Encoding|13
T1132.002|Data Encoding: Non-Standard Encoding|13
T1133|External Remote Services|3,5
T1134|Access Token Manipulation|6,7
T1134.001|Access Token Manipulation: Token Impersonation/Theft|6,7
T1134.002|Access Token Manipulation: Create Process with Token|6,7
T1134.003|Access Token Manipulation: Make and Impersonate Token|6,7
T1134.004|Access Token Manipulation: Parent PID Spoofing|6,7
T1134.005|Access Token Manipulation: SID-History Injection|6,7
T1135|Network Share Discovery|10
T1136|Create Account|5
T1136.001|Create Account: Local Account|5
T1136.002|Create Account: Domain Account|5
T1136.003|Create Account: Cloud Account|5
T1137|Office Application Startup|5
T1137.001|Office Application Startup: Office Template Macros|5
T1137.002|Office Application Startup: Office Test|5
T1137.003|Office Application Startup: Outlook Forms|5
T1137.004|Office Application Startup: Outlook Home Page|5
T1137.005|Office Application Startup: Outlook Rules|5
T1137.006|Office Application Startup: Add-ins|5
T1140|Deobfuscate/Decode Files or Information|7
T1176|Software Extensions|5
T1176.001|Software Extensions: Browser Extensions|5
T1176.002|Software Extensions: IDE Extensions|5
T1185|Browser Session Hijacking|12
T1187|Forced Authentication|9
T1189|Drive-by Compromise|3
T1190|Exploit Public-Facing Application|3
T1195|Supply Chain Compromise|3
T1195.001|Supply Chain Compromise: Compromise Software Dependencies and Development Tools|3
T1195.002|Supply Chain Compromise: Compromise Software Supply Chain|3
T1195.003|Supply Chain Compromise: Compromise Hardware Supply Chain|3
T1197|BITS Jobs|4,5,7
T1199|Trusted Relationship|3
T1200|Hardware Additions|3
T1201|Password Policy Discovery|10
T1202|Indirect Command Execution|7
T1203|Exploitation for Client Execution|4
T1204|User Execution|4
T1204.001|User Execution: Malicious Link|4
T1204.002|User Execution: Malicious File|4
T1204.003|User Execution: Malicious Image|4
T1204.004|User Execution: Malicious Copy and Paste|4
T1204.005|User Execution: Malicious Library|4
T1205|Traffic Signaling|5,7,13
T1205.001|Traffic Signaling: Port Knocking|5,7,13
T1205.002|Traffic Signaling: Socket Filters|5,7,13
T1207|Rogue Domain Controller|8
T1210|Exploitation of Remote Services|11
T1211|Exploitation for Stealth|7
T1212|Exploitation for Credential Access|9
T1213|Data from Information Repositories|12
T1213.001|Data from Information Repositories: Confluence|12
T1213.002|Data from Information Repositories: Sharepoint|12
T1213.003|Data from Information Repositories: Code Repositories|12
T1213.004|Data from Information Repositories: Customer Relationship Management Software|12
T1213.005|Data from Information Repositories: Messaging Applications|12
T1213.006|Data from Information Repositories: Databases|12
T1216|System Script Proxy Execution|7
T1216.001|System Script Proxy Execution: PubPrn|7
T1216.002|System Script Proxy Execution: SyncAppvPublishingServer|7
T1217|Browser Information Discovery|10
T1218|System Binary Proxy Execution|7
T1218.001|System Binary Proxy Execution: Compiled HTML File|7
T1218.002|System Binary Proxy Execution: Control Panel|7
T1218.003|System Binary Proxy Execution: CMSTP|7
T1218.004|System Binary Proxy Execution: InstallUtil|7
T1218.005|System Binary Proxy Execution: Mshta|7
T1218.007|System Binary Proxy Execution: Msiexec|7
T1218.008|System Binary Proxy Execution: Odbcconf|7
T1218.009|System Binary Proxy Execution: Regsvcs/Regasm|7
T1218.010|System Binary Proxy Execution: Regsvr32|7
T1218.011|System Binary Proxy Execution: Rundll32|7
T1218.012|System Binary Proxy Execution: Verclsid|7
T1218.013|System Binary Proxy Execution: Mavinject|7
T1218.014|System Binary Proxy Execution: MMC|7
T1218.015|System Binary Proxy Execution: Electron Applications|7
T1219|Remote Access Tools|13
T1219.001|Remote Access Tools: IDE Tunneling|13
T1219.002|Remote Access Tools: Remote Desktop Software|13
T1219.003|Remote Access Tools: Remote Access Hardware|13
T1220|XSL Script Processing|7
T1221|Template Injection|7
T1222|File and Directory Permissions Modification|8
T1222.001|File and Directory Permissions Modification: Windows Permissions|8
T1222.002|File and Directory Permissions Modification: Linux and Mac Permissions|8
T1480|Execution Guardrails|7
T1480.001|Execution Guardrails: Environmental Keying|7
T1480.002|Execution Guardrails: Mutual Exclusion|7
T1482|Domain Trust Discovery|10
T1484|Domain or Tenant Policy Modification|6,8
T1484.001|Domain or Tenant Policy Modification: Group Policy Modification|6,8
T1484.002|Domain or Tenant Policy Modification: Trust Modification|6,8
T1485|Data Destruction|15
T1485.001|Data Destruction: Lifecycle-Triggered Deletion|15
T1486|Data Encrypted for Impact|15
T1489|Service Stop|15
T1490|Inhibit System Recovery|15
T1491|Defacement|15
T1491.001|Defacement: Internal Defacement|15
T1491.002|Defacement: External Defacement|15
T1495|Firmware Corruption|15
T1496|Resource Hijacking|15
T1496.001|Resource Hijacking: Compute Hijacking|15
T1496.002|Resource Hijacking: Bandwidth Hijacking|15
T1496.003|Resource Hijacking: SMS Pumping|15
T1496.004|Resource Hijacking: Cloud Service Hijacking|15
T1497|Virtualization/Sandbox Evasion|7,10
T1497.001|Virtualization/Sandbox Evasion: System Checks|7,10
T1497.002|Virtualization/Sandbox Evasion: User Activity Based Checks|7,10
T1497.003|Virtualization/Sandbox Evasion: Time Based Checks|7,10
T1498|Network Denial of Service|15
T1498.001|Network Denial of Service: Direct Network Flood|15
T1498.002|Network Denial of Service: Reflection Amplification|15
T1499|Endpoint Denial of Service|15
T1499.001|Endpoint Denial of Service: OS Exhaustion Flood|15
T1499.002|Endpoint Denial of Service: Service Exhaustion Flood|15
T1499.003|Endpoint Denial of Service: Application Exhaustion Flood|15
T1499.004|Endpoint Denial of Service: Application or System Exploitation|15
T1505|Server Software Component|5
T1505.001|Server Software Component: SQL Stored Procedures|5
T1505.002|Server Software Component: Transport Agent|5
T1505.003|Server Software Component: Web Shell|5
T1505.004|Server Software Component: IIS Components|5
T1505.005|Server Software Component: Terminal Services DLL|5
T1505.006|Server Software Component: vSphere Installation Bundles|5
T1518|Software Discovery|10
T1518.001|Software Discovery: Security Software Discovery|10
T1518.002|Software Discovery: Backup Software Discovery|10
T1525|Implant Internal Image|5
T1526|Cloud Service Discovery|10
T1528|Steal Application Access Token|9
T1529|System Shutdown/Reboot|15
T1530|Data from Cloud Storage|12
T1531|Account Access Removal|15
T1534|Internal Spearphishing|11
T1535|Unused/Unsupported Cloud Regions|7
T1537|Transfer Data to Cloud Account|14
T1538|Cloud Service Dashboard|10
T1539|Steal Web Session Cookie|9
T1542|Pre-OS Boot|5,7
T1542.001|Pre-OS Boot: System Firmware|5,7
T1542.002|Pre-OS Boot: Component Firmware|5,7
T1542.003|Pre-OS Boot: Bootkit|5,7
T1542.004|Pre-OS Boot: ROMMONkit|5,7
T1542.005|Pre-OS Boot: TFTP Boot|5,7
T1543|Create or Modify System Process|5,6
T1543.001|Create or Modify System Process: Launch Agent|5,6
T1543.002|Create or Modify System Process: Systemd Service|5,6
T1543.003|Create or Modify System Process: Windows Service|5,6
T1543.004|Create or Modify System Process: Launch Daemon|5,6
T1543.005|Create or Modify System Process: Container Service|5,6
T1546|Event Triggered Execution|5,6
T1546.001|Event Triggered Execution: Change Default File Association|5,6
T1546.002|Event Triggered Execution: Screensaver|5,6
T1546.003|Event Triggered Execution: Windows Management Instrumentation Event Subscription|5,6
T1546.004|Event Triggered Execution: Unix Shell Configuration Modification|5,6
T1546.005|Event Triggered Execution: Trap|5,6
T1546.006|Event Triggered Execution: LC_LOAD_DYLIB Addition|5,6
T1546.007|Event Triggered Execution: Netsh Helper DLL|5,6
T1546.008|Event Triggered Execution: Accessibility Features|5,6
T1546.009|Event Triggered Execution: AppCert DLLs|5,6
T1546.010|Event Triggered Execution: AppInit DLLs|5,6
T1546.011|Event Triggered Execution: Application Shimming|5,6
T1546.012|Event Triggered Execution: Image File Execution Options Injection|5,6
T1546.013|Event Triggered Execution: PowerShell Profile|5,6
T1546.014|Event Triggered Execution: Emond|5,6
T1546.015|Event Triggered Execution: Component Object Model Hijacking|5,6
T1546.016|Event Triggered Execution: Installer Packages|5,6
T1546.017|Event Triggered Execution: Udev Rules|5,6
T1546.018|Event Triggered Execution: Python Startup Hooks|5,6
T1547|Boot or Logon Autostart Execution|5,6
T1547.001|Boot or Logon Autostart Execution: Registry Run Keys / Startup Folder|5,6
T1547.002|Boot or Logon Autostart Execution: Authentication Package|5,6
T1547.003|Boot or Logon Autostart Execution: Time Providers|5,6
T1547.004|Boot or Logon Autostart Execution: Winlogon Helper DLL|5,6
T1547.005|Boot or Logon Autostart Execution: Security Support Provider|5,6
T1547.006|Boot or Logon Autostart Execution: Kernel Modules and Extensions|5,6
T1547.007|Boot or Logon Autostart Execution: Re-opened Applications|5,6
T1547.008|Boot or Logon Autostart Execution: LSASS Driver|5,6
T1547.009|Boot or Logon Autostart Execution: Shortcut Modification|5,6
T1547.010|Boot or Logon Autostart Execution: Port Monitors|5,6
T1547.012|Boot or Logon Autostart Execution: Print Processors|5,6
T1547.013|Boot or Logon Autostart Execution: XDG Autostart Entries|5,6
T1547.014|Boot or Logon Autostart Execution: Active Setup|5,6
T1547.015|Boot or Logon Autostart Execution: Login Items|5,6
T1548|Abuse Elevation Control Mechanism|6
T1548.001|Abuse Elevation Control Mechanism: Setuid and Setgid|6
T1548.002|Abuse Elevation Control Mechanism: Bypass User Account Control|6
T1548.003|Abuse Elevation Control Mechanism: Sudo and Sudo Caching|6
T1548.004|Abuse Elevation Control Mechanism: Elevated Execution with Prompt|6
T1548.005|Abuse Elevation Control Mechanism: Temporary Elevated Cloud Access|6
T1548.006|Abuse Elevation Control Mechanism: TCC Manipulation|6
T1550|Use Alternate Authentication Material|11
T1550.001|Use Alternate Authentication Material: Application Access Token|11
T1550.002|Use Alternate Authentication Material: Pass the Hash|11
T1550.003|Use Alternate Authentication Material: Pass the Ticket|11
T1550.004|Use Alternate Authentication Material: Web Session Cookie|11
T1552|Unsecured Credentials|9
T1552.001|Unsecured Credentials: Credentials In Files|9
T1552.002|Unsecured Credentials: Credentials in Registry|9
T1552.003|Unsecured Credentials: Shell History|9
T1552.004|Unsecured Credentials: Private Keys|9
T1552.005|Unsecured Credentials: Cloud Instance Metadata API|9
T1552.006|Unsecured Credentials: Group Policy Preferences|9
T1552.007|Unsecured Credentials: Container API|9
T1552.008|Unsecured Credentials: Chat Messages|9
T1553|Subvert Trust Controls|8
T1553.001|Subvert Trust Controls: Gatekeeper Bypass|8
T1553.002|Subvert Trust Controls: Code Signing|8
T1553.003|Subvert Trust Controls: SIP and Trust Provider Hijacking|8
T1553.004|Subvert Trust Controls: Install Root Certificate|8
T1553.005|Subvert Trust Controls: Mark-of-the-Web Bypass|8
T1553.006|Subvert Trust Controls: Code Signing Policy Modification|8
T1554|Compromise Host Software Binary|5
T1555|Credentials from Password Stores|9
T1555.001|Credentials from Password Stores: Keychain|9
T1555.002|Credentials from Password Stores: Securityd Memory|9
T1555.003|Credentials from Password Stores: Credentials from Web Browsers|9
T1555.004|Credentials from Password Stores: Windows Credential Manager|9
T1555.005|Credentials from Password Stores: Password Managers|9
T1555.006|Credentials from Password Stores: Cloud Secrets Management Stores|9
T1556|Modify Authentication Process|5,8,9
T1556.001|Modify Authentication Process: Domain Controller Authentication|5,8,9
T1556.002|Modify Authentication Process: Password Filter DLL|5,8,9
T1556.003|Modify Authentication Process: Pluggable Authentication Modules|5,8,9
T1556.004|Modify Authentication Process: Network Device Authentication|5,8,9
T1556.005|Modify Authentication Process: Reversible Encryption|5,8,9
T1556.006|Modify Authentication Process: Multi-Factor Authentication|5,8,9
T1556.007|Modify Authentication Process: Hybrid Identity|5,8,9
T1556.008|Modify Authentication Process: Network Provider DLL|5,8,9
T1556.009|Modify Authentication Process: Conditional Access Policies|5,8,9
T1557|Adversary-in-the-Middle|9,12
T1557.001|Adversary-in-the-Middle: Name Resolution Poisoning and SMB Relay|9,12
T1557.002|Adversary-in-the-Middle: ARP Cache Poisoning|9,12
T1557.003|Adversary-in-the-Middle: DHCP Spoofing|9,12
T1557.004|Adversary-in-the-Middle: Evil Twin|9,12
T1558|Steal or Forge Kerberos Tickets|9
T1558.001|Steal or Forge Kerberos Tickets: Golden Ticket|9
T1558.002|Steal or Forge Kerberos Tickets: Silver Ticket|9
T1558.003|Steal or Forge Kerberos Tickets: Kerberoasting|9
T1558.004|Steal or Forge Kerberos Tickets: AS-REP Roasting|9
T1558.005|Steal or Forge Kerberos Tickets: Ccache Files|9
T1559|Inter-Process Communication|4
T1559.001|Inter-Process Communication: Component Object Model|4
T1559.002|Inter-Process Communication: Dynamic Data Exchange|4
T1559.003|Inter-Process Communication: XPC Services|4
T1560|Archive Collected Data|12
T1560.001|Archive Collected Data: Archive via Utility|12
T1560.002|Archive Collected Data: Archive via Library|12
T1560.003|Archive Collected Data: Archive via Custom Method|12
T1561|Disk Wipe|15
T1561.001|Disk Wipe: Disk Content Wipe|15
T1561.002|Disk Wipe: Disk Structure Wipe|15
T1563|Remote Service Session Hijacking|11
T1563.001|Remote Service Session Hijacking: SSH Hijacking|11
T1563.002|Remote Service Session Hijacking: RDP Hijacking|11
T1564|Hide Artifacts|7
T1564.001|Hide Artifacts: Hidden Files and Directories|7
T1564.002|Hide Artifacts: Hidden Users|7
T1564.003|Hide Artifacts: Hidden Window|7
T1564.004|Hide Artifacts: NTFS File Attributes|7
T1564.005|Hide Artifacts: Hidden File System|7
T1564.006|Hide Artifacts: Run Virtual Instance|7
T1564.007|Hide Artifacts: VBA Stomping|7
T1564.008|Hide Artifacts: Email Hiding Rules|7
T1564.009|Hide Artifacts: Resource Forking|7
T1564.010|Hide Artifacts: Process Argument Spoofing|7
T1564.011|Hide Artifacts: Ignore Process Interrupts|7
T1564.012|Hide Artifacts: File/Path Exclusions|7
T1564.013|Hide Artifacts: Bind Mounts|7
T1564.014|Hide Artifacts: Extended Attributes|7
T1565|Data Manipulation|15
T1565.001|Data Manipulation: Stored Data Manipulation|15
T1565.002|Data Manipulation: Transmitted Data Manipulation|15
T1565.003|Data Manipulation: Runtime Data Manipulation|15
T1566|Phishing|3
T1566.001|Phishing: Spearphishing Attachment|3
T1566.002|Phishing: Spearphishing Link|3
T1566.003|Phishing: Spearphishing via Service|3
T1566.004|Phishing: Spearphishing Voice|3
T1567|Exfiltration Over Web Service|14
T1567.001|Exfiltration Over Web Service: Exfiltration to Code Repository|14
T1567.002|Exfiltration Over Web Service: Exfiltration to Cloud Storage|14
T1567.003|Exfiltration Over Web Service: Exfiltration to Text Storage Sites|14
T1567.004|Exfiltration Over Web Service: Exfiltration Over Webhook|14
T1568|Dynamic Resolution|13
T1568.001|Dynamic Resolution: Fast Flux DNS|13
T1568.002|Dynamic Resolution: Domain Generation Algorithms|13
T1568.003|Dynamic Resolution: DNS Calculation|13
T1569|System Services|4
T1569.001|System Services: Launchctl|4
T1569.002|System Services: Service Execution|4
T1569.003|System Services: Systemctl|4
T1570|Lateral Tool Transfer|11
T1571|Non-Standard Port|13
T1572|Protocol Tunneling|13
T1573|Encrypted Channel|13
T1573.001|Encrypted Channel: Symmetric Cryptography|13
T1573.002|Encrypted Channel: Asymmetric Cryptography|13
T1574|Hijack Execution Flow|4,7
T1574.001|Hijack Execution Flow: DLL|4,7
T1574.004|Hijack Execution Flow: Dylib Hijacking|4,7
T1574.005|Hijack Execution Flow: Executable Installer File Permissions Weakness|4,7
T1574.006|Hijack Execution Flow: Dynamic Linker Hijacking|4,7
T1574.007|Hijack Execution Flow: Path Interception by PATH Environment Variable|4,7
T1574.008|Hijack Execution Flow: Path Interception by Search Order Hijacking|4,7
T1574.009|Hijack Execution Flow: Path Interception by Unquoted Path|4,7
T1574.010|Hijack Execution Flow: Services File Permissions Weakness|4,7
T1574.011|Hijack Execution Flow: Services Registry Permissions Weakness|4,7
T1574.012|Hijack Execution Flow: COR_PROFILER|4,7
T1574.013|Hijack Execution Flow: KernelCallbackTable|4,7
T1574.014|Hijack Execution Flow: AppDomainManager|4,7
T1578|Modify Cloud Compute Infrastructure|8
T1578.001|Modify Cloud Compute Infrastructure: Create Snapshot|8
T1578.002|Modify Cloud Compute Infrastructure: Create Cloud Instance|8
T1578.003|Modify Cloud Compute Infrastructure: Delete Cloud Instance|8
T1578.004|Modify Cloud Compute Infrastructure: Revert Cloud Instance|8
T1578.005|Modify Cloud Compute Infrastructure: Modify Cloud Compute Configurations|8
T1580|Cloud Infrastructure Discovery|10
T1583|Acquire Infrastructure|2
T1583.001|Acquire Infrastructure: Domains|2
T1583.002|Acquire Infrastructure: DNS Server|2
T1583.003|Acquire Infrastructure: Virtual Private Server|2
T1583.004|Acquire Infrastructure: Server|2
T1583.005|Acquire Infrastructure: Botnet|2
T1583.006|Acquire Infrastructure: Web Services|2
T1583.007|Acquire Infrastructure: Serverless|2
T1583.008|Acquire Infrastructure: Malvertising|2
T1584|Compromise Infrastructure|2
T1584.001|Compromise Infrastructure: Domains|2
T1584.002|Compromise Infrastructure: DNS Server|2
T1584.003|Compromise Infrastructure: Virtual Private Server|2
T1584.004|Compromise Infrastructure: Server|2
T1584.005|Compromise Infrastructure: Botnet|2
T1584.006|Compromise Infrastructure: Web Services|2
T1584.007|Compromise Infrastructure: Serverless|2
T1584.008|Compromise Infrastructure: Network Devices|2
T1585|Establish Accounts|2
T1585.001|Establish Accounts: Social Media Accounts|2
T1585.002|Establish Accounts: Email Accounts|2
T1585.003|Establish Accounts: Cloud Accounts|2
T1586|Compromise Accounts|2
T1586.001|Compromise Accounts: Social Media Accounts|2
T1586.002|Compromise Accounts: Email Accounts|2
T1586.003|Compromise Accounts: Cloud Accounts|2
T1587|Develop Capabilities|2
T1587.001|Develop Capabilities: Malware|2
T1587.002|Develop Capabilities: Code Signing Certificates|2
T1587.003|Develop Capabilities: Digital Certificates|2
T1587.004|Develop Capabilities: Exploits|2
T1588|Obtain Capabilities|2
T1588.001|Obtain Capabilities: Malware|2
T1588.002|Obtain Capabilities: Tool|2
T1588.003|Obtain Capabilities: Code Signing Certificates|2
T1588.004|Obtain Capabilities: Digital Certificates|2
T1588.005|Obtain Capabilities: Exploits|2
T1588.006|Obtain Capabilities: Vulnerabilities|2
T1588.007|Obtain Capabilities: Artificial Intelligence|2
T1589|Gather Victim Identity Information|1
T1589.001|Gather Victim Identity Information: Credentials|1
T1589.002|Gather Victim Identity Information: Email Addresses|1
T1589.003|Gather Victim Identity Information: Employee Names|1
T1590|Gather Victim Network Information|1
T1590.001|Gather Victim Network Information: Domain Properties|1
T1590.002|Gather Victim Network Information: DNS|1
T1590.003|Gather Victim Network Information: Network Trust Dependencies|1
T1590.004|Gather Victim Network Information: Network Topology|1
T1590.005|Gather Victim Network Information: IP Addresses|1
T1590.006|Gather Victim Network Information: Network Security Appliances|1
T1591|Gather Victim Org Information|1
T1591.001|Gather Victim Org Information: Determine Physical Locations|1
T1591.002|Gather Victim Org Information: Business Relationships|1
T1591.003|Gather Victim Org Information: Identify Business Tempo|1
T1591.004|Gather Victim Org Information: Identify Roles|1
T1592|Gather Victim Host Information|1
T1592.001|Gather Victim Host Information: Hardware|1
T1592.002|Gather Victim Host Information: Software|1
T1592.003|Gather Victim Host Information: Firmware|1
T1592.004|Gather Victim Host Information: Client Configurations|1
T1593|Search Open Websites/Domains|1
T1593.001|Search Open Websites/Domains: Social Media|1
T1593.002|Search Open Websites/Domains: Search Engines|1
T1593.003|Search Open Websites/Domains: Code Repositories|1
T1594|Search Victim-Owned Websites|1
T1595|Active Scanning|1
T1595.001|Active Scanning: Scanning IP Blocks|1
T1595.002|Active Scanning: Vulnerability Scanning|1
T1595.003|Active Scanning: Wordlist Scanning|1
T1596|Search Open Technical Databases|1
T1596.001|Search Open Technical Databases: DNS/Passive DNS|1
T1596.002|Search Open Technical Databases: WHOIS|1
T1596.003|Search Open Technical Databases: Digital Certificates|1
T1596.004|Search Open Technical Databases: CDNs|1
T1596.005|Search Open Technical Databases: Scan Databases|1
T1597|Search Closed Sources|1
T1597.001|Search Closed Sources: Threat Intel Vendors|1
T1597.002|Search Closed Sources: Purchase Technical Data|1
T1598|Phishing for Information|1
T1598.001|Phishing for Information: Spearphishing Service|1
T1598.002|Phishing for Information: Spearphishing Attachment|1
T1598.003|Phishing for Information: Spearphishing Link|1
T1598.004|Phishing for Information: Spearphishing Voice|1
T1599|Network Boundary Bridging|8
T1599.001|Network Boundary Bridging: Network Address Translation Traversal|8
T1600|Weaken Encryption|8
T1600.001|Weaken Encryption: Reduce Key Space|8
T1600.002|Weaken Encryption: Disable Crypto Hardware|8
T1601|Modify System Image|8
T1601.001|Modify System Image: Patch System Image|8
T1601.002|Modify System Image: Downgrade System Image|8
T1602|Data from Configuration Repository|12
T1602.001|Data from Configuration Repository: SNMP (MIB Dump)|12
T1602.002|Data from Configuration Repository: Network Device Configuration Dump|12
T1606|Forge Web Credentials|9
T1606.001|Forge Web Credentials: Web Cookies|9
T1606.002|Forge Web Credentials: SAML Tokens|9
T1608|Stage Capabilities|2
T1608.001|Stage Capabilities: Upload Malware|2
T1608.002|Stage Capabilities: Upload Tool|2
T1608.003|Stage Capabilities: Install Digital Certificate|2
T1608.004|Stage Capabilities: Drive-by Target|2
T1608.005|Stage Capabilities: Link Target|2
T1608.006|Stage Capabilities: SEO Poisoning|2
T1608.007|Stage Capabilities: AI Result Poisoning|2
T1609|Container Administration Command|4
T1610|Deploy Container|4
T1611|Escape to Host|6
T1612|Build Image on Host|7
T1613|Container and Resource Discovery|10
T1614|System Location Discovery|10
T1614.001|System Location Discovery: System Language Discovery|10
T1615|Group Policy Discovery|10
T1619|Cloud Storage Object Discovery|10
T1620|Reflective Code Loading|7
T1621|Multi-Factor Authentication Request Generation|9
T1622|Debugger Evasion|7,10
T1647|Plist File Modification|8
T1648|Serverless Execution|4
T1649|Steal or Forge Authentication Certificates|9
T1650|Acquire Access|2
T1651|Cloud Administration Command|4
T1652|Device Driver Discovery|10
T1653|Power Settings|5
T1654|Log Enumeration|10
T1657|Financial Theft|15
T1659|Content Injection|3,13
T1665|Hide Infrastructure|13
T1666|Modify Cloud Resource Hierarchy|8
T1667|Email Bombing|15
T1668|Exclusive Control|5
T1669|Wi-Fi Networks|3
T1671|Cloud Application Integration|5
T1673|Virtual Machine Discovery|10
T1674|Input Injection|4
T1675|ESXi Administration Command|4
T1677|Poisoned Pipeline Execution|4
T1678|Delay Execution|7
T1679|Selective Exclusion|7
T1680|Local Storage Discovery|10
T1681|Search Threat Vendor Data|1
T1682|Query Public AI Services|1
T1683|Generate Content|2
T1683.001|Generate Content: Written Content|2
T1683.002|Generate Content: Audio-Visual Content|2
T1684|Social Engineering|7
T1684.001|Social Engineering: Impersonation|7
T1684.002|Social Engineering: Email Spoofing|7
T1685|Disable or Modify Tools|8
T1685.001|Disable or Modify Tools: Disable or Modify Windows Event Log|8
T1685.002|Disable or Modify Tools: Disable or Modify Cloud Log|8
T1685.003|Disable or Modify Tools: Modify or Spoof Tool UI|8
T1685.004|Disable or Modify Tools: Disable or Modify Linux Audit System Log|8
T1685.005|Disable or Modify Tools: Clear Windows Event Logs|8
T1685.006|Disable or Modify Tools: Clear Linux or Mac System Logs|8
T1685.007|Disable or Modify Tools: Impair Autonomous Defenses|8
T1686|Disable or Modify System Firewall|8
T1686.001|Disable or Modify System Firewall: Cloud Firewall|8
T1686.002|Disable or Modify System Firewall: Network Device Firewall|8
T1686.003|Disable or Modify System Firewall: Windows Host Firewall|8
T1687|Exploitation for Defense Impairment|8
T1688|Safe Mode Boot|8
T1689|Downgrade Attack|8
T1690|Prevent Command History Logging|8
T1696|Anti-Automation Evasion|7
T1696.001|Anti-Automation Evasion: Automate CAPTCHA Completion|7
T1696.002|Anti-Automation Evasion: Avoid CAPTCHA|7
T1697|Steal Application Specific Passwords|9
T1698|Indirect Prompt Injection|4
T1699|Direct Prompt Injection|4
T1700|AI-Enabled Exfiltration|14'
]

{ #category : 'data' }
EbiosRMAttackDonnees class >> version [

	^ '20.2'
]
