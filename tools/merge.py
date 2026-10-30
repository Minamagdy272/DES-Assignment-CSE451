"""Generate the required single-file submission from the three team-owned files."""

from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCES = (ROOT / "src/key.c", ROOT / "src/des.c", ROOT / "src/main.c")
HEADER = ROOT / "submission/team_header.txt"
OUTPUT = ROOT / "submission/studentID.c"
PROJECT_INCLUDES = {'#include "key.h"', '#include "des.h"'}


def main() -> None:
    parts = [HEADER.read_text(encoding="utf-8").rstrip()]
    for source in SOURCES:
        lines = source.read_text(encoding="utf-8").splitlines()
        lines = [line for line in lines if line.strip() not in PROJECT_INCLUDES]
        parts.append(f"/* ===== {source.relative_to(ROOT).as_posix()} ===== */\n" + "\n".join(lines).rstrip())

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text("\n\n".join(parts) + "\n", encoding="utf-8")
    print(f"Generated {OUTPUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
