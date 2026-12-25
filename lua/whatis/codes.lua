-- numbers and names that only mean something in one place, like key codes and system calls
local M = {}

-- who a user id usually belongs to. the ones of images are from their dockerfiles
M.users = {
  [0] = 'root, who may do everything',
  [33] = 'www-data on debian and ubuntu',
  [70] = 'postgres in its alpine image',
  [82] = 'www-data on alpine',
  [101] = 'nginx in its docker image',
  [472] = 'grafana in its docker image',
  [501] = 'the first person on a mac',
  [999] = 'postgres, mysql, mongodb, redis, valkey or rabbitmq in their docker images',
  [1000] = 'the first person on most linux systems, and node, jenkins and elasticsearch in their docker images',
  [1001] = 'the second person on most linux systems, and what bitnami images use',
  [5050] = 'pgadmin in its docker image',
  [10001] = 'loki and microsoft sql server in their docker images',
  [11211] = 'memcached in its docker image',
  [65532] = 'nonroot in distroless images',
  [65534] = 'nobody, for things that should own no files',
  [4294967295] = 'nobody signed in, like for services (it means -1)',
}

-- keyCode in browsers, and the virtual keys of windows
M.keys = {
  [8] = 'backspace', [9] = 'tab', [12] = 'clear', [13] = 'enter', [16] = 'shift', [17] = 'ctrl', [18] = 'alt',
  [19] = 'pause', [20] = 'caps lock', [27] = 'escape', [32] = 'space', [33] = 'page up', [34] = 'page down',
  [35] = 'end', [36] = 'home', [37] = 'arrow left', [38] = 'arrow up', [39] = 'arrow right', [40] = 'arrow down',
  [44] = 'print screen', [45] = 'insert', [46] = 'delete', [48] = '0', [49] = '1', [50] = '2', [51] = '3', [52] = '4',
  [53] = '5', [54] = '6', [55] = '7', [56] = '8', [57] = '9', [65] = 'a', [66] = 'b', [67] = 'c', [68] = 'd',
  [69] = 'e', [70] = 'f', [71] = 'g', [72] = 'h', [73] = 'i', [74] = 'j', [75] = 'k', [76] = 'l', [77] = 'm',
  [78] = 'n', [79] = 'o', [80] = 'p', [81] = 'q', [82] = 'r', [83] = 's', [84] = 't', [85] = 'u', [86] = 'v',
  [87] = 'w', [88] = 'x', [89] = 'y', [90] = 'z', [91] = 'the windows key, or the left command key',
  [92] = 'the right windows key', [93] = 'the menu key, or the right command key', [96] = '0 on the number pad',
  [97] = '1 on the number pad', [98] = '2 on the number pad', [99] = '3 on the number pad',
  [100] = '4 on the number pad', [101] = '5 on the number pad', [102] = '6 on the number pad',
  [103] = '7 on the number pad', [104] = '8 on the number pad', [105] = '9 on the number pad',
  [106] = '* on the number pad', [107] = '+ on the number pad', [109] = '- on the number pad',
  [110] = '. on the number pad', [111] = '/ on the number pad', [112] = 'f1', [113] = 'f2', [114] = 'f3', [115] = 'f4',
  [116] = 'f5', [117] = 'f6', [118] = 'f7', [119] = 'f8', [120] = 'f9', [121] = 'f10', [122] = 'f11', [123] = 'f12',
  [144] = 'num lock', [145] = 'scroll lock', [186] = ';', [187] = '=', [188] = ',', [189] = '-', [190] = '.',
  [191] = '/', [192] = '`', [219] = '[', [220] = '\\', [221] = ']', [222] = "'",
  [229] = 'an input method is still working on it, like for japanese (ime)',
}

-- keyCode of an event on a mac
M.mac_keys = {
  [0] = 'a', [1] = 's', [2] = 'd', [3] = 'f', [4] = 'h', [5] = 'g', [6] = 'z', [7] = 'x', [8] = 'c', [9] = 'v',
  [11] = 'b', [12] = 'q', [13] = 'w', [14] = 'e', [15] = 'r', [16] = 'y', [17] = 't', [18] = '1', [19] = '2',
  [20] = '3', [21] = '4', [22] = '6', [23] = '5', [24] = '=', [25] = '9', [26] = '7', [27] = '-', [28] = '8',
  [29] = '0', [30] = ']', [31] = 'o', [32] = 'u', [33] = '[', [34] = 'i', [35] = 'p', [36] = 'return', [37] = 'l',
  [38] = 'j', [39] = "'", [40] = 'k', [41] = ';', [42] = '\\', [43] = ',', [44] = '/', [45] = 'n', [46] = 'm',
  [47] = '.', [48] = 'tab', [49] = 'space', [50] = '`', [51] = 'backspace', [53] = 'escape',
  [54] = 'the right command key', [55] = 'command', [56] = 'shift', [57] = 'caps lock', [58] = 'option', [59] = 'ctrl',
  [60] = 'the right shift key', [61] = 'the right option key', [62] = 'the right ctrl key', [63] = 'fn', [64] = 'f17',
  [65] = '. on the number pad', [67] = '* on the number pad', [69] = '+ on the number pad',
  [71] = 'clear on the number pad', [72] = 'volume up', [73] = 'volume down', [74] = 'mute',
  [75] = '/ on the number pad', [76] = 'enter on the number pad', [78] = '- on the number pad', [79] = 'f18',
  [80] = 'f19', [81] = '= on the number pad', [82] = '0 on the number pad', [83] = '1 on the number pad',
  [84] = '2 on the number pad', [85] = '3 on the number pad', [86] = '4 on the number pad',
  [87] = '5 on the number pad', [88] = '6 on the number pad', [89] = '7 on the number pad', [90] = 'f20',
  [91] = '8 on the number pad', [92] = '9 on the number pad', [96] = 'f5', [97] = 'f6', [98] = 'f7', [99] = 'f3',
  [100] = 'f8', [101] = 'f9', [103] = 'f11', [105] = 'f13', [106] = 'f16', [107] = 'f14', [109] = 'f10',
  [110] = 'the menu key', [111] = 'f12', [113] = 'f15', [114] = 'help', [115] = 'home', [116] = 'page up',
  [117] = 'delete', [118] = 'f4', [119] = 'end', [120] = 'f2', [121] = 'page down', [122] = 'f1', [123] = 'arrow left',
  [124] = 'arrow right', [125] = 'arrow down', [126] = 'arrow up',
}

-- adb shell input keyevent, and keyCode in android apps
M.android_keys = {
  [3] = 'home', [4] = 'back', [5] = 'call', [6] = 'end call', [7] = '0', [8] = '1', [9] = '2', [10] = '3', [11] = '4',
  [12] = '5', [13] = '6', [14] = '7', [15] = '8', [16] = '9', [17] = '*', [18] = '#', [19] = 'arrow up',
  [20] = 'arrow down', [21] = 'arrow left', [22] = 'arrow right', [23] = 'the middle of the arrow keys',
  [24] = 'volume up', [25] = 'volume down', [26] = 'the power button', [27] = 'camera', [28] = 'clear', [29] = 'a',
  [30] = 'b', [31] = 'c', [32] = 'd', [33] = 'e', [34] = 'f', [35] = 'g', [36] = 'h', [37] = 'i', [38] = 'j',
  [39] = 'k', [40] = 'l', [41] = 'm', [42] = 'n', [43] = 'o', [44] = 'p', [45] = 'q', [46] = 'r', [47] = 's',
  [48] = 't', [49] = 'u', [50] = 'v', [51] = 'w', [52] = 'x', [53] = 'y', [54] = 'z', [55] = ',', [56] = '.',
  [57] = 'alt left', [58] = 'alt right', [59] = 'shift left', [60] = 'shift right', [61] = 'tab', [62] = 'space',
  [64] = 'browser', [65] = 'mail', [66] = 'enter', [67] = 'backspace', [68] = '`', [69] = '-', [70] = '=', [71] = '[',
  [72] = ']', [73] = '\\', [74] = ';', [75] = "'", [76] = '/', [77] = '@', [79] = 'the button on a headset', [81] = '+',
  [82] = 'menu', [84] = 'search', [85] = 'play or pause', [86] = 'stop playing', [87] = 'next song',
  [88] = 'previous song', [89] = 'media rewind', [90] = 'media fast forward', [91] = 'mute the microphone',
  [92] = 'page up', [93] = 'page down', [111] = 'escape', [112] = 'delete', [113] = 'ctrl left', [114] = 'ctrl right',
  [115] = 'caps lock', [116] = 'scroll lock', [117] = 'meta left', [118] = 'meta right', [119] = 'fn',
  [120] = 'print screen, takes a screenshot', [121] = 'break', [122] = 'move home', [123] = 'move end',
  [124] = 'insert', [125] = 'forward', [126] = 'media play', [127] = 'media pause', [131] = 'f1', [132] = 'f2',
  [133] = 'f3', [134] = 'f4', [135] = 'f5', [136] = 'f6', [137] = 'f7', [138] = 'f8', [139] = 'f9', [140] = 'f10',
  [141] = 'f11', [142] = 'f12', [143] = 'num lock', [144] = '0 on the number pad', [145] = '1 on the number pad',
  [146] = '2 on the number pad', [147] = '3 on the number pad', [148] = '4 on the number pad',
  [149] = '5 on the number pad', [150] = '6 on the number pad', [151] = '7 on the number pad',
  [152] = '8 on the number pad', [153] = '9 on the number pad', [164] = 'mute the speaker', [176] = 'settings',
  [187] = 'the list of open apps', [204] = 'language switch', [219] = 'assist', [220] = 'brightness down',
  [221] = 'brightness up', [223] = 'sleep', [224] = 'wake up', [231] = 'voice assist',
  [276] = 'sleep, unless something keeps the screen on', [277] = 'cut', [278] = 'copy', [279] = 'paste',
  [318] = 'take a screenshot',
}

-- what a linux process may do without being root. the first one is bit 0
M.capabilities = {
  'chown', 'dac_override', 'dac_read_search', 'fowner', 'fsetid', 'kill', 'setgid', 'setuid', 'setpcap',
  'linux_immutable', 'net_bind_service', 'net_broadcast', 'net_admin', 'net_raw', 'ipc_lock', 'ipc_owner', 'sys_module',
  'sys_rawio', 'sys_chroot', 'sys_ptrace', 'sys_pacct', 'sys_admin', 'sys_boot', 'sys_nice', 'sys_resource', 'sys_time',
  'sys_tty_config', 'mknod', 'lease', 'audit_write', 'audit_control', 'setfcap', 'mac_override', 'mac_admin', 'syslog',
  'wake_alarm', 'block_suspend', 'audit_read', 'perfmon', 'bpf', 'checkpoint_restore',
}

-- the names in order. =424 jumps to that number
M.syscalls = {
  x86_64 = [[
    read write open close stat fstat lstat poll lseek mmap mprotect munmap brk rt_sigaction rt_sigprocmask
    rt_sigreturn ioctl pread64 pwrite64 readv writev access pipe select sched_yield mremap msync mincore madvise
    shmget shmat shmctl dup dup2 pause nanosleep getitimer alarm setitimer getpid sendfile socket connect accept
    sendto recvfrom sendmsg recvmsg shutdown bind listen getsockname getpeername socketpair setsockopt getsockopt
    clone fork vfork execve exit wait4 kill uname semget semop semctl shmdt msgget msgsnd msgrcv msgctl fcntl flock
    fsync fdatasync truncate ftruncate getdents getcwd chdir fchdir rename mkdir rmdir creat link unlink symlink
    readlink chmod fchmod chown fchown lchown umask gettimeofday getrlimit getrusage sysinfo times ptrace getuid
    syslog getgid setuid setgid geteuid getegid setpgid getppid getpgrp setsid setreuid setregid getgroups setgroups
    setresuid getresuid setresgid getresgid getpgid setfsuid setfsgid getsid capget capset rt_sigpending
    rt_sigtimedwait rt_sigqueueinfo rt_sigsuspend sigaltstack utime mknod uselib personality ustat statfs fstatfs
    sysfs getpriority setpriority sched_setparam sched_getparam sched_setscheduler sched_getscheduler
    sched_get_priority_max sched_get_priority_min sched_rr_get_interval mlock munlock mlockall munlockall vhangup
    modify_ldt pivot_root _sysctl prctl arch_prctl adjtimex setrlimit chroot sync acct settimeofday mount umount2
    swapon swapoff reboot sethostname setdomainname iopl ioperm create_module init_module delete_module
    get_kernel_syms query_module quotactl nfsservctl getpmsg putpmsg afs_syscall tuxcall security gettid readahead
    setxattr lsetxattr fsetxattr getxattr lgetxattr fgetxattr listxattr llistxattr flistxattr removexattr
    lremovexattr fremovexattr tkill time futex sched_setaffinity sched_getaffinity set_thread_area io_setup
    io_destroy io_getevents io_submit io_cancel get_thread_area lookup_dcookie epoll_create epoll_ctl_old
    epoll_wait_old remap_file_pages getdents64 set_tid_address restart_syscall semtimedop fadvise64 timer_create
    timer_settime timer_gettime timer_getoverrun timer_delete clock_settime clock_gettime clock_getres
    clock_nanosleep exit_group epoll_wait epoll_ctl tgkill utimes vserver mbind set_mempolicy get_mempolicy mq_open
    mq_unlink mq_timedsend mq_timedreceive mq_notify mq_getsetattr kexec_load waitid add_key request_key keyctl
    ioprio_set ioprio_get inotify_init inotify_add_watch inotify_rm_watch migrate_pages openat mkdirat mknodat
    fchownat futimesat newfstatat unlinkat renameat linkat symlinkat readlinkat fchmodat faccessat pselect6 ppoll
    unshare set_robust_list get_robust_list splice tee sync_file_range vmsplice move_pages utimensat epoll_pwait
    signalfd timerfd_create eventfd fallocate timerfd_settime timerfd_gettime accept4 signalfd4 eventfd2
    epoll_create1 dup3 pipe2 inotify_init1 preadv pwritev rt_tgsigqueueinfo perf_event_open recvmmsg fanotify_init
    fanotify_mark prlimit64 name_to_handle_at open_by_handle_at clock_adjtime syncfs sendmmsg setns getcpu
    process_vm_readv process_vm_writev kcmp finit_module sched_setattr sched_getattr renameat2 seccomp getrandom
    memfd_create kexec_file_load bpf execveat userfaultfd membarrier mlock2 copy_file_range preadv2 pwritev2
    pkey_mprotect pkey_alloc pkey_free statx io_pgetevents rseq uretprobe uprobe =424 pidfd_send_signal
    io_uring_setup io_uring_enter io_uring_register open_tree move_mount fsopen fsconfig fsmount fspick pidfd_open
    clone3 close_range openat2 pidfd_getfd faccessat2 process_madvise epoll_pwait2 mount_setattr quotactl_fd
    landlock_create_ruleset landlock_add_rule landlock_restrict_self memfd_secret process_mrelease futex_waitv
    set_mempolicy_home_node cachestat fchmodat2 map_shadow_stack futex_wake futex_wait futex_requeue statmount
    listmount lsm_get_self_attr lsm_set_self_attr lsm_list_modules mseal setxattrat getxattrat listxattrat
    removexattrat open_tree_attr file_getattr file_setattr listns rseq_slice_yield fchroot
  ]],
  arm64 = [[
    io_setup io_destroy io_submit io_cancel io_getevents setxattr lsetxattr fsetxattr getxattr lgetxattr fgetxattr
    listxattr llistxattr flistxattr removexattr lremovexattr fremovexattr getcwd lookup_dcookie eventfd2
    epoll_create1 epoll_ctl epoll_pwait dup dup3 fcntl inotify_init1 inotify_add_watch inotify_rm_watch ioctl
    ioprio_set ioprio_get flock mknodat mkdirat unlinkat symlinkat linkat renameat umount2 mount pivot_root
    nfsservctl statfs fstatfs truncate ftruncate fallocate faccessat chdir fchdir chroot fchmod fchmodat fchownat
    fchown openat close vhangup pipe2 quotactl getdents64 lseek read write readv writev pread64 pwrite64 preadv
    pwritev sendfile pselect6 ppoll signalfd4 vmsplice splice tee readlinkat newfstatat fstat sync fsync fdatasync
    sync_file_range timerfd_create timerfd_settime timerfd_gettime utimensat acct capget capset personality exit
    exit_group waitid set_tid_address unshare futex set_robust_list get_robust_list nanosleep getitimer setitimer
    kexec_load init_module delete_module timer_create timer_gettime timer_getoverrun timer_settime timer_delete
    clock_settime clock_gettime clock_getres clock_nanosleep syslog ptrace sched_setparam sched_setscheduler
    sched_getscheduler sched_getparam sched_setaffinity sched_getaffinity sched_yield sched_get_priority_max
    sched_get_priority_min sched_rr_get_interval restart_syscall kill tkill tgkill sigaltstack rt_sigsuspend
    rt_sigaction rt_sigprocmask rt_sigpending rt_sigtimedwait rt_sigqueueinfo rt_sigreturn setpriority getpriority
    reboot setregid setgid setreuid setuid setresuid getresuid setresgid getresgid setfsuid setfsgid times setpgid
    getpgid getsid setsid getgroups setgroups uname sethostname setdomainname getrlimit setrlimit getrusage umask
    prctl getcpu gettimeofday settimeofday adjtimex getpid getppid getuid geteuid getgid getegid gettid sysinfo
    mq_open mq_unlink mq_timedsend mq_timedreceive mq_notify mq_getsetattr msgget msgctl msgrcv msgsnd semget semctl
    semtimedop semop shmget shmctl shmat shmdt socket socketpair bind listen accept connect getsockname getpeername
    sendto recvfrom setsockopt getsockopt shutdown sendmsg recvmsg readahead brk munmap mremap add_key request_key
    keyctl clone execve mmap fadvise64 swapon swapoff mprotect msync mlock munlock mlockall munlockall mincore
    madvise remap_file_pages mbind get_mempolicy set_mempolicy migrate_pages move_pages rt_tgsigqueueinfo
    perf_event_open accept4 recvmmsg =260 wait4 prlimit64 fanotify_init fanotify_mark name_to_handle_at
    open_by_handle_at clock_adjtime syncfs setns sendmmsg process_vm_readv process_vm_writev kcmp finit_module
    sched_setattr sched_getattr renameat2 seccomp getrandom memfd_create bpf execveat userfaultfd membarrier mlock2
    copy_file_range preadv2 pwritev2 pkey_mprotect pkey_alloc pkey_free statx io_pgetevents rseq kexec_file_load
    =424 pidfd_send_signal io_uring_setup io_uring_enter io_uring_register open_tree move_mount fsopen fsconfig
    fsmount fspick pidfd_open clone3 close_range openat2 pidfd_getfd faccessat2 process_madvise epoll_pwait2
    mount_setattr quotactl_fd landlock_create_ruleset landlock_add_rule landlock_restrict_self memfd_secret
    process_mrelease futex_waitv set_mempolicy_home_node cachestat fchmodat2 map_shadow_stack futex_wake futex_wait
    futex_requeue statmount listmount lsm_get_self_attr lsm_set_self_attr lsm_list_modules mseal setxattrat
    getxattrat listxattrat removexattrat open_tree_attr file_getattr file_setattr listns rseq_slice_yield fchroot
  ]],
}

M.syscall_words = {
  read = 'reads from a file or socket',
  write = 'writes to a file or socket',
  open = 'opens a file',
  openat = 'opens a file',
  openat2 = 'opens a file, with rules for the path',
  close = 'closes a file or socket',
  close_range = 'closes many files at once',
  stat = 'asks about a file, like its size and mode',
  lstat = 'asks about a file, without following a link',
  fstat = 'asks about an open file',
  newfstatat = 'asks about a file, like its size and mode',
  statx = 'asks about a file, like its size and mode',
  statfs = 'asks about a filesystem',
  access = 'checks whether a file may be used',
  faccessat = 'checks whether a file may be used',
  faccessat2 = 'checks whether a file may be used',
  poll = 'waits for files or sockets',
  ppoll = 'waits for files or sockets',
  select = 'waits for files or sockets',
  pselect6 = 'waits for files or sockets',
  epoll_wait = 'waits for files or sockets',
  epoll_pwait = 'waits for files or sockets',
  epoll_pwait2 = 'waits for files or sockets',
  epoll_ctl = 'adds or removes a file or socket to wait for',
  mmap = 'gets memory, or puts a file into it',
  munmap = 'gives memory back',
  mprotect = 'changes whether memory can be read, written or run',
  mremap = 'makes a piece of memory bigger or smaller',
  brk = 'gets more memory',
  madvise = 'tells the kernel how memory will be used',
  mbind = 'puts memory near a processor (numa)',
  set_mempolicy = 'puts memory near a processor (numa)',
  get_mempolicy = 'asks where memory gets put (numa)',
  move_pages = 'moves memory to another processor (numa)',
  userfaultfd = "lets a program fill memory when it's touched",
  memfd_create = 'makes a file that only lives in memory',
  memfd_secret = "makes memory that even the kernel can't read",
  rt_sigaction = 'says what to do on a signal',
  rt_sigprocmask = 'holds signals back',
  ioctl = 'a special command for a device or terminal',
  fcntl = 'changes settings of an open file',
  flock = 'locks a file',
  socket = 'makes a socket',
  connect = 'connects a socket',
  accept = 'takes a new connection',
  accept4 = 'takes a new connection',
  bind = 'gives a socket its address and port',
  listen = 'waits for connections',
  sendto = 'sends over a socket',
  recvfrom = 'receives from a socket',
  sendmsg = 'sends over a socket',
  recvmsg = 'receives from a socket',
  setsockopt = 'changes settings of a socket',
  sendfile = 'copies between files or sockets',
  splice = 'moves data between a pipe and a file or socket',
  copy_file_range = 'copies a part of a file',
  clone = 'starts a process or thread',
  clone3 = 'starts a process or thread',
  fork = 'starts a copy of the process',
  vfork = 'starts a copy of the process that will run another program',
  execve = 'runs a program',
  execveat = 'runs a program',
  exit = 'ends the thread',
  exit_group = 'ends the process',
  wait4 = 'waits for a child process',
  waitid = 'waits for a child process',
  kill = 'sends a signal',
  tgkill = 'sends a signal to a thread',
  tkill = 'sends a signal to a thread',
  getpid = 'asks for its process id',
  gettid = 'asks for its thread id',
  futex = 'waits for a lock, or wakes who waits for it',
  futex_waitv = 'waits for one of several locks',
  set_robust_list = 'tidies up locks if the thread dies',
  rseq = 'makes short pieces of code per processor safe',
  nanosleep = 'sleeps',
  clock_nanosleep = 'sleeps',
  clock_gettime = 'asks for the time',
  clock_settime = 'sets the clock',
  clock_adjtime = 'adjusts the clock',
  settimeofday = 'sets the clock',
  adjtimex = 'adjusts the clock',
  gettimeofday = 'asks for the time',
  mkdir = 'makes a folder',
  mkdirat = 'makes a folder',
  rmdir = 'deletes an empty folder',
  unlink = 'deletes a file',
  unlinkat = 'deletes a file or folder',
  rename = 'renames a file',
  renameat = 'renames a file',
  renameat2 = 'renames a file',
  symlinkat = 'makes a link to a file',
  linkat = 'gives a file another name',
  readlink = 'reads where a link points to',
  readlinkat = 'reads where a link points to',
  getdents = 'lists a folder',
  getdents64 = 'lists a folder',
  getcwd = 'asks for the current folder',
  chdir = 'changes the current folder',
  chmod = 'changes the mode of a file',
  fchmod = 'changes the mode of a file',
  fchmodat = 'changes the mode of a file',
  fchmodat2 = 'changes the mode of a file',
  chown = 'changes who owns a file',
  fchown = 'changes who owns a file',
  fchownat = 'changes who owns a file',
  mknod = 'makes a device file or pipe',
  mknodat = 'makes a device file or pipe',
  truncate = 'cuts a file to a size',
  ftruncate = 'cuts a file to a size',
  fallocate = 'keeps space for a file',
  fsync = 'writes a file to the disk for real',
  fdatasync = 'writes a file to the disk for real',
  sync = 'writes everything to the disk for real',
  umask = "sets which rights new files don't get",
  utimensat = 'changes the times of a file',
  mount = 'mounts a filesystem',
  umount2 = 'unmounts a filesystem',
  move_mount = 'mounts a filesystem',
  fsopen = 'gets a filesystem ready to mount',
  open_tree = 'picks a mount to move or copy',
  pivot_root = 'swaps the root folder, containers do it',
  chroot = 'changes what / is for the process',
  unshare = 'gets own namespaces, like containers have',
  setns = 'enters a namespace, like docker exec does',
  setuid = 'becomes another user',
  setgid = 'becomes another group',
  setresuid = 'becomes another user',
  setresgid = 'becomes another group',
  setgroups = "changes the groups it's in",
  capset = 'changes its capabilities',
  capget = 'asks for its capabilities',
  prctl = 'changes settings of the process',
  arch_prctl = 'changes settings of the processor for the thread',
  personality = 'makes the kernel act like another one, or turns random addresses off',
  ptrace = 'looks into another process, debuggers do it',
  process_vm_readv = 'reads the memory of another process',
  process_vm_writev = 'writes into the memory of another process',
  pidfd_open = 'gets a handle for a process',
  pidfd_getfd = 'takes a file from another process',
  pidfd_send_signal = 'sends a signal',
  kcmp = 'compares two processes',
  perf_event_open = 'measures how fast something runs',
  bpf = 'loads a bpf program or uses its data',
  seccomp = 'limits which system calls the process may use',
  landlock_create_ruleset = 'limits which files the process may use',
  landlock_add_rule = 'limits which files the process may use',
  landlock_restrict_self = 'limits which files the process may use',
  keyctl = 'uses the keys the kernel stores',
  add_key = 'stores a key in the kernel',
  request_key = 'asks for a key the kernel stores',
  getrandom = 'gets random bytes',
  reboot = 'restarts or turns off the machine',
  kexec_load = 'starts another kernel',
  kexec_file_load = 'starts another kernel',
  init_module = 'loads a kernel module',
  finit_module = 'loads a kernel module',
  delete_module = 'removes a kernel module',
  swapon = 'starts using swap',
  swapoff = 'stops using swap',
  acct = 'turns on a log of every process',
  quotactl = 'changes how much space users get',
  syslog = 'reads the messages of the kernel, like dmesg',
  sethostname = 'changes the name of the machine',
  setdomainname = 'changes the domain name of the machine',
  iopl = 'gets direct access to hardware ports',
  ioperm = 'gets direct access to hardware ports',
  modify_ldt = 'changes how memory is split into segments',
  uselib = 'loads a library the old way',
  ustat = 'asks about a filesystem the old way',
  sysfs = 'lists the kinds of filesystems the old way',
  lookup_dcookie = "an old way to find a file's path, for profiling",
  name_to_handle_at = 'gets a handle for a file',
  open_by_handle_at = 'opens a file by its handle',
  fanotify_init = 'watches files for changes',
  fanotify_mark = 'watches files for changes',
  inotify_add_watch = 'watches a file or folder for changes',
  io_uring_setup = 'gets a queue for reading and writing without waiting',
  io_uring_enter = 'hands over reads and writes that wait in the queue',
  io_uring_register = 'gets files or memory ready for the queue',
  io_submit = 'starts reads and writes without waiting',
  sched_setaffinity = 'picks which processors it may run on',
  sched_getaffinity = 'asks which processors it may run on',
  sched_yield = 'lets others run first',
  sched_setscheduler = 'changes how the thread gets its turn',
  setpriority = 'changes how nice the process is',
  setrlimit = 'sets a limit, like how many files can be open',
  prlimit64 = 'asks for a limit or sets it, like how many files can be open',
  getuid = 'asks which user it runs as',
  geteuid = 'asks which user it runs as',
  uname = 'asks for the name and version of the kernel',
  sysinfo = 'asks how much memory is free',
  dup = 'copies the number of an open file',
  dup2 = 'copies the number of an open file',
  dup3 = 'copies the number of an open file',
  pipe = 'makes a pipe',
  pipe2 = 'makes a pipe',
  eventfd2 = 'makes a counter to wake others with',
  timerfd_create = 'makes a timer',
  signalfd4 = 'reads signals like a file',
  restart_syscall = 'goes on with a call that a signal interrupted',
  rt_sigreturn = 'goes back to where a signal interrupted it',
  membarrier = 'makes sure every thread sees the same memory',
}

-- tls cipher suites
M.ciphers = {
  [0x0005] = 'TLS_RSA_WITH_RC4_128_SHA',
  [0x000a] = 'TLS_RSA_WITH_3DES_EDE_CBC_SHA',
  [0x002f] = 'TLS_RSA_WITH_AES_128_CBC_SHA',
  [0x0033] = 'TLS_DHE_RSA_WITH_AES_128_CBC_SHA',
  [0x0035] = 'TLS_RSA_WITH_AES_256_CBC_SHA',
  [0x0039] = 'TLS_DHE_RSA_WITH_AES_256_CBC_SHA',
  [0x003c] = 'TLS_RSA_WITH_AES_128_CBC_SHA256',
  [0x003d] = 'TLS_RSA_WITH_AES_256_CBC_SHA256',
  [0x0067] = 'TLS_DHE_RSA_WITH_AES_128_CBC_SHA256',
  [0x006b] = 'TLS_DHE_RSA_WITH_AES_256_CBC_SHA256',
  [0x009c] = 'TLS_RSA_WITH_AES_128_GCM_SHA256',
  [0x009d] = 'TLS_RSA_WITH_AES_256_GCM_SHA384',
  [0x009e] = 'TLS_DHE_RSA_WITH_AES_128_GCM_SHA256',
  [0x009f] = 'TLS_DHE_RSA_WITH_AES_256_GCM_SHA384',
  [0x00ff] = 'TLS_EMPTY_RENEGOTIATION_INFO_SCSV',
  [0x1301] = 'TLS_AES_128_GCM_SHA256',
  [0x1302] = 'TLS_AES_256_GCM_SHA384',
  [0x1303] = 'TLS_CHACHA20_POLY1305_SHA256',
  [0x1304] = 'TLS_AES_128_CCM_SHA256',
  [0x1305] = 'TLS_AES_128_CCM_8_SHA256',
  [0x5600] = 'TLS_FALLBACK_SCSV',
  [0xc009] = 'TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA',
  [0xc00a] = 'TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA',
  [0xc013] = 'TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA',
  [0xc014] = 'TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA',
  [0xc023] = 'TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA256',
  [0xc024] = 'TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA384',
  [0xc027] = 'TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA256',
  [0xc028] = 'TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA384',
  [0xc02b] = 'TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256',
  [0xc02c] = 'TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384',
  [0xc02f] = 'TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256',
  [0xc030] = 'TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384',
  [0xcca8] = 'TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256',
  [0xcca9] = 'TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256',
  [0xccaa] = 'TLS_DHE_RSA_WITH_CHACHA20_POLY1305_SHA256',
}

-- linux numbers
M.signals = {
  { 'sighup', 'its terminal went away. many servers read their settings again when they get it' },
  { 'sigint', 'ctrl+c' },
  { 'sigquit', 'ctrl+\\, quit and leave a core dump' },
  { 'sigill', 'a bad instruction' },
  { 'sigtrap', 'a breakpoint' },
  { 'sigabrt', 'it stopped itself, like after a failed assert' },
  { 'sigbus', "memory that isn't there or isn't aligned" },
  { 'sigfpe', 'bad math like dividing by zero' },
  { 'sigkill', "stop right now. a program can't catch or ignore it" },
  { 'sigusr1', 'whatever the program wants it to mean' },
  { 'sigsegv', 'it touched memory it should not' },
  { 'sigusr2', 'whatever the program wants it to mean' },
  { 'sigpipe', 'it wrote to something nobody reads anymore' },
  { 'sigalrm', 'a timer ran out' },
  { 'sigterm', 'a request to stop, what kill sends by default' },
  { 'sigstkflt', 'nothing uses it' },
  { 'sigchld', 'a child process ended or was paused' },
  { 'sigcont', 'go on after a pause' },
  { 'sigstop', "pause. a program can't catch or ignore it" },
  { 'sigtstp', 'ctrl+z, pause' },
  { 'sigttin', 'it wanted to read from the terminal while in the background' },
  { 'sigttou', 'it wanted to write to the terminal while in the background' },
  { 'sigurg', 'urgent data on a socket. go also uses it to switch between goroutines' },
  { 'sigxcpu', 'it used more cpu time than it may' },
  { 'sigxfsz', 'it wrote a bigger file than it may' },
  { 'sigvtalrm', 'a timer for its own cpu time ran out' },
  { 'sigprof', 'a timer for profiling ran out' },
  { 'sigwinch', 'the terminal changed its size' },
  { 'sigio', 'a file or socket is ready' },
  { 'sigpwr', 'the power is about to go' },
  { 'sigsys', "a system call that doesn't exist or isn't allowed" },
  -- only on macs and bsd
  siginfo = { 'siginfo', 'ctrl+t. programs like dd and ping say how far they are when they get it' },
  sigemt = { 'sigemt', 'an emulator trap, hardly anything uses it' },
}
M.mac_signals = {
  'sighup', 'sigint', 'sigquit', 'sigill', 'sigtrap', 'sigabrt', 'sigemt', 'sigfpe', 'sigkill', 'sigbus', 'sigsegv', 'sigsys',
  'sigpipe', 'sigalrm', 'sigterm', 'sigurg', 'sigstop', 'sigtstp', 'sigcont', 'sigchld', 'sigttin', 'sigttou', 'sigio', 'sigxcpu',
  'sigxfsz', 'sigvtalrm', 'sigprof', 'sigwinch', 'siginfo', 'sigusr1', 'sigusr2',
}

-- why macos or ios ended a program, by who did it: "Namespace JETSAM, Code 7" and "Termination Reason: DYLD 1"
M.reasons = {
  codesigning = {
    [1] = "the program's signature isn't valid",
    [2] = "a part of the program doesn't fit its signature, often because the file was replaced while macos still knew the old one",
    [4] = 'apple only allows other programs to start this one',
  },
  jetsam = {
    [2] = 'the program used more memory than it was allowed to',
    [4] = 'memory ran out, and this program was chosen to free some',
    [5] = 'memory ran out, and this program was chosen to free some',
    [6] = 'memory ran out, and this program was chosen to free some',
    [7] = 'the program used more memory than one program may use',
    [8] = 'the disk is almost full',
    [9] = 'nobody used the program, so it was closed to free memory',
    [100] = 'the program used too much of the processor',
  },
  dyld = {
    [1] = 'a library is missing',
    [2] = 'a library is built for another processor',
    [3] = 'a library is older than the program needs',
    [4] = "a library doesn't have a function that the program needs, often because the system is too old",
    [5] = "a library's signature isn't valid",
    [6] = 'the sandbox keeps the program away from a library',
    [7] = 'a library is damaged',
  },
  tcc = { [0] = 'the app wanted something private, like the camera or the contacts, and its info.plist has no text that says why' },
}

-- type= in the audit log
M.audit = {
  [1100] = 'somebody signs in, checking who it is', [1101] = 'somebody signs in, checking whether they may',
  [1103] = 'got the rights of a user', [1104] = 'gave the rights of a user back', [1105] = 'a session started',
  [1106] = 'a session ended', [1107] = 'selinux, asked by a program', [1108] = 'a new password', [1112] = 'somebody signed in',
  [1130] = 'a service started', [1131] = 'a service stopped', [1300] = 'a system call', [1302] = 'a file the call before used',
  [1305] = 'the rules of the audit log changed', [1306] = 'the address a socket used', [1307] = 'the folder it ran in',
  [1309] = 'the arguments of a program that started', [1325] = 'the firewall changed', [1326] = 'seccomp stopped a system call',
  [1327] = 'the command line, in hex', [1334] = 'a bpf program got loaded or removed',
  [1400] = 'selinux or apparmor said no, or would have', [1403] = 'selinux got new rules', [1404] = 'selinux was turned on or off',
  [1701] = 'a program crashed',
}

-- the audit log and seccomp write these for the kind of processor
M.processors = {
  ['c000003e'] = 'x86-64', ['40000003'] = '32-bit x86', ['c00000b7'] = 'arm64', ['40000028'] = '32-bit arm',
  ['c00000f3'] = '64-bit risc-v', ['c0000015'] = '64-bit powerpc', ['80000016'] = 's390x',
  ['c0000102'] = '64-bit loongarch',
}

-- what the header of an ip packet says is inside of it
M.protocols = {
  [-1] = 'all of them (aws)', [0] = 'any, or the options of ipv6', [1] = 'icmp, like ping', [2] = 'igmp, for multicast',
  [4] = 'ipv4 inside of ip', [6] = 'tcp', [17] = 'udp', [41] = 'ipv6 inside of ipv4', [47] = 'gre, a tunnel',
  [50] = 'esp, encrypted by ipsec', [51] = 'ah, signed by ipsec', [58] = 'icmpv6, like ping', [88] = 'eigrp, for routers',
  [89] = 'ospf, for routers', [94] = 'ip inside of ip', [103] = 'pim, for multicast', [112] = 'vrrp, for spare routers',
  [115] = 'l2tp, a tunnel', [132] = 'sctp', [255] = 'any raw packet',
}

M.ethernet = {
  ['0800'] = 'ipv4', ['0806'] = 'arp', ['0842'] = 'wake-on-lan', ['8035'] = 'rarp', ['8100'] = 'a vlan tag (802.1q)',
  ['86dd'] = 'ipv6', ['8847'] = 'mpls', ['8863'] = 'pppoe, finding a server', ['8864'] = 'pppoe',
  ['888e'] = 'signing in to the network (802.1x)', ['88a8'] = 'a second vlan tag (802.1ad)',
  ['88cc'] = 'lldp, devices telling who they are', ['88f7'] = 'ptp, for exact clocks',
}

M.tls = {
  ['0300'] = 'ssl 3.0, broken', ['0301'] = 'tls 1.0, too old', ['0302'] = 'tls 1.1, too old',
  ['0303'] = 'tls 1.2', ['0304'] = 'tls 1.3', ['fefd'] = 'dtls 1.2', ['fefc'] = 'dtls 1.3', ['feff'] = 'dtls 1.0, too old',
}

-- where a line in the system log comes from, and how bad it is
M.facilities = {
  [0] = 'the kernel', 'a program', 'mail', 'a system service', 'signing in', 'the log itself', 'the printer', 'news', 'uucp',
  'cron', 'signing in, private', 'ftp', 'the clock (ntp)', 'an audit', 'an alert', 'the clock', 'local0', 'local1', 'local2',
  'local3', 'local4', 'local5', 'local6', 'local7',
}
M.levels = { [0] = 'emergency, nothing works', 'alert, act now', 'critical', 'error', 'warning', 'notice', 'info', 'debug' }

-- account numbers in aws that many people run into
M.aws_accounts = {
  ['099720109477'] = "canonical, ubuntu's images",
  ['137112412989'] = "amazon, amazon linux's images",
  ['801119661308'] = "amazon, windows' images",
  ['591542846629'] = 'amazon, images for ecs and the old amazon linux',
  ['602401143452'] = "amazon, eks' container images",
  ['763104351884'] = 'amazon, container images for deep learning',
  ['906394416424'] = "amazon, fluent bit's container images",
  ['328549459982'] = "amazon, bottlerocket's container images",
  ['679593333241'] = 'the aws marketplace',
  ['136693071363'] = "debian's images",
  ['379101102735'] = "debian's images up to debian 9",
  ['309956199498'] = "red hat's images",
  ['125523088429'] = "fedora's and centos' images",
  ['792107900819'] = "rocky linux's images",
  ['764336703387'] = "almalinux's images",
  ['131827586825'] = "oracle linux's images",
  ['013907871322'] = "suse's images",
  ['075585003325'] = "flatcar's images",
  ['595879546273'] = "coreos' images, gone since 2020",
  ['540036508848'] = "talos linux's images",
  ['123456789012'] = "nobody's, aws uses it in examples",
  ['111122223333'] = "nobody's, aws uses it in examples",
  ['444455556666'] = "nobody's, aws uses it in examples",
}

-- load balancers write their logs with these accounts
M.aws_balancers = {
  ['098369216593'] = 'af-south-1', ['754344448648'] = 'ap-east-1', ['582318560864'] = 'ap-northeast-1',
  ['600734575887'] = 'ap-northeast-2', ['383597477331'] = 'ap-northeast-3', ['718504428378'] = 'ap-south-1',
  ['114774131450'] = 'ap-southeast-1', ['783225319266'] = 'ap-southeast-2', ['589379963580'] = 'ap-southeast-3',
  ['985666609251'] = 'ca-central-1', ['054676820928'] = 'eu-central-1', ['897822967062'] = 'eu-north-1',
  ['635631232127'] = 'eu-south-1', ['156460612806'] = 'eu-west-1', ['652711504416'] = 'eu-west-2',
  ['009996457667'] = 'eu-west-3', ['076674570225'] = 'me-south-1', ['507241528517'] = 'sa-east-1',
  ['127311923021'] = 'us-east-1', ['033677994240'] = 'us-east-2', ['027434742980'] = 'us-west-1',
  ['797873946194'] = 'us-west-2',
}

-- the first four letters of ids in aws
M.aws_ids = {
  AKIA = 'an access key that lasts until somebody deletes it', ASIA = 'an access key that runs out after some hours',
  ABIA = 'a bearer token', ACCA = 'a credential for one service', AGPA = 'a group of users', AIDA = 'a user',
  AIPA = 'an instance profile', ANPA = 'a policy', ANVA = 'a version of a policy', APKA = 'a public key',
  AROA = 'a role', ASCA = 'a certificate',
}

-- the first half of a mac address, for the ones that say something about the machine
M.devices = {
  ['000569'] = 'a virtual machine in vmware', ['000c29'] = 'a virtual machine in vmware',
  ['001c14'] = 'a virtual machine in vmware', ['005056'] = 'a virtual machine in vmware',
  ['080027'] = 'a virtual machine in virtualbox', ['0a0027'] = "virtualbox's network on this machine",
  ['00155d'] = 'a virtual machine in hyper-v, or wsl', ['000d3a'] = 'microsoft, often a machine in azure',
  ['525400'] = 'a virtual machine in qemu or kvm', ['fa163e'] = 'a virtual machine in openstack',
  ['00163e'] = 'a virtual machine in xen, or a container in lxc', ['001c42'] = 'a virtual machine in parallels',
  ['bc2411'] = 'a virtual machine in proxmox', ['506b8d'] = 'a virtual machine in nutanix',
  ['b827eb'] = 'a raspberry pi', ['dca632'] = 'a raspberry pi', ['e45f01'] = 'a raspberry pi',
  ['28cdc1'] = 'a raspberry pi', ['d83add'] = 'a raspberry pi', ['2ccf67'] = 'a raspberry pi',
  ['88a29e'] = 'a raspberry pi', ['98fe54'] = 'a raspberry pi', ['3a3541'] = 'a raspberry pi',
}

-- users and groups in windows.
M.sids = {
  ['S-1-0-0'] = 'nobody', ['S-1-1-0'] = 'everyone', ['S-1-2-0'] = 'users who sit at this machine',
  ['S-1-2-1'] = 'users at the console', ['S-1-3-0'] = 'whoever makes the file (creator owner)',
  ['S-1-3-1'] = 'the group of whoever makes the file (creator group)', ['S-1-3-4'] = 'whoever owns the file (owner rights)',
  ['S-1-5-1'] = 'users over a phone line (dialup)', ['S-1-5-2'] = 'users over the network', ['S-1-5-3'] = 'tasks (batch)',
  ['S-1-5-4'] = 'users who signed in at the machine or by remote desktop (interactive)', ['S-1-5-6'] = 'services',
  ['S-1-5-7'] = 'somebody without a name or password (anonymous)', ['S-1-5-9'] = 'the domain controllers of the whole forest',
  ['S-1-5-10'] = 'the object itself (self)', ['S-1-5-11'] = 'everyone who signed in (authenticated users)',
  ['S-1-5-12'] = 'programs with fewer rights (restricted)', ['S-1-5-13'] = 'users of remote desktop',
  ['S-1-5-14'] = 'users who signed in by remote desktop', ['S-1-5-15'] = 'users of this organization',
  ['S-1-5-17'] = 'the user iis uses for visitors (iusr)', ['S-1-5-18'] = 'the system itself (local system)',
  ['S-1-5-19'] = 'local service, for services with few rights',
  ['S-1-5-20'] = 'network service, for services with few rights that use the network',
  ['S-1-5-113'] = 'local accounts', ['S-1-5-114'] = 'local accounts that are administrators',
  ['S-1-5-64-10'] = 'users who signed in with ntlm', ['S-1-5-64-14'] = 'users who signed in with a certificate (schannel)',
  ['S-1-5-64-21'] = 'users who signed in with digest', ['S-1-5-80-0'] = 'every service',
  ['S-1-5-80-956008885-3418522649-1831038044-1853292631-2271478464'] = 'trustedinstaller, who owns the files of windows',
  ['S-1-5-83-0'] = 'every virtual machine in hyper-v', ['S-1-15-2-1'] = 'every app from the store',
  ['S-1-15-2-2'] = 'every app from the store with the fewest rights',
  ['S-1-16-0'] = 'no trust, as an integrity level', ['S-1-16-4096'] = 'low, as an integrity level',
  ['S-1-16-8192'] = 'medium, as an integrity level. most programs have it',
  ['S-1-16-8448'] = 'medium plus, as an integrity level',
  ['S-1-16-12288'] = 'high, as an integrity level. programs started as administrator have it',
  ['S-1-16-16384'] = 'system, as an integrity level', ['S-1-16-20480'] = 'protected, as an integrity level',
}

-- the last number of S-1-5-32-544
M.windows_groups = {
  [544] = 'administrators', [545] = 'users', [546] = 'guests', [547] = 'power users', [548] = 'account operators',
  [549] = 'server operators', [550] = 'print operators', [551] = 'backup operators', [552] = 'replicators',
  [554] = 'who may read all users, for programs from before windows 2000', [555] = 'remote desktop users',
  [556] = 'network configuration operators', [557] = 'incoming forest trust builders', [558] = 'performance monitor users',
  [559] = 'performance log users', [560] = 'windows authorization access group', [561] = 'terminal server license servers',
  [562] = 'distributed com users', [568] = 'iis_iusrs, for websites in iis', [569] = 'cryptographic operators',
  [573] = 'event log readers', [574] = 'certificate service dcom access', [575] = 'rds remote access servers',
  [576] = 'rds endpoint servers', [577] = 'rds management servers', [578] = 'hyper-v administrators',
  [579] = 'access control assistance operators', [580] = 'remote management users', [582] = 'storage replica administrators',
}

-- the last number of a sid that starts with S-1-5-21
M.windows_users = {
  [500] = 'the user administrator', [501] = 'the user guest', [502] = 'krbtgt, whose password signs every kerberos ticket',
  [503] = 'the default account', [504] = 'the user of windows sandbox and application guard', [512] = 'domain admins',
  [513] = 'domain users', [514] = 'domain guests',
  [515] = 'domain computers', [516] = 'domain controllers', [517] = 'cert publishers', [518] = 'schema admins',
  [519] = 'enterprise admins', [520] = 'group policy creator owners', [521] = 'read-only domain controllers',
  [522] = 'cloneable domain controllers', [525] = 'protected users', [526] = 'key admins', [527] = 'enterprise key admins',
  [553] = 'ras and ias servers', [571] = 'allowed rodc password replication group',
  [572] = 'denied rodc password replication group',
}

return M
