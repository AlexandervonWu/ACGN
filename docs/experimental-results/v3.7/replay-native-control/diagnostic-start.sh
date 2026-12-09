#!/bin/bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
/usr/bin/python3 -u -B run.py
/usr/bin/python3 -u -B audit.py
