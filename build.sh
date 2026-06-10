#!/bin/bash -eu
odin build . -target:js_wasm32 -out:main.wasm
cp "$(odin root)/core/sys/wasm/js/odin.js" odin.js
