"""Run PySWIP in a child process with its own SWI-Prolog library path.
This is just so that the expert system runs smoothly in my machine. 
I'm not concerned with nor sure what's happening here honestly."""

from functools import lru_cache
from importlib.metadata import PackageNotFoundError, version
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.request import urlopen
import hashlib
import json
import os
import shutil
import subprocess
import sys

PROJECT = Path(__file__).resolve().parent


def command_output(command, **options):
    process = subprocess.run(command, capture_output=True, text=True, **options)
    if process.returncode:
        message = process.stderr.strip() or process.stdout.strip()
        raise RuntimeError(message or f"{Path(command[0]).name} exited with status {process.returncode}.")
    return process.stdout


def download_checked(url, target, sha256):
    with urlopen(url, timeout=60) as response, target.open("wb") as output:
        shutil.copyfileobj(response, output)
    digest = hashlib.sha256()
    with target.open("rb") as downloaded:
        for chunk in iter(lambda: downloaded.read(1024 * 1024), b""):
            digest.update(chunk)
    if digest.hexdigest() != sha256:
        raise RuntimeError(f"{target.name} failed its checksum. Rerun the cell to retry.")


def download_swipl_for_mac(directory):
    image = directory / "swipl.dmg"
    download_checked(
        "https://www.swi-prolog.org/download/stable/bin/swipl-10.0.2-1.fat.dmg", image,
        "bf775f0b8d7880f4908dee513316013ef42a73793be392814fde2a0a8e9ddc5d",
    )
    mount = directory / "mount"
    bundle = directory / "SWI-Prolog.app"
    command_output(["/usr/bin/hdiutil", "attach", "-readonly", "-nobrowse", "-mountpoint",
                    str(mount), str(image)], timeout=120)
    try:
        command_output(["/usr/bin/ditto", str(mount / bundle.name), str(bundle)], timeout=120)
    finally:
        command_output(["/usr/bin/hdiutil", "detach", str(mount)], timeout=45)
    image.unlink()
    return bundle / "Contents"


def prolog_environment(directory):
    env = os.environ.copy()
    binary = shutil.which("swipl")
    configured = env.get("LIBSWIPL_PATH") and env.get("SWI_HOME_DIR")
    if sys.platform == "darwin" and not configured:
        locations = [Path("/Applications/SWI-Prolog.app/Contents")]
        if binary:
            locations = list(Path(binary).resolve().parents) + locations
        bundle = next((path for path in locations if (path / "MacOS/swipl").is_file()), None)
        if not bundle and not binary:
            print("Preparing SWI-Prolog…", flush=True)
            bundle = download_swipl_for_mac(directory)
        if bundle:
            frameworks = bundle / "Frameworks"
            env["LIBSWIPL_PATH"] = str(frameworks / "libswipl.dylib")
            env["SWI_HOME_DIR"] = str(bundle / "Resources/swipl")
            env["DYLD_LIBRARY_PATH"] = os.pathsep.join(
                part for part in [str(frameworks), env.get("DYLD_LIBRARY_PATH")] if part
            )
    elif (not binary and not configured and sys.platform.startswith("linux")
          and shutil.which("apt-get") and os.geteuid() == 0):
        print("Preparing SWI-Prolog…", flush=True)
        apt_env = {**env, "DEBIAN_FRONTEND": "noninteractive"}
        command_output(["apt-get", "update", "-qq"], env=apt_env, timeout=180)
        command_output(["apt-get", "install", "-qy", "--no-install-recommends", "swi-prolog-nox"],
                       env=apt_env, timeout=180)

    try:
        installed = version("pyswip")
    except PackageNotFoundError:
        installed = None
    if installed != "0.3.3":
        print("Preparing PySWIP…", flush=True)
        wheel = directory / "pyswip-0.3.3-py3-none-any.whl"
        download_checked(
            "https://files.pythonhosted.org/packages/b5/2b/"
            "c3bfc5a53714f7fb1b092aadb95277f133ce8c605f411f8888ca7ba340dd/"
            "pyswip-0.3.3-py3-none-any.whl",
            wheel, "abddc4729917e3631e4a516e16211cbee93d4b701700eb116d6c3e8228ec3052",
        )
        env["PYTHONPATH"] = os.pathsep.join(
            part for part in [str(wheel), env.get("PYTHONPATH")] if part
        )
    return env


class PrologEngine:
    def __init__(self):
        self.runtime = TemporaryDirectory(prefix="ba-prolog-")
        try:
            self.env = prolog_environment(Path(self.runtime.name))
        except BaseException:
            self.runtime.cleanup()
            raise

    def query(self, goal):
        # Keep the native library path scoped to the worker. On macOS, the
        # bundled libraries can interfere with HTTPS in the interactive process.
        result = command_output(
            [sys.executable, str(Path(__file__).resolve()), "--worker"],
            input=goal, env=self.env, timeout=45,
        )
        return iter(json.loads(result))


@lru_cache(maxsize=1)
def start_engine():
    return PrologEngine()


def run_worker():
    from pyswip import Prolog

    prolog = Prolog()
    prolog.consult(str(PROJECT / "ba_rules.pl"), catcherrors=True)
    print(json.dumps(list(prolog.query(sys.stdin.read())), ensure_ascii=False))


if __name__ == "__main__":
    if sys.argv[1:] == ["--worker"]:
        run_worker()
    else:
        from ba_expert_system import run

        run()
