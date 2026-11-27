#!/usr/bin/env python3
"""Makes Doomsday.app self-contained on macOS (Apple Silicon).

Copies Homebrew (or otherwise external) dylibs that the bundle depends on, including
transitive dependencies that the installer doesn't follow, into Contents/Frameworks,
rewrites the references, and ad-hoc signs the result.

Usage: fix_bundle_deps.py Doomsday.app
"""
import os
import shutil
import subprocess
import sys

app = sys.argv[1]
fw = os.path.join(app, "Contents", "Frameworks")
opt = "/opt/homebrew/opt"
SEARCH = ["/opt/homebrew/lib"] + [os.path.join(opt, d, "lib") for d in os.listdir(opt)]


def is_macho(path):
    if os.path.islink(path) or not os.path.isfile(path):
        return False
    with open(path, "rb") as f:
        return f.read(4) in (b"\xcf\xfa\xed\xfe", b"\xca\xfe\xba\xbe")


def macho_files():
    for root, _, files in os.walk(app):
        for name in files:
            path = os.path.join(root, name)
            if is_macho(path):
                yield path


def otool(flag, path):
    return subprocess.run(["otool", flag, path], capture_output=True, text=True).stdout.splitlines()


def deps(path):
    return [line.strip().split(" (")[0] for line in otool("-L", path)[1:]]


def install_name(path):
    out = otool("-D", path)
    return out[1].strip() if len(out) > 1 else None


def locate(name):
    for directory in SEARCH:
        candidate = os.path.join(directory, name)
        if os.path.exists(candidate):
            return os.path.realpath(candidate)
    return None


changed = True
rounds = 0
while changed and rounds < 20:
    changed = False
    rounds += 1
    for target in list(macho_files()):
        own = install_name(target)
        for dep in deps(target):
            if dep == own:
                continue
            name = os.path.basename(dep)
            if dep.startswith(("/opt/homebrew", "/usr/local")):
                src = os.path.realpath(dep)
            elif dep.startswith("@rpath/") and ".framework/" not in dep:
                if os.path.exists(os.path.join(fw, name)):
                    continue
                src = locate(name)
                if not src:
                    print("Unresolved:", dep, "in", target)
                    continue
            else:
                continue
            dst = os.path.join(fw, name)
            if not os.path.exists(dst):
                shutil.copy(src, dst)
                os.chmod(dst, 0o755)
                subprocess.run(["install_name_tool", "-id", "@rpath/" + name, dst],
                               capture_output=True)
                print("Bundled", name)
                changed = True
            if dep.startswith("/"):
                subprocess.run(["install_name_tool", "-change", dep,
                                "@executable_path/../Frameworks/" + name, target],
                               capture_output=True)
                changed = True

subprocess.run(["codesign", "--force", "--deep", "-s", "-", app], check=True)
