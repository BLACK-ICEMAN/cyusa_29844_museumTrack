# Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack
"""Checks all .sql files in the repository for the required 1-line student header."""
import os

HEADER = "-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack"
missing = []

for root, _, files in os.walk("."):
    if ".git" in root:
        continue
    for fn in sorted(files):
        if fn.lower().endswith(".sql"):
            path = os.path.join(root, fn)
            with open(path, "r", encoding="utf-8", errors="ignore") as f:
                first_lines = "".join([f.readline() for _ in range(5)])
            if "29844" not in first_lines or "Cyusa" not in first_lines:
                missing.append(path)

if not missing:
    print("PASS: All .sql files contain the standard Cyusa Bruno (29844) header.")
else:
    print(f"Found {len(missing)} .sql file(s) missing the header:")
    for p in missing:
        print("  -", p)
    ans = input("Prepend header to these files now? (y/n): ").strip().lower()
    if ans == "y":
        for p in missing:
            with open(p, "r", encoding="utf-8", errors="ignore") as f:
                body = f.read()
            with open(p, "w", encoding="utf-8") as f:
                f.write(HEADER + "\n" + body)
        print("Updated all listed files.")
