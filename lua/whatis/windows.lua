-- numbers from windows: why a program crashed, blue screens, updates, logons and what the security log writes down.
-- each line is the number, the name windows has for it (- when it has none), then what it means
return {
  status = [[
00000102 STATUS_TIMEOUT it took too long
00000103 STATUS_PENDING it isn't finished yet. as an exit code it means that the program still runs
40010004 DBG_TERMINATE_PROCESS the program was ended, often because windows shut down or the user logged off
40010005 DBG_CONTROL_C stopped with ctrl+c
80000001 STATUS_GUARD_PAGE_VIOLATION the program touched the page that marks the end of its stack or of a buffer
80000002 STATUS_DATATYPE_MISALIGNMENT a value isn't at an address that is a multiple of its size
80000003 STATUS_BREAKPOINT the program hit a breakpoint and no debugger was there, often because a check inside of it failed
80000004 STATUS_SINGLE_STEP a debugger went one step further
80000005 STATUS_BUFFER_OVERFLOW there's more data than the buffer can hold, so it only got the first part
80000006 STATUS_NO_MORE_FILES the end of a list of files, not a problem
c0000001 STATUS_UNSUCCESSFUL it failed, without saying why
c0000002 STATUS_NOT_IMPLEMENTED this isn't implemented
c0000004 STATUS_INFO_LENGTH_MISMATCH the buffer has the wrong size
c0000005 STATUS_ACCESS_VIOLATION the program touched memory it should not
c0000006 STATUS_IN_PAGE_ERROR a part of the program couldn't be read, often because the disk is broken or the network share is gone
c0000008 STATUS_INVALID_HANDLE the program used something that is closed already or never got opened
c000000d STATUS_INVALID_PARAMETER an argument that isn't allowed
c000000e STATUS_NO_SUCH_DEVICE the device is missing. at the start of the computer: windows can't find its disk
c000000f STATUS_NO_SUCH_FILE the file is missing. at the start of the computer: a file that windows needs to start is missing
c0000010 STATUS_INVALID_DEVICE_REQUEST the device or the drive can't do that
c0000011 STATUS_END_OF_FILE the end of the file
c0000016 STATUS_MORE_PROCESSING_REQUIRED the logon isn't finished yet, the next message goes on with it. not a problem
c0000017 STATUS_NO_MEMORY out of memory
c000001d STATUS_ILLEGAL_INSTRUCTION the processor doesn't know this instruction, often because it's too old for the program
c0000022 STATUS_ACCESS_DENIED no permission
c0000023 STATUS_BUFFER_TOO_SMALL the buffer is too small
c0000025 STATUS_NONCONTINUABLE_EXCEPTION the program tried to go on after an error that can't be repaired
c0000026 STATUS_INVALID_DISPOSITION the code that handles exceptions answered with something that isn't allowed
c0000033 STATUS_OBJECT_NAME_INVALID that isn't a valid name for a file or object
c0000034 STATUS_OBJECT_NAME_NOT_FOUND nothing has that name, often a missing file
c0000035 STATUS_OBJECT_NAME_COLLISION the name is taken already
c000003a STATUS_OBJECT_PATH_NOT_FOUND the folder doesn't exist
c0000043 STATUS_SHARING_VIOLATION another program uses the file
c0000056 STATUS_DELETE_PENDING the file is about to be deleted, but a program still has it open
c000005e STATUS_NO_LOGON_SERVERS no domain controller answers
c0000061 STATUS_PRIVILEGE_NOT_HELD the user doesn't have the right for this, like taking ownership or loading drivers
c0000064 STATUS_NO_SUCH_USER there's no user with that name
c000006a STATUS_WRONG_PASSWORD the user exists, but the password is wrong
c000006c STATUS_PASSWORD_RESTRICTION the new password doesn't follow the rules
c000006d STATUS_LOGON_FAILURE wrong name or password
c000006e STATUS_ACCOUNT_RESTRICTION the account isn't allowed to do it this way, like with an empty password over the network
c000006f STATUS_INVALID_LOGON_HOURS the user may not log on at this time
c0000070 STATUS_INVALID_WORKSTATION the user may not log on from this computer
c0000071 STATUS_PASSWORD_EXPIRED the password is too old
c0000072 STATUS_ACCOUNT_DISABLED the account is turned off
c000007b STATUS_INVALID_IMAGE_FORMAT not a valid program file, often because 32-bit and 64-bit files got mixed
c000007f STATUS_DISK_FULL the disk is full
c000008c STATUS_ARRAY_BOUNDS_EXCEEDED the program went past the end of a list
c000008e STATUS_FLOAT_DIVIDE_BY_ZERO a decimal number was divided by zero
c0000090 STATUS_FLOAT_INVALID_OPERATION a calculation with decimal numbers that has no answer
c0000094 STATUS_INTEGER_DIVIDE_BY_ZERO a whole number was divided by zero
c0000095 STATUS_INTEGER_OVERFLOW a number got too big for its type
c0000096 STATUS_PRIVILEGED_INSTRUCTION the program tried something that only windows itself may do
c0000098 STATUS_FILE_INVALID the file changed while it was open. at the start of the computer: the boot configuration is broken
c000009a STATUS_INSUFFICIENT_RESOURCES the system ran out of memory or something else it needs
c00000aa STATUS_INSTRUCTION_MISALIGNMENT the program jumped to an address where no instruction starts, like through a broken pointer
c00000b5 STATUS_IO_TIMEOUT the device or the server took too long to answer
c00000ba STATUS_FILE_IS_A_DIRECTORY it's a folder and no file
c00000bb STATUS_NOT_SUPPORTED this isn't supported. in a failed logon it's often a smart card whose certificate the domain controller doesn't accept
c00000be STATUS_BAD_NETWORK_PATH the server wasn't found
c00000c9 STATUS_NETWORK_NAME_DELETED the connection to the share is gone
c00000ca STATUS_NETWORK_ACCESS_DENIED no permission to use the share
c00000cc STATUS_BAD_NETWORK_NAME the server has no share with that name
c00000dc STATUS_INVALID_SERVER_STATE the domain controller isn't ready for this
c00000e9 STATUS_UNEXPECTED_IO_ERROR reading or writing failed, often because of the disk or its cable
c00000fd STATUS_STACK_OVERFLOW stack overflow, often a function that calls itself forever
c0000101 STATUS_DIRECTORY_NOT_EMPTY the folder isn't empty
c0000102 STATUS_FILE_CORRUPT_ERROR the file or folder is broken, chkdsk may repair it
c0000103 STATUS_NOT_A_DIRECTORY it isn't a folder
c0000120 STATUS_CANCELLED it was canceled
c0000121 STATUS_CANNOT_DELETE the file can't be deleted, because it's read-only or a program runs from it
c0000133 STATUS_TIME_DIFFERENCE_AT_DC the clocks of the computer and the domain controller are too far apart
c0000135 STATUS_DLL_NOT_FOUND a dll the program needs is missing
c0000138 STATUS_ORDINAL_NOT_FOUND a dll doesn't have a function the program needs, often because it's the wrong version
c0000139 STATUS_ENTRYPOINT_NOT_FOUND a dll doesn't have a function the program needs, often because it's the wrong version
c000013a STATUS_CONTROL_C_EXIT stopped with ctrl+c, or its window was closed
c0000142 STATUS_DLL_INIT_FAILED a dll failed to start
c0000144 STATUS_UNHANDLED_EXCEPTION the program had an error that nothing in it takes care of
c000014c STATUS_REGISTRY_CORRUPT a part of the registry is broken
c0000155 STATUS_LOGON_NOT_GRANTED the user doesn't have the right to log on this way
c000015b STATUS_LOGON_TYPE_NOT_GRANTED the user doesn't have the right to log on this way, like over remote desktop
c0000185 STATUS_IO_DEVICE_ERROR the disk or another device answered with an error
c000018a STATUS_NO_TRUST_LSA_SECRET the computer doesn't have its password for the domain
c000018b STATUS_NO_TRUST_SAM_ACCOUNT the domain doesn't have an account for this computer
c000018c STATUS_TRUSTED_DOMAIN_FAILURE the two domains don't trust each other any more
c000018d STATUS_TRUSTED_RELATIONSHIP_FAILURE the computer and its domain don't trust each other any more
c0000192 STATUS_NETLOGON_NOT_STARTED the service netlogon isn't running
c0000193 STATUS_ACCOUNT_EXPIRED the account was only valid until a date that has passed
c0000194 STATUS_POSSIBLE_DEADLOCK two parts of the program probably wait for each other
c0000199 STATUS_NOLOGON_WORKSTATION_TRUST_ACCOUNT that is the account of a computer, not of a user
c0000203 STATUS_USER_SESSION_DELETED the server ended the session
c000020d STATUS_CONNECTION_RESET the other side dropped the connection
c0000224 STATUS_PASSWORD_MUST_CHANGE the user has to pick a new password first
c0000225 STATUS_NOT_FOUND it wasn't found. at the start of the computer: something that windows needs to start is missing
c0000233 STATUS_DOMAIN_CONTROLLER_NOT_FOUND no domain controller was found
c0000234 STATUS_ACCOUNT_LOCKED_OUT the account is locked after too many wrong passwords
c0000236 STATUS_CONNECTION_REFUSED nothing listens on that port
c000023c STATUS_NETWORK_UNREACHABLE there's no way to that network
c000023d STATUS_HOST_UNREACHABLE there's no way to that computer
c00002e3 STATUS_SAM_INIT_FAILURE the list of users is broken
c00002ee STATUS_UNFINISHED_CONTEXT_DELETED the logon was given up before it was done
c00002fa STATUS_SMARTCARD_LOGON_REQUIRED the user has to log on with a smart card
c0000321 STATUS_SMARTCARD_SUBSYSTEM_FAILURE the smart card couldn't be used
c000035a STATUS_INVALID_IMAGE_WIN_64 a 64-bit program on a 32-bit windows
c000035b STATUS_BAD_BINDINGS the logon was made for another connection, which happens behind a proxy and also when somebody passes a logon on
c000035c STATUS_NETWORK_SESSION_EXPIRED the session with the server is too old and has to be made again
c0000365 STATUS_FAILED_DRIVER_ENTRY the driver didn't want to start
c0000371 STATUS_NO_SECRETS the domain controller doesn't have the password of this account, like a read-only one
c0000374 STATUS_HEAP_CORRUPTION the program broke its own memory, like by writing past the end of a buffer
c0000409 STATUS_STACK_BUFFER_OVERRUN the program noticed that something is broken and stopped itself. c++ programs end like this after abort() too
c0000413 STATUS_AUTHENTICATION_FIREWALL_FAILED the user comes from another domain and may not log on to this computer
c0000417 STATUS_INVALID_CRUNTIME_PARAMETER the program called a c function with an argument that isn't allowed
c0000418 STATUS_NTLM_BLOCKED the old ntlm logon is turned off
c000041d - the program crashed in the code that windows calls for an event, like a click
c0000420 STATUS_ASSERTION_FAILURE a check inside of the program failed
c0000428 STATUS_INVALID_IMAGE_HASH the signature of the file isn't valid, so windows doesn't load it
c0000602 STATUS_FAIL_FAST_EXCEPTION the program stopped itself after an error
c06d007e - a dll is missing that the program only loads when it needs it
c06d007f - a dll that the program only loads when it needs it doesn't have the right function
cfffffff - the program didn't respond any more, so it was ended
e0000008 - chrome or a program made with electron ran out of memory
e0434352 - a .net exception nobody caught. the last three bytes are 'ccr'
e06d7363 - a c++ exception nobody caught, in a program made with visual c++. the last three bytes are 'msc'
]],

  hresult = [[
8000000a E_PENDING it isn't finished yet
8000000b E_BOUNDS there's nothing at that position in the list
8000000d E_ILLEGAL_STATE_CHANGE the program did something that isn't allowed at this moment
80004001 E_NOTIMPL this isn't implemented
80004002 E_NOINTERFACE the object can't do what the program asks for
80004003 E_POINTER a pointer that isn't valid
80004004 E_ABORT it was canceled
80004005 E_FAIL it failed, without saying why
8000ffff E_UNEXPECTED something happened that should not
80010001 RPC_E_CALL_REJECTED the other program is busy, like excel while a cell is being edited
80010105 RPC_E_SERVERFAULT the other program had an error
80010106 RPC_E_CHANGED_MODE com was already started in another way in this thread
80010108 RPC_E_DISCONNECTED the object is gone, because the program it lives in ended
8001010a RPC_E_SERVERCALL_RETRYLATER the other program is busy and asks to try again later
8001010d RPC_E_CANTCALLOUT_ININPUTSYNCCALL other programs can't be called while this one answers a message
8001010e RPC_E_WRONG_THREAD the object belongs to another thread
80020003 DISP_E_MEMBERNOTFOUND the object has nothing with that name
80020004 DISP_E_PARAMNOTFOUND an argument is missing
80020005 DISP_E_TYPEMISMATCH an argument has the wrong type
80020006 DISP_E_UNKNOWNNAME the object has nothing with that name
80020009 DISP_E_EXCEPTION the code that was called had an error of its own
8002000e DISP_E_BADPARAMCOUNT the wrong number of arguments
8002801d TYPE_E_LIBNOTREGISTERED the description of a com library isn't in the registry
8002802b TYPE_E_ELEMENTNOTFOUND the library doesn't have that part
80029c4a TYPE_E_CANTLOADLIBRARY a com library can't be loaded, often because office was repaired or updated
80030002 STG_E_FILENOTFOUND the file is missing
80030003 STG_E_PATHNOTFOUND the folder is missing
80030005 STG_E_ACCESSDENIED no permission for the file
80030020 STG_E_SHAREVIOLATION another program uses the file
80030050 STG_E_FILEALREADYEXISTS the file exists already
80030070 STG_E_MEDIUMFULL the disk is full
800300fc STG_E_INVALIDNAME that isn't a valid name for a file
80030109 STG_E_DOCFILECORRUPT the file is damaged
80040110 CLASS_E_NOAGGREGATION the class can't be a part of another object
80040111 CLASS_E_CLASSNOTAVAILABLE the dll doesn't have this class
80040154 REGDB_E_CLASSNOTREG the class isn't registered, often because a program isn't installed or is 32-bit instead of 64-bit
80040155 REGDB_E_IIDNOTREG the interface isn't registered
800401e3 MK_E_UNAVAILABLE no running program has that object, like when excel isn't open
800401f0 CO_E_NOTINITIALIZED the thread didn't start com with coinitialize
800401f3 CO_E_CLASSSTRING no program with that name is registered
800401f5 CO_E_APPNOTFOUND the program is missing
800401f8 CO_E_DLLNOTFOUND the dll is missing
80040301 WSL_E_DEFAULT_DISTRO_NOT_FOUND wsl has no default linux, "wsl --install" gets one
80040302 WSL_E_DISTRO_NOT_FOUND wsl has no linux with that name, "wsl -l -v" shows them
80040303 WSL_E_WSL1_NOT_SUPPORTED this windows can't run wsl 1
80040304 WSL_E_VM_MODE_NOT_SUPPORTED this windows can't run wsl 2
80040306 WSL_E_CONSOLE wsl needs a real console window for this
80040307 WSL_E_CUSTOM_KERNEL_NOT_FOUND the kernel named in .wslconfig is missing
80040308 WSL_E_USER_NOT_FOUND there's no user with that name in the linux
8004030a WSL_E_EXPORT_FAILED wsl couldn't write the linux to a file
8004030b WSL_E_IMPORT_FAILED wsl couldn't read the linux from the file
8004030f WSL_E_LOWER_INTEGRITY wsl already runs as administrator, and this program doesn't
80040310 WSL_E_HIGHER_INTEGRITY wsl already runs without administrator rights, and this program has them
80040311 WSL_E_FS_UPGRADE_NEEDED the files of the linux have to be converted first
80040315 WSL_E_ELEVATION_NEEDED_TO_MOUNT_DISK a disk can only be mounted as administrator
8004031c WSL_E_WSL2_NEEDED this only works in wsl 2
80040321 WSL_E_WSL_OPTIONAL_COMPONENT_REQUIRED the windows feature for wsl 1 is turned off
80040324 WSL_E_VMSWITCH_NOT_FOUND the virtual switch named in .wslconfig is missing
80040326 WSL_E_NOT_A_LINUX_DISTRO that file has no linux in it that wsl can use
80040327 WSL_E_OS_NOT_SUPPORTED this windows is too old for wsl
8004032c WSL_E_WSL1_DISABLED the administrator turned off wsl 1
8004032d WSL_E_VIRTUAL_MACHINE_PLATFORM_REQUIRED the windows feature "virtual machine platform" is turned off
8004032f WSL_E_DISK_CORRUPTED the disk of the linux is broken
80040332 WSL_E_VM_CRASHED the virtual machine of wsl crashed
80040333 WSL_E_GITHUB_RATE_LIMITED wsl asked github too often, it works again later
80040e07 DB_E_CANTCONVERTVALUE a value has the wrong type for its column
80040e09 DB_SEC_E_PERMISSIONDENIED the user isn't allowed to do that in the database
80040e10 DB_E_PARAMNOTOPTIONAL a parameter of the query has no value, or a column is misspelled
80040e14 DB_E_ERRORSINCOMMAND the sql has a mistake in it
80040e21 DB_E_ERRORSOCCURRED a part of the request to the database didn't work, often because of a wrong value or type
80040e2f DB_E_INTEGRITYVIOLATION the value breaks a rule of the table, like a second row with the same key
80040e31 DB_E_ABORTLIMITREACHED the query took too long
80040e37 DB_E_NOTABLE there's no table with that name
80040e4d DB_SEC_E_AUTH_FAILED wrong user or password for the database
80040e57 DB_E_DATAOVERFLOW a value is too big for its column
80041001 WBEM_E_FAILED wmi failed without saying why
80041002 WBEM_E_NOT_FOUND wmi has no such object
80041003 WBEM_E_ACCESS_DENIED no permission in wmi, often because the program doesn't run as administrator
80041004 WBEM_E_PROVIDER_FAILURE the part of wmi that answers this failed
80041006 WBEM_E_OUT_OF_MEMORY wmi ran out of memory
80041008 WBEM_E_INVALID_PARAMETER wmi got an argument that isn't allowed
8004100a WBEM_E_CRITICAL_ERROR wmi itself is broken
8004100e WBEM_E_INVALID_NAMESPACE wmi has no namespace with that name, often because the program it belongs to isn't installed
80041010 WBEM_E_INVALID_CLASS wmi has no class with that name
80041013 WBEM_E_PROVIDER_LOAD_FAILURE wmi couldn't load the part that answers this
80041014 WBEM_E_INITIALIZATION_FAILURE a part of wmi couldn't start
80041017 WBEM_E_INVALID_QUERY the question to wmi has a mistake in it
80041032 WBEM_E_CALL_CANCELLED the question to wmi was canceled, often because it took too long
80041033 WBEM_E_SHUTTING_DOWN wmi is stopping
8004106c WBEM_E_QUOTA_VIOLATION wmi reached one of its limits, like for memory
80070005 E_ACCESSDENIED no permission
80070006 E_HANDLE the program used something that is closed already or never got opened
8007000e E_OUTOFMEMORY out of memory
80070057 E_INVALIDARG an argument isn't valid
80080005 CO_E_SERVER_EXEC_FAILURE the other program didn't start, or not in time
80090005 NTE_BAD_DATA the data can't be decrypted, often because it was encrypted by another user or computer
80090006 NTE_BAD_SIGNATURE the signature isn't valid
8009000b NTE_BAD_KEY_STATE the key can't be used, often because it may not be exported or the password was reset
8009000d NTE_NO_KEY the key doesn't exist
8009000f NTE_EXISTS there's already something with that name
80090010 NTE_PERM no permission for the key
80090011 NTE_NOT_FOUND the key or certificate wasn't found
80090016 NTE_BAD_KEYSET the key doesn't exist, often because it belongs to another user or the security chip was cleared
80090019 NTE_KEYSET_NOT_DEF there's no store for keys here
80090302 SEC_E_UNSUPPORTED_FUNCTION this isn't supported
80090303 SEC_E_TARGET_UNKNOWN the server's name isn't known to the domain
80090304 SEC_E_INTERNAL_ERROR the part of windows that checks logons can't be reached
80090308 SEC_E_INVALID_TOKEN what the other side sent makes no sense, often because it doesn't speak tls
8009030c SEC_E_LOGON_DENIED wrong name or password
8009030e SEC_E_NO_CREDENTIALS there's no logon or certificate to use for this
8009030f SEC_E_MESSAGE_ALTERED the message was changed on the way
80090311 SEC_E_NO_AUTHENTICATING_AUTHORITY no domain controller answers
80090318 SEC_E_INCOMPLETE_MESSAGE a part of the message is still missing
80090322 SEC_E_WRONG_PRINCIPAL the certificate or the account is for another server name
80090324 SEC_E_TIME_SKEW the clocks of the two computers are too far apart
80090325 SEC_E_UNTRUSTED_ROOT the certificate comes from an authority that this computer doesn't trust
80090326 SEC_E_ILLEGAL_MESSAGE the other side sent something unexpected, often because the two have no tls version in common
80090328 SEC_E_CERT_EXPIRED the certificate is too old
80090330 SEC_E_DECRYPT_FAILURE the message can't be decrypted
80090331 SEC_E_ALGORITHM_MISMATCH the two sides have no encryption in common
80090350 SEC_E_DOWNGRADE_DETECTED no domain controller answers, or somebody tries to force a weaker logon
80092004 CRYPT_E_NOT_FOUND the certificate or key wasn't found
80092010 CRYPT_E_REVOKED the certificate was revoked
80092012 CRYPT_E_NO_REVOCATION_CHECK it can't be checked whether the certificate was revoked
80092013 CRYPT_E_REVOCATION_OFFLINE the server that knows whether the certificate was revoked can't be reached
8009310b CRYPT_E_ASN1_BADTAG the certificate request or file can't be read
80096010 TRUST_E_BAD_DIGEST the file was changed after it was signed
800b0004 TRUST_E_SUBJECT_NOT_TRUSTED the file isn't trusted
800b0100 TRUST_E_NOSIGNATURE the file isn't signed
800b0101 CERT_E_EXPIRED the certificate is too old, or the clock is wrong
800b0109 CERT_E_UNTRUSTEDROOT the certificate comes from an authority that this computer doesn't trust
800b010a CERT_E_CHAINING a certificate between this one and the authority is missing
800b010c CERT_E_REVOKED the certificate was revoked
800b010f CERT_E_CN_NO_MATCH the certificate is for another name
800b0110 CERT_E_WRONG_USAGE the certificate isn't made for this use
800b0111 TRUST_E_EXPLICIT_DISTRUST the certificate is on the list of the ones not to trust
8010000c SCARD_E_NO_SMARTCARD there's no smart card in the reader
8010001d SCARD_E_NO_SERVICE the service for smart cards isn't running
8010002e SCARD_E_NO_READERS_AVAILABLE there's no reader for smart cards
8010006b SCARD_W_WRONG_CHV wrong pin
8010006c SCARD_W_CHV_BLOCKED the smart card is blocked after too many wrong pins
80131040 FUSION_E_REF_DEF_MISMATCH the program was built with another version of this dll
80131047 FUSION_E_INVALID_NAME the name of the assembly isn't valid
80131500 COR_E_EXCEPTION an error in .net without a number of its own, the text says more
80131501 COR_E_SYSTEM an error in .net without a number of its own, the text says more
80131502 COR_E_ARGUMENTOUTOFRANGE an argument is too small or too big, in .net
80131505 COR_E_TIMEOUT it took too long, in .net
80131506 COR_E_EXECUTIONENGINE .net itself broke, often because of memory that other code overwrote
80131508 COR_E_INDEXOUTOFRANGE a position that a list doesn't have, in .net
80131509 COR_E_INVALIDOPERATION the object can't do that right now, in .net
80131513 COR_E_MISSINGMETHOD a function is missing, often because a dll has the wrong version, in .net
80131515 COR_E_NOTSUPPORTED this isn't supported. in powershell it's often a dll that came from the internet and is still blocked
80131516 COR_E_OVERFLOW a number got too big for its type, in .net
80131522 COR_E_TYPELOAD a type is missing, often because a dll has the wrong version, in .net
80131523 COR_E_ENTRYPOINTNOTFOUND the dll doesn't have that function, in .net
80131524 COR_E_DLLNOTFOUND the dll is missing, in .net
80131534 COR_E_TYPEINITIALIZATION the static part of a class failed, the inner exception says why
80131537 COR_E_FORMAT the text can't be turned into a number, date or id, in .net
80131539 COR_E_PLATFORMNOTSUPPORTED this system can't do that, in .net
8013153b COR_E_OPERATIONCANCELED it was canceled, in .net
80131577 COR_E_KEYNOTFOUND the dictionary doesn't have that key, in .net
80131604 COR_E_TARGETINVOCATION the code that was called had an error, the inner exception says which
80131620 COR_E_IO reading or writing a file failed, in .net
80131621 COR_E_FILELOAD a dll is there, but can't be loaded, in .net
80131622 COR_E_OBJECTDISPOSED the object was closed already, in .net
80131623 COR_E_FAILFAST the program stopped itself, in .net
80131904 - an error from sql server in .net, its number and text say which
80310000 FVE_E_LOCKED_VOLUME the drive is locked by bitlocker
80310001 FVE_E_NOT_ENCRYPTED the drive isn't encrypted
80310031 FVE_E_PROTECTOR_EXISTS bitlocker already has a protector of that kind for the drive
80320009 FWP_E_ALREADY_EXISTS there's already something with that name in the firewall
80370101 HCS_E_IMAGE_MISMATCH the container is made for another version of windows
80370102 HCS_E_HYPERV_NOT_INSTALLED virtual machines don't work here. virtualization is off in the bios, or the windows feature "virtual machine platform" is
80370109 HCS_E_CONNECTION_TIMEOUT the virtual machine or container didn't answer in time
80370110 HCS_E_SYSTEM_ALREADY_STOPPED the virtual machine or container is stopped already
80370114 HCS_E_SERVICE_NOT_AVAILABLE the windows feature "virtual machine platform" is turned off
80370118 HCS_E_OPERATION_TIMEOUT the virtual machine or container took too long
8037011b HCS_E_ACCESS_DENIED only administrators and hyper-v administrators may do that
8037011e HCS_E_SERVICE_DISCONNECT the service for virtual machines stopped in the middle
80d02002 - the download didn't get any further for a while, in windows update or the store
80200013 BG_E_INSUFFICIENT_RANGE_SUPPORT the server or a proxy can't send parts of a file, which windows update needs
80200053 BG_E_VALIDATION_FAILED the downloaded file isn't what was expected, often because a firewall changes downloads
887a0001 DXGI_ERROR_INVALID_CALL the program used directx in a wrong way
887a0004 DXGI_ERROR_UNSUPPORTED the graphics card or its driver can't do that
887a0005 DXGI_ERROR_DEVICE_REMOVED the graphics card is gone for the program, often because its driver crashed or got updated
887a0006 DXGI_ERROR_DEVICE_HUNG the graphics card didn't answer in time
887a0007 DXGI_ERROR_DEVICE_RESET the graphics card was reset, often because of an error in another program
887a0020 DXGI_ERROR_DRIVER_INTERNAL_ERROR the driver of the graphics card had an error
887a0022 DXGI_ERROR_NOT_CURRENTLY_AVAILABLE it isn't free right now, like when too many programs record the screen
8899000c D2DERR_RECREATE_TARGET the graphics card or its driver was reset, so the program has to set up its drawing again
8a150001 APPINSTALLER_CLI_ERROR_INTERNAL_ERROR winget itself failed, its log says more
8a150002 APPINSTALLER_CLI_ERROR_INVALID_CL_ARGUMENTS winget doesn't know one of the arguments
8a150006 APPINSTALLER_CLI_ERROR_SHELLEXEC_INSTALL_FAILED the installer that winget started failed
8a15000b APPINSTALLER_CLI_ERROR_SOURCES_INVALID the list of winget's sources is broken, "winget source reset --force" makes it new
8a15000f APPINSTALLER_CLI_ERROR_SOURCE_DATA_MISSING winget's list of programs is missing, "winget source update" gets it again
8a150008 APPINSTALLER_CLI_ERROR_DOWNLOAD_FAILED winget couldn't download the installer
8a150010 APPINSTALLER_CLI_ERROR_NO_APPLICABLE_INSTALLER winget has no installer for this computer, like for its processor
8a150011 APPINSTALLER_CLI_ERROR_INSTALLER_HASH_MISMATCH the installer isn't the file that winget expects, often because a newer version is out
8a150014 APPINSTALLER_CLI_ERROR_NO_APPLICATIONS_FOUND winget found no program with that name
8a150016 APPINSTALLER_CLI_ERROR_MULTIPLE_APPLICATIONS_FOUND winget found several programs, --id picks one
8a150019 APPINSTALLER_CLI_ERROR_COMMAND_REQUIRES_ADMIN winget needs to run as administrator for this
8a15002b APPINSTALLER_CLI_ERROR_UPDATE_NOT_APPLICABLE winget has no newer version for this computer
8a15002c APPINSTALLER_CLI_ERROR_UPDATE_ALL_HAS_FAILURE winget couldn't update some of the programs
8a15002d APPINSTALLER_CLI_ERROR_INSTALLER_SECURITY_CHECK_FAILED windows thinks the installer could be malware
8a15003a APPINSTALLER_CLI_ERROR_BLOCKED_BY_POLICY the administrator doesn't allow that in winget
8a150041 APPINSTALLER_CLI_ERROR_PACKAGE_AGREEMENTS_NOT_ACCEPTED winget needs a yes to the terms, --accept-package-agreements gives it
8a150045 APPINSTALLER_CLI_ERROR_SOURCE_OPEN_FAILED winget can't open one of its sources, "winget source reset --force" makes them new
8a150046 APPINSTALLER_CLI_ERROR_SOURCE_AGREEMENTS_NOT_ACCEPTED winget needs a yes to the terms, --accept-source-agreements gives it
8a150049 APPINSTALLER_CLI_ERROR_MSI_INSTALL_FAILED the .msi that winget started failed
8a15004f APPINSTALLER_CLI_ERROR_UPGRADE_VERSION_NOT_NEWER the installed version is the same or newer
8a150056 APPINSTALLER_CLI_ERROR_INSTALLER_PROHIBITS_ELEVATION this installer doesn't run as administrator
8a150061 APPINSTALLER_CLI_ERROR_PACKAGE_ALREADY_INSTALLED the program is installed already
8a150068 APPINSTALLER_CLI_ERROR_PACKAGE_IS_PINNED the program is pinned in winget, so it stays at its version
8a150101 APPINSTALLER_CLI_ERROR_INSTALL_PACKAGE_IN_USE the program is running and has to be closed first
8a150102 APPINSTALLER_CLI_ERROR_INSTALL_INSTALL_IN_PROGRESS another installation is running
8a150103 APPINSTALLER_CLI_ERROR_INSTALL_FILE_IN_USE a program uses one of the files
8a150104 APPINSTALLER_CLI_ERROR_INSTALL_MISSING_DEPENDENCY something the program needs isn't installed
8a150105 APPINSTALLER_CLI_ERROR_INSTALL_DISK_FULL the disk is full
8a150109 APPINSTALLER_CLI_ERROR_INSTALL_REBOOT_REQUIRED_TO_FINISH it worked, but windows has to restart
8a15010a APPINSTALLER_CLI_ERROR_INSTALL_REBOOT_REQUIRED_FOR_INSTALL windows has to restart first
8a15010c APPINSTALLER_CLI_ERROR_INSTALL_CANCELLED_BY_USER the user canceled the installation
8a15010d APPINSTALLER_CLI_ERROR_INSTALL_ALREADY_INSTALLED another version is installed already
8a15010e APPINSTALLER_CLI_ERROR_INSTALL_DOWNGRADE a newer version is installed already
8a15010f APPINSTALLER_CLI_ERROR_INSTALL_BLOCKED_BY_POLICY the administrator doesn't allow this program
8a150113 APPINSTALLER_CLI_ERROR_INSTALL_SYSTEM_NOT_SUPPORTED the program doesn't run on this windows
c03a0014 ERROR_VIRTDISK_PROVIDER_NOT_FOUND windows can't open this kind of virtual disk, often because the part for it is turned off
]],

  update = [[
80240008 WU_E_ITEMNOTFOUND it isn't in the list of updates
8024000b WU_E_CALL_CANCELLED it was canceled
8024000e WU_E_XML_INVALID the description of an update can't be read
80240013 WU_E_DUPLICATE_ITEM the item is in the list already
80240016 WU_E_INSTALL_NOT_ALLOWED another update is being installed, or the computer has to restart first
80240017 WU_E_NOT_APPLICABLE the update isn't made for this computer, or it's installed already
80240018 WU_E_NO_USERTOKEN nobody is logged on
8024001e WU_E_SERVICE_STOP the update service was stopped, like when the computer shuts down
8024001f WU_E_NO_CONNECTION there's no network
80240020 WU_E_NO_INTERACTIVE_USER nobody is logged on, and the update needs that
80240022 WU_E_ALL_UPDATES_FAILED none of the updates worked, the log says why
80240024 WU_E_NO_UPDATE there are no updates
8024002c WU_E_BIN_SOURCE_ABSENT a small update needs the older files, and they are missing
8024002d WU_E_SOURCE_ABSENT the update needs files that are missing
8024002e WU_E_WU_DISABLED the administrator turned off updates from microsoft's servers
80240031 WU_E_INVALID_FILE the downloaded file isn't valid
80240032 WU_E_INVALID_CRITERIA the search for updates has a mistake in it
80240034 WU_E_DOWNLOAD_FAILED the download failed
80240037 WU_E_NOT_SUPPORTED this windows can't do that
80240042 WU_E_UNKNOWN_SERVICE the server for updates isn't registered any more
80240056 WU_E_SYSTEM_UNSUPPORTED this windows doesn't get updates any more
80240438 WU_E_PT_ENDPOINT_UNREACHABLE the server for updates can't be reached
80240fff WU_E_UNEXPECTED something went wrong, without saying what
80242001 WU_E_UH_LOCALONLY this can't be done from another computer
80242006 WU_E_UH_INVALIDMETADATA the description of the update is broken
80242008 WU_E_UH_OPERATIONCANCELLED it was canceled
8024200b WU_E_UH_INSTALLERFAILURE the installer of the update failed
8024200d WU_E_UH_NEEDANOTHERDOWNLOAD the update has to be downloaded again
80242014 WU_E_UH_POSTREBOOTSTILLPENDING the update is still working after the restart
80242015 WU_E_UH_POSTREBOOTRESULTUNKNOWN nobody knows whether the update worked after the restart
80242016 WU_E_UH_POSTREBOOTUNEXPECTEDSTATE the update isn't in the state it should be in after the restart
80242017 WU_E_UH_NEW_SERVICING_STACK_REQUIRED the part of windows that installs updates has to be updated first
80243003 WU_E_INSTALLATION_RESULTS_NOT_FOUND nobody wrote down how it went, so it probably never started
80243fff WU_E_AUCLIENT_UNEXPECTED the window with the updates had an error
80244007 WU_E_PT_SOAPCLIENT_SOAPFAULT the server for updates answered with an error
80244010 WU_E_PT_EXCEEDED_MAX_SERVER_TRIPS the server has so many updates that the search was stopped. trying again goes on with it
80244011 WU_E_PT_SUS_SERVER_NOT_SET the address of the update server of the company (wsus) is missing in the registry
80244017 WU_E_PT_HTTP_STATUS_DENIED the server wants a password (http 401)
80244018 WU_E_PT_HTTP_STATUS_FORBIDDEN the server or a proxy doesn't allow it (http 403)
80244019 WU_E_PT_HTTP_STATUS_NOT_FOUND the server doesn't have the file (http 404)
8024401b WU_E_PT_HTTP_STATUS_PROXY_AUTH_REQ the proxy wants a password (http 407)
8024401c WU_E_PT_HTTP_STATUS_REQUEST_TIMEOUT the server took too long, often because it's overloaded (http 408)
8024401f WU_E_PT_HTTP_STATUS_SERVER_ERROR the server had an error (http 500)
80244021 WU_E_PT_HTTP_STATUS_BAD_GATEWAY the proxy got no valid answer from the server (http 502)
80244022 WU_E_PT_HTTP_STATUS_SERVICE_UNAVAIL the server is overloaded or its program stopped (http 503)
80244023 WU_E_PT_HTTP_STATUS_GATEWAY_TIMEOUT the proxy waited too long for the server (http 504)
8024402c WU_E_PT_WINHTTP_NAME_NOT_RESOLVED the name of the server or the proxy isn't in the dns
8024402f WU_E_PT_ECP_SUCCEEDED_WITH_ERRORS a list of updates only worked partly, often because a filter changed the download
8024500b WU_E_REDIRECTOR_SLS_GENERIC_ERROR windows couldn't find out which server has the updates
8024500c WU_E_REDIRECTOR_CONNECT_POLICY a setting of the administrator doesn't allow windows to ask microsoft's servers
80246007 WU_E_DM_NOTDOWNLOADED the update wasn't downloaded
80246008 WU_E_DM_FAILTOCONNECTTOBITS the service that downloads in the background (bits) doesn't answer
80246013 WU_E_DM_UPDATEREMOVED the update was taken back
80248007 WU_E_DS_NODATA it isn't in the database of windows update
80248014 WU_E_DS_UNKNOWNSERVICE the database of windows update doesn't know this server
80248015 WU_E_DS_SERVICEEXPIRED the entry for the server is too old
8024a000 WU_E_AU_NOSERVICE automatic updates can't work right now
8024a10a - the update service is shutting down, because nothing happened for a long time
8024d007 WU_E_SETUP_REGISTRATION_FAILED the parts of windows update can't be registered
8024d009 WU_E_SETUP_SKIP_UPDATE the program for updates didn't update itself, because the server told it so
800f0805 CBS_E_INVALID_PACKAGE that isn't a valid package for windows
800f080c CBS_E_UNKNOWN_UPDATE windows has no feature with that name
800f081e CBS_E_NOT_APPLICABLE the package isn't made for this windows
800f081f CBS_E_SOURCE_MISSING the files for it weren't found. dism needs a /source, or windows' own store of files is broken
800f0821 CBS_E_ABORT the update took too long and was stopped
800f0823 CBS_E_NEW_SERVICING_STACK_REQUIRED the part of windows that installs updates has to be updated first
800f0825 CBS_E_CANNOT_UNINSTALL the package can't be removed
800f0831 CBS_E_STORE_CORRUPTION an older update is missing in windows' own store of files, so this one can't build on it
800f0900 CBS_E_XML_PARSER_FAILURE a file in windows' own store of files can't be read
800f0906 CBS_E_DOWNLOAD_FAILURE the files for it couldn't be downloaded
800f0907 CBS_E_GROUPPOLICY_DISALLOWED the administrator doesn't allow the download
800f0920 CBS_E_HANG_DETECTED the update took too long and was stopped
800f0922 CBS_E_INSTALLERS_FAILED the last steps of the update failed, often because the system reserved partition is full or a vpn is on
800f0950 CBS_E_INVALID_WINDOWS_UPDATE_COUNT the files for this feature or language weren't found on the server
800f0954 CBS_E_INVALID_WINDOWS_UPDATE_COUNT_WSUS the update server of the company (wsus) doesn't have the files for this feature
800f0982 PSFX_E_MATCHING_COMPONENT_NOT_FOUND a part of an older update is missing in windows' own store of files
800f0983 PSFX_E_MATCHING_COMPONENT_DIRECTORY_MISSING a part of an older update is missing in windows' own store of files
800f0984 PSFX_E_MATCHING_BINARY_MISSING a file of an older update is missing in windows' own store of files
800f0985 PSFX_E_APPLY_REVERSE_DELTA_FAILED the update couldn't put its files together
800f0986 PSFX_E_APPLY_FORWARD_DELTA_FAILED the update couldn't put its files together
800f0988 PSFX_E_INVALID_DELTA_COMBINATION the update couldn't put its files together, often after a cleanup of the disk
800f0991 - a file of the update is missing
c1900101 - windows went back to the old version, often because of a driver. the second number says when it happened
c1900107 - the rest of an older upgrade is still there, a restart removes it
c1900200 MOSETUP_E_COMPAT_SYSREQ_BLOCK the computer is too old or too small for this windows
c1900201 - the system reserved partition is too small for the upgrade
c1900204 MOSETUP_E_COMPAT_MIGCHOICE_BLOCK this kind of upgrade isn't possible, like from enterprise to home
c1900208 MOSETUP_E_COMPAT_INSTALLREQ_BLOCK an app on the computer doesn't work with the new windows and has to go first
c190020e MOSETUP_E_INSTALLDISKSPACE_BLOCK the disk doesn't have enough space for the upgrade
c1900210 MOSETUP_E_COMPAT_SCANONLY the check found no problem, the upgrade can start
]],

  -- the second number of 0xC1900101 - 0x20017, first the 2 and then the 17
  phases = [[
1 while the old windows was still running
2 in the small windows that copies the new one (safe os)
3 at the first start of the new windows
4 at the second start of the new windows
5 while it went back to the old windows
]],
  steps = [[
1 it copied files
2 it downloaded updates
3 it installed updates
4 it set up the recovery tools
5 it set up the recovery image
6 it moved the optional features
7 it installed drivers
8 it prepared the restart
9 it prepared the way back
a it prepared the first start
b it prepared the second start
c it unpacked the new windows
d it moved the apps and data of the users
e it set the product key
f it added the settings
10 it added a driver
11 it turned on a feature
12 it turned off a feature
15 it made a file
16 it wrote to the registry
17 it started
18 it ran sysprep
19 it asked the questions of the first start
1a it began the first start
1b it finished the first start
1c it began the second start
1d it finished the second start
1e it was about to ask the questions of the first start
1f it had asked the questions of the first start
20 it added a provisioning package
]],

  activation = [[
c004b100 - the server says that this computer can't be activated
c004c001 - the server says that the product key isn't valid
c004c003 - the server says that the product key is blocked
c004c008 - the product key was used on too many computers
c004c020 - the product key for many computers has none left
c004c021 - the product key for many computers has none left, even with the extra ones
c004f009 - the time to try windows without activating it is over
c004f00f - too many parts of the computer changed
c004f014 - there's no product key
c004f02c - the data for activating by phone or without a network has the wrong format
c004f035 - this product key for companies doesn't work here, because the computer didn't come with a windows that can be upgraded
c004f038 - too few computers asked the activation server of the company (kms), it wants 25, or 5 for servers
c004f039 - the activation server of the company (kms) isn't turned on
c004f041 - the activation server of the company (kms) isn't activated itself
c004f042 - the activation server of the company (kms) can't activate this
c004f050 - the product key isn't valid
c004f051 - the product key is blocked
c004f064 - the time to use a windows that isn't genuine is over
c004f06c - the clocks of the computer and the activation server are too far apart
c004f074 - no activation server of the company (kms) answers
]],

  bugs = [[
1 APC_INDEX_MISMATCH a driver didn't put back what it had turned off
a IRQL_NOT_LESS_OR_EQUAL a driver used memory at a moment when it may not, or with a wrong address
18 REFERENCE_BY_POINTER a driver counted wrong how often something is in use
19 BAD_POOL_HEADER a driver broke the memory of the kernel, or the memory itself is broken
1a MEMORY_MANAGEMENT the list of memory pages is broken, often because of a driver or broken memory
1e KMODE_EXCEPTION_NOT_HANDLED a driver had an error nobody caught, the first number in brackets says which
23 FAT_FILE_SYSTEM a drive with the file system fat is broken
24 NTFS_FILE_SYSTEM the disk or its file system is broken
2e DATA_BUS_ERROR broken memory, or a driver that used an address that doesn't exist
3b SYSTEM_SERVICE_EXCEPTION an error while a program called windows, the first number in brackets says which
3d INTERRUPT_EXCEPTION_NOT_HANDLED an error while windows answered a device
3f NO_MORE_SYSTEM_PTES the kernel ran out of room for its lists of memory, often because of a driver
44 MULTIPLE_IRP_COMPLETE_REQUESTS a driver finished the same request twice
4e PFN_LIST_CORRUPT the list of memory pages is broken, often because of a driver or broken memory
50 PAGE_FAULT_IN_NONPAGED_AREA a driver used memory that isn't there, or the memory is broken
51 REGISTRY_ERROR the registry is broken
5c HAL_INITIALIZATION_FAILED the part of windows closest to the hardware didn't start
74 BAD_SYSTEM_CONFIG_INFO the registry or the boot configuration has something wrong in it
76 PROCESS_HAS_LOCKED_PAGES a driver didn't let go of memory
77 KERNEL_STACK_INPAGE_ERROR windows couldn't read its own memory back from the disk
7a KERNEL_DATA_INPAGE_ERROR windows couldn't read its own memory back from the disk, often because the disk or its cable is broken
7b INACCESSIBLE_BOOT_DEVICE windows can't read the disk it starts from, often after a change of the sata mode or a missing driver
7e SYSTEM_THREAD_EXCEPTION_NOT_HANDLED a driver had an error nobody caught, the first number in brackets says which
7f UNEXPECTED_KERNEL_MODE_TRAP the processor reported an error, often because of broken memory or a full stack
80 NMI_HARDWARE_FAILURE the hardware reported an error
8e KERNEL_MODE_EXCEPTION_NOT_HANDLED a driver had an error nobody caught, the first number in brackets says which
9c MACHINE_CHECK_EXCEPTION the processor reported an error in the hardware
9f DRIVER_POWER_STATE_FAILURE a driver got stuck while the computer went to sleep or woke up
a0 INTERNAL_POWER_ERROR something went wrong with sleep or hibernation
a5 ACPI_BIOS_ERROR the firmware of the computer doesn't follow the rules, an update of it may help
be ATTEMPTED_WRITE_TO_READONLY_MEMORY a driver wrote to memory that is read-only
c1 SPECIAL_POOL_DETECTED_MEMORY_CORRUPTION a driver wrote past the end of its memory
c2 BAD_POOL_CALLER a driver asked for memory or gave it back in a wrong way
c4 DRIVER_VERIFIER_DETECTED_VIOLATION driver verifier, the tool that watches drivers, found a mistake
c5 DRIVER_CORRUPTED_EXPOOL a driver broke the memory of the kernel
c9 DRIVER_VERIFIER_IOMANAGER_VIOLATION driver verifier, the tool that watches drivers, found a mistake
ce DRIVER_UNLOADED_WITHOUT_CANCELLING_PENDING_OPERATIONS a driver was unloaded before it was done
d1 DRIVER_IRQL_NOT_LESS_OR_EQUAL a driver used memory at a moment when it may not, or with a wrong address
d5 DRIVER_PAGE_FAULT_IN_FREED_SPECIAL_POOL a driver used memory it had already given back
d6 DRIVER_PAGE_FAULT_BEYOND_END_OF_ALLOCATION a driver went past the end of its memory
da SYSTEM_PTE_MISUSE a driver used the lists of memory in a wrong way
e2 MANUALLY_INITIATED_CRASH somebody made the computer crash on purpose, with the keyboard or a debugger
ea THREAD_STUCK_IN_DEVICE_DRIVER the driver of the graphics card is stuck in a loop
ed UNMOUNTABLE_BOOT_VOLUME the file system of the disk that windows starts from is broken
ef CRITICAL_PROCESS_DIED a program that windows can't live without ended
f4 CRITICAL_OBJECT_TERMINATION a program that windows can't live without ended, often because the disk was gone for a moment
f5 FLTMGR_FILE_SYSTEM a filter for files failed, like the one of a virus scanner
f7 DRIVER_OVERRAN_STACK_BUFFER a driver wrote past the end of a buffer on the stack
fc ATTEMPTED_EXECUTE_OF_NOEXECUTE_MEMORY a driver tried to run something that is only data
fe BUGCODE_USB_DRIVER a usb driver made a mistake
101 CLOCK_WATCHDOG_TIMEOUT a core of the processor doesn't answer any more, often because of overclocking or the firmware
109 CRITICAL_STRUCTURE_CORRUPTION something changed the kernel, a driver or broken memory
10d WDF_VIOLATION a driver used windows' framework for drivers in a wrong way
10e VIDEO_MEMORY_MANAGEMENT_INTERNAL the memory of the graphics card is in a wrong state, often because of its driver
113 VIDEO_DXGKRNL_FATAL_ERROR the part of windows that draws had an error, often because of the graphics driver
116 VIDEO_TDR_FAILURE the graphics card didn't answer, and restarting its driver failed
117 VIDEO_TDR_TIMEOUT_DETECTED the graphics card didn't answer in time and its driver was restarted. not a crash
119 VIDEO_SCHEDULER_INTERNAL_ERROR the graphics card reported something impossible
124 WHEA_UNCORRECTABLE_ERROR the hardware reported an error, often the processor, too little voltage or overclocking
12b FAULTY_HARDWARE_CORRUPTED_PAGE a bit in the memory was flipped, so the memory is probably broken
133 DPC_WATCHDOG_VIOLATION a driver kept windows waiting for too long, often the one of an ssd
139 KERNEL_SECURITY_CHECK_FAILURE something in the kernel's memory is broken, often because of a driver
13a KERNEL_MODE_HEAP_CORRUPTION a driver broke the memory of the kernel
144 BUGCODE_USB3_DRIVER a usb 3 driver made a mistake
14f PDC_WATCHDOG_TIMEOUT something got stuck while the computer went into or out of modern standby
154 UNEXPECTED_STORE_EXCEPTION the part of windows that packs memory had an error, often because of the disk
17e MICROCODE_REVISION_MISMATCH the cores of the processor have different microcode
18b SECURE_KERNEL_ERROR the protected part of the kernel had an error
1c8 MANUALLY_INITIATED_POWER_BUTTON_HOLD somebody held the power button
1ca SYNTHETIC_WATCHDOG_TIMEOUT the whole computer didn't answer any more, so windows crashed on purpose
1d3 WFP_INVALID_OPERATION a filter for the network made a mistake, like the one of a firewall or vpn
20001 HYPERVISOR_ERROR the hypervisor, which runs virtual machines, had an error
1000007e SYSTEM_THREAD_EXCEPTION_NOT_HANDLED_M a driver had an error nobody caught, the first number in brackets says which
1000008e KERNEL_MODE_EXCEPTION_NOT_HANDLED_M a driver had an error nobody caught, the first number in brackets says which
c000021a WINLOGON_FATAL_ERROR the program for logging on or another important one ended, often after a broken update
c0000221 STATUS_IMAGE_CHECKSUM_MISMATCH a driver or a file of windows is broken
deaddead MANUALLY_INITIATED_CRASH1 somebody made the computer crash on purpose
]],

  logon = [[
0 System the system itself, only while windows starts
2 Interactive at the computer itself, with keyboard and screen
3 Network over the network, like for a shared folder
4 Batch a scheduled task
5 Service a service that starts with a user
7 Unlock the locked screen was unlocked
8 NetworkCleartext over the network, and the password arrived readable, like with basic auth in iis
9 NewCredentials runas /netonly, the program uses another account only on the network
10 RemoteInteractive over remote desktop
11 CachedInteractive at the computer itself, while no domain controller could be reached
12 CachedRemoteInteractive over remote desktop, while no domain controller could be reached
13 CachedUnlock the locked screen was unlocked, while no domain controller could be reached
]],

  reasons = [[
1833 Impersonation the server can act as the user on its own computer
1840 Delegation the server can act as the user on other computers too
1842 yes yes
1843 no no
1936 TokenElevationTypeDefault the program has everything the user may do, because uac is off or the user is no administrator
1937 TokenElevationTypeFull the program runs as administrator, after the question of uac
1938 TokenElevationTypeLimited the user is an administrator, but the program runs without these rights
2304 - an error during the logon
2305 - the account was only valid until a date that has passed
2306 - the service netlogon isn't running
2307 - the account is locked after too many wrong passwords
2308 - the user doesn't have the right to log on this way
2309 - the password is too old
2310 - the account is turned off
2311 - the user may not log on at this time
2312 - the user may not log on from this computer
2313 - wrong name or password
2314 - the id of the domain doesn't fit
2315 - the user has to log on with a smart card
]],

  events = [[
104 somebody cleared a log
1100 the service that writes the logs was stopped, like when the computer shuts down
1102 somebody cleared the security log
4608 windows starts
4616 the time of the computer was changed
4624 somebody logged on, the logon type says how
4625 a logon failed, the status says why
4627 the groups of somebody who logged on
4634 a session ended
4647 a user logged off
4648 a program logged on with a name and password it was given, like runas
4649 somebody sent the same logon message a second time
4656 somebody asked for access to a file, a registry key or another object
4657 a value in the registry was changed
4658 a file, a registry key or another object was closed
4660 a file, a registry key or another object was deleted
4661 somebody asked for access to something in the directory of users
4662 somebody did something with an object in active directory
4663 somebody used a file, a registry key or another object
4670 the permissions of an object were changed
4672 somebody with administrator rights logged on
4673 somebody used a special right, like changing the time
4674 somebody used a special right on an object
4688 a program was started
4689 a program ended
4697 a service was installed
4698 a scheduled task was made
4699 a scheduled task was deleted
4700 a scheduled task was turned on
4701 a scheduled task was turned off
4702 a scheduled task was changed
4704 a user got a new right
4705 a right was taken from a user
4719 what gets written to the security log was changed
4720 a user was made
4722 a user was turned on
4723 a user tried to change their own password
4724 somebody tried to reset the password of another user
4725 a user was turned off
4726 a user was deleted
4728 somebody was added to a global group of the domain
4729 somebody was taken out of a global group of the domain
4731 a local group was made
4732 somebody was added to a local group, like administrators
4733 somebody was taken out of a local group
4734 a local group was deleted
4735 a local group was changed
4738 a user was changed
4739 the rules of the domain were changed, like the ones for passwords
4740 a user was locked after too many wrong passwords
4741 an account for a computer was made
4742 an account for a computer was changed
4743 an account for a computer was deleted
4756 somebody was added to a universal group
4757 somebody was taken out of a universal group
4765 an account got an old id from another domain
4767 a locked user was unlocked
4768 somebody asked the domain controller for a kerberos ticket, the start of every logon in a domain
4769 somebody asked the domain controller for a kerberos ticket for a service
4770 a kerberos ticket for a service was renewed
4771 a kerberos logon failed, often because of a wrong password
4776 the domain controller checked a name and password with the old ntlm
4778 somebody came back to a remote desktop session or switched to it
4779 somebody left a remote desktop session without logging off, or switched to another user
4781 an account got a new name
4798 somebody looked up in which local groups a user is
4799 somebody looked up who is in a local group
4800 the screen was locked
4801 the screen was unlocked
4802 the screen saver started
4803 the screen saver ended
4904 a program registered to write to the security log
4905 a program doesn't write to the security log any more
4907 what gets written down about an object was changed
4946 a rule was added to the firewall
4947 a rule of the firewall was changed
4948 a rule of the firewall was deleted
4964 somebody from a watched group logged on
5024 the firewall started
5025 the firewall was stopped
5038 a file doesn't fit its signature, so it was changed or is broken
5136 an object in active directory was changed
5137 an object in active directory was made
5139 an object in active directory was moved
5140 somebody opened a shared folder
5141 an object in active directory was deleted
5142 a shared folder was made
5143 a shared folder was changed
5144 a shared folder was deleted
5145 it was checked whether somebody may use a file in a shared folder
5152 the firewall blocked a packet
5156 the firewall let a connection through
5157 the firewall blocked a connection
5158 the firewall let a program listen on a port
6416 a new device was plugged in
]],

  system = [[
41 the computer restarted without shutting down first, because of a crash, a power cut or a held power button
1001 a report after a crash, the text says which program or blue screen
1000 a program crashed, the text says which file it was
1002 a program didn't respond any more and was closed
1026 a .net program crashed
1074 somebody or a program restarted or shut down the computer, the text says who
1033 a program was installed, the status at the end says whether it worked
1034 a program was removed, the status at the end says whether it worked
11707 an installation worked
11708 an installation failed
1116 defender found malware, the text says where
1117 defender did something against malware, the text says what
5001 the part of defender that watches all the time was turned off
5007 a setting of defender was changed
4104 a powershell script that ran, with its text
4103 a powershell command that ran, with its arguments
6005 the service that writes the logs started, so windows started
6006 the service that writes the logs was stopped, so windows was shut down properly
6008 the last shutdown came as a surprise
6013 how many seconds the computer has been running
7000 a service didn't start
7001 a service didn't start, because another one it needs failed
7009 a service took too long to start
7011 a service took too long to answer
7022 a service got stuck while it started
7023 a service ended with an error
7024 a service ended with an error of its own
7026 a driver didn't load while windows started
7031 a service ended when it should not, and windows does something about it, like starting it again
7034 a service ended when it should not
7036 a service started or stopped
7040 somebody changed whether a service starts by itself
7045 a service was installed
10010 a com program didn't start in time
10016 a program may not start a com program. microsoft says it's harmless and can be ignored
36871 windows couldn't set up tls, often because the versions or the certificate don't fit
36874 a client wanted a tls connection, but has no encryption in common with this computer
36882 the certificate of the other side comes from an authority that this computer doesn't trust
36887 the other side ended a tls connection with an alert, the number says why
36888 this computer ended a tls connection with an alert, the number says why
]],

  sysmon = [[
1 a program was started
2 a program changed the time at which a file was made
3 a program opened a connection to the network
4 sysmon started or stopped
5 a program ended
6 a driver was loaded
7 a program loaded a dll
8 a program started a thread inside of another program, malware does that to hide
9 a program read the disk directly, past the file system
10 a program opened another one, like to read its memory
11 a file was made or overwritten
12 a key or value in the registry was made or deleted
13 a value in the registry was set
14 a key or value in the registry got a new name
15 a file got a hidden second part, browsers write there that it was downloaded
16 the settings of sysmon were changed
17 a named pipe was made
18 a program connected to a named pipe
19 a wmi filter was made, which waits for something to happen
20 a wmi consumer was made, which does something when a filter fits
21 a wmi consumer was connected to a filter
22 a program looked up a name in the dns
23 a file was deleted, and sysmon kept a copy
24 something was copied to the clipboard
25 the code of a running program was replaced, malware does that to hide
26 a file was deleted
27 sysmon blocked a new program file
28 sysmon blocked the shredding of a file
29 a new program file was made
255 sysmon had an error
]],

  kerberos = [[
0 KDC_ERR_NONE it worked
1 KDC_ERR_NAME_EXP the entry of the user is too old
2 KDC_ERR_SERVICE_EXP the entry of the service is too old
3 KDC_ERR_BAD_PVNO another version of kerberos
6 KDC_ERR_C_PRINCIPAL_UNKNOWN there's no user with that name
7 KDC_ERR_S_PRINCIPAL_UNKNOWN there's no service with that name, often because its spn is missing
8 KDC_ERR_PRINCIPAL_NOT_UNIQUE two accounts have the same name or spn
9 KDC_ERR_NULL_KEY the account has no key, a new password makes one
a KDC_ERR_CANNOT_POSTDATE tickets that start later aren't allowed
b KDC_ERR_NEVER_VALID the ticket would end before it starts, so the clocks are probably wrong
c KDC_ERR_POLICY not allowed, like a logon at the wrong time or from the wrong computer
d KDC_ERR_BADOPTION the ticket can't be made that way, often because the account isn't trusted for delegation
e KDC_ERR_ETYPE_NOSUPP the two sides have no encryption in common
f KDC_ERR_SUMTYPE_NOSUPP the two sides have no checksum in common
10 KDC_ERR_PADATA_TYPE_NOSUPP this kind of logon isn't supported, often a smart card while the domain controller has no certificate for that
12 KDC_ERR_CLIENT_REVOKED the account is turned off, locked or too old
13 KDC_ERR_SERVICE_REVOKED the account of the service is turned off, locked or too old
14 KDC_ERR_TGT_REVOKED the ticket was revoked
17 KDC_ERR_KEY_EXPIRED the password is too old
18 KDC_ERR_PREAUTH_FAILED wrong password
19 KDC_ERR_PREAUTH_REQUIRED the first message without the password was refused. that's normal, the next one has it
1b KDC_ERR_MUST_USE_USER2USER the service is a user without an spn
1d KDC_ERR_SVC_UNAVAILABLE the service isn't available right now
1f KRB_AP_ERR_BAD_INTEGRITY the ticket can't be decrypted
20 KRB_AP_ERR_TKT_EXPIRED the ticket is too old. that's normal, the computer gets a new one
21 KRB_AP_ERR_TKT_NYV the ticket isn't valid yet, so the clocks are probably wrong
22 KRB_AP_ERR_REPEAT the same message came twice, by a network error or an attacker
23 KRB_AP_ERR_NOT_US the ticket is for another server
24 KRB_AP_ERR_BADMATCH the ticket belongs to another user than the message says
25 KRB_AP_ERR_SKEW the clocks are more than five minutes apart
26 KRB_AP_ERR_BADADDR the ticket came from another address
27 KRB_AP_ERR_BADVERSION another version of kerberos
28 KRB_AP_ERR_MSG_TYPE the wrong kind of message
29 KRB_AP_ERR_MODIFIED the server can't read the ticket, often because the spn belongs to another account
2a KRB_AP_ERR_BADORDER the messages came in the wrong order
2c KRB_AP_ERR_BADKEYVER the server doesn't have this version of the key
2d KRB_AP_ERR_NOKEY the server doesn't have its key
34 KRB_ERR_RESPONSE_TOO_BIG the answer is too big for udp, the computer asks again over tcp. that's normal
3c KRB_ERR_GENERIC an error, the text says more
3d KRB_ERR_FIELD_TOOLONG the request is too long
3e KDC_ERR_CLIENT_NOT_TRUSTED the smart card's certificate isn't trusted
44 KDC_ERR_WRONG_REALM the user belongs to another domain
]],

  encryption = [[
1 des-cbc-crc, long broken
3 des-cbc-md5, long broken
11 aes-128
12 aes-256
17 rc4, weak. tickets with it are what kerberoasting is after, guessing the password of a service from its ticket
18 rc4 for export, weak
ffffffff none, because the request failed
]],

  account = [[
1 SCRIPT runs a logon script
2 ACCOUNTDISABLE turned off
8 HOMEDIR_REQUIRED needs a home folder
16 LOCKOUT locked
32 PASSWD_NOTREQD needs no password
64 PASSWD_CANT_CHANGE can't change the password
128 ENCRYPTED_TEXT_PWD_ALLOWED the password is stored in a way that it can be read back
256 TEMP_DUPLICATE_ACCOUNT the main account is in another domain
512 NORMAL_ACCOUNT a normal user
2048 INTERDOMAIN_TRUST_ACCOUNT the account of a trusted domain
4096 WORKSTATION_TRUST_ACCOUNT a computer in the domain
8192 SERVER_TRUST_ACCOUNT a domain controller
65536 DONT_EXPIRE_PASSWORD the password never gets too old
131072 MNS_LOGON_ACCOUNT an old kind of cluster
262144 SMARTCARD_REQUIRED has to log on with a smart card
524288 TRUSTED_FOR_DELEGATION may act as any user on every other server (unconstrained delegation)
1048576 NOT_DELEGATED no server may act as this user
2097152 USE_DES_KEY_ONLY only uses des, which is long broken
4194304 DONT_REQ_PREAUTH gives out kerberos answers without a password, so it can be guessed offline (as-rep roasting)
8388608 PASSWORD_EXPIRED the password is too old
16777216 TRUSTED_TO_AUTH_FOR_DELEGATION may act as other users on some servers, even without their logon
67108864 PARTIAL_SECRETS_ACCOUNT a read-only domain controller
]],

  -- the same with other numbers, in the security log as "new uac value" and as %%2080 to %%2101
  audit = [[
1 turned off
2 needs a home folder
4 needs no password
8 the main account is in another domain
16 a normal user
32 an old kind of cluster
64 the account of a trusted domain
128 a computer in the domain
256 a domain controller
512 the password never gets too old
1024 locked
2048 the password is stored in a way that it can be read back
4096 has to log on with a smart card
8192 may act as any user on every other server (unconstrained delegation)
16384 no server may act as this user
32768 only uses des, which is long broken
65536 gives out kerberos answers without a password, so it can be guessed offline (as-rep roasting)
131072 the password is too old
262144 may act as other users on some servers, even without their logon
524288 leaves out the list of groups in kerberos tickets
2097152 gets tickets with aes
]],

  kinds = [[
268435456 a group
268435457 a list for emails, not for permissions
536870912 a local group of the domain
536870913 a local list for emails, not for permissions
805306368 a user
805306369 a computer
805306370 the account of a trusted domain
1073741824 a group that a program made
1073741825 a group that a program makes with a search
]],

  rights = [[
SeAssignPrimaryTokenPrivilege start a program as another user, when it has their token
SeAuditPrivilege write to the security log
SeBackupPrivilege read every file, whatever its permissions say
SeChangeNotifyPrivilege go through folders without a permission for them. everybody has it
SeCreateGlobalPrivilege share memory with the sessions of other users
SeCreatePagefilePrivilege make a page file
SeCreatePermanentPrivilege make objects in the kernel that stay
SeCreateSymbolicLinkPrivilege make symbolic links
SeCreateTokenPrivilege make a token for any user. nobody should have it
SeDebugPrivilege open every program and read or change its memory. whoever has it can become the system
SeDelegateSessionUserImpersonatePrivilege act as another user of the same session
SeEnableDelegationPrivilege decide which accounts may act as other users
SeImpersonatePrivilege act as a user who logs on to the program. services have it, and whoever has it can often become the system
SeIncreaseBasePriorityPrivilege give a program more time of the processor
SeIncreaseQuotaPrivilege give a program more memory
SeIncreaseWorkingSetPrivilege give a program more real memory
SeLoadDriverPrivilege load drivers, so run code in the kernel
SeLockMemoryPrivilege keep memory from being moved to the disk. databases want it
SeMachineAccountPrivilege add computers to the domain
SeManageVolumePrivilege work on whole drives, and make big files without filling them with zeros
SeProfileSingleProcessPrivilege measure a program
SeRelabelPrivilege change the integrity level of an object
SeRemoteShutdownPrivilege shut down the computer over the network
SeRestorePrivilege write every file, whatever its permissions say
SeSecurityPrivilege read and clear the security log
SeShutdownPrivilege shut down the computer
SeSyncAgentPrivilege read everything in active directory
SeSystemEnvironmentPrivilege change the settings of the firmware
SeSystemProfilePrivilege measure the whole system
SeSystemtimePrivilege change the time
SeTakeOwnershipPrivilege become the owner of every file
SeTcbPrivilege act as a part of the system itself
SeTimeZonePrivilege change the time zone
SeTrustedCredManAccessPrivilege read saved passwords as the credential manager
SeUndockPrivilege take a laptop out of its dock
SeInteractiveLogonRight log on at the computer itself
SeNetworkLogonRight log on over the network
SeBatchLogonRight run as a scheduled task
SeServiceLogonRight run as a service
SeRemoteInteractiveLogonRight log on over remote desktop
SeDenyInteractiveLogonRight may not log on at the computer itself
SeDenyNetworkLogonRight may not log on over the network
SeDenyBatchLogonRight may not run as a scheduled task
SeDenyServiceLogonRight may not run as a service
SeDenyRemoteInteractiveLogonRight may not log on over remote desktop
]],

  task = [[
0 - it worked
1 - the program ended with exit code 1, so it had an error of its own
41300 SCHED_S_TASK_READY the task waits for its next time
41301 SCHED_S_TASK_RUNNING the task is running right now
41302 SCHED_S_TASK_DISABLED the task is turned off
41303 SCHED_S_TASK_HAS_NOT_RUN the task has never run yet
41304 SCHED_S_TASK_NO_MORE_RUNS the task won't run again
41306 SCHED_S_TASK_TERMINATED somebody ended the task
80041315 SCHED_E_SERVICE_NOT_RUNNING the service for scheduled tasks isn't running
8004131f SCHED_E_ALREADY_RUNNING the task was still running, so it wasn't started again
80041326 SCHED_E_TASK_DISABLED the task is turned off
800710e0 - the task wasn't started, because its conditions don't allow it, like running on battery
]],

  -- "Ticket Options: 0x40810010"
  options = [[
40000000 can be passed on to another computer
20000000 was passed on from another computer
10000000 can be used to get tickets for other addresses
08000000 is for another address
04000000 may start later
02000000 starts later
00800000 can be renewed
00020000 is for another user (constrained delegation)
00010000 the names may be changed to the official ones
00000020 the domains on the way aren't checked
00000010 a shorter one that can be renewed is fine too
00000008 is encrypted with the key of another ticket
00000002 renews an older one
00000001 checks one that started later
]],

  -- what a program may do with a file, or with another program (sysmon's GrantedAccess)
  files = [[
1 read
2 write
4 append
8 read extra attributes
10 write extra attributes
20 run it or go through the folder
40 delete what's in the folder
80 read attributes
100 write attributes
10000 delete
20000 read permissions
40000 change permissions
80000 take ownership
100000 wait for it
1000000 change what gets logged about it
]],
  processes = [[
1 end it
2 start a thread in it
8 change its memory layout
10 read its memory
20 write its memory
40 copy its handles
80 start programs as its child
100 change its limits
200 change its settings
400 look at everything about it
800 pause it
1000 look at its name and state
10000 delete it
20000 read its permissions
40000 change its permissions
80000 take ownership of it
100000 wait until it ends
]],

  -- the letters in D:(A;OICI;FA;;;BA), from sddl.h
  sddl_types = [[
A may
D may not
OA may
OD may not
AU is logged
OU is logged
AL alarm
OL alarm
ML integrity level
XA may
XD may not
XU is logged
ZA may
RA attribute
SP central rule
TL trust level
FL filter
]],
  sddl_rights = [[
FA everything
FR read
FW write
FX run
KA everything
KR read
KW write
KX read
GA everything
GR read
GW write
GX run
SD delete
RC read permissions
WD change permissions
WO take ownership
NR programs with a lower level can't read
NW programs with a lower level can't write
NX programs with a lower level can't run it
]],
  -- the same letters mean something else for a service and in active directory
  sddl_service = [[
CC read its settings
DC change its settings
LC see whether it runs
SW see which services need it
RP start
WP stop
DT pause
LO ask it for its state
CR send it own commands
]],
  sddl_directory = [[
CC make objects in it
DC delete objects in it
LC list what's in it
SW write a checked value
RP read values
WP write values
DT delete it with everything in it
LO see it
CR use special rights
]],
  sddl_users = [[
AA access control assistance operators
AC all apps from the store
AN somebody without a name (anonymous)
AO account operators
AP protected users
AU everybody who logged on
BA administrators
BG guests
BO backup operators
BU users
CA cert publishers
CD who may ask for certificates over dcom
CG the group of whoever makes it
CN cloneable domain controllers
CO whoever makes it
CY cryptographic operators
DA domain admins
DC domain computers
DD domain controllers
DG domain guests
DU domain users
EA enterprise admins
ED all domain controllers
EK enterprise key admins
ER event log readers
ES rds endpoint servers
HA hyper-v administrators
HI high integrity level
IS iis_iusrs
IU users at the computer itself
KA key admins
LA the first administrator
LG the guest account
LS local service
LU performance log users
LW low integrity level
ME medium integrity level
MP medium plus integrity level
MU performance monitor users
NO network configuration operators
NS network service
NU users over the network
OW the owner
PA group policy creator owners
PO print operators
PS the object itself
PU power users
RA rds remote access servers
RC restricted programs
RD remote desktop users
RE replicators
RO enterprise read-only domain controllers
RS ras and ias servers
RU programs from before windows 2000
SA schema admins
SI system integrity level
SO server operators
SU services
SY the system
UD user-mode drivers
WD everyone
WR write restricted programs
]],

  -- the letters of icacls
  icacls = [[
F everything
M change
RX read and run
R read
W write
D delete
N nothing
DE delete
RC read permissions
WDAC change permissions
WO take ownership
S wait for it
AS change what gets logged
MA as much as possible
GR read
GW write
GE run
GA everything
RD read
WD write
AD append
REA read extra attributes
WEA write extra attributes
X run
DC delete what's inside
RA read attributes
WA write attributes
]],

  -- "Error 1722." in the text of an installer
  messages = [[
1303 the installer may not write into this folder
1304 a file couldn't be written, because of a missing permission or because a program uses it
1305 a file couldn't be read
1306 a program uses the file
1307 the disk is full
1308 a file of the installer is missing
1309 a file of the installer couldn't be opened
1310 a file couldn't be made, because of a missing permission or because a program uses it
1311 a .cab file of the installer is missing
1316 the installer looks for its own file and doesn't find it, often because it has another name now
1317 a folder couldn't be made
1320 the path is too long
1321 the installer may not change this file
1324 the path has a letter that isn't allowed
1325 that isn't a valid name for a file
1327 a folder is on a drive that isn't there, like a network drive
1330 the signature of a .cab file is broken, so the download probably is too
1334 a file is missing in the .cab file
1335 the .cab file is damaged, another download can help
1401 a key in the registry couldn't be made
1402 a key in the registry couldn't be opened, mostly because of its permissions
1404 a key in the registry couldn't be deleted
1406 a value in the registry couldn't be written, mostly because of its permissions
1500 another installation is running
1606 a folder can't be reached, often because the registry still names a network drive that is gone
1609 there's no user or group with that name
1704 an older installation stopped halfway and has to be undone first
1706 the original installer of the program is gone, and windows needs it
1707 the installation worked
1708 the installation failed
1712 the files for going back to the old state are gone
1714 the old version can't be removed, so the new one stops
1719 the installer service of windows doesn't run or is broken
1720 a script of the installer couldn't run
1721 a program of the installer couldn't be started
1722 a program that the installer started failed. the log says which one
1723 a dll of the installer couldn't run, often because another dll is missing
1730 only administrators can remove it
1904 a dll couldn't be registered, the hresult says why
1909 a shortcut couldn't be made
1920 a service didn't start during the installation
1921 a service couldn't be stopped
1922 a service couldn't be deleted
1923 a service couldn't be installed, often because the old one isn't gone yet
1925 only administrators can install it for all users
1926 the permissions of a file couldn't be changed
1935 a part of .net or visual c++ couldn't be installed, the hresult says why
2203 the installer can't open a file, often in the temp folder
2318 the file doesn't exist
2502 the installer may not write into its temp folder, running it as administrator often helps
2503 the installer may not write into its temp folder, running it as administrator often helps
2738 the installer needs vbscript, and it isn't set up on this computer
2755 windows can't read the .msi, often because it's on a network drive or encrypted
2869 an error happened, and its message couldn't be shown
]],

  -- "HTTP Error 500.30", the part behind the dot is only from iis
  iis = [[
401.1 the logon failed
401.2 the settings of the server don't allow this kind of logon
401.3 the user has no permission for the file
401.5 the application itself refused it
403.1 programs may not run in this folder
403.2 this folder may not be read
403.4 only with https
403.6 this ip address is blocked
403.7 the server wants a certificate from the client
403.13 the certificate of the client was revoked
403.14 the folder has no start page, and showing its list of files is turned off. often the app itself didn't start
403.16 the certificate of the client isn't trusted
403.17 the certificate of the client is too old or not valid yet
403.18 this address can't run in this application pool
404.0 the file doesn't exist
404.2 this kind of program is turned off in "isapi and cgi restrictions"
404.3 no mime type is set for this kind of file, so iis doesn't send it
404.4 nothing handles this kind of file
404.5 request filtering blocks something in the address
404.6 request filtering blocks this method, like PUT
404.7 request filtering blocks this kind of file
404.8 request filtering hides this folder, like bin
404.10 request filtering found a header that is too long
404.11 the address is encoded twice, like %252f
404.12 the address has letters that aren't ascii
404.13 the upload is too big, maxAllowedContentLength is 30 mb if nobody changed it
404.14 the address is too long
404.15 the part of the address behind the ? is too long
404.17 iis tried to send a program as a file, because its handler is missing
404.18 request filtering blocks something behind the ? in the address
404.19 a rule of request filtering blocks it
500.0 a module or program in iis failed
500.13 the server is too busy
500.19 web.config can't be read. a module is missing, a section is locked, or there's a typo
500.21 a handler needs a module that isn't installed, often asp.net
500.22 web.config has settings of the classic mode under httpModules
500.23 web.config has settings of the classic mode under httpHandlers
500.24 web.config turns on impersonation, which the integrated mode doesn't know
500.30 the asp.net core app crashed while it started, the event log says why
500.31 the version of .net that the asp.net core app needs isn't installed
500.32 the asp.net core app is 64-bit and the application pool 32-bit, or the other way around
500.33 the app doesn't use the framework of asp.net core, or its files don't fit together
500.34 two asp.net core apps in one application pool want to run in different ways
500.35 only one asp.net core app can run in an application pool
500.36 the hosting bundle of asp.net core is broken
500.37 the asp.net core app took more than two minutes to start
500.38 the dll of the asp.net core app is missing, often because it was published as a single file
500.50 a rule for incoming addresses in url rewrite has a mistake
500.52 a rule for outgoing pages in url rewrite has a mistake
502.1 the cgi program took too long
502.2 the cgi program ended without a proper answer
502.3 iis couldn't reach the server behind it
502.4 no server behind iis is free
502.5 the asp.net core app didn't start, often because its version of .net isn't installed
503.0 the application pool is stopped, often because it crashed several times
503.2 too many requests at once
503.3 the queue of asp.net is full
503.4 the queue of fastcgi is full, like of php
]],

  -- what a service does, "Start"=dword:00000002
  start = [[
0 loaded with the kernel
1 loaded while windows starts
2 starts by itself
3 starts when something needs it
4 turned off
]],

  device = [[
1 it isn't set up right, it probably has no driver
3 its driver is broken, or the computer has too little memory
9 windows doesn't know what it is, because it doesn't have a valid id
10 it doesn't start, often because of its driver
12 it needs something that another device uses already
14 it needs a restart
16 windows doesn't know what the device needs
18 its driver has to be installed again
19 its entries in the registry are broken
21 windows is removing it right now
22 it's turned off
24 it's gone, broken or doesn't have all of its drivers
28 it has no driver
29 the firmware of the computer turned it off
31 windows can't load its driver
32 its driver is turned off in the registry
33 windows can't find out what the device needs
34 it has to be set up by hand
35 the firmware of the computer knows too little about it
36 it wants another interrupt than the firmware gives it
37 its driver failed while starting
38 its old driver is still in memory, a restart helps
39 its driver is missing or broken
40 its entries in the registry are missing or wrong
41 its driver was loaded, but the device wasn't found
42 there's already a device like that
43 the device itself reported a problem, often a graphics card or something on usb
44 a program turned it off
45 it isn't connected
46 windows is shutting down
47 it was removed safely, but it's still plugged in
48 its driver is blocked, because it causes problems
49 the registry is too big
50 windows can't set all of its properties
51 it waits for another device
52 the signature of its driver isn't valid
53 the debugger of the kernel uses it
54 it failed and is being reset
]],

  roots = [[
HKLM HKEY_LOCAL_MACHINE the settings of the whole computer
HKCU HKEY_CURRENT_USER the settings of the user who is logged on
HKCR HKEY_CLASSES_ROOT which program opens which file
HKU HKEY_USERS the settings of all users
HKCC HKEY_CURRENT_CONFIG the settings of the hardware right now
]],

  values = [[
REG_SZ text
REG_EXPAND_SZ text with variables like %path% that get filled in
REG_MULTI_SZ several lines of text
REG_DWORD a number with 32 bits
REG_QWORD a number with 64 bits
REG_BINARY bytes
REG_NONE no type
REG_LINK a link to another key
]],
}
