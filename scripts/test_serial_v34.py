"""Run the historical v3.4 JAR and workspace ranking regression."""
from pathlib import Path
import sys

from test_serial_runner import main


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve(), pipelines=("v3.4", "workspace"))
