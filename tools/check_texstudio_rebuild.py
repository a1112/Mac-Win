#!/usr/bin/env python3
"""Check the TeXstudio definition through CompatForge using only test files."""

import argparse
import hashlib
import json
import shutil
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory


DEFINITION = Path(__file__).resolve().parents[1] / "migration/rebuild/texstudio.application.json"
LAUNCHER_PATH = "Program Files/texstudio/texstudio.exe"
LAUNCHER_ARGUMENTS = ["--no-session", "-platform", "windows:fontengine=freetype"]


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def check_definition(cli, provider, pe_fixture, root):
    application = json.loads(DEFINITION.read_text(encoding="utf-8"))
    app_id, bottle_id = application["id"], application["bottleId"]
    (launcher,) = application["launchers"]
    require(launcher["executable"] == LAUNCHER_PATH, "Unexpected TeXstudio launcher path")
    require(launcher["arguments"] == LAUNCHER_ARGUMENTS, "Unexpected TeXstudio launcher arguments")

    storage = root / "storage"
    context = root / "context.json"
    with context.open("w", encoding="utf-8") as output:
        subprocess.run([cli, "provider", "macos", "context", provider, storage], stdout=output, check=True)
    service = root / "service.json"
    service.write_text(json.dumps({"schemaVersion": "1", "serviceRoot": str(root / "service")}), encoding="utf-8")
    request = root / "request.json"

    def call(operation, payload, *, error=None):
        request.write_text(
            json.dumps({
                "schemaVersion": "1",
                "requestId": operation.replace(".", "-"),
                "operation": operation,
                "payload": payload,
            }),
            encoding="utf-8",
        )
        response = subprocess.run(
            [cli, "api", context, service, request], capture_output=True, text=True, check=False
        )
        if error is not None:
            require(
                response.returncode == 1 and error in response.stderr and not response.stdout,
                f"{operation} did not reject the input as expected: {response.stderr.strip()}",
            )
            print(f"{operation}: {response.stderr.strip()}")
            return None
        response.check_returncode()
        return json.loads(response.stdout)["result"]

    stored = call("applications.upsert", {"application": application})
    retrieved = call("applications.get", {"id": app_id})
    require(stored["application"] == retrieved["application"] == application, "The definition did not round-trip")
    print("applications.upsert/get: exact definition round-trip")

    bottle = call("bottles.create", {"id": bottle_id})
    require(bottle["status"] == "empty" and bottle["installedLauncherCount"] == 0, "The test Bottle is not empty")
    drive_c = storage / "bottles" / bottle_id / "prefix" / "drive_c"
    other = drive_c / "Program Files/texstudio-other/texstudio.exe"
    other.parent.mkdir(parents=True)
    other.write_text("unrelated path fixture\n", encoding="utf-8")
    require(
        call("bottles.get", {"id": bottle_id})["installedLauncherCount"] == 0,
        "The application matched an unrelated path",
    )
    mapped = drive_c / LAUNCHER_PATH
    mapped.parent.mkdir()
    mapped.write_text("expected path fixture\n", encoding="utf-8")
    bottle = call("bottles.get", {"id": bottle_id})
    require(
        bottle["status"] == "ready" and bottle["installedLauncherCount"] == 1
        and bottle["applicationIds"] == [app_id],
        "The Bottle did not resolve the TeXstudio launcher under drive_c",
    )
    print(f"bottles.get: empty/0 -> ready/1 at drive_c/{LAUNCHER_PATH}")

    rejected_launcher = {**launcher, "executable": "../texstudio.exe"}
    call(
        "applications.upsert",
        {"application": {**application, "launchers": [rejected_launcher]}},
        error="launcher executable must be a bounded relative path",
    )
    require(
        call("applications.get", {"id": app_id})["application"] == application,
        "The rejected update changed the application definition",
    )

    install = {"schemaVersion": "1", "applicationId": app_id, "kind": "install"}
    wrong_name = root / "wrong-name.exe"
    shutil.copyfile(pe_fixture, wrong_name)
    call(
        "jobs.submit",
        {**install, "executablePath": str(wrong_name)},
        error="installer file name does not match application definition",
    )

    wrong_digest = root / application["installer"]["fileName"]
    shutil.copyfile(pe_fixture, wrong_digest)
    with wrong_digest.open("rb") as fixture:
        fixture_digest = hashlib.file_digest(fixture, "sha256").hexdigest()
    require(fixture_digest != application["installer"]["sha256"], "Use the repository PE test fixture")
    call(
        "jobs.submit",
        {**install, "executablePath": str(wrong_digest)},
        error="requested executable digest does not match inspected content",
    )
    rejected_jobs = call("jobs.list", {})
    require(
        len(rejected_jobs) == 2 and all(job["status"] == "failed" and not job.get("events") for job in rejected_jobs),
        "An invalid installer reached execution",
    )
    print("TeXstudio mapping and validation checks passed")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compatforge_cli", type=Path)
    parser.add_argument("provider_config", type=Path)
    parser.add_argument("pe_fixture", type=Path)
    args = parser.parse_args()
    with TemporaryDirectory(prefix="mw3-map-", dir="/private/tmp") as directory:
        check_definition(
            args.compatforge_cli.resolve(strict=True),
            args.provider_config.resolve(strict=True),
            args.pe_fixture.resolve(strict=True),
            Path(directory),
        )


if __name__ == "__main__":
    main()
