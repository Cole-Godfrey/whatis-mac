#!/bin/sh
# gets the answers from a copy of https://github.com/Cole-Godfrey/whatis.nvim: ./update.sh ../whatis.nvim
set -eu
cd "$(dirname "$0")"
rm -rf lua
mkdir lua
cp "$1/cli/vim.lua" lua/
cp -R "$1/lua/whatis" lua/
rm lua/whatis/cli.lua lua/whatis/cluster.lua lua/whatis/ended.lua lua/whatis/graph.lua lua/whatis/kubectl.lua lua/whatis/look.lua lua/whatis/server.lua lua/whatis/stdio.lua
