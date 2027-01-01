#!/usr/bin/env bash

set -euo pipefail

cd /usr/share/fonts
mkfontscale
mkfontdir
fc-cache -fv
cd -
