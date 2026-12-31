#!/usr/bin/env bash

# browser-sync
# https://github.com/Browsersync/browser-sync
npm install -g browser-sync

# https://browsersync.io/docs/command-line
cat >> ~/.zsh/zshrc <<'EOF'

# BrowserSync
alias bwsync='browser-sync start \
  --server \
  --files "**/*.html,**/*.css,**/*.js,**/*.svg,**/*.png,**/*.jpg,**/*.webp"'

EOF

source ~/.zsh/zshrc
