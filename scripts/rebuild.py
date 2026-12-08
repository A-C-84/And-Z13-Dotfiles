#!/usr/bin/env python3

import os
import sys

os.execvp("nixos-rebuild", ["nixos-rebuild", *sys.argv[1:]])
