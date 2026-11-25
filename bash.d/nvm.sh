#!/bin/bash
# Evaluate the location at startup so it follows devbox home directory moves.
export NVM_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nvm"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  source "$NVM_DIR/nvm.sh"
fi
if [ -s "$NVM_DIR/bash_completion" ]; then
  source "$NVM_DIR/bash_completion"
fi
