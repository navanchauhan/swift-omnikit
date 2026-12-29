#!/usr/bin/env python3
import os
from pathlib import Path
import plistlib
import shlex
import shutil
import subprocess
import tempfile

PORT = Path(__file__).resolve().parent
ROOT = PORT.parents[2]
CACHE = ROOT / ".build/repoprompt-linux"
UPSTREAM = Path(os.environ.get("REPOPROMPT_CHECKOUT", ROOT.parent / "repoprompt-ce")).resolve()
REVISION = (PORT / "revision").read_text().strip()
OPENAI_REVISION = (PORT / "swiftopenai-revision").read_text().strip()


def run(*args, cwd=None, **kwargs):
    return subprocess.run(args, cwd=cwd, check=True, **kwargs)


def export(repo, revision, target, paths=()):
    target.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryFile() as archive:
        run("git", "archive", revision, "--", *paths, cwd=repo, stdout=archive)
        archive.seek(0)
        run("tar", "-xf", "-", cwd=target, stdin=archive)


def openai_source():
    checkout = UPSTREAM / ".build/checkouts/SwiftOpenAI"
    cache = Path.home() / ".cache/org.swift.swiftpm/repositories"
    for repo in [checkout, *cache.glob("SwiftOpenAI-*"), CACHE / "SwiftOpenAI.git"]:
        if repo.is_dir() and subprocess.run(
            ["git", "cat-file", "-e", OPENAI_REVISION + "^{commit}"],
            cwd=repo, stderr=subprocess.DEVNULL
        ).returncode == 0:
            return repo
    repo = CACHE / "SwiftOpenAI.git"
    if not repo.exists():
        run("git", "init", "--bare", "-q", repo)
    run("git", "fetch", "--depth=1", "https://github.com/repoprompt/SwiftOpenAI", OPENAI_REVISION, cwd=repo)
    return repo


def translate(target):
    export(UPSTREAM, REVISION, target, ["Sources", "Packages", "Tests", "Vendor/UniversalCharsetDetection", "LICENSE", "version.env"])
    export(openai_source(), OPENAI_REVISION, target / "Vendor/SwiftOpenAI")
    # Foundation reads this metadata for the app-backed MCP handshake.
    version = dict(item.split("=", 1) for item in shlex.split(
        (target / "version.env").read_text(), comments=True
    ))
    metadata = {
        "CFBundleName": version["DISPLAY_NAME"],
        "CFBundleShortVersionString": version["MARKETING_VERSION"],
        "CFBundleVersion": version["BUILD_NUMBER"],
    }
    (target / "Info.plist").write_bytes(plistlib.dumps(metadata))
    shutil.copytree(PORT / "Support", target / "Compatibility")
    for name in ("Package.swift", "Package.resolved"):
        shutil.copyfile(PORT / name, target / name)

    # A parent repository makes git apply silently skip paths outside its prefix.
    env = dict(os.environ, GIT_CEILING_DIRECTORIES=str(target.parent))
    patches = [PORT / "SwiftOpenAI.patch", *sorted((PORT / "Translation").glob("*.patch"))]
    for patch in patches:
        run("git", "apply", "--whitespace=nowarn", patch, cwd=target, env=env)
        run("git", "apply", "--reverse", "--check", patch, cwd=target, env=env)


def publish(stage, project):
    # Keep SwiftPM's object cache and preserve timestamps for identical inputs.
    if not project.exists():
        stage.rename(project)
        return
    if project.is_symlink() or not (project / ".omnikit-generated").is_file():
        raise SystemExit(f"Refusing to replace an unmanaged directory: {project}")
    for tree in (stage, project):
        for directory, children, files in os.walk(tree):
            if Path(directory) == tree and ".build" in children:
                children.remove(".build")
            if any((Path(directory) / item).is_symlink() for item in children + files):
                raise SystemExit(f"Unexpected symlink in generated inputs: {directory}")
    run("rsync", "-rc", "--delete", "--exclude=/.build", str(stage) + "/", str(project) + "/")


def main():
    CACHE.mkdir(parents=True, exist_ok=True)
    kit = CACHE / "swift-omnikit"
    if not kit.exists():
        kit.symlink_to(ROOT, target_is_directory=True)
    if kit.resolve() != ROOT:
        raise SystemExit(f"Unexpected OmniKit package path: {kit}")
    with tempfile.TemporaryDirectory(dir=CACHE) as tmp:
        stage = Path(tmp) / "source"
        translate(stage)
        (stage / ".omnikit-generated").write_text(REVISION + "\n")
        publish(stage, CACHE / "repoprompt-ce")
    print(f"Prepared RepoPrompt CE {REVISION} for Linux")


if __name__ == "__main__":
    main()
