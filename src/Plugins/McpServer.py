"""Windows stdio entry point for PoB2 CN."""
from pathlib import Path
import sys

if __name__ == "__main__":
    # Windows embedded Python may omit the script directory from sys.path.
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from BuildPlanner.cli import main

    main()
