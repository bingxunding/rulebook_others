#!/usr/bin/env python3
"""Steps 9 to 11 of the experiment procedure, for one experiment that Codex has finished.

Usage: python3 finish_experiment.py EXPERIMENT_ID

Run it on the Linux server with the Conda environment active, after Codex has exited.
EXPERIMENT_ID defaults to $EXPERIMENT_ID. The directories are $WORKSPACES, $LOGS, $ARCHIVE,
$VERIFY and $MONITOR when they are exported, and otherwise workspaces/, logs/, archive/, verify/
and Error-Collection/ under $BASE (default ~/rulebook_experiments).

The script runs the commands of Steps 9, 10 and 11 in order and shows their output.
- Step 9, and the look for old CMake caches in step 10.1, report what they find and go on.
- The rest of Step 10 stops the script at the first problem, so nothing is archived after a
  failed verification. verify_all is built only after CMake printed "RLC monitor: disabled".
- Step 11 reports a problem and goes on with the other archive steps.
- Before doing anything, the script stops if the archive already has experiment_logs, project,
  monitor_check.txt or independent_verification.log. It never overwrites them; cp -a would
  otherwise copy the logs into the existing experiment_logs directory.

Exit status: 0 every step gave the expected result, 1 a step did not, 2 the script could not start.
"""
import argparse
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

BUILD_FILES = ("CMakeLists.txt", "environment.yml", "cmake/rulebook_game.cmake")
UNSET_FOR_VERIFICATION = ("EXPERIMENT_ID", "RLC_MONITOR_WRAPPER", "RLC_MONITOR_LOG_DIR", "RULEBOOK_RLC")
ARCHIVE_OUTPUTS = ("experiment_logs", "project", "monitor_check.txt", "independent_verification.log")
ARCHIVE_EXPECTED = ("input_reference", "rules_sha256.txt") + ARCHIVE_OUTPUTS
TOOLS = ("diff", "cmp", "find", "rsync", "ls", "cmake", "ninja", "cp", "cat")
SAFE_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]*$")


class Stop(Exception):
    """A part of Step 10 did not give the expected result."""


class Results:
    def __init__(self):
        self.items = []

    def add(self, number, ok, text):
        self.items.append((number, ok, text))
        print("%-7s  %s" % ("OK" if ok else "PROBLEM", text))
        return ok

    def require(self, number, ok, text):
        if not self.add(number, ok, text):
            raise Stop(number)

    def all_ok(self):
        return all(ok for _, ok, _ in self.items)


def step(number, title):
    print("\n=== Step %s: %s ===" % (number, title))


def run(command, cwd=None, env=None, show=True, terminal=False):
    """Print command, run it and return (exit status, output). The output is shown as it comes
    unless show is false; with terminal, the command writes to the terminal itself."""
    print("$ " + shlex.join(command))
    sys.stdout.flush()
    try:
        if terminal:
            return subprocess.run(command, cwd=cwd, env=env).returncode, ""
        process = subprocess.Popen(command, cwd=cwd, env=env, stdin=subprocess.DEVNULL,
                                   stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    except OSError as error:
        print("cannot run %s: %s" % (command[0], error))
        return 127, ""
    lines = []
    with process.stdout:
        for raw in iter(process.stdout.readline, b""):
            line = raw.decode("utf-8", "replace")
            lines.append(line)
            if show:
                sys.stdout.write(line)
    if show and lines and not lines[-1].endswith("\n"):
        print()
    return process.wait(), "".join(lines)


def directories():
    base = os.environ.get("BASE") or "~/rulebook_experiments"

    def pick(variable, default):
        return os.path.abspath(os.path.expanduser(os.environ.get(variable) or os.path.join(base, default)))

    return {"WORKSPACES": pick("WORKSPACES", "workspaces"), "LOGS": pick("LOGS", "logs"),
            "ARCHIVE": pick("ARCHIVE", "archive"), "VERIFY": pick("VERIFY", "verify"),
            "MONITOR": pick("MONITOR", "Error-Collection")}


def start_problems(experiment_id, paths):
    """Reasons the script cannot start; empty when it can."""
    if not SAFE_ID.match(experiment_id or ""):
        return ["no valid experiment id: give it as the argument or export EXPERIMENT_ID"]
    problems = []
    workspace = os.path.join(paths["WORKSPACES"], experiment_id)
    archive_dir = os.path.join(paths["ARCHIVE"], experiment_id)
    for path in (os.path.join(workspace, "source_template"), os.path.join(workspace, "project"),
                 os.path.join(paths["LOGS"], experiment_id), os.path.join(archive_dir, "input_reference"),
                 paths["VERIFY"]):
        if not os.path.isdir(path):
            problems.append("directory not found: %s" % path)
    check_script = os.path.join(paths["MONITOR"], "rlc_monitor", "run_experiment.py")
    if not os.path.isfile(check_script):
        problems.append("file not found: %s" % check_script)
    existing = [name for name in ARCHIVE_OUTPUTS if os.path.lexists(os.path.join(archive_dir, name))]
    if existing:
        problems.append("the archive already has %s in %s. The script does not overwrite them: move them "
                        "out of the archive first." % (", ".join(existing), archive_dir))
    if not os.environ.get("CONDA_PREFIX"):
        problems.append("CONDA_PREFIX is not set: activate the Conda environment first")
    problems.extend("%s is not on PATH" % tool for tool in TOOLS if not shutil.which(tool))
    return problems


def archive_listing(root):
    """The listing of tree -L 2 -I 'invocation_*', for a server without tree."""
    lines = [root]
    for name in sorted(os.listdir(root)):
        path = os.path.join(root, name)
        lines.append("    " + name + ("/" if os.path.isdir(path) else ""))
        if os.path.isdir(path):
            for inner in sorted(os.listdir(path)):
                if not inner.startswith("invocation_"):
                    lines.append("        " + inner + ("/" if os.path.isdir(os.path.join(path, inner)) else ""))
    return lines


def step_9(results, workspace, archive_dir):
    step("9.1", "the input template is unchanged")
    print("$ cd " + shlex.quote(workspace))
    status, output = run(["diff", "-rq", os.path.join(archive_dir, "input_reference"), "source_template"],
                         cwd=workspace)
    same = status == 0 and not output.strip()
    results.add("9.1", same, "diff printed nothing" if same
                else "diff found differences (exit status %d)" % status)

    step("9.2", "the build files of the generated project")
    different = []
    for name in BUILD_FILES:
        status, output = run(["cmp", "source_template/" + name, "project/" + name], cwd=workspace)
        if status != 0 or output.strip():
            different.append(name)
    results.add("9.2", not different, "cmp printed nothing and returned 0 for all three files" if not different
                else "cmp reported a difference: %s" % ", ".join(different))

    step("9.3", "the files of the generated project")
    status, output = run(["find", "project", "(", "-name", "build_cmake", "-o", "-name", ".git", ")",
                          "-prune", "-o", "-type", "f", "-print"], cwd=workspace, show=False)
    files = sorted(output.splitlines())
    print("\n".join(files))
    results.add("9.3", status == 0, "%d files, listed above" % len(files) if status == 0
                else "find failed (exit status %d)" % status)


def step_10(results, paths, project, check):
    """Return the verification directory V; raise Stop at the first problem."""
    step("10.1", "a fresh verification directory")
    experiment_id = os.path.basename(os.path.dirname(project))
    verification = tempfile.mkdtemp(prefix=experiment_id + ".", dir=paths["VERIFY"])
    print("V=" + verification)
    status, _ = run(["rsync", "-a", "--exclude=build_cmake/", "--exclude=.git/", project + "/", verification + "/"])
    results.require("10.1", status == 0, "project copied to V" if status == 0
                    else "rsync failed (exit status %d)" % status)
    run(["ls", "-la", verification])
    caches = sorted(os.path.relpath(os.path.join(directory, "CMakeCache.txt"), verification)
                    for directory, _, names in os.walk(verification) if "CMakeCache.txt" in names)
    results.add("10.1", not caches, "no build directory with an old CMake cache was copied" if not caches
                else "build directories with an old CMake cache were copied: %s" % ", ".join(caches))

    step("10.2", "verification in a separate environment with the monitor disabled")
    environment = {name: value for name, value in os.environ.items() if name not in UNSET_FOR_VERIFICATION}
    print("$ unset " + " ".join(UNSET_FOR_VERIFICATION))
    print("$ cd " + shlex.quote(verification))
    status, output = run(["cmake", "-S", ".", "-B", "build_cmake", "-G", "Ninja"], cwd=verification, env=environment)
    results.require("10.2", status == 0, "CMake configuration finished" if status == 0
                    else "CMake configuration failed (exit status %d)" % status)
    disabled = "RLC monitor: disabled" in output and "RLC monitor: enabled" not in output
    results.require("10.2", disabled, "CMake printed 'RLC monitor: disabled'" if disabled
                    else "CMake did not print 'RLC monitor: disabled', so verify_all was not built")
    status, _ = run(["cmake", "--build", "build_cmake", "--target", "verify_all"], cwd=verification,
                    env=environment, terminal=True)
    results.require("10.2", status == 0, "verify_all passed" if status == 0
                    else "verify_all failed (exit status %d)" % status)

    step("10.3", "the experiment log is not polluted")
    status, _ = run(check)
    results.require("10.3", status == 0, "check: PASS" if status == 0
                    else "check did not report PASS (exit status %d)" % status)
    return verification


def step_11(results, project, log_dir, archive_dir, verification, check):
    step("11.1", "back up the experiment logs")
    os.makedirs(archive_dir, exist_ok=True)
    print("A=" + archive_dir)
    status, _ = run(["cp", "-a", log_dir, os.path.join(archive_dir, "experiment_logs")])
    results.add("11.1", status == 0, "logs copied to A/experiment_logs" if status == 0
                else "cp -a failed (exit status %d)" % status)

    step("11.2.1", "save the final game project")
    archived_project = os.path.join(archive_dir, "project")
    os.makedirs(archived_project, exist_ok=True)
    status, _ = run(["rsync", "-a", "--exclude=build_cmake/", "--exclude=.git/", project + "/",
                     archived_project + "/"])
    results.add("11.2.1", status == 0, "project copied to A/project" if status == 0
                else "rsync failed (exit status %d)" % status)
    run(["ls", "-la", archived_project])

    step("11.3.1", "save the final monitor check")
    monitor_check = os.path.join(archive_dir, "monitor_check.txt")
    print("$ %s > %s" % (shlex.join(check), shlex.quote(monitor_check)))
    sys.stdout.flush()
    with open(monitor_check, "wb") as handle:
        status = subprocess.run(check, stdin=subprocess.DEVNULL, stdout=handle).returncode
    run(["cat", monitor_check])
    results.add("11.3.1", status == 0, "monitor_check.txt saved (check: PASS)" if status == 0
                else "monitor_check.txt saved, but check did not report PASS (exit status %d)" % status)

    step("11.3.2", "save the independent verification log")
    verification_log = os.path.join(archive_dir, "independent_verification.log")
    status, _ = run(["cp", os.path.join(verification, "build_cmake", "Testing", "Temporary", "LastTest.log"),
                     verification_log])
    results.add("11.3.2", status == 0, "LastTest.log saved as independent_verification.log" if status == 0
                else "cp failed (exit status %d)" % status)
    run(["ls", "-l", verification_log])

    step("11.4", "check the final archive")
    if not shutil.which("tree") or run(["tree", "-L", "2", "-I", "invocation_*", archive_dir])[0] != 0:
        print("(tree is not available; the same listing:)")
        print("\n".join(archive_listing(archive_dir)))
    missing = [name for name in ARCHIVE_EXPECTED if not os.path.lexists(os.path.join(archive_dir, name))]
    results.add("11.4", not missing, "the archive has %s" % ", ".join(ARCHIVE_EXPECTED) if not missing
                else "the archive lacks %s" % ", ".join(missing))


def main(argv=None):
    parser = argparse.ArgumentParser(description="Steps 9 to 11 for one finished experiment.")
    parser.add_argument("experiment_id", nargs="?", default=os.environ.get("EXPERIMENT_ID", ""),
                        help="experiment id (default: $EXPERIMENT_ID)")
    experiment_id = parser.parse_args(argv).experiment_id
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(line_buffering=True)

    paths = directories()
    print("finish_experiment.py %s" % experiment_id)
    for name, value in paths.items():
        print("  %-10s %s" % (name, value))
    problems = start_problems(experiment_id, paths)
    if problems:
        print("\nCannot start; nothing was done:")
        print("\n".join("  - " + problem for problem in problems))
        return 2

    workspace = os.path.join(paths["WORKSPACES"], experiment_id)
    project = os.path.join(workspace, "project")
    log_dir = os.path.join(paths["LOGS"], experiment_id)
    archive_dir = os.path.join(paths["ARCHIVE"], experiment_id)
    check = [sys.executable, os.path.join(paths["MONITOR"], "rlc_monitor", "run_experiment.py"), "check",
             experiment_id, "--log-dir", paths["LOGS"], "--workspace-root", paths["WORKSPACES"]]
    results = Results()
    stopped = None

    step_9(results, workspace, archive_dir)
    try:
        verification = step_10(results, paths, project, check)
    except Stop as stop:
        stopped = str(stop)
    else:
        step_11(results, project, log_dir, archive_dir, verification, check)

    print("\n=== Result for %s ===" % experiment_id)
    for number, ok, text in results.items:
        print("%-7s  %-6s %s" % ("OK" if ok else "PROBLEM", number, text))
    if stopped:
        print("Stopped at step %s: the later steps were not run, and nothing was written to the archive."
              % stopped)
    elif results.all_ok():
        print("Every step gave the expected result. Archive: %s" % archive_dir)
    else:
        print("Every step ran; look at the steps marked PROBLEM. Archive: %s" % archive_dir)
    return 0 if not stopped and results.all_ok() else 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("\nInterrupted. Files already written stay where they are.")
        sys.exit(130)
