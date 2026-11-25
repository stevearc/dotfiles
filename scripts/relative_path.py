#!/usr/bin/env python3
"""Calculate a symlink target relative to its destination's actual parent."""

import os
import sys

source, dest = sys.argv[1:]
# Resolve directory aliases without following the source symlink itself.
source = os.path.abspath(source)
source = os.path.join(os.path.realpath(os.path.dirname(source)), os.path.basename(source))
print(os.path.relpath(source, os.path.realpath(os.path.dirname(dest))))
