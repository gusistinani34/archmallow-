#!/usr/bin/env bash
# neofetch wrapper for Archmallow - runs fastfetch with our config

exec fastfetch --config /etc/fastfetch/config.jsonc "$@"