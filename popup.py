#!/usr/bin/env python3
import sys, subprocess

# Reads Claude Code hook payload from stdin (ignored — bubble binary handles display)
sys.stdin.read()

subprocess.Popen(["/Users/aniketh/claude-popup-notifier/bubble"])
3