# whatis for mac

select a value in any app, press ⇧⌘E, and see what it means.

![values in a log get selected one after the other, and a small window next to each says what it means: a unix time, a cron schedule, exit code 137, 0x8badf00d and -1009](.github/demo.gif)

it knows unix times, cron schedules, exit codes, crash reports, error codes of linux, [windows](https://cole-godfrey.github.io/whatis.nvim/windows.html) and [apple's systems](https://cole-godfrey.github.io/whatis.nvim/apple.html), [what kubernetes says](https://cole-godfrey.github.io/whatis.nvim/kubernetes.html), device names like `iPhone17,1`, magic numbers, file modes, colors, uuids, tokens, ip ranges, regexes, shell commands with their flags, and [a lot more](https://github.com/Cole-Godfrey/whatis.nvim).

everything happens on your mac. the app needs no permissions, and macos doesn't let it use the network, because it never asked for that right.

## install

```sh
curl -L https://github.com/Cole-Godfrey/whatis-mac/releases/latest/download/Whatis.tar.gz | tar xz -C /Applications
open /Applications/Whatis.app
```

it's for macos 13 and later, on apple and intel macs. i tested it on macos 15, 26 and 27.

the app isn't signed with an apple developer account, which costs $99 a year. so macos blocks it if you download it with a browser, but not with the lines above. github builds the download from the code in this repo, and `gh attestation verify Whatis.tar.gz -R Cole-Godfrey/whatis-mac` checks that. you can also build it yourself in a minute, with xcode or only its command line tools:

```sh
git clone https://github.com/Cole-Godfrey/whatis-mac
cd whatis-mac
./build.sh
```

## use

- select some text and press ⇧⌘E, or right click it and pick services > what is this. another key is possible in system settings > keyboard > keyboard shortcuts > services.
- ⌃⌥W opens a field to type or paste into, and so does a click on the icon in the menu bar.
- if you select several lines, like a piece of a log, you get a note under each one that has a value in it.
- a click on a row copies it, and esc closes the window.
- `open 'whatis:0x5f3759df'` does the same from a script.

## where the answers come from

from [whatis.nvim](https://github.com/Cole-Godfrey/whatis.nvim), which does this in neovim, vs code, tmux and the terminal. its lua code is in `lua/`, and `./update.sh` gets a newer one. if a value gets a wrong answer or none, [tell me there](https://github.com/Cole-Godfrey/whatis.nvim/issues).
