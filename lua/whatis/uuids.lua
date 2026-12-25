-- uuids that always mean the same, and a few words on each
local M = {}

-- all sorts
M.other = [[
258eafa5-e914-47da-95ca-c5ab0dc85b11 what both sides add to the key when a websocket starts
8be4df61-93ca-11d2-aa0d-00e098032b8c settings that belong to uefi itself
d719b2cb-3d3a-4596-a3bc-dad00e67656f what secure boot lets start and what not
77fa9abd-0359-4d32-bd60-28f4e78f784b microsoft, as the owner of a secure boot key
605dab50-e046-4300-abb6-3dd810dd8b23 shim, which starts linux with secure boot
4a67b082-0a4c-41cf-b6c7-440b29bb8c4f systemd's boot loader
8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a windows 10 and 11, in an app manifest
1f676c76-80e1-4239-95bb-83d0f6d0da78 windows 8.1, in an app manifest
4a2f28e3-53b9-4441-ba9c-d69d4a4a6e38 windows 8, in an app manifest
35138b9a-5d96-4fbd-8e2d-a2440225f93a windows 7, in an app manifest
e2011457-1546-43c5-a5fe-008deee3d3f0 windows vista, in an app manifest
00000000-0000-0000-c000-000000000046 IUnknown, which every com object has
00020400-0000-0000-c000-000000000046 IDispatch, for com objects that scripts can use
374de290-123f-4565-9164-39c4925e467b the downloads folder in windows
fdd39ad0-238f-46af-adb4-6c85480369c7 the documents folder in windows
b4bfcc3a-db2c-424c-b029-7fe99a87c641 the desktop in windows
645ff040-5081-101b-9f08-00aa002f954e the recycle bin in windows
20d04fe0-3aea-1069-a2d8-08002b30309d this pc in windows
26ee0668-a00a-44d7-9371-beb064c98683 the control panel in windows
ed7ba470-8e54-465e-825c-99712043e01c every setting of windows in one folder (god mode)
1131f6aa-9c07-11d1-f79f-00c04fc2dcd2 the right to copy active directory
1131f6ad-9c07-11d1-f79f-00c04fc2dcd2 the right to copy active directory with its passwords, a dcsync attack needs it
89e95b76-444d-4c62-991a-0facbeda640c the right to copy a part of active directory
00299570-246d-11d0-a768-00aa006e0529 the right to give a user in active directory a new password
ab721a53-1e2f-11d0-9819-00aa0040529b the right to change a password in active directory, for those who know the old one
45ec5156-db7e-47bb-b53f-dbeb2d03c40f the right to bring back deleted objects in active directory
0e10c968-78fb-11d2-90d4-00c04f79dc55 the right to get certificates from a template in active directory
68b1d179-0d15-4d4f-ab71-46152e79a7bc the right to log on to a computer from a domain that is only trusted for some
ab721a54-1e2f-11d0-9819-00aa0040529b the right to send emails as somebody else in exchange
72e39547-7b18-11d1-adef-00c04fd8d5cd the dns name of a computer in active directory
f3a64788-5306-11d1-a9c5-0000f80367c1 the service names (spn) of an account in active directory
bf9679c0-0de6-11d0-a285-00aa003049e2 the members of a group in active directory
bf9679a8-0de6-11d0-a285-00aa003049e2 the logon script of a user in active directory
3f78c3e5-f79a-46bd-a0b8-9d18116ddc79 who may act for other users on a computer in active directory
bf967a68-0de6-11d0-a285-00aa003049e2 userAccountControl, the flags of an account in active directory
bf967a0a-0de6-11d0-a285-00aa003049e2 pwdLastSet, when the password of an account in active directory was set
4c164200-20c0-11d0-a768-00aa006e0529 the settings of a user's account in active directory
19195a5b-6da0-11d0-afd3-00c04fd930c9 the domain itself in active directory
bf967aa5-0de6-11d0-a285-00aa003049e2 organizational units in active directory
f30e3bc2-9ff0-11d1-b603-0000f80367c1 group policies in active directory
7b8b558a-93a5-4af7-adca-c017e67f1057 managed service accounts for several servers in active directory
bf967aba-0de6-11d0-a285-00aa003049e2 users in active directory
bf967a86-0de6-11d0-a285-00aa003049e2 computers in active directory
bf967a9c-0de6-11d0-a285-00aa003049e2 groups in active directory
6ba7b810-9dad-11d1-80b4-00c04fd430c8 the namespace for domain names in version 3 and 5 uuids
6ba7b811-9dad-11d1-80b4-00c04fd430c8 the namespace for urls in version 3 and 5 uuids
6ba7b812-9dad-11d1-80b4-00c04fd430c8 the namespace for object ids (oid) in version 3 and 5 uuids
6ba7b814-9dad-11d1-80b4-00c04fd430c8 the namespace for x.500 names in version 3 and 5 uuids
]]

-- types of partitions on a disk (gpt)
M.partitions = [[
c12a7328-f81f-11d2-ba4b-00a0c93ec93b EFI System
024dee41-33e7-11d3-9d69-0008c781f39f MBR partition scheme
21686148-6449-6e6f-744e-656564454649 BIOS boot
9e1a2d38-c612-4316-aa26-8b49521e5a8b PowerPC PReP boot
7412f7d5-a156-4b13-81dc-867174929325 ONIE boot
d4e6e2cd-4469-46f3-b5cb-1bff57afc149 ONIE config
e3c9e316-0b5c-4db8-817d-f92df00215ae Microsoft reserved
ebd0a0a2-b9e5-4433-87c0-68b6b72699c7 Microsoft basic data
5808c8aa-7e8f-42e0-85d2-e1e90434cfb3 Microsoft LDM metadata
af9b60a0-1431-4f62-bc68-3311714a69ad Microsoft LDM data
de94bba4-06d1-4d40-a16a-bfd50179d6ac Windows recovery environment
e75caf8f-f680-4cee-afa3-b001e56efc2d Microsoft Storage Spaces
0657fd6d-a4ab-43c4-84e5-0933c84b4f4f Linux swap
0fc63daf-8483-4772-8e79-3d69d8477de4 Linux filesystem
3b8f8425-20e0-4f3b-907f-1a25a76f98e8 Linux server data
44479540-f297-41b2-9af7-d131d5f0458a Linux root (x86)
4f68bce3-e8cd-4db1-96e7-fbcaf984b709 Linux root (x86-64)
69dad710-2ce4-4e3c-b16c-21a1d49abed3 Linux root (ARM)
b921b045-1df0-41c3-af44-4c6f280d3fae Linux root (ARM-64)
72ec70a6-cf74-40e6-bd49-4bda08e8f224 Linux root (RISC-V-64)
8da63339-0007-60c0-c436-083ac8230908 Linux reserved
933ac7e1-2eb4-4f13-b844-0e14e2aef915 Linux home
a19d880f-05fc-4d3b-a006-743f0f84911e Linux RAID
e6d6d379-f507-44c2-a23c-238f2a3df928 Linux LVM
4d21b016-b534-45c2-a9fb-5c16e091fd2d Linux variable data
7ec6f557-3bc5-4aca-b293-16ef5df639d1 Linux temporary data
8484680c-9521-48c6-9c11-b0720656f69e Linux /usr (x86-64)
b0e01050-ee5f-4390-949a-9101b17104e9 Linux /usr (ARM-64)
2c7357ed-ebd2-46d9-aec1-23d437ec2bf5 Linux root verity (x86-64)
df3300ce-d69f-4c92-978c-9bfb0f38d820 Linux root verity (ARM-64)
41092b05-9fc8-4523-994f-2def0408b176 Linux root verity sign. (x86-64)
6db69de6-29f4-4758-a7a5-962190f00ce3 Linux root verity sign. (ARM-64)
bc13c2ff-59e6-4262-a352-b275fd6f7172 Linux extended boot
773f91ef-66d4-49b5-bd83-d683bf40ad16 Linux user's home
516e7cb4-6ecf-11d6-8ff8-00022d09712b FreeBSD data
83bd6b9d-7f41-11dc-be0b-001560b84f0f FreeBSD boot
516e7cb5-6ecf-11d6-8ff8-00022d09712b FreeBSD swap
516e7cb6-6ecf-11d6-8ff8-00022d09712b FreeBSD UFS
516e7cba-6ecf-11d6-8ff8-00022d09712b FreeBSD ZFS
516e7cb8-6ecf-11d6-8ff8-00022d09712b FreeBSD Vinum
48465300-0000-11aa-aa11-00306543ecac Apple HFS/HFS+
7c3457ef-0000-11aa-aa11-00306543ecac Apple APFS
55465300-0000-11aa-aa11-00306543ecac Apple UFS
52414944-0000-11aa-aa11-00306543ecac Apple RAID
52414944-5f4f-11aa-aa11-00306543ecac Apple RAID offline
426f6f74-0000-11aa-aa11-00306543ecac Apple boot
4c616265-6c00-11aa-aa11-00306543ecac Apple label
5265636f-7665-11aa-aa11-00306543ecac Apple TV recovery
53746f72-6167-11aa-aa11-00306543ecac Apple Core storage
6a82cb45-1dd2-11b2-99a6-080020736631 Solaris boot
6a85cf4d-1dd2-11b2-99a6-080020736631 Solaris root
49f48d5a-b10e-11dc-b99b-0019d1879648 NetBSD FFS
fe3a2a5d-4f32-41a7-b725-accc3285a309 ChromeOS kernel
3cb8e202-3b7e-47dd-8a3c-7ff2a13cfcec ChromeOS root fs
2e0a753d-9e48-43b0-8337-b15192cb1b5e ChromeOS reserved
cab6e88e-abf3-4102-a07a-d4bb9be3c1d3 ChromeOS firmware
09845860-705f-4bb5-b16c-8a8a099caf52 ChromeOS miniOS
3f0f8318-f146-4e6b-8222-c28c8f02e0d5 ChromeOS hibernate
45b0969e-9b03-4f30-b4c6-b4b80ceff106 Ceph Journal
45b0969e-9b03-4f30-b4c6-5ec00ceff106 Ceph Encrypted Journal
4fbd7e29-9d25-41b8-afd0-062c0ceff05d Ceph OSD
4fbd7e29-9d25-41b8-afd0-5ec00ceff05d Ceph crypt OSD
89c57f98-2fe5-4dc0-89c1-f3ad0ceff2be Ceph disk in creation
89c57f98-2fe5-4dc0-89c1-5ec00ceff2be Ceph crypt disk in creation
aa31e02a-400f-11db-9590-000c2911d1b8 VMware VMFS
9d275380-40ad-11db-bf97-000c2911d1b8 VMware Diagnostic
381cfccc-7288-11e0-92ee-000c2911d0b2 VMware Virtual SAN
77719a0c-a4a0-11e3-a47e-000c29745a24 VMware Virsto
9198effc-31c0-11db-8f78-000c2911d1b8 VMware Reserved
824cc7a0-36a8-11e3-890a-952519ad3f61 OpenBSD data
c91818f9-8025-47af-89d2-f030d7000c2c Plan 9 partition
5b193300-fc78-40cd-8002-e86c45580b47 HiFive FSBL
2e54b353-1271-4842-806f-e436d6af6985 HiFive BBL
42465331-3ba3-10f1-802a-4861696b7521 Haiku BFS
3de21764-95bd-54bd-a5c3-4abe786f38a8 U-Boot environment
]]

-- types of projects in a .sln file
M.visual_studio = [[
8bb2217d-0f2d-49d1-97bc-3654ed321f3b ASP.NET 5
356cae8b-cfd3-4221-b0a8-081a261c0c10 ASP.NET Core Empty
687ad6de-2df8-4b75-a007-def66cd68131 ASP.NET Core Web API
e27d8b1d-37a3-4efc-afae-77744ed86bca ASP.NET Core Web App
065c0379-b32b-4e17-b529-0a722277fe2d ASP.NET Core Web App (Model-View-Controller)
32f807d6-6071-4239-8605-a9b2205aad60 ASP.NET Core with Angular
4c3a4df3-0aad-4113-8201-4eeea5a70eed ASP.NET Core with React.js
603c0e0b-db56-11dc-be95-000d561079b0 ASP.NET MVC 1
f85e285d-a4e0-4152-9332-ab1d724d3325 ASP.NET MVC 2
e53f8fea-eae0-44a6-8774-ffd645390401 ASP.NET MVC 3
e3e379df-f4c6-4180-9b81-6769533abe47 ASP.NET MVC 4
349c5851-65df-11da-9384-00065b846f21 ASP.NET MVC 5
30e03e5a-5f87-4398-9d0d-feb397afc92d Azure Functions
14b7e1dc-c58c-427c-9728-eed16291b2da Azure Resource Group (Blank Template)
e2ff0ea2-4842-46e0-a434-c62c75baec67 Azure Resource Group (Web app)
bfbc8063-f137-4fc6-aeb4-f96101ba5c8a Azure WebJob (.NET Framework)
c8a4cd56-20f4-440b-8375-78386a4431b9 Blazor Server App
fae04ec0-301f-11d3-bf4b-00c04f79efbc C#
9a19103f-16f7-4668-be54-9a1e7a4f7556 C# (SDK style)
8bc9ceb8-8b4a-11d0-8d11-00a0c91bc942 C++
2eff6e4d-ff75-4adf-a9be-74bec0b0aff8 Class Library
008a663c-3f22-40ef-81b0-012b6c27e2fb Console App
a9ace9bb-cece-4e62-9aa4-c7e7c5bd2124 Database
4f174c21-8c12-11d0-8340-0000f80270f8 Database (other project types)
3ea9e505-35ac-4774-b492-ad1749c4943a Deployment Cab
06a35ccd-c46d-44d5-987b-cf40ff872267 Deployment Merge Module
978c614f-708e-4e1a-b201-565925725dba Deployment Setup
ab322303-2255-48ef-a496-5904eb18da55 Deployment Smart Device Cab
f135691a-bf7e-435d-8960-f99683d2d49c Distributed System
bf6f8e12-879d-49e7-adf0-5503146b24b8 Dynamics 2012 AX C# in AOT
82b43b9b-a64c-4715-b499-d71e9ca2bd60 Extensibility
f2a71f9b-5d33-465a-a702-920d77279786 F#
e6fdf86b-f3d1-11d4-8576-0002a516ece8 J#
262852c6-cd72-467d-83fe-5eeb1973a190 JScript
20d4826a-c6fa-45db-90f4-c717570b9f32 Legacy (2003) Smart Device (C#)
cb4ce8c6-1bdb-4dc7-a4d3-65a1999772f8 Legacy (2003) Smart Device (VB.NET)
8bb0c5e8-0616-4f60-8e55-a43933e57e9c LightSwitch
da98106f-defa-4a62-8804-0bd2f166a45d Lightswitch
581633eb-b896-402f-8e60-36f3da191c85 LightSwitch Project
b69e3092-b931-443c-abe7-7e7b65f2a37f Micro Framework
efba0ad7-5a72-4c68-af49-83d382785dcf Mono for Android
86f6bf2a-e449-4b3e-813b-9acc37e5545f MonoDevelop Addin
6bc8ed88-2882-458c-8e55-dfd12b67127b MonoTouch
f5b4f3bc-b597-4e2b-b552-ef5d8a32436f MonoTouch Binding
c1cddadd-2546-481f-9697-4ea41081f2fc Office/SharePoint App
8db26a54-e6c6-494f-9b32-acbb256cd3a5 Platform Toolset v120
c2cafe0e-dce1-4d03-bbf6-18283cf86e48 Platform Toolset v141
786c830f-07a1-408b-bd7f-6ee04809d6db Portable Class Library
f5034706-568f-408a-b7b3-4d38c6db8a32 PowerShell
66a26720-8fb5-11d2-aa7e-00c04f688dde Project Folders
888888a0-9f3d-457c-b088-3a5042f75d52 Python
593b0543-81f6-4436-ba1e-4747859caae2 SharePoint (C#)
ec05e597-79d4-47f3-ada0-324c4f7c7484 SharePoint (VB.NET)
f8810ec1-6754-47fc-a15f-dfabd2e3fa90 SharePoint Workflow
a1591282-1198-4647-a2b1-27e5ff5f6f3b Silverlight
4d628b5b-2fbc-4aa6-8c16-197242aeb884 Smart Device (C#)
68b1623d-7fb9-47d8-8664-7ecea3297d4f Smart Device (VB.NET)
2150e333-8fdc-42a3-9474-1a3956d46de8 a folder in the solution, not a project
159641d6-6404-4a2a-ae62-294de0fe8301 SSIS
d183a3d8-5fd8-494b-b014-37f57b35e655 SSIS
c9674dcb-5085-4a16-b785-4c70dd1589bd SSIS
f14b399a-7131-4c87-9e4b-1186c45ef12d SSRS
d954291e-2a0b-460d-934e-dc6b0785db48 Shared Project
3ac096d0-a1c2-e12c-1390-a8335801fdab Test
a5a43c5b-de2a-4c0c-9213-0a381af9435a Universal Windows Class Library (UWP)
f184b08f-c81c-45f6-a57f-5abd9991f28f VB.NET
778dae3c-4631-46ea-aa77-85c1314464d9 Visual Basic (SDK style)
c252feb5-a946-4202-b1d4-9916a0590387 Visual Database Tools
54435603-dbb4-11d2-8724-00a0c9a8b90c Visual Studio 2015 Installer Project Extension
a860303f-1f3f-4691-b57e-529fc101a107 Visual Studio Tools for Applications (VSTA)
baa0c2d2-18e2-41b9-852f-f413020caa33 Visual Studio Tools for Office (VSTO)
04d02946-0dbe-48f9-8383-8b75a5b7ba34 Visual Studio Tools for Office Visual C# Add-in
bb1f664b-9266-4fd6-b973-e1e44974b511 Visual Studio Tools for Office SharePoint
e24c65dc-7377-472b-9aba-bc803b73c61a Web Site
c7167f0d-bc9f-4e6e-afe1-012c56b48db5 Windows Application Packaging Project (MSIX)
3d9ad99f-2412-4246-b90b-4eaa41c64699 Windows Communication Foundation (WCF)
76f1466a-8b6d-4e39-a767-685a06062a39 Windows Phone 8/8.1 Blank/Hub/Webview App
c089c8c0-30e0-4e22-80c0-ce093f111a43 Windows Phone 8/8.1 App (C#)
db03555f-0c8b-43be-9ff9-57896b3c5e56 Windows Phone 8/8.1 App (VB.NET)
60dc8134-eba5-43b8-bcc9-bb4bc16c2548 Windows Presentation Foundation (WPF)
bc8a1ffa-bee3-4634-8014-f334798102b3 Windows Store (Metro) Apps & Components
b7dd6f7e-def8-4e67-b5b7-07ef123db6f0 Windows Installer XML Toolset (WiX)
14822709-b5a1-4724-98ca-57a101d1b079 Workflow (C#)
d59be175-2ed0-4c54-be3d-cdaa9f3214c8 Workflow (VB.NET)
32f31d43-81cc-4c15-9de6-3fc5453562b6 Workflow Foundation
2aa76af3-4d9e-4af0-b243-eb9bcdfb143b Workflow Foundation (Alternate)
6d335f3a-9d43-41b4-9d22-f6f17c4be596 XNA (Windows)
2df5c3f4-5a5f-47a9-8e94-23b4456f55e2 XNA (XBox)
d399b71a-8929-442a-a9ac-8bec78bb2433 XNA (Zune)
6ec3ee1d-3c4e-46dd-8f32-0cc8e7565705 F# (SDK style)
]]

-- classes of devices in windows
M.devices = [[
5989fce8-9cd0-467d-8a6a-5419e31529d4 Audio Processing Objects (APOs)
72631e54-78a4-11d0-bcf7-00aa00b7b32a Battery Devices
53d29ef7-377c-4d14-864b-eb3a85769359 Biometric Device
e0cbf06c-cd8b-4647-bb8a-263b43f0f974 Bluetooth Devices
ca3e7ab9-b4c3-4ae6-8251-579ef933890f Camera Device
4d36e965-e325-11ce-bfc1-08002be10318 CD-ROM Drives
4d36e967-e325-11ce-bfc1-08002be10318 Disk Drives
4d36e968-e325-11ce-bfc1-08002be10318 Display Adapters
e2f84ce7-8efa-411c-aa69-97454ca4cb57 Extension INF
4d36e969-e325-11ce-bfc1-08002be10318 Floppy Disk Controllers
4d36e980-e325-11ce-bfc1-08002be10318 Floppy Disk Drives
4d36e96a-e325-11ce-bfc1-08002be10318 Hard Disk Controllers
745a17a0-74d3-11d0-b6fe-00a0c90f57da Human Interface Devices (HID)
48721b56-6795-11d2-b1a8-0080c72e74a2 IEEE 1284.4 Devices
49ce6ac8-6f86-11d2-b1e5-0080c72e74a2 IEEE 1284.4 Print Functions
7ebefbc0-3200-11d2-b4c2-00a0c9697d07 IEEE 1394 Devices That Support the 61883 Protocol
c06ff265-ae09-48f0-812c-16753d7cba83 IEEE 1394 Devices That Support the AVC Protocol
d48179be-ec20-11d1-b6b8-00c04fa372a7 IEEE 1394 Devices That Support the SBP2 Protocol
6bdd1fc1-810f-11d0-bec7-08002be2092f IEEE 1394 Host Bus Controller
6bdd1fc6-810f-11d0-bec7-08002be2092f Imaging Device
6bdd1fc5-810f-11d0-bec7-08002be2092f IrDA Devices
4d36e96b-e325-11ce-bfc1-08002be10318 Keyboard
ce5939ae-ebde-11d0-b181-0000f8753ec4 Media Changers
4d36e970-e325-11ce-bfc1-08002be10318 Memory Technology Driver
4d36e96d-e325-11ce-bfc1-08002be10318 Modem
4d36e96e-e325-11ce-bfc1-08002be10318 Monitor
4d36e96f-e325-11ce-bfc1-08002be10318 Mouse
4d36e971-e325-11ce-bfc1-08002be10318 Multifunction Devices
4d36e96c-e325-11ce-bfc1-08002be10318 Multimedia
50906cb8-ba12-11d1-bf5d-0000f805f530 Multiport Serial Adapters
4d36e972-e325-11ce-bfc1-08002be10318 Network Adapter
4d36e973-e325-11ce-bfc1-08002be10318 Network Client
4d36e974-e325-11ce-bfc1-08002be10318 Network Service
4d36e975-e325-11ce-bfc1-08002be10318 Network Transport
268c95a1-edfe-11d3-95c3-0010dc4050a5 PCI SSL Accelerator
4d36e977-e325-11ce-bfc1-08002be10318 PCMCIA Adapters
4d36e978-e325-11ce-bfc1-08002be10318 Ports (COM & LPT ports)
4d36e979-e325-11ce-bfc1-08002be10318 Printers
4658ee7e-f050-11d1-b6bd-00c04fa372a7 Printers, Bus-specific class drivers
50127dc3-0f36-415e-a6cc-4cb3be910b65 Processors
4d36e97b-e325-11ce-bfc1-08002be10318 SCSI, RAID, and NVMe Controllers
d94ee5d8-d189-4994-83d2-f68d7d41b0e6 Security Devices
5175d334-c371-4806-b3ba-71fd53c9258d Sensors
50dd5230-ba8a-11d1-bf5d-0000f805f530 Smart Card Readers
5c4c3332-344d-483c-8739-259e934c9cc8 Software Component
75416e63-5912-4dfa-ae8f-3efaccaffb14 Storage Disks
71a27cdd-812a-11d0-bec7-08002be2092f Storage Volumes
4d36e97d-e325-11ce-bfc1-08002be10318 System Devices
6d807884-7d21-11cf-801c-08002be10318 Tape Drives
e6f1aa1c-7f3b-4473-b2e8-c97d8ac71d53 USB Connector Managers
88bae032-5a81-49f0-bc3d-a4ff138216d6 USB Device
25dbce51-6c8f-4a72-8a6d-b54c2b4fc835 Windows CE USB ActiveSync Devices
eec5ad98-8080-425f-922a-dabf3de3f69a Windows Portable Devices (WPD)
]]

-- rules of microsoft defender that block what attacks often do (attack surface reduction)
M.asr = [[
56a863a9-875e-4185-98a7-b882c64b5ce5 Block abuse of exploited vulnerable signed drivers (Device)
9e6c4e1f-7d60-472f-ba1a-a39ef669e4b2 Block credential stealing from the Windows local security authority subsystem
e6db77e5-3df2-4cf1-b95a-636979351e5b Block persistence through WMI event subscription
7674ba52-37eb-4a4f-a9a1-f0f9a1619a2c Block Adobe Reader from creating child processes
d4f940ab-401b-4efc-aadc-ad5f3c50688a Block Office application from creating child processes
be9ba2d9-53ea-4cdc-84e5-9b1eeee46550 Block executable content from email client and webmail
01443614-cd74-433a-b99e-2ecdc07bfc25 Block executable files from running unless they meet a prevalence, age, or trusted list criteria
5beb7efe-fd9a-4556-801d-275e5ffc04cc Block execution of potentially obfuscated scripts
d3e037e1-3eb8-44c8-a917-57927947596d Block JavaScript or VBScript from launching downloaded executable content
3b576869-a4ec-4529-8536-b80a7769e899 Block Office applications from creating executable content
75668c1f-73b5-4cf0-bb93-3ecf5cb7cc84 Block Office applications from injecting code into other processes
26190899-1602-49e8-8b27-eb1d0a1ce869 Block Office communication application from creating child processes
d1e49aac-8f56-4280-b9ba-993a6d77406c Block process creations originating from PSExec and WMI commands
33ddedf1-c6e0-47cb-833e-de6133960387 Block rebooting machine in Safe Mode
b2b3f03d-6a65-4f7b-a9c7-1c7ef74a9ba4 Block untrusted and unsigned processes that run from USB
c0033c00-d16d-4114-a5a0-dc9b3a7d2ceb Block use of copied or impersonated system tools
a8f5898e-1dc8-49a9-9878-85004b8a61e6 Block Webshell creation for Servers
92e97fa1-2edf-4476-bdd6-9dd0b4dddc7b Block Win32 API calls from Office macros
c1db55ab-c21a-4637-bb3f-a12568109d35 Use advanced protection against ransomware
]]

-- microsoft's own apps and tenants
M.apps = [[
cfa8b339-82a2-471a-a3c9-0fc0be7a4093 Azure Key Vault
00000007-0000-0000-c000-000000000000 Dynamics 365
00000004-0000-0ff1-ce00-000000000000 Skype for Business Online
00000002-0000-0ff1-ce00-000000000000 Exchange Online
499b84ac-1321-427f-aa17-267ca6975798 Azure DevOps
022907d3-0f1b-48f7-badc-1ba6abab6d66 Azure SQL Database
0000000a-0000-0000-c000-000000000000 Microsoft Intune
abfa0a7c-a6b6-4736-8310-5855508787cd Azure App Service
1fec8e78-bce4-4aaf-ab1b-5451cc387264 Microsoft Teams on a computer or phone
00000003-0000-0000-c000-000000000000 Microsoft Graph
00000003-0000-0ff1-ce00-000000000000 SharePoint Online
797f4846-ba00-4fd7-ba43-dac1f8f63013 Azure Resource Manager
00000002-0000-0000-c000-000000000000 Azure AD Graph, the old one
04f0c124-f2bc-4f59-8241-bf6df9866bbd Visual Studio
0000000c-0000-0000-c000-000000000000 My Apps
c44b4083-3bb0-49c1-b47d-974e53cbdf3c Azure Portal
e406a681-f3d4-42a8-90b6-c2b029497af1 Azure Storage
5e3ce6c0-2b1f-4285-8d4b-75ee78787346 Microsoft Teams in a browser
d4ebce55-015a-49b5-a083-c84d1797ae8c Microsoft Intune, adding a device
04b07795-8ddb-461a-bbee-02f9e1bf7b46 Azure CLI
00000009-0000-0000-c000-000000000000 Power BI
aebc6443-996d-45c2-90f0-388ff96faa56 Visual Studio Code
de8bc8b5-d9f9-48b1-a8ad-b748da725064 Graph Explorer
14d82eec-204b-4c2f-b7e8-296a70dab67e Microsoft Graph Command Line Tools
9188040d-6c67-4c5b-b112-36a304b66dad the tenant of every personal Microsoft account
f8cdef31-a31e-4b4a-93e4-5f571e91255a the tenant of Microsoft's own services
29d9ed98-a469-4536-ade2-f981bc1d605e Microsoft Authentication Broker
1950a258-227b-4e31-a9cf-717495945fc2 Azure PowerShell
fb78d390-0c51-40cd-8e17-fdbfab77341b Microsoft Exchange REST API Based Powershell
d3590ed6-52b3-4102-aeff-aad2292ab01c Microsoft Office
4765445b-32c6-49b0-83e6-1d93765276ca Office on the web
ab9b8c07-8f02-4f72-87fa-80105867a763 OneDrive on a computer
27922004-5251-4030-b22d-91ecd9a37ea4 Outlook on a phone
38aa3b87-a06d-4817-b275-7a316988d93b signing in to Windows
72f988bf-86f1-41af-91ab-2d7cd011db47 the tenant where Microsoft's employees are
2ff814a6-3304-4ab8-85cb-cd0e6f879c1d Azure Databricks
6dae42f8-4368-4678-94ff-3960e28e3630 Azure Kubernetes Service, signing in to a cluster
80faf920-1908-4b52-b5ef-a8e7bedfc67a Azure Kubernetes Service, kubelogin
]]

-- roles that every azure account has
M.azure_roles = [[
b24988ac-6180-42a0-ab88-20f7382dd24c Contributor
8e3af657-a8ff-443c-a75c-2fe8c4bcb635 Owner
a8889054-8d42-49c9-bc1c-52486c10e7cd Reservations Administrator
f58310d9-a9f6-439a-9e8d-f62e7b41a168 Role Based Access Control Administrator
18d7d88d-d35e-4fb5-a5c3-7773c20a72d9 User Access Administrator
acdd72a7-3385-48ef-bd42-f606fba81ae7 Reader
b748a06d-6150-4f8a-aaa9-ce3940cd96cb Azure Arc VMware VM Contributor
29fe4964-1e60-436b-bd3a-77fd4c178b3c Azure Batch Account Contributor
11076f67-66f6-4be0-8f6b-f0609fd05cc9 Azure Batch Account Reader
6aaa78f1-f7de-44ca-8722-c64a23943cae Azure Batch Data Contributor
48e5e92e-a480-4e71-aa9c-2778f4c13781 Azure Batch Job Submitter
d73bb868-a0df-4d4d-bd69-98a00b01fccb Classic Virtual Machine Contributor
2bed379c-9fba-455b-99e4-6b911073bcf2 Compute Fleet Contributor
85a2d0d9-2eba-4c9c-b355-11c2cc0788ab Compute Gallery Artifacts Publisher
cf7c76d2-98a3-4358-a134-615aa78bf44d Compute Gallery Image Reader
1ef6a3be-d0ac-425d-8c01-acb62866290b Compute Gallery Sharing Admin
980cf6f7-edec-4fd1-8e9e-28f70b1d5258 Compute Limit Operator
959f8984-c045-4866-89c7-12bf9737be2e Data Operator for Managed Disks
86240b0e-9422-4c43-887b-b61143f32ba8 Desktop Virtualization Application Group Contributor
aebf23d0-b568-4e86-b8f9-fe83a2c6ab55 Desktop Virtualization Application Group Reader
082f0a83-3be5-4ba1-904c-961cca79b387 Desktop Virtualization Contributor
e307426c-f9b6-4e81-87de-d99efb3c32bc Desktop Virtualization Host Pool Contributor
ceadfde2-b300-400a-ab7b-6143895aa822 Desktop Virtualization Host Pool Reader
489581de-a3bd-480d-9518-53dea7416b33 Desktop Virtualization Power On Contributor
40c5ff49-9181-41f8-ae61-143b0e78555e Desktop Virtualization Power On Off Contributor
49a72310-ab8d-41df-bbb0-79b649203868 Desktop Virtualization Reader
2ad6aaab-ead9-4eaa-8ac5-da422f562408 Desktop Virtualization Session Host Operator
1d18fff3-a72a-46b5-b4a9-0b38a3cd7e63 Desktop Virtualization User
ea4bfff8-7fb4-485a-aadd-d4129a0ffaa6 Desktop Virtualization User Session Operator
a959dbd1-f747-45e3-8ba6-dd80f235f97c Desktop Virtualization Virtual Machine Contributor
21efdde3-836f-432b-bf3d-3e8e734d4b2b Desktop Virtualization Workspace Contributor
0fa44ee9-7a7d-466b-9bb2-2bf446b1204d Desktop Virtualization Workspace Reader
3e5e47e6-65f7-47ef-90b5-e5dd4d455f24 Disk Backup Reader
60fc6e62-5479-42d4-8bf4-67625fcc2840 Disk Pool Operator
b50d9833-a0cb-478e-945f-707fcc997c13 Disk Restore Operator
7efff54f-a5b4-42b5-a1c5-5411624893ce Disk Snapshot Contributor
c1410b24-3e69-4857-8f86-4d0a2e603250 Quantum Workspace Data Contributor
1c0163c0-47e6-4577-8991-ea5c82e286e4 Virtual Machine Administrator Login
9980e02c-c2be-4d73-94e8-173b1dc7cf3c Virtual Machine Contributor
66f75aeb-eabe-4b70-9f1e-c350c4c9ad04 Virtual Machine Data Access Administrator (preview)
602da2ba-a5c2-41da-b01d-5360126ab525 Virtual Machine Local User Login
fb879df8-f326-4884-b1cf-06f3ad86be52 Virtual Machine User Login
dfce8971-25e3-42e3-ba33-6055438e3080 VM Restore Operator
1f135831-5bbe-4924-9016-264044c00788 Windows 365 Network Interface Contributor
7eabc9a4-85f7-4f71-b8ab-75daaccc1033 Windows 365 Network User
a6333a3e-0164-44c3-b281-7a577aff287f Windows Admin Center Administrator Login
0ab34830-df19-4f8c-b84e-aa85b8afa6e8 Azure Front Door Domain Contributor
0f99d363-226e-4dca-9920-b807cf8e1a5f Azure Front Door Domain Reader
662802e2-50f6-46b0-aed2-e834bacc6d12 Azure Front Door Profile Reader
3f2eb865-5811-4578-b90a-6fc6fa0df8e5 Azure Front Door Secret Contributor
0db238c4-885e-4c4f-a933-aa2cef684fca Azure Front Door Secret Reader
426e0c7f-0c7e-4658-b36f-ff54d6c29b45 CDN Endpoint Contributor
871e35f6-b5c1-49cc-a043-bde969a0f2cd CDN Endpoint Reader
ec156ff8-a8d1-4d15-830c-5b80698ca432 CDN Profile Contributor
8f96442b-4075-438f-813d-ad51ab4019af CDN Profile Reader
b34d265f-36f7-4a0d-a4d4-e158ca92e90f Classic Network Contributor
befefa01-2a29-4197-83a8-272ff33ce314 DNS Zone Contributor
4d97b98b-1d4f-4787-a291-c67834d212e7 Network Contributor
b12aa53e-6015-4669-85d0-8515ebb3ae7f Private DNS Zone Contributor
a4b10055-b0c7-44c2-b00f-c7b5b3550cf7 Traffic Manager Contributor
4f8fab4f-1852-4a58-a46a-8eaf358af14a Avere Contributor
c025889f-8102-4ebf-b32c-fc0c6f0c6bd9 Avere Operator
92b92042-07d9-4307-87f7-36a593fc5850 Azure File Sync Administrator
754c1a27-40dc-4708-8ad4-2bffdeee09e8 Azure File Sync Reader
5e467623-bb1f-42f4-a55d-6e525e11384b Backup Contributor
c2a970b4-16a7-4a51-8c84-8a8ea6ee0bb8 Backup MUA Admin
f54b6d04-23c6-443e-b462-9c16ab7b4a52 Backup MUA Operator
00c29273-979b-4161-815c-10b084fb9324 Backup Operator
a795c7a0-d4a2-40c1-ae25-d81f01202912 Backup Reader
86e8f5dc-a6e9-4c67-9d15-de283e8eac25 Classic Storage Account Contributor
985d6b00-f706-48f5-a6fe-d0ca12fb668d Classic Storage Account Key Operator Service Role
add466c9-e687-43fc-8d98-dfcf8d720be5 Data Box Contributor
028f4ed7-e2a9-465e-a8f4-9c0ffdfdc027 Data Box Reader
47b7735b-770e-4598-a7da-8b91488b4c88 Data Lake Analytics Developer
1e7ca9b1-60d1-4db8-a914-f2ca1ff27c40 Defender for Storage Data Scanner
fa6cecf6-5db3-4c43-8470-c540bcb4eafa Elastic SAN Network Admin
80dcbedb-47ef-405d-95bd-188a1b4ac406 Elastic SAN Owner
af6a70f8-3c9f-4105-acf1-d719e9fca4ca Elastic SAN Reader
a8281131-f312-4f34-8d98-ae12be9f0d23 Elastic SAN Volume Group Owner
c12c1c16-33a1-487b-954d-41c89c60f349 Reader and Data Access
e5e2a7ff-d759-4cd2-bb51-3152d37e2eb1 Storage Account Backup Contributor
17d1049b-9a84-46fb-8f53-869881c3d3ab Storage Account Contributor
81a9662b-bebf-436f-a333-f67b29880f12 Storage Account Key Operator Service Role
4bad4d9e-2a13-4888-94bb-c8432f6f3040 Storage Actions Blob Data Operator
bd8acdb0-202c-4493-a7fe-ef98eefbfbc4 Storage Actions Contributor
77789c21-1643-48a2-8f27-47f858540b51 Storage Actions Task Assignment Contributor
ba92f5b4-2d11-453d-a403-e96b0029c9fe Storage Blob Data Contributor
b7e6dc6d-f1e8-4753-8033-0f276bb0955b Storage Blob Data Owner
2a2b9908-6ea1-4ae2-8e65-a410df84e7d1 Storage Blob Data Reader
db58b8e5-c6ad-4a2a-8342-4190687cbf4a Storage Blob Delegator
9d819e60-1b9f-4871-b492-4e6cdee0b50a Storage Connector Contributor
35c49d44-ccc1-4b18-8267-cfb3bacdd396 Storage DataShare Contributor
69566ab7-960f-475b-8e7c-b3118f30c6bd Storage File Data Privileged Contributor
b8eda974-7b85-4f76-af95-65846b26df6d Storage File Data Privileged Reader
bbf004e3-0e4b-4f86-ae4f-1f8fb47b357b Storage File Data SMB Admin
a235d3ee-5935-4cfb-8cc5-a3303ad5995e Storage File Data SMB MI Admin
0c867c2a-1d8c-454a-a3db-ab2ea1bdc8bb Storage File Data SMB Share Contributor
a7264617-510b-434b-a828-9731dc254ea7 Storage File Data SMB Share Elevated Contributor
aba4ae5f-2193-4029-9191-0cb91df5e314 Storage File Data SMB Share Reader
5d9bac3f-34b2-432f-bde5-78aa8e73ce6b Storage File Data SMB Take Ownership
765a04e0-5de8-4bb2-9bf6-b2a30bc03e91 Storage File Delegator
974c5e8b-45b9-4653-ba55-5f855dd0fb88 Storage Queue Data Contributor
8a0f0c08-91a1-4084-bc3d-661d67233fed Storage Queue Data Message Processor
c6a89b2d-59bc-44d0-9896-0f6e12d7b80a Storage Queue Data Message Sender
19e7f393-937e-4f77-808e-94535e297925 Storage Queue Data Reader
7ee386e9-84f0-448e-80a6-f185f6533131 Storage Queue Delegator
0a9a7e1f-b9d0-4cc4-a60d-0319b160aaa3 Storage Table Data Contributor
76199698-9eea-4c19-bc75-cec21354c6b6 Storage Table Data Reader
965033a5-c8eb-4f35-b82f-fef460a3606d Storage Table Delegator
8f5e0ce6-4f7b-4dcf-bddf-e6f48634a204 Azure Maps Data Contributor
423170ca-a8f6-4b0f-8487-9e4eb8f49bfa Azure Maps Data Reader
6be48352-4f82-47c9-ad5e-0acacefdb005 Azure Maps Search and Render Data Reader
25211fc6-dc78-40b6-b205-e4ac934fd9fd Azure Spring Apps Application Configuration Service Config File Pattern Reader Role
6593e776-2a30-40f9-8a32-4fe28b77655d Azure Spring Apps Application Configuration Service Log Reader Role
80558df3-64f9-4c0f-b32d-e5094b036b0b Azure Spring Apps Connect Role
b459aa1d-e3c8-436f-ae21-c0531140f43e Azure Spring Apps Job Log Reader Role
a99b0159-1064-4c22-a57b-c9b3caa1c054 Azure Spring Apps Remote Debugging Role
4301dc2a-25a9-44b0-ae63-3636cf7f2bd2 Azure Spring Apps Spring Cloud Gateway Log Reader Role
a06f5c24-21a7-4e1a-aa2b-f19eb6684f5b Azure Spring Cloud Config Server Contributor
d04c6db6-4947-4782-9e91-30a88feb7be7 Azure Spring Cloud Config Server Reader
b5537268-8956-4941-a8f0-646150406f0c Azure Spring Cloud Data Reader
f5880b48-c26d-48be-b172-7927bfa1c8f1 Azure Spring Cloud Service Registry Contributor
cff1b556-2399-4e7e-856d-a8f754be7b65 Azure Spring Cloud Service Registry Reader
04165923-9d83-45d5-8227-78b77b0a687e SignalR AccessKey Reader
420fcaa2-552c-430f-98ca-3264be4806c7 SignalR App Server
fd53cd77-2268-407a-8f46-7e7863d0f521 SignalR REST API Owner
ddde6b66-c0df-4114-a159-3618637b3035 SignalR REST API Reader
7e4f1700-ea5a-4f59-8f37-079cfe29dce3 SignalR Service Owner
8cf5e20a-e4b2-4e9d-b3a1-5ceb692c2761 SignalR/Web PubSub Contributor
2cc479cb-7b4d-49a8-b449-8c00fd0f0a4b Web Plan Contributor
12cf5a90-567b-43ae-8102-96cf46c7d9b4 Web PubSub Service Owner
bfb1c7d2-fb1a-466b-b2ba-aee63b92deaf Web PubSub Service Reader
de139f84-1756-47ae-9be6-808fbbe84772 Website Contributor
c2f4ef07-c644-48eb-af81-4b1b4947fb11 AcrDelete
6cef56e8-d556-48e5-a04f-b8e64114680f AcrImageSigner
7f951dda-4ed3-4680-a7ca-43fe172d538d AcrPull
8311e382-0749-4cb8-b61a-304f252e45ec AcrPush
cdda3590-29a3-44f6-95f2-9f980659eb04 AcrQuarantineReader
c8d4ff99-41c3-41a8-9f60-21dfdad59608 AcrQuarantineWriter
00493d72-78f6-4148-b6c5-d3ce8e4799dd Azure Arc Enabled Kubernetes Cluster User Role
dffb1e0c-446f-4dde-a09f-99eb5cc68b96 Azure Arc Kubernetes Admin
8393591c-06b9-48a2-a542-1bd6b377f6a2 Azure Arc Kubernetes Cluster Admin
06927065-6e3c-475e-b565-1dd2c3a93b60 Azure Arc Kubernetes Reader
63f0a09d-1495-4db4-a681-037d84835eb4 Azure Arc Kubernetes Viewer
5b999177-9696-4545-85c7-50de3797e5a1 Azure Arc Kubernetes Writer
5d977122-f97e-4b4d-a52f-6b43003ddb4d Azure Container Instances Contributor Role
95dd08a6-00bd-4661-84bf-f6726f83a4d0 Azure Container Storage Contributor
08d4c71a-cc63-4ce4-a9c8-5dd251b4d619 Azure Container Storage Operator
95de85bd-744d-4664-9dde-11430bc34793 Azure Container Storage Owner
20cf746c-c765-402a-885e-c389c64478ce Azure Kubernetes Fleet Manager ABAC Custom Resources Reader
e1663658-d5f7-4383-9afb-af9fdc9c5eae Azure Kubernetes Fleet Manager ABAC Custom Resources Reader for Member Clusters
ff8eb232-5069-437e-94e5-31112ef30539 Azure Kubernetes Fleet Manager ABAC Custom Resources Writer
673366d4-9664-4020-b03b-b0093366bff9 Azure Kubernetes Fleet Manager ABAC Custom Resources Writer for Member Clusters
63bb64ad-9799-4770-b5c3-24ed299a07bf Azure Kubernetes Fleet Manager Contributor Role
de2b316d-7a2c-4143-b4cd-c148f6a355a1 Azure Kubernetes Fleet Manager Hub Agent Role
850c5848-fc51-4a9a-8823-f220370626e3 Azure Kubernetes Fleet Manager Hub Cluster User Role
434fb43a-c01c-447e-9f67-c3ad923cfaba Azure Kubernetes Fleet Manager RBAC Admin
d1f699ed-700a-4c77-a22f-29890ac7b115 Azure Kubernetes Fleet Manager RBAC Admin for Member Clusters
18ab4d3d-a1bf-4477-8ad9-8359bc988f69 Azure Kubernetes Fleet Manager RBAC Cluster Admin
79a36d98-eb96-4a76-ae1d-481dc98d2c23 Azure Kubernetes Fleet Manager RBAC Cluster Admin for Member Clusters
30b27cfc-9c84-438e-b0ce-70e35255df80 Azure Kubernetes Fleet Manager RBAC Reader
463ad26c-fcce-4469-9c7f-5653d8acbab5 Azure Kubernetes Fleet Manager RBAC Reader for Member Clusters
5af6afb3-c06c-4fa4-8848-71a8aee05683 Azure Kubernetes Fleet Manager RBAC Writer
50346970-0998-40f2-b47d-f3b8809840f8 Azure Kubernetes Fleet Manager RBAC Writer for Member Clusters
b29efa5f-7782-4dc3-9537-4d5bc70a5e9f Azure Kubernetes Service Arc Cluster Admin Role
233ca253-b031-42ff-9fba-87ef12d6b55f Azure Kubernetes Service Arc Cluster User Role
5d3f1697-4507-4d08-bb4a-477695db5f82 Azure Kubernetes Service Arc Contributor Role
0ab0b1a8-8aac-4efd-b8c2-3ee1fb270be8 Azure Kubernetes Service Cluster Admin Role
1afdec4b-e479-420e-99e7-f82237c7c5e6 Azure Kubernetes Service Cluster Monitoring User
4abbcc35-e782-43d8-92c5-2d3f1bd2253f Azure Kubernetes Service Cluster User Role
ed7f3fbd-7b88-4dd4-9017-9adb7ce333f8 Azure Kubernetes Service Contributor Role
289d8817-ee69-43f1-a0af-43a45505b488 Azure Kubernetes Service Namespace Contributor
c9f76ca8-b262-4b10-8ed2-09cf0948aa35 Azure Kubernetes Service Namespace User
3498e952-d568-435e-9b2c-8d77e338d7f7 Azure Kubernetes Service RBAC Admin
b1ff04bb-8a4e-4dc4-8eb5-8693973ce19b Azure Kubernetes Service RBAC Cluster Admin
7f6c6a51-bcf8-42ba-9220-52d62157d7db Azure Kubernetes Service RBAC Reader
a7ffa36f-339b-4b5c-8bdf-e2c188b2c0eb Azure Kubernetes Service RBAC Writer
a1f96423-95ce-4224-ab27-4e3dc72facd4 Azure Red Hat OpenShift Cloud Controller Manager
0336e1d3-7a87-462b-b6db-342b63f7802c Azure Red Hat OpenShift Cluster Ingress Operator
5b7237c5-45e1-49d6-bc18-a1f62f400748 Azure Red Hat OpenShift Disk Storage Operator
ef318e2a-8334-4a05-9e4a-295a196c6a6e Azure Red Hat OpenShift Federated Credential
0d7aedc0-15fd-4a67-a412-efad370c947e Azure Red Hat OpenShift File Storage Operator
8b32b316-c2f5-4ddf-b05b-83dacd2d08b5 Azure Red Hat OpenShift Image Registry Operator
0358943c-7e01-48ba-8889-02cc51d78637 Azure Red Hat OpenShift Machine API Operator
be7a6435-15ae-4171-8f30-4a343eff9e8f Azure Red Hat OpenShift Network Operator
4436bae4-7702-4c84-919b-c4069ff25ee2 Azure Red Hat OpenShift Service Operator
65a14201-8f6c-4c28-bec4-12619c5a9aaa Connected Cluster Managed Identity CheckAccess Reader
6f4fe6fc-f04f-4d97-8528-8bc18c848dca Container Apps ConnectedEnvironments Contributor
d5adeb5b-107f-4aca-99ea-4e3f4fc008d5 Container Apps ConnectedEnvironments Reader
358470bc-b998-42bd-ab17-a7e34c199c0f Container Apps Contributor
4e3d2b60-56ae-4dc6-a233-09c8e5a82e68 Container Apps Jobs Contributor
b9a307c4-5aa3-4b52-ba60-2b17c136cd7b Container Apps Jobs Operator
edd66693-d32a-450b-997d-0158c03976b0 Container Apps Jobs Reader
57cc5028-e6a7-4284-868d-0611c5923f8d Container Apps ManagedEnvironments Contributor
1b32c00b-7eff-4c22-93e6-93d11d72d2d8 Container Apps ManagedEnvironments Reader
f3bd1b5c-91fa-40e7-afe7-0c11d331232c Container Apps Operator
f7669afb-68b2-44b4-9c5f-6d2a47fddda0 Container Apps SessionPools Contributor
af61e8fc-2633-4b95-bed3-421ad6826515 Container Apps SessionPools Reader
df87f177-bb12-4db1-9793-a413691eff94 Container Registry Cache Rule Administrator
c357b964-0002-4b64-a50d-7a28f02edc52 Container Registry Cache Rule Reader
69b07be0-09bf-439a-b9a6-e73de851bd59 Container Registry Configuration Reader and Data Access Configuration Reader
3bc748fc-213d-45c1-8d91-9da5725539b9 Container Registry Contributor and Data Access Configuration Administrator
f094fb07-0703-4400-ad6a-e16dd8000e14 Container Registry Credential Set Administrator
29093635-9924-4f2c-913b-650a12949526 Container Registry Credential Set Reader
577a9874-89fd-4f24-9dbd-b5034d0ad23a Container Registry Data Importer and Data Reader
bfdb9389-c9a5-478a-bb2f-ba9ca092c3c7 Container Registry Repository Catalog Lister
2efddaa5-3f1f-4df3-97df-af3f13818f4c Container Registry Repository Contributor
b93aa761-3e63-49ed-ac28-beffa264f7ac Container Registry Repository Reader
2a1e307c-b015-4ebd-883e-5b7698a07328 Container Registry Repository Writer
fb382eab-e894-4461-af04-94435c366c3f Container Registry Tasks Contributor
bf94e731-3a51-4a7c-8c54-a1ab9971dfc1 Container Registry Transfer Pipeline Contributor
d5a2ae44-610b-4500-93be-660a0c5f5ca6 Defender Kubernetes API Access
34e09817-6cbe-4d01-b1a2-e0eac5743d41 Kubernetes Cluster - Azure Arc Onboarding
85cb6faf-e071-4c9b-8136-154b5a04f717 Kubernetes Extension Contributor
b6efc156-f0da-4e90-a50a-8c000140b017 Service Fabric Cluster Contributor
83f80186-3729-438c-ad2d-39e94d718838 Service Fabric Managed Cluster Contributor
e8113dce-c529-4d33-91fa-e9b972617508 Azure Connected SQL Server Onboarding
3015e5ed-6856-4ab3-b2f0-b8492aa30ca6 Azure Managed Redis Contributor
f287ba2f-f923-4464-a5bd-721c3951d32d Azure Managed Redis Reader
fbdf93bf-df7d-467e-a4d2-9458aa1360c8 Cosmos DB Account Reader Role
230815da-be43-4aae-9cb4-875f7bd000aa Cosmos DB Operator
db7b14f2-5adf-42da-9f96-f2ee17bab5cb CosmosBackupOperator
5432c526-bc82-444a-b7ba-57c5b0b5b34f CosmosRestoreOperator
5bd9cd88-fe45-4216-938b-f97437e15450 DocumentDB Account Contributor
c088a766-074b-43ba-90d4-1fb21feae531 PostgreSQL Flexible Server Long Term Retention Backup Role
e0f68234-74aa-48ed-b826-c38b57376e17 Redis Cache Contributor
6c74a7c5-4a87-40f9-bb03-61e49aecbc78 Semantic Reranker User
9b7fa17d-e63e-47b0-bb0a-15c516ac86ec SQL DB Contributor
4939a1f6-9ae0-4e48-a1e0-f2cbe897382d SQL Managed Instance Contributor
056cd41c-7e88-42e1-933e-88ba6a50c9c3 SQL Security Manager
6d8ee4ec-f05a-4a1d-8b00-a9b17e38b437 SQL Server Contributor
f526a384-b230-433a-b45c-95f59c4a2dec Azure Event Hubs Data Owner
a638d3c7-ab3a-418d-83e6-5f17a39d4fde Azure Event Hubs Data Receiver
2b629674-e913-4c01-ae53-ef4638d8f975 Azure Event Hubs Data Sender
673868aa-7521-48a0-acc6-0f60742d39f5 Data Factory Contributor
61ed4efc-fab3-44fd-b111-e24485cc132a HDInsight Cluster Operator
8d8d5a11-05d3-4bda-a417-a08778121c7c HDInsight Domain Services Contributor
fd036e6b-1266-47a0-b0bb-a05d04831731 HDInsight on AKS Cluster Admin
7656b436-37d4-490a-a4ab-d39f838f0042 HDInsight on AKS Cluster Pool Admin
5dffeca3-4936-4216-b2bc-10343a5abb25 Schema Registry Contributor
2c56ea50-c6b3-40a6-83c0-9d98858bc7d2 Schema Registry Reader
1ec5b3c1-b17e-4e25-8312-2acb3c3c5abf Stream Analytics Query Tester
b78c5d69-af96-48a3-bf8d-a8b4d589de94 Azure AI Administrator
64702f94-c441-49e6-a78b-ef80e0188fee Azure AI Developer
b556d68e-0be0-4f35-a333-ad7ee1ce17ea Azure AI Enterprise Network Connection Approver
3afb7f49-54cb-416e-8c09-6dc049efa503 Azure AI Inference Deployment Operator
e503ece1-11d0-4e8e-8e2c-7a6c3bf38815 AzureML Compute Operator
f6c7c914-8db3-469d-8ca1-694a8f32e121 AzureML Data Scientist
635dd51f-9968-44d3-b7fb-6d9a6bd613ae AzureML Metrics Writer (preview)
1823dd4f-9b8c-4ab6-ab4e-7397a3684615 AzureML Registry User
25fbc0a9-bd7c-42a3-aa1a-3b75d497ee68 Cognitive Services Contributor
c1ff6cc2-c111-46fe-8896-e0ef812ad9f3 Cognitive Services Custom Vision Contributor
5c4089e1-6d96-4d2f-b296-c1bc7137275f Cognitive Services Custom Vision Deployment
88424f51-ebe7-446f-bc41-7fa16989e96c Cognitive Services Custom Vision Labeler
93586559-c37d-4a6b-ba08-b9f0940c2d73 Cognitive Services Custom Vision Reader
0a5ae4ab-0d65-4eeb-be61-29fc9b54394b Cognitive Services Custom Vision Trainer
b59867f0-fa02-499b-be73-45a86b5b3e1c Cognitive Services Data Reader
9894cab4-e18a-44aa-828b-cb588cd6f2d7 Cognitive Services Face Recognizer
b2de6794-95db-4659-8781-7e080d3f2b9d Cognitive Services Immersive Reader User
f07febfe-79bc-46b1-8b37-790e26e6e498 Cognitive Services Language Owner
7628b7b8-a8b2-4cdc-b46f-e9b35248918e Cognitive Services Language Reader
f2310ca1-dc64-4889-bb49-c8e0fa3d47a8 Cognitive Services Language Writer
f72c8140-2111-481c-87ff-72b910f6e3f8 Cognitive Services LUIS Owner
18e81cdc-4e98-4e29-a639-e7d10c5a6226 Cognitive Services LUIS Reader
6322a993-d5c9-4bed-b113-e49bbea25b27 Cognitive Services LUIS Writer
cb43c632-a144-4ec5-977c-e80c4affc34a Cognitive Services Metrics Advisor Administrator
3b20f47b-3825-43cb-8114-4bd2201156a8 Cognitive Services Metrics Advisor User
a001fd3d-188f-4b5d-821b-7da978bf7442 Cognitive Services OpenAI Contributor
5e0bd9bd-7b93-4f28-af87-19fc36ad61bd Cognitive Services OpenAI User
f4cc2bf9-21be-47a1-bdf1-5c5804381025 Cognitive Services QnA Maker Editor
466ccd10-b268-4a11-b098-b4849f024126 Cognitive Services QnA Maker Reader
0e75ca1e-0464-4b4d-8b93-68208a576181 Cognitive Services Speech Contributor
f2dc8367-1007-4938-bd23-fe263f013447 Cognitive Services Speech User
bba48692-92b0-4667-a9ad-c31c7b334ac2 Cognitive Services Usages Reader
a97b65f3-24c7-4388-baec-2e87135dc908 Cognitive Services User
e47c6f54-e4a2-4754-9501-8e0985b135e1 Foundry Account Owner
c883944f-8b7b-4483-af10-35834be79c4a Foundry Owner
eadc314b-1a2d-4efa-be10-5d325db5065e Foundry Project Manager
53ca6127-db72-4b80-b1b0-d745d6d5456d Foundry User
f1082fec-a70f-419f-9230-885d2550fb38 Healthcare Agent Admin
af854a69-80ce-4ff7-8447-f1118a2e0ca8 Healthcare Agent Editor
eb5a76d5-50e7-4c33-a449-070e7c9c4cf2 Healthcare Agent Reader
8ebe5a00-799e-43f5-93ac-243d3dce84a7 Search Index Data Contributor
1407120a-92aa-4202-b7e9-c0e197c71c8f Search Index Data Reader
7ca78c08-252a-4471-8644-bb5ff32d4ba0 Search Service Contributor
12675fd7-7f59-493f-9201-f7944860a2f1 Azure Device Registry Administrator
a5c3590a-3a1a-4cd4-9648-ea0a32b15137 Azure Device Registry Contributor
09267e11-2e06-40b5-8fe4-68cea20794c9 Azure Device Registry Credentials Contributor
547f7f0a-69c0-4807-bd9e-0321dfb66a84 Azure Device Registry Onboarding
bcd981a7-7f74-457b-83e1-cceb9e632ffe Azure Digital Twins Data Owner
d57506d4-4c8d-48b1-8587-93c323f6a5a3 Azure Digital Twins Data Reader
5bc02df6-6cd5-43fe-ad3d-4c93cf56cc16 Azure IoT Operations Administrator
7b7c71ed-33fa-4ed2-a91a-e56d5da260b5 Azure IoT Operations Onboarding
dfce44e4-17b7-4bd1-a6d1-04996ec95633 Device Provisioning Service Data Contributor
10745317-c249-44a1-a5ce-3a4353c0bbd8 Device Provisioning Service Data Reader
02ca0879-e8e4-47a5-a61e-5c618b76e64a Device Update Administrator
0378884a-3af5-44ab-8323-f5b22f9f3c98 Device Update Content Administrator
d1ee9a80-8b14-47f0-bdc2-f4a351625a7b Device Update Content Reader
e4237640-0e3d-4a46-8fda-70bc94856432 Device Update Deployments Administrator
49e2f5d2-7741-4835-8efa-19e1fe35e47f Device Update Deployments Reader
e9dba6fb-3d52-4cf0-bce3-f06ce71b9e0f Device Update Reader
9c1607d1-791d-4c68-885d-c7b7aaff7c8a Firmware Analysis Admin
2a94a2fd-3c4f-45d1-847d-6585ba88af94 Firmware Analysis Reader
53b2724d-1e51-44fa-b586-bcace0c82609 Firmware Analysis User
4fc6c259-987e-4a07-842e-c321cc9d413f IoT Hub Data Contributor
b447c946-2db7-41ec-983d-d8bf3b1c77e3 IoT Hub Data Reader
4ea46cd5-c1b2-4a8e-910b-273211f9ce47 IoT Hub Registry Contributor
494bdba2-168f-4f31-a0a1-191d2f7c028c IoT Hub Twin Contributor
c031e6a8-4391-4de0-8d69-4706a7ed3729 API Management Developer Portal Content Editor
312a565d-c81f-4fd8-895a-4e21e48d571c API Management Service Contributor
e022efe7-f5ba-4159-bbe4-b44f577e9b61 API Management Service Operator Role
71522526-b88f-4d52-b57f-d31fc3546d0d API Management Service Reader Role
9565a273-41b9-4368-97d2-aeb0c976a9b3 API Management Service Workspace API Developer
d59a3e9c-6d52-4a5a-aeed-6bf3cf0e31da API Management Service Workspace API Product Manager
56328988-075d-4c6a-8766-d93edd6725b6 API Management Workspace API Developer
73c2c328-d004-4c5e-938c-35c6f5679a1f API Management Workspace API Product Manager
0c34c906-8d99-4cb7-8bb7-33f5b0a1a799 API Management Workspace Contributor
ef1c2c96-4a77-49e8-b9a4-6179fe1d2fd2 API Management Workspace Reader
fe86443c-f201-4fc4-9d2a-ac61149fbda0 App Configuration Contributor
5ae67dd6-50cb-40e7-96ff-dc2bfa4b606b App Configuration Data Owner
516239f1-63e1-4d78-a4de-a74fb236a071 App Configuration Data Reader
175b81b9-6e0d-490a-85e4-0d422273c10c App Configuration Reader
ede9aaa3-4627-494e-be13-4aa7c256148d Azure API Center Compliance Manager
c7244dfb-f447-457d-b2ba-3999044d1706 Azure API Center Data Reader
dd24193f-ef65-44e5-8a7e-6fa6e03f7713 Azure API Center Service Contributor
6cba8790-29c5-48e5-bab1-c7541b01cb04 Azure API Center Service Reader
26e0b698-aa6d-4085-9386-aadae190014d Azure Relay Listener
2787bf04-f1f5-4bfe-8383-c8a24483ee38 Azure Relay Owner
26baccc8-eea7-41f1-98f4-1762cc7f685d Azure Relay Sender
0b962ed2-6d56-471c-bd5f-3477d83a7ba4 Azure Resource Notifications System Topics Subscriber
090c5cfd-751d-490a-894a-3ce6f1109419 Azure Service Bus Data Owner
4f6d3b9b-027b-4f4c-9142-0e5a2a2247e0 Azure Service Bus Data Receiver
69a216fc-b8fb-44d8-bc22-1f3c2cd27a39 Azure Service Bus Data Sender
5e3c6656-6cfa-4708-81fe-0de47ac73342 BizTalk Contributor
8a90fa6b-6997-4a07-8a95-30633a7c97b9 DeID Batch Data Owner
b73a14ee-91f5-41b7-bd81-920e12466be9 DeID Batch Data Reader
78e4b983-1a0b-472e-8b7d-8d770f7c5890 DeID Data Owner
bb6577c4-ea0a-40b2-8962-ea18cb8ecd4e DeID Realtime Data User
58a3b984-7adf-4c20-983a-32417c86fbc8 DICOM Data Owner
e89c7a3c-2f64-4fa1-a847-3e4c9ba4283a DICOM Data Reader
0ad04412-c4d5-4796-b79c-f76d14c8d402 Durable Task Data Contributor
d6a5505f-6ebb-45a4-896e-ac8274cfc0ac Durable Task Data Reader
80d0d6b0-f522-40a4-8886-a5a11720c375 Durable Task Worker
1e241071-0855-49ea-94dc-649edcd759de EventGrid Contributor
d5a91429-5739-47e2-a06b-3470a27159e7 EventGrid Data Sender
428e0ff0-5e57-4d9c-a221-2c70d0e0a443 EventGrid EventSubscription Contributor
2414bbcf-6497-4faf-8c65-045460748405 EventGrid EventSubscription Reader
a12b0b94-b317-4dcd-84a8-502ce99884c6 EventGrid TopicSpaces Publisher
4b0f2fd7-60b4-4eca-896f-4435034f8bf5 EventGrid TopicSpaces Subscriber
804db8d3-32c7-4ad4-a975-3f6f90d5f5f5 FHIR Data Bulk Operator
5a1fc7df-4bf1-4951-a576-89034ee01acd FHIR Data Contributor
a1705bd2-3a8f-45a5-8683-466fcfd5cc24 FHIR Data Converter
3db33094-8700-4567-8da5-1501d4e7e843 FHIR Data Exporter
4465e953-8ced-4406-a58e-0f6e3f3b530b FHIR Data Importer
4c8d0bbc-75d3-4935-991f-5f3c56d81508 FHIR Data Reader
3f88fce4-5892-4214-ae73-ba5294559913 FHIR Data Writer
4ba50f17-9666-485c-a643-ff00808643f0 FHIR SMART User
a41e2c5b-bd99-4a07-88f4-9bf657a760b8 Integration Service Environment Contributor
c7aa55d3-1abb-444a-a5ca-5e51e485d6ec Integration Service Environment Developer
03a6d094-3444-4b3d-88af-7477090a9e5e Intelligent Systems Account Contributor
87a39d53-fc1b-424a-814c-f7e04687dc9e Logic App Contributor
515c2055-d9d4-4321-b1b9-bd0c9a0f79fe Logic App Operator
ad710c24-b039-4e85-a019-deb4a06e8570 Logic Apps Standard Contributor
523776ba-4eb2-4600-a3c8-f2dc93da4bdb Logic Apps Standard Developer
b70c96e9-66fe-4c09-b6e7-c98e69c98555 Logic Apps Standard Operator
4accf36b-2c05-432f-91c8-5c532dff4c73 Logic Apps Standard Reader
188a0f2f-5c9e-469b-ae67-2aa5ce574b94 Scheduler Job Collections Contributor
82200a5b-e217-47a5-b665-6d8765ee745b Services Hub Operator
eeaeda52-9324-47f6-8069-5d5bade478b2 Domain Services Contributor
361898ef-9ed1-48c2-849c-a832951106bb Domain Services Reader
e40ec5ca-96e0-45a2-b4ff-59039f2c2b59 Managed Identity Contributor
f1a07417-d97a-45cb-824c-7a7467783830 Managed Identity Operator
0f37683f-2463-46b6-9ce7-9b788b988ba2 App Compliance Automation Administrator
ffc6bbe0-e443-4c3b-bf54-26581bb2f78e App Compliance Automation Reader
bbf86eb8-f7b4-4cce-96e4-18cddf81d86e Attestation Contributor
fd1bd22b-8476-40bc-a0bc-69b95687b9f3 Attestation Reader
00482a5a-887f-4fb3-b363-3b7fe8e74483 Key Vault Administrator
db79e9a7-68ee-4b58-9aeb-b90e7c24fcba Key Vault Certificate User
a4417e6f-fecd-4de8-b567-7b0420556985 Key Vault Certificates Officer
f25e0fa2-a7c8-4377-a976-54943a77a395 Key Vault Contributor
14b46e9e-c2b7-41b4-b07b-48a6ebf60603 Key Vault Crypto Officer
e147488a-f6f5-4113-8e2d-b22465e65bf6 Key Vault Crypto Service Encryption User
08bbd89e-9f13-488c-ac41-acfcb10c90ab Key Vault Crypto Service Release User
12338af0-0e69-4776-bea7-57ae8d297424 Key Vault Crypto User
8b54135c-b56d-4d72-a534-26097cfdc8d8 Key Vault Data Access Administrator
21090545-7ca7-4776-b22c-e363652d74d2 Key Vault Reader
b86a8fe4-44ce-4948-aee5-eccb2c155cd7 Key Vault Secrets Officer
4633458b-17de-408a-b874-0445c86b69e6 Key Vault Secrets User
28bf596f-4eb7-45ce-b5bc-6cf482fec137 Locks Contributor
18500a29-7fe2-46b2-a342-b16a415e101d Managed HSM contributor
f4c81013-99ee-4d62-a7ee-b3f1f648599a Microsoft Sentinel Automation Contributor
ab8e14d6-4a74-4a29-9ba8-549422addade Microsoft Sentinel Contributor
51d6186e-6489-4900-b93f-92e23144cca5 Microsoft Sentinel Playbook Operator
8d289c81-5878-46d4-8554-54e1e3d8b5cb Microsoft Sentinel Reader
3e150937-b8fe-4cfb-8069-0eaf05ecd056 Microsoft Sentinel Responder
fb1c8493-542b-48eb-b624-b4c8fea62acd Security Admin
612c2aa1-cb24-443b-ac28-3ab7272de6f5 Security Assessment Contributor
e3d13bf0-dd5a-482e-ba6b-9b8433878d10 Security Manager (Legacy)
39bc4728-0917-49c7-9d2c-d95423bc2eb4 Security Reader
7c2e40b7-25eb-482a-82cb-78ba06cb46d5 Chaos Studio Experiment Contributor
1a40e87e-6645-48e0-b27a-0b115d849a20 Chaos Studio Operator
29e2da8a-229c-4157-8ae8-cc72fc506b74 Chaos Studio Reader
59a618e3-3c9a-406e-9f03-1a20dd1c55f1 Chaos Studio Target Contributor
eb960402-bf75-4cc3-8d68-35b34f960f72 Deployment Environments Reader
18e40d4e-8d2e-438d-97e1-9528336e149c Deployment Environments User
45d50f46-0b78-4001-a660-4198cbe8cd05 DevCenter Dev Box User
4c6569b6-f23e-4295-9b90-bd4cc4ff3292 DevCenter Owner
331c37c6-af14-46d9-b9f4-e1909e1b95a0 DevCenter Project Admin
76153a9e-0edb-49bc-8e01-93c47e6b5180 DevOps Infrastructure Contributor
76283e04-6283-4c54-8f91-bcf1374a3c64 DevTest Labs User
ce40b423-cede-4313-a93f-9b28290b72e1 Lab Assistant
5daaa2af-1fe8-407c-9122-bba179798270 Lab Contributor
b97fb8bc-a8b2-4522-a38b-dd33c7e65ead Lab Creator
a36e6959-b6be-4b12-8e9f-ef4b474d304d Lab Operator
f69b8690-cc87-41d6-b77a-a4bc3c0a966f Lab Services Contributor
2a5c394f-5eb7-4d4f-9c8e-e8eae39faebc Lab Services Reader
749a398d-560b-491b-bb21-08924219302e Load Test Contributor
45bb0b16-2f0c-4e78-afaa-a07599b003f6 Load Test Owner
3ae3fb29-0000-4ccd-bf80-542e7b26e081 Load Test Reader
78cf819f-0969-4ebe-8759-015c6efcd5bf Playwright Workspace Contributor
45265627-32f7-4da4-9ab0-b1cb0e9ec70b Playwright Workspace Owner
19d36063-d00b-4ea5-a1ac-a7c4926a0b78 Playwright Workspace Reader
7859c0b0-0bb9-4994-bd12-cd529af7d646 Azure Migrate Decide and Plan Expert
1cfa4eac-9a23-481c-a793-bfb6958e836b Azure Migrate Execute Expert
fd8ea4d5-6509-4db0-bada-356ab233b4fa Azure Migrate Owner
ba480ccd-6499-4709-b581-8f38bb215c63 Azure Migrate Service Reader
1cfa4eac-9a23-481c-a793-bfb6958e836c Azure Local Migrate Execute Expert
fd8ea4d5-6509-4db0-bada-356ab233b4fb Azure Local Migrate Owner
5d5dddae-e124-4753-972d-aae60b37deb4 Migrate Arc Discovery Reader - Preview
ae349356-3a1b-4a5e-921d-050484c6347e Application Insights Component Contributor
08954f03-6346-4c2e-81c0-ec3a5cfae23b Application Insights Snapshot Debugger
5c2d7e57-b7c2-4d8a-be4f-82afa42c6e95 Azure Managed Grafana Workspace Contributor
150f5e0c-0603-4f03-8c7f-cf70034c4e90 Data Purger
22926164-76b3-42b3-bc55-97df8dab3e41 Grafana Admin
a79a5197-3a5c-4973-a920-486035ffd60f Grafana Editor
41e04612-9dac-4699-a02b-c82ff2cc3fb5 Grafana Limited Viewer
60921a7e-fef1-4a43-9b16-a26c52ad4769 Grafana Viewer
92aaf0da-9dab-42b6-94a3-d43ce8d16293 Log Analytics Contributor
3b03c2da-16b3-4a49-8834-0f8130efdd3b Log Analytics Data Reader
73c42c96-874c-492b-b04d-ab87d138a893 Log Analytics Reader
749f88d5-cbae-40b8-bcfc-e573ddc772fa Monitoring Contributor
3913510d-42f4-4e42-8a64-420c390055eb Monitoring Metrics Publisher
47be4a87-7950-4631-9daf-b664a405f074 Monitoring Policy Contributor
43d0d8ad-25c7-4714-9337-8ba259a9fe05 Monitoring Reader
1a928ab0-1fee-43cf-9266-f9d8c22a8ddb Service Health Security Reader
e8ddcd69-c73f-4f9f-9844-4100522f16ad Workbook Contributor
b279062a-9be3-42a0-92ae-8b3cf002ec4d Workbook Reader
6b534d80-e337-47c4-864f-140f5c7f593d Advisor Recommendations Contributor (Assessments and Reviews)
8aac15f0-d885-4138-8afa-bfb5872f7d13 Advisor Reviews Contributor
c64499e0-74c3-47ad-921c-13865957895c Advisor Reviews Reader
f353d9bd-d4a6-484e-a77a-8050b599b867 Automation Contributor
4fe576fe-1146-4730-92eb-48519fa6bf9f Automation Job Operator
d3881f73-407a-4167-8283-e981cbba0404 Automation Operator
5fb5aef8-1081-4b8e-bb16-9d5d0385bab5 Automation Runbook Operator
7b0c7e81-271f-4c71-90bf-e30bdfdbc2f7 Azure Center for SAP solutions administrator
05352d14-a920-4328-a0de-4cbe7430e26b Azure Center for SAP solutions reader
aabbc5dd-1af0-458b-a942-81af88f9c138 Azure Center for SAP solutions service role
b64e21ea-ac4e-4cdf-9dc9-5b892992bee7 Azure Connected Machine Onboarding
cd570a14-e51a-42ad-bac8-bafd67325302 Azure Connected Machine Resource Administrator
f5819b54-e033-4d82-ac66-4fec3cbf3f4c Azure Connected Machine Resource Manager
4dae6930-7baf-46f5-909e-0383bc931c46 Azure Customer Lockbox Approver for Subscription
fa23ad8b-c56e-40d8-ac0c-ce449e1d2c64 Billing Reader
41077137-e803-4205-871c-5a86e6a753b4 Blueprint Contributor
437d2ced-4a38-4302-8479-ed2bcb43d090 Blueprint Operator
fa0d39e6-28e5-40cf-8521-1eb320653a4c Carbon Optimization Reader
434105ed-43f6-45c7-a02f-909b2ba83430 Cost Management Contributor
72fafb9e-0641-4937-9268-a91bfd8191a3 Cost Management Reader
34013b0a-565b-43aa-8755-1b7c286f6cf7 Essential Machine Management Administrator
350f8d15-c687-4448-8ae1-157740a3936d Hierarchy Settings Administrator
641177b8-a67a-45b9-a033-47bc880bb21e Managed Application Contributor Role
c7393b34-138c-406f-901b-d8cf2b17e6ae Managed Application Operator Role
b9331d33-8a36-4f8c-b097-4f54124fdb44 Managed Application Publisher Operator
91c1777a-f3dc-4fae-b103-61d183457e46 Managed Services Registration assignment Delete Role
5d58bcaf-24a5-4b20-bdb6-eed9f69fbe4c Management Group Contributor
ac63b705-f282-497d-ac71-919bf39d939d Management Group Reader
5d28c62d-5b37-4476-8438-e587778df237 New Relic APM Account Contributor
66bb4e9e-b016-4a94-8249-4c0511c2be84 Policy Insights Data Writer (Preview)
0e5f05e5-9ab9-446b-b98d-1e2157c94125 Quota Request Operator
f7b75c60-3036-4b75-91c3-6b41c27c1689 Reservation Purchaser
582fc458-8989-419f-a480-75249bc5db7e Reservations Reader
36243c78-bf99-498c-9df9-86d9f8d28608 Resource Policy Contributor
3d24a3a0-c154-4f6f-a5ed-adc8e01ddb74 Savings plan Purchaser
cd08ab90-6b14-449c-ad9a-8f8e549482c6 Scheduled Patching Contributor
4e50c84c-c78e-4e37-b47e-e60ffea0a775 Service Group Administrator
32e6a4ec-6095-4e37-b54b-12aa350ba81f Service Group Contributor
de754d53-652d-4c75-a67f-1e48d8b49c97 Service Group Reader
6670b86e-a3f7-4917-ac9b-5d6ab1be4567 Site Recovery Contributor
494ae006-db33-4328-bf46-533a6560a3ca Site Recovery Operator
dbaa88c4-0c30-4179-9fb3-46319faa6149 Site Recovery Reader
e79298df-d852-4c6d-84f9-5d13249d1e55 SRE Agent Administrator
a4b156ac-253f-4a1a-9851-96d62b71b047 SRE Agent Reader
2d84a65a-63b2-4343-bbb6-31105d857bc1 SRE Agent Standard User
cfd33db0-3dd1-45e3-aa9d-cdbdf3b6f24e Support Request Contributor
4a9ae827-6dc8-4573-8ac7-8239d42aa03f Tag Contributor
1c9b6475-caf0-4164-b5a1-2142a7116f4b Template Spec Contributor
392ae280-861d-42bd-9ea5-08ee6d83b80e Template Spec Reader
f6e92014-8af2-414d-9948-9b1abf559285 Arc Gateway Manager
a92dfd61-77f9-4aec-a531-19858b406c87 Azure Arc ScVmm Administrator role
c0781e91-8102-4553-8951-97c6d4243cda Azure Arc ScVmm Private Cloud User
6aac74c4-6311-40d2-bbdd-7d01e7c6e3a9 Azure Arc ScVmm Private Clouds Onboarding
e582369a-e17b-42a5-b10c-874c387c530b Azure Arc ScVmm VM Contributor
7b1f81f9-4196-4058-8aae-762e593270df Azure Resource Bridge Deployment Role
bda0d508-adf1-4af0-9c28-88919fc3ae06 Azure Stack HCI Administrator
c99c945f-8bd1-4fb1-a903-01460aae6068 Azure Stack HCI Connected InfraVMs
865ae368-6a45-4bd1-8fbf-0d5151f56fc1 Azure Stack HCI Device Management Role
874d1c73-6003-4e60-a13a-cb31ea190a85 Azure Stack HCI VM Contributor
4b3fe76c-f777-4d24-a2d7-b027b0f7b273 Azure Stack HCI VM Reader
6f12a6df-dd06-4f3e-bcb1-ce8be600526a Azure Stack Registration Owner
48b40c6e-82e0-4eb3-90d5-19e40f49b624 Hybrid Server Resource Administrator
]]

-- roles in entra, which was called azure ad
M.entra_roles = [[
db506228-d27e-4b7d-95e5-295956d6615f Agent ID Administrator
adb2368d-a9be-41b5-8667-d96778e081b0 Agent ID Developer
6b942400-691f-4bf0-9d12-d8a254a2baf5 Agent Registry Administrator
d2562ede-74db-457e-a7b6-544e236ebb61 AI Administrator
1fe13547-53f6-408d-ac04-7f8eed167b38 AI Reader
9b895d92-2cd3-44c7-9d02-a6ac2d5ea5c3 Application Administrator
cf1c38e5-3621-4004-a7cb-879624dced7c Application Developer
9c6df0f2-1e7c-4dc3-b195-66dfbd24aa8f Attack Payload Author
c430b396-e693-46cc-96f3-db01bf8bb62a Attack Simulation Administrator
58a13ea3-c632-46ae-9ee0-9c0d43cd7f3d Attribute Assignment Administrator
ffd52fa5-98dc-465c-991d-fc073eb59f8f Attribute Assignment Reader
8424c6f0-a189-499e-bbd0-26c1753c96d4 Attribute Definition Administrator
1d336d2c-4ae8-42ef-9711-b3604ce3fc2c Attribute Definition Reader
5b784334-f94b-471a-a387-e7219fc49ca2 Attribute Log Administrator
9c99539d-8186-4804-835f-fd51ef9e2dcd Attribute Log Reader
ecb2c6bf-0ab6-418e-bd87-7986f8d63bbe Attribute Provisioning Administrator
422218e4-db15-4ef9-bbe0-8afb41546d79 Attribute Provisioning Reader
c4e39bd9-1100-46d3-8c65-fb160da0071f Authentication Administrator
25a516ed-2fa0-40ea-a2d0-12923a21473a Authentication Extensibility Administrator
0b00bede-4072-4d22-b441-e7df02a1ef63 Authentication Extensibility Password Administrator
0526716b-113d-4c15-b2c8-68e3c22b9f80 Authentication Policy Administrator
e3973bdf-4987-49ae-837a-ba8e231c7286 Azure DevOps Administrator
7495fdc4-34c4-4d15-a289-98788ce399fd Azure Information Protection Administrator
aaf43236-0c0d-4d5f-883a-6955382ac081 B2C IEF Keyset Administrator
3edaf663-341e-4475-9f94-5c398ef6c070 B2C IEF Policy Administrator
b0f54661-2d74-4c50-afa3-1ec803f12efe Billing Administrator
892c5842-a9a6-463a-8041-72aa08ca3cf6 Cloud App Security Administrator
158c047a-c907-4556-b7ef-446551a6b5f7 Cloud Application Administrator
7698a772-787b-4ac8-901f-60d6b08affd2 Cloud Device Administrator
17315797-102d-40b4-93e0-432062caca18 Compliance Administrator
e6d1a23a-da11-4be4-9570-befc86d067a7 Compliance Data Administrator
b1be1c3e-b65d-4f19-8427-f6fa0d97feb9 Conditional Access Administrator
fc8ad4e2-40e4-4724-8317-bcda7503ecbf Customer Delegated Admin Relationship Administrator
5c4f9dcd-47dc-4cf7-8c9a-9e4207cbfc91 Customer Lockbox Access Approver
38a96431-2bdf-4b4c-8b6e-5d3d8abac1a4 Desktop Analytics Administrator
88d8e3e3-8f55-4a1e-953a-9b9898b8876b Directory Readers
d29b2b05-8046-44ba-8758-1e26182fcf32 Directory Synchronization Accounts
9360feb5-f418-4baa-8175-e2a00bac4301 Directory Writers
8329153b-31d0-4727-b945-745eb3bc5f31 Domain Name Administrator
e93e3737-fa85-474a-aee4-7d3fb86510f3 Dragon Administrator
44367163-eba1-44c3-98af-f5787879f96a Dynamics 365 Administrator
963797fb-eb3b-4cde-8ce3-5878b3f32a3f Dynamics 365 Business Central Administrator
3f1acade-1e04-4fbc-9b69-f0302cd84aef Edge Administrator
b6a27b2b-f905-4b2e-81b5-0d90e0ef1fdb Entra Backup Administrator
f42252d9-5400-4d7b-b9ef-cc582dbb8577 Entra Backup Reader
58f930cc-fcf4-4152-852c-1d7dbf502139 Entra SOC Identity Responder
29232cdf-9323-42fd-ade2-1d097af3e4de Exchange Administrator
49eb8f75-97e9-4e37-9b2b-6c3ebfcffa31 Exchange Backup Administrator
31392ffb-586c-42d1-9346-e59415a2cc4e Exchange Recipient Administrator
dd13091a-6207-4fc0-82ba-3641e056ab95 Extended Directory User Administrator
6e591065-9bad-43ed-90f3-e9424366d2f0 External ID User Flow Administrator
0f971eea-41eb-4569-a71e-57bb8a3eff1e External ID User Flow Attribute Administrator
be2f45a1-457d-42af-a067-6ec1fa63bc45 External Identity Provider Administrator
a9ea8996-122f-4c74-9520-8edcd192826c Fabric Administrator
62e90394-69f5-4237-9190-012177145e10 Global Administrator
f2ef992c-3afb-46b9-b7cf-a126ee74c451 Global Reader
ac434307-12b9-4fa1-a708-88bf58caabc1 Global Secure Access Administrator
843318fb-79a6-4168-9e6f-aa9a07481cc4 Global Secure Access Log Reader
fdd7a751-b60b-444a-984c-02652fe8fa1c Groups Administrator
95e79109-95c0-4d8e-aee3-d01accf2d47b Guest Inviter
729827e3-9c14-49f7-bb1b-9608f156bbb8 Helpdesk Administrator
8ac3fc64-6eca-42ea-9e69-59f4c7b60eb2 Hybrid Identity Administrator
45d8d3c5-c802-45c6-b32a-1d70b5e1e86e Identity Governance Administrator
eb1f4a8d-243a-41f0-9fbd-c7cdf6c5ef7c Insights Administrator
25df335f-86eb-4119-b717-0ff02de207e9 Insights Analyst
31e939ad-9672-4796-9c2e-873181342d2d Insights Business Leader
3a2c62db-5318-420d-8d74-23affee5d9d5 Intune Administrator
2ea5ce4c-b2d8-4668-bd81-3680bd2d227a IoT Device Administrator
74ef975b-6605-40af-a5d2-b9539d836353 Kaizala Administrator
b5a8dcf3-09d5-43a9-a639-8e29ef291470 Knowledge Administrator
744ec460-397e-42ad-a462-8b3f9747a02c Knowledge Manager
4d6ac14f-3453-41d0-bef9-a3e0c569773a License Administrator
59d46f88-662b-457b-bceb-5c3809e5908f Lifecycle Workflows Administrator
ac16e43d-7b2d-40e0-ac05-243ff356ab5b Message Center Privacy Reader
790c1fb9-7f7d-4f88-86a1-ef1f95c05c1b Message Center Reader
1707125e-0aa2-4d4d-8655-a7c786c76a25 Microsoft 365 Backup Administrator
8c8b803f-96e1-4129-9349-20738d9f9652 Microsoft 365 Migration Administrator
9f06204d-73c1-4d4c-880a-6edb90606fd8 Microsoft Entra Joined Device Local Administrator
ee67aa9c-e510-4759-b906-227085a7fd4d Microsoft Graph Data Connect Administrator
1501b917-7653-4ff9-a4b5-203eaf33784f Microsoft Hardware Warranty Administrator
281fe777-fb20-4fbb-b7a3-ccebce5b0d96 Microsoft Hardware Warranty Specialist
d37c8bed-0711-4417-ba38-b4abe66ce4c2 Network Administrator
2b745bdf-0803-4d80-aa65-822c4493daac Office Apps Administrator
92ed04bf-c94a-4b82-9729-b799a7a4c178 Organizational Branding Administrator
9d70768a-0cbc-4b4c-aea3-2e124b2477f4 Organizational Data Source Administrator
e48398e2-f4bb-4074-8f31-4586725e205b Organizational Messages Approver
507f53e4-4e52-4077-abd3-d2e1558b6ea2 Organizational Messages Writer
4ba39ca4-527c-499a-b93d-d9b492c50246 Partner Tier1 Support
e00e864a-17c5-4a4b-9c06-f5b95a8d5bd8 Partner Tier2 Support
966707d0-3269-4727-9be2-8c3a10f19b9d Password Administrator
024906de-61e5-49c8-8572-40335f1e0e10 People Administrator
af78dc32-cf4d-46f9-ba4e-4428526346b5 Permissions Management Administrator
78b0ccd1-afc2-4f92-9116-b41aedd09592 Places Administrator
11648597-926c-4cf3-9c36-bcebb0ba8dcc Power Platform Administrator
644ef478-e28f-4e28-b9dc-3fdde9aa0b1f Printer Administrator
e8cef6f1-e4bd-4ea8-bc07-4b8d950f4477 Printer Technician
7be44c8a-adaf-4e2a-84d6-ab2649e08a13 Privileged Authentication Administrator
e8611ab8-c189-46e8-94e1-60213ab1f814 Privileged Role Administrator
3f04f91a-4ad7-4bd3-bcfa-49882ea1a88a Purview Workload Content Administrator
e07494ad-1654-4dd2-922e-6f81a71bf00f Purview Workload Content Reader
02d5655b-c1cf-4e5f-98da-5fb919085bf6 Purview Workload Content Writer
4a5d8f65-41da-4de4-8968-e035b65339cf Reports Reader
c0c46a03-c257-4f91-ab71-3c7e59c89d97 Resource Policy Administrator
1dae4b79-8aea-40ab-9ad0-30d3ab1fa9c1 Resource Policy Evaluator
311877b7-9a2e-4337-81c2-068a250eaa22 Resource Policy Reader
0964bb5e-9bdb-4d7b-ac29-58e794862a40 Search Administrator
8835291a-918c-4fd7-a9ce-faa49f0cf7d9 Search Editor
194ae4cb-b126-40b2-bd5b-6091b380977d Security Administrator
5f2222b1-57c3-48ba-8ad5-d4759f1fde6f Security Operator
5d6b6bb7-de71-4623-b4af-96380a352509 Security Reader
f023fd81-a637-4b56-95fd-791ac0226033 Service Support Administrator
f28a1f50-f6e7-4571-818b-6a12f2af6b6c SharePoint Administrator
99009c4a-3b3f-4957-82a9-9d35e12db77e SharePoint Advanced Management Administrator
9d3e04ba-3ee4-4d1b-a3a7-9aef423a09be SharePoint Backup Administrator
1a7d78b6-429f-476b-b8eb-35fb715fffd4 SharePoint Embedded Administrator
75941009-915a-4869-abe7-691bff18279e Skype for Business Administrator
69091246-20e8-4a56-aa4d-066075b2a7a8 Teams Administrator
baf37b3a-610e-45da-9e62-d9d1e5e8914b Teams Communications Administrator
f70938a0-fc10-4177-9e90-2178f8765737 Teams Communications Support Engineer
fcf91098-03e3-41a9-b5ba-6f0ec8188a12 Teams Communications Support Specialist
3d762c5a-1b6c-493f-843e-55a3b42923d4 Teams Devices Administrator
2fe872fb-daa8-4afc-8f6c-53c4565cfef4 Teams External Collaboration Administrator
1076ac91-f3d9-41a7-a339-dcdf5f480acc Teams Reader
aa38014f-0993-46e9-9b45-30501a20909d Teams Telephony Administrator
112ca1a2-15ad-4102-995e-45b0bc479a6a Tenant Creator
1981f584-96e9-4a6f-95b0-f522373f8fae Tenant Governance Administrator
e0a4caa6-fe82-443f-b92f-d87341d17b2e Tenant Governance Reader
b8e31d83-1534-480f-9b10-0338ded51b7e Tenant Governance Relationship Administrator
124577f8-48ed-456a-839f-13b419002e33 Tenant Governance Relationship Reader
75934031-6c7e-415a-99d7-48dbd49e875e Usage Summary Reports Reader
fe930be7-5e62-47db-91af-98c3a49a38b1 User Administrator
27460883-1df1-4691-b032-3b79643e5e63 User Experience Success Manager
e300d9e7-4a2b-4295-9eff-f1c78b36cc98 Virtual Visits Administrator
0ec3f692-38d6-4d14-9e69-0377ca7797ad Viva Glint Tenant Administrator
92b086b3-e367-4ef2-b869-1de128fb986e Viva Goals Administrator
87761b17-1ed2-4af3-9acd-92a150038160 Viva Pulse Administrator
11451d60-acb2-45eb-a7d6-43d0f0125c13 Windows 365 Administrator
32696413-001a-46ae-978c-ce0f6b3620d2 Windows Update Deployment Administrator
810a2642-a034-447f-a5e8-41beaa378541 Yammer Administrator
]]

-- the four digits in 0000180f-0000-1000-8000-00805f9b34fb
M.bluetooth = [[
1233 Deprecated Fast Pair Model ID
1234 Deprecated Fast Pair Key-based Pairing
1235 Deprecated Fast Pair Passkey
1236 Deprecated Fast Pair Account Key
1237 Deprecated Fast Pair Data
1524 Throughput Characteristic
1800 Generic Access
1801 Generic Attribute
1802 Immediate Alert
1803 Link Loss
1804 Tx Power
1805 Current Time Service
1806 Reference Time Update Service
1807 Next DST Change Service
1808 Glucose
1809 Health Thermometer
180a Device Information
180d Heart Rate
180e Phone Alert Status Service
180f Battery Service
1810 Blood Pressure
1811 Alert Notification Service
1812 Human Interface Device
1813 Scan Parameters
1814 Running Speed and Cadence
1815 Automation IO
1816 Cycling Speed and Cadence
1818 Cycling Power
1819 Location and Navigation
181a Environmental Sensing
181b Body Composition
181c User Data
181d Weight Scale
181e Bond Management Service
181f Continuous Glucose Monitoring
1820 Internet Protocol Support Service
1821 Indoor Positioning
1822 Pulse Oximeter Service
1823 HTTP Proxy
1824 Transport Discovery
1825 Object Transfer Service
1826 Fitness Machine
1827 Mesh Provisioning Service
1828 Mesh Proxy Service
1829 Reconnection Configuration
183a Insulin Delivery
183b Binary Sensor
183c Emergency Configuration
183e Physical Activity Monitor
1843 Audio Input Control
1844 Volume Control
1845 Volume Offset Control
1846 Coordinated Set Identification
1847 Device Time
1848 Media Control
1849 Generic Media Control
184a Constant Tone Extension
184b Telephone Bearer
184c Generic Telephone Bearer
184d Microphone Control
184e Audio Stream Control
184f Broadcast Audio Scan
1850 Published Audio Capabilities
1851 Basic Audio Announcement
1852 Broadcast Audio Announcement
1853 Common Audio
1854 Hearing Access
1855 Telephony and Media Audio
1856 Public Broadcast Announcement
1857 Electronic Shelf Label
1858 Gaming Audio
1859 Mesh Proxy Solicitation
185b Ranging Service (RAS)
1860 Tire Pressure Monitoring System Service
2900 Characteristic Extended Properties
2901 Characteristic User Descriptor
2902 Client Characteristic Configuration
2903 Server Characteristic Configuration
2904 Characteristic Presentation Format
2905 Characteristic Aggregate Format
2906 Valid Range
2907 External Report Reference
2908 Report Reference
2909 Number of Digitals
290a Value Trigger Setting
290b Environmental Sensing Configuration
290c Environmental Sensing Measurement
290d Environmental Sensing Trigger Setting
290e Time Trigger Setting
290f Complete BR-EDR Transport Block Data
2910 Observation Schedule
2911 Valid Range and Accuracy
2a00 Device Name
2a01 Appearance
2a02 Peripheral Privacy Flag
2a03 Reconnection Address
2a04 Peripheral Preferred Connection Parameters
2a05 Service Changed
2a06 Alert Level
2a07 Tx Power Level
2a08 Date Time
2a09 Day of Week
2a0a Day Date Time
2a0b Exact Time 100
2a0c Exact Time 256
2a0d DST Offset
2a0e Time Zone
2a0f Local Time Information
2a10 Secondary Time Zone
2a11 Time with DST
2a12 Time Accuracy
2a13 Time Source
2a14 Reference Time Information
2a15 Time Broadcast
2a16 Time Update Control Point
2a17 Time Update State
2a18 Glucose Measurement
2a19 Battery Level
2a1a Battery Power State
2a1b Battery Level State
2a1c Temperature Measurement
2a1d Temperature Type
2a1e Intermediate Temperature
2a1f Temperature Celsius
2a20 Temperature Fahrenheit
2a21 Measurement Interval
2a22 Boot Keyboard Input Report
2a23 System ID
2a24 Model Number String
2a25 Serial Number String
2a26 Firmware Revision String
2a27 Hardware Revision String
2a28 Software Revision String
2a29 Manufacturer Name String
2a2a IEEE 11073-20601 Regulatory Certification Data List
2a2b Current Time
2a2c Magnetic Declination
2a2f Position 2D
2a30 Position 3D
2a31 Scan Refresh
2a32 Boot Keyboard Output Report
2a33 Boot Mouse Input Report
2a34 Glucose Measurement Context
2a35 Blood Pressure Measurement
2a36 Intermediate Cuff Pressure
2a37 Heart Rate Measurement
2a38 Body Sensor Location
2a39 Heart Rate Control Point
2a3a Removable
2a3b Service Required
2a3c Scientific Temperature Celsius
2a3d String
2a3e Network Availability
2a3f Alert Status
2a40 Ringer Control point
2a41 Ringer Setting
2a42 Alert Category ID Bit Mask
2a43 Alert Category ID
2a44 Alert Notification Control Point
2a45 Unread Alert Status
2a46 New Alert
2a47 Supported New Alert Category
2a48 Supported Unread Alert Category
2a49 Blood Pressure Feature
2a4a HID Information
2a4b Report Map
2a4c HID Control Point
2a4d Report
2a4e Protocol Mode
2a4f Scan Interval Window
2a50 PnP ID
2a51 Glucose Feature
2a52 Record Access Control Point
2a53 RSC Measurement
2a54 RSC Feature
2a55 SC Control Point
2a56 Digital
2a57 Digital Output
2a58 Analog
2a59 Analog Output
2a5a Aggregate
2a5b CSC Measurement
2a5c CSC Feature
2a5d Sensor Location
2a5e PLX Spot-Check Measurement
2a5f PLX Continuous Measurement Characteristic
2a60 PLX Features
2a62 Pulse Oximetry Control Point
2a63 Cycling Power Measurement
2a64 Cycling Power Vector
2a65 Cycling Power Feature
2a66 Cycling Power Control Point
2a67 Location and Speed Characteristic
2a68 Navigation
2a69 Position Quality
2a6a LN Feature
2a6b LN Control Point
2a6c Elevation
2a6d Pressure
2a6e Temperature
2a6f Humidity
2a70 True Wind Speed
2a71 True Wind Direction
2a72 Apparent Wind Speed
2a73 Apparent Wind Direction
2a74 Gust Factor
2a75 Pollen Concentration
2a76 UV Index
2a77 Irradiance
2a78 Rainfall
2a79 Wind Chill
2a7a Heat Index
2a7b Dew Point
2a7d Descriptor Value Changed
2a7e Aerobic Heart Rate Lower Limit
2a7f Aerobic Threshold
2a80 Age
2a81 Anaerobic Heart Rate Lower Limit
2a82 Anaerobic Heart Rate Upper Limit
2a83 Anaerobic Threshold
2a84 Aerobic Heart Rate Upper Limit
2a85 Date of Birth
2a86 Date of Threshold Assessment
2a87 Email Address
2a88 Fat Burn Heart Rate Lower Limit
2a89 Fat Burn Heart Rate Upper Limit
2a8a First Name
2a8b Five Zone Heart Rate Limits
2a8c Gender
2a8d Heart Rate Max
2a8e Height
2a8f Hip Circumference
2a90 Last Name
2a91 Maximum Recommended Heart Rate
2a92 Resting Heart Rate
2a93 Sport Type for Aerobic and Anaerobic Thresholds
2a94 Three Zone Heart Rate Limits
2a95 Two Zone Heart Rate Limit
2a96 VO2 Max
2a97 Waist Circumference
2a98 Weight
2a99 Database Change Increment
2a9a User Index
2a9b Body Composition Feature
2a9c Body Composition Measurement
2a9d Weight Measurement
2a9e Weight Scale Feature
2a9f User Control Point
2aa0 Magnetic Flux Density - 2D
2aa1 Magnetic Flux Density - 3D
2aa2 Language
2aa3 Barometric Pressure Trend
2aa4 Bond Management Control Point
2aa5 Bond Management Features
2aa6 Central Address Resolution
2aa7 CGM Measurement
2aa8 CGM Feature
2aa9 CGM Status
2aaa CGM Session Start Time
2aab CGM Session Run Time
2aac CGM Specific Ops Control Point
2aad Indoor Positioning Configuration
2aae Latitude
2aaf Longitude
2ab0 Local North Coordinate
2ab1 Local East Coordinate
2ab2 Floor Number
2ab3 Altitude
2ab4 Uncertainty
2ab5 Location Name
2ab6 URI
2ab7 HTTP Headers
2ab8 HTTP Status Code
2ab9 HTTP Entity Body
2aba HTTP Control Point
2abb HTTPS Security
2abc TDS Control Point
2abd OTS Feature
2abe Object Name
2abf Object Type
2ac0 Object Size
2ac1 Object First-Created
2ac2 Object Last-Modified
2ac3 Object ID
2ac4 Object Properties
2ac5 Object Action Control Point
2ac6 Object List Control Point
2ac7 Object List Filter
2ac8 Object Changed
2ac9 Resolvable Private Address Only
2acc Fitness Machine Feature
2acd Treadmill Data
2ace Cross Trainer Data
2acf Step Climber Data
2ad0 Stair Climber Data
2ad1 Rower Data
2ad2 Indoor Bike Data
2ad3 Training Status
2ad4 Supported Speed Range
2ad5 Supported Inclination Range
2ad6 Supported Resistance Level Range
2ad7 Supported Heart Rate Range
2ad8 Supported Power Range
2ad9 Fitness Machine Control Point
2ada Fitness Machine Status
2adb Mesh Provisioning Data In
2adc Mesh Provisioning Data Out
2add Mesh Proxy Data In
2ade Mesh Proxy Data Out
2ae0 Average Current
2ae1 Average Voltage
2ae2 Boolean
2ae3 Chromatic Distance From Planckian
2ae4 Chromaticity Coordinates
2ae5 Chromaticity In CCT And Duv Values
2ae6 Chromaticity Tolerance
2ae7 CIE 13.3-1995 Color Rendering Index
2ae8 Coefficient
2ae9 Correlated Color Temperature
2aea Count 16
2aeb Count 24
2aec Country Code
2aed Date UTC
2aee Electric Current
2aef Electric Current Range
2af0 Electric Current Specification
2af1 Electric Current Statistics
2af2 Energy
2af3 Energy In A Period Of Day
2af4 Event Statistics
2af5 Fixed String 16
2af6 Fixed String 24
2af7 Fixed String 36
2af8 Fixed String 8
2af9 Generic Level
2afa Global Trade Item Number
2afb Illuminance
2afc Luminous Efficacy
2afd Luminous Energy
2afe Luminous Exposure
2aff Luminous Flux
2b00 Luminous Flux Range
2b01 Luminous Intensity
2b02 B02 Mass Flow
2b03 Perceived Lightness
2b04 Percentage 8
2b05 Power
2b06 Power Specification
2b07 Relative Runtime In A Current Range
2b08 Relative Runtime In A Generic Level Range
2b09 Relative Value In A Voltage Range
2b0a Relative Value In An Illuminance Range
2b0b Relative Value In A Period Of Day
2b0c Relative Value In A Temperature Range
2b0d Temperature 8
2b0e Temperature 8 In A Period Of Day
2b0f Temperature 8 Statistics
2b10 Temperature Range
2b11 Temperature Statistics
2b12 Time Decihour 8
2b13 Time Exponential 8
2b14 Time Hour 24
2b15 Time Millisecond 24
2b16 Time Second 16
2b17 Time Second 8
2b18 Voltage
2b19 Voltage Specification
2b1a Voltage Statistics
2b1b Volume Flow
2b1c Chromaticity Coordinate
2b1d RC Feature
2b1e RC Settings
2b1f Reconnection Configuration Control Point
2b20 IDD Status Changed
2b21 IDD Status
2b22 IDD Annunciation Status
2b23 IDD Features
2b24 IDD Status Reader Control Point
2b25 IDD Command Control Point
2b26 IDD Command Data
2b27 IDD Record Access Control Point
2b28 IDD History Data
2b29 Client Supported Features
2b2a Database Hash
2b2b BSS Control Point
2b2c BSS Response
2b2d Emergency ID
2b2e Emergency Text
2b34 Enhanced Blood Pressure Measurement
2b35 Enhanced Intermediate Cuff Pressure
2b36 Blood Pressure Record
2b38 BR-EDR Handover Data
2b39 Bluetooth SIG Data
2b3a Server Supported Features
2b3b Physical Activity Monitor Features
2b3c General Activity Instantaneous Data
2b3d General Activity Summary Data
2b3e CardioRespiratory Activity Instantaneous Data
2b3f CardioRespiratory Activity Summary Data
2b40 Step Counter Activity Summary Data
2b41 Sleep Activity Instantaneous Data
2b42 Sleep Activity Summary Data
2b43 Physical Activity Monitor Control Point
2b44 Activity Current Session
2b45 Physical Activity Session Descriptor
2b46 Preferred Units
2b47 High Resolution Height
2b48 Middle Name
2b49 Stride Length
2b4a Handedness
2b4b Device Wearing Position
2b4c Four Zone Heart Rate Limits
2b4d High Intensity Exercise Threshold
2b4e Activity Goal
2b4f Sedentary Interval Notification
2b50 Caloric Intake
2b51 TMAP Role
2b77 Audio Input State
2b78 Gain Settings Attribute
2b79 Audio Input Type
2b7a Audio Input Status
2b7b Audio Input Control Point
2b7c Audio Input Description
2b7d Volume State
2b7e Volume Control Point
2b7f Volume Flags
2b80 Volume Offset State
2b81 Audio Location
2b82 Volume Offset Control Point
2b83 Audio Output Description
2b84 Set Identity Resolving Key
2b85 Coordinated Set Size
2b86 Set Member Lock
2b87 Set Member Rank
2b8c Carbon Dioxide Concentration
2b8e Device Time Feature
2b8f Device Time Parameters
2b90 Device Time
2b91 Device Time Control Point
2b92 Time Change Log Data
2b93 Media Player Name
2b94 Media Player Icon Object ID
2b95 Media Player Icon URL
2b96 Track Changed
2b97 Track Title
2b98 Track Duration
2b99 Track Position
2b9a Playback Speed
2b9b Seeking Speed
2b9c Current Track Segments Object ID
2b9d Current Track Object ID
2b9e Next Track Object ID
2b9f Parent Group Object ID
2ba0 Current Group Object ID
2ba1 Playing Order
2ba2 Playing Orders Supported
2ba3 Media State
2ba4 Media Control Point
2ba5 Media Control Point Opcodes Supported
2ba6 Search Results Object ID
2ba7 Search Control Point
2ba9 Media Player Icon Object Type
2baa Track Segments Object Type
2bab Track Object Type
2bac Group Object Type
2bad Constant Tone Extension Enable
2bae Advertising Constant Tone Extension Minimum Length
2baf Advertising Constant Tone Extension Minimum Transmit Count
2bb0 Advertising Constant Tone Extension Transmit Duration
2bb1 Advertising Constant Tone Extension Interval
2bb2 Advertising Constant Tone Extension PHY
2bb3 Bearer Provider Name
2bb4 Bearer UCI
2bb5 Bearer Technology
2bb6 Bearer URI Schemes Supported List
2bb7 Bearer Signal Strength
2bb8 Bearer Signal Strength Reporting Interval
2bb9 Bearer List Current Calls
2bba Content Control ID
2bbb Status Flags
2bbc Incoming Call Target Bearer URI
2bbd Call State
2bbe Call Control Point
2bbf Call Control Point Optional Opcodes
2bc0 Termination Reason
2bc1 Incoming Call
2bc2 Call Friendly Name
2bc3 Mute
2bc4 Sink ASE
2bc5 Source ASE
2bc6 ASE Control Point
2bc7 Broadcast Audio Scan Control Point
2bc8 Broadcast Receive State
2bc9 Sink PAC
2bca Sink Audio Locations
2bcb Source PAC
2bcc Source Audio Locations
2bcd Available Audio Contexts
2bce Supported Audio Contexts
2bcf Ammonia Concentration
2bd0 Carbon Monoxide Concentration
2bd1 Methane Concentration
2bd2 Nitrogen Dioxide Concentration
2bd3 Non-Methane Volatile Organic Compounds Concentration
2bd4 Ozone Concentration
2bd5 Particulate Matter - PM1 Concentration
2bd6 Particulate Matter - PM2.5 Concentration
2bd7 Particulate Matter - PM10 Concentration
2bd8 Sulfur Dioxide Concentration
2bd9 Sulfur Hexafluoride Concentration
2bda Hearing Aid Features
2bdb Hearing Aid Preset Control Point
2bdc Active Preset Index
2bdd Stored Health Observations
2bde Fixed String 64
2bdf High Temperature
2be0 High Voltage
2be1 Light Distribution
2be2 Light Output
2be3 Light Source Type
2be4 Noise
2be5 Relative Runtime in a Correlated Color Temperature Range
2be6 Time Second 32
2be7 VOC Concentration
2be8 Voltage Frequency
2be9 Battery Critical Status
2bea Battery Health Status
2beb Battery Health Information
2bec Battery Information
2bed Battery Level Status
2bee Battery Time Status
2bef Estimated Service Date
2bf0 Battery Energy Status
2bf1 Observation Schedule Changed
2bf2 Current Elapsed Time
2bf3 Health Sensor Features
2bf4 GHS Control Point
2bf5 LE GATT Security Levels
2bf6 ESL Address
2bf7 AP Sync Key Material
2bf8 ESL Response Key Material
2bf9 ESL Current Absolute Time
2bfa ESL Display Information
2bfb ESL Image Information
2bfc ESL Sensor Information
2bfd ESL LED Information
2bfe ESL Control Point
2bff UDI for Medical Devices
2c00 GMAP Role
2c01 UGG Features
2c02 UGT Features
2c03 BGS Features
2c04 BGR Features
2c05 Percentage 8 Steps
2c14 RAS Features Characteristic
2c15 Real-time Ranging Data Characteristic
2c16 On-demand Ranging Data Characteristic
2c17 RAS Control Point Characteristic
2c18 Ranging Data Ready Characteristic
2c19 Ranging Data Overwritten Characteristic
2c3b Tire Pressure
2c3c Tire Temperature
2c3d Tire Acceleration
2c3e TPMS Properties
2c3f TPMS Duty Cycle
2c40 TPMS Position
2c41 TPMS Signing Key
fcb2 Location Enabled Advertisement Service
fd0d Blecon Advertising Service
fd6f Exposure Notification Service
fe0f Signify Netherlands B.V. (formerly Philips Lighting) Service
fe2c Fast Pair Service
fe59 Secure DFU Service
feaa Eddystone
febb File Transfer Service by Adafruit
]]

return M
