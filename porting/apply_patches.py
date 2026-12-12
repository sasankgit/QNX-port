# SPDX-License-Identifier: MPL-2.0
"""Apply exact unified diffs to existing files in an extracted release."""

import argparse
from pathlib import Path
import re


HUNK = re.compile(rb"@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@")


def apply_patch(root, patch, files):
    lines = patch.read_bytes().replace(b"\r\n", b"\n").splitlines(keepends=True)
    if len(lines) < 3 or not lines[0].startswith(b"--- a/") or not lines[1].startswith(b"+++ b/"):
        raise ValueError("expected a single-file unified diff")
    name = lines[0][6:].strip().decode("utf-8")
    if lines[1][6:].strip().decode("utf-8") != name:
        raise ValueError("the patch must edit an existing file in place")
    path = (root / name).resolve()
    path.relative_to(root)

    source = files.get(path)
    if source is None:
        source = path.read_bytes()
    original = source.splitlines(keepends=True)
    result = []
    cursor = 0
    index = 2
    while index < len(lines):
        match = HUNK.match(lines[index])
        if not match:
            raise ValueError(f"invalid hunk header on line {index + 1}")
        old_start, old_count, new_start, new_count = (int(item or 1) for item in match.groups())
        start = old_start if old_count == 0 else old_start - 1
        if start < cursor or start > len(original):
            raise ValueError(f"hunk is outside the source at line {old_start}")
        result.extend(original[cursor:start])
        expected_position = new_start if new_count == 0 else new_start - 1
        if len(result) != expected_position:
            raise ValueError(f"invalid destination position at line {new_start}")
        index += 1
        before = []
        after = []
        while index < len(lines) and lines[index][:1] in (b" ", b"-", b"+"):
            marker, content = lines[index][:1], lines[index][1:]
            if marker != b"+":
                before.append(content)
            if marker != b"-":
                after.append(content)
            index += 1
        if len(before) != old_count or len(after) != new_count:
            raise ValueError(f"hunk line count mismatch at source line {old_start}")
        cursor = start + old_count
        if original[start:cursor] != before:
            raise ValueError(f"hunk does not match {name} at line {old_start}")
        result.extend(after)
    result.extend(original[cursor:])
    files[path] = b"".join(result)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("source", type=Path)
    parser.add_argument("patches", type=Path, nargs="+")
    args = parser.parse_args()
    files = {}
    for patch in args.patches:
        try:
            apply_patch(args.source.resolve(strict=True), patch, files)
        except (OSError, ValueError) as error:
            parser.exit(1, f"{patch.name}: {error}\n")
        print(f"{'Checked' if args.check else 'Matched'} {patch.name}")
    if not args.check:
        for path, data in files.items():
            path.write_bytes(data)


if __name__ == "__main__":
    main()
