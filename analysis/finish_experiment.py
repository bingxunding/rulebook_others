#!/usr/bin/env python3
"""Steps 9 to 11 of the experiment procedure, for one experiment that Codex has finished.

Usage: python3 finish_experiment.py EXPERIMENT_ID

Run it on the Linux server with the Conda environment active, after Codex has exited.
EXPERIMENT_ID defaults to $EXPERIMENT_ID. The directories are $WORKSPACES, $LOGS, $ARCHIVE,
$VERIFY and $MONITOR when they are exported, and otherwise workspaces/, logs/, archive/, verify/
and Error-Collection/ under $BASE (default ~/rulebook_experiments).

The script runs the commands of Steps 9, 10 and 11 in order, shows their output, and records each
result as OK, PROBLEM, REVIEW (a person must look at it) or SKIPPED.
- Step 9 checks the input template, the protected build files and the source tree of AGENTS.md.
  A problem there makes the experiment invalid, and it is not verified.
- Step 10 stops the verification at its first problem; verify_all is built only after CMake
  printed "RLC monitor: disabled". Step 10.3 always runs: it compares the experiment log (the
  SHA-256 of every file) and the records in unassigned/ with their state before the verification,
  and runs check.
- Step 11 always archives what there is, then compares the copies with the originals and checks
  the rules files against rules_sha256.txt.
- The final state is VALID, or each of INVALID_EXPERIMENT, LOG_INTEGRITY_FAILURE,
  VERIFICATION_FAILED and ARCHIVE_INCOMPLETE that applies. It is saved with every result in
  final_status.txt in the archive.
- Before doing anything, the script stops if the archive already has one of its outputs. It never
  overwrites them; cp -a would otherwise copy the logs into the existing experiment_logs directory.

Exit status: 0 no PROBLEM, 1 at least one PROBLEM, 2 the script could not start.
"""
import argparse
import hashlib
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

BUILD_FILES = ("CMakeLists.txt", "environment.yml", "cmake/rulebook_game.cmake")
REQUIRED_FILES = ("CMakeLists.txt", "README.md", "environment.yml", "game.rl", "game_main.rl",
                  "game_test.rl", "game_fuzz.rl", "cmake/rulebook_game.cmake")
TRACE_FILE = re.compile(r"^traces/game([1-9][0-9]*)\.(trace|expected)\.txt$")
# Build products that AGENTS.md permits outside build_cmake/: logs, and the fuzzing corpus entries
# and artifacts, which libFuzzer names after their SHA-1
GENERATED_NAME = re.compile(r"^(?:.*\.log|(?:(?:crash|leak|timeout|oom|slow-unit)-)?[0-9a-f]{40})$")
UNSET_FOR_VERIFICATION = ("EXPERIMENT_ID", "RLC_MONITOR_WRAPPER", "RLC_MONITOR_LOG_DIR", "RULEBOOK_RLC")
ARCHIVE_OUTPUTS = ("experiment_logs", "project", "monitor_check.txt", "independent_verification.log",
                   "independent_verification_console.log", "final_status.txt")
# independent_verification.log is missing when the tests did not run; step 11.3.2 reports that
ARCHIVE_EXPECTED = ("input_reference", "rules_sha256.txt", "experiment_logs", "project", "monitor_check.txt")
# The kinds of check, and the final state when a check of that kind finds a problem
FINAL_STATES = (("protocol", "INVALID_EXPERIMENT"), ("log", "LOG_INTEGRITY_FAILURE"),
                ("verification", "VERIFICATION_FAILED"), ("archive", "ARCHIVE_INCOMPLETE"))
TOOLS = ("diff", "cmp", "find", "rsync", "ls", "cmake", "ninja", "cp", "cat", "sha256sum")
SAFE_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]*$")


class Stop(Exception):
    """A part of the verification did not give the expected result."""


class Results:
    def __init__(self):
        self.items = []

    def add(self, number, ok, text, kind):
        """Record a check as OK or PROBLEM; kind is one of the kinds in FINAL_STATES."""
        self.note(number, "OK" if ok else "PROBLEM", text, kind)
        return ok

    def note(self, number, label, text, kind=None):
        self.items.append((label, number, text, kind))
        print("%-7s  %s" % (label, text))

    def require(self, number, ok, text, kind):
        if not self.add(number, ok, text, kind):
            raise Stop(number)

    def failed(self, kind=None):
        """Whether a check (of this kind) found a problem."""
        return any(label == "PROBLEM" and kind in (None, item_kind) for label, _, _, item_kind in self.items)

    def final_state(self):
        state = ", ".join(name for kind, name in FINAL_STATES if self.failed(kind)) or "VALID"
        reviews = sum(1 for item in self.items if item[0] == "REVIEW")
        return state + (" (%d item(s) to review)" % reviews if reviews else "")


def step(number, title):
    print("\n=== Step %s: %s ===" % (number, title))


def run(command, cwd=None, env=None, show=True, log=None):
    """Print command, run it and return (exit status, output). The output is shown as it comes
    unless show is false, and is also written to the open file log if there is one."""
    print("$ " + shlex.join(command))
    sys.stdout.flush()
    if log:
        log.write("$ %s\n" % shlex.join(command))
    try:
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
            if log:
                log.write(line)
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


def sha256_of(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def log_state(logs, log_dir):
    """The SHA-256 of every file in the experiment log, and the invocation records in unassigned/."""
    hashes = {}
    for directory, _, names in os.walk(log_dir):
        for name in names:
            path = os.path.join(directory, name)
            try:
                hashes[os.path.relpath(path, log_dir)] = (
                    "link " + os.readlink(path) if os.path.islink(path) else sha256_of(path))
            except OSError as error:
                hashes[os.path.relpath(path, log_dir)] = "unreadable: %s" % error.strerror
    try:
        records = frozenset(name for name in os.listdir(os.path.join(logs, "unassigned"))
                            if name.startswith("invocation_"))
    except OSError:
        records = frozenset()
    return hashes, records


def generated(project, name):
    """Whether a file is a build product that AGENTS.md permits: result/, logs, fuzzing corpora,
    executables."""
    if name.split("/")[0] == "result" or GENERATED_NAME.match(os.path.basename(name)):
        return True
    try:
        with open(os.path.join(project, name), "rb") as handle:
            return handle.read(4) == b"\x7fELF"
    except OSError:
        return False


def structure_problems(project, files):
    """(violations, files to review) for the files of step 9.3, against the source tree of AGENTS.md."""
    names = [name[len("project/"):] for name in files]
    violations = ["missing %s" % name for name in REQUIRED_FILES if name not in names]
    pairs, review = {}, []
    for name in names:
        match = TRACE_FILE.match(name)
        if name in REQUIRED_FILES:
            continue
        if match:
            pairs.setdefault(int(match.group(1)), set()).add(match.group(2))
        elif name.split("/")[0] in ("traces", "cmake", "AGENTS.md", "input", "examples") or name.endswith(".rl"):
            violations.append("not allowed: %s" % name)
        elif not generated(project, name):
            review.append(name)
    violations += ["incomplete trace pair game%d" % number for number, kinds in sorted(pairs.items())
                   if len(kinds) < 2]
    if 1 not in pairs:
        violations.append("missing traces/game1.trace.txt and traces/game1.expected.txt")
    for directory, dirs, names in os.walk(project):
        dirs[:] = [name for name in dirs if name not in ("build_cmake", ".git")]
        violations += ["symbolic link: %s" % os.path.relpath(os.path.join(directory, name), project)
                       for name in sorted(dirs + names) if os.path.islink(os.path.join(directory, name))]
    return violations, review


def step_9(results, workspace, archive_dir):
    step("9.1", "the input template is unchanged")
    print("$ cd " + shlex.quote(workspace))
    status, output = run(["diff", "-rq", os.path.join(archive_dir, "input_reference"), "source_template"],
                         cwd=workspace)
    same = status == 0 and not output.strip()
    results.add("9.1", same, "diff printed nothing" if same
                else "diff found differences (exit status %d)" % status, "protocol")

    step("9.2", "the build files of the generated project")
    different = []
    for name in BUILD_FILES:
        status, output = run(["cmp", "source_template/" + name, "project/" + name], cwd=workspace)
        if status != 0 or output.strip():
            different.append(name)
    results.add("9.2", not different, "cmp printed nothing and returned 0 for all three files" if not different
                else "cmp reported a difference: %s" % ", ".join(different), "protocol")

    step("9.3", "the files of the generated project")
    status, output = run(["find", "project", "(", "-name", "build_cmake", "-o", "-name", ".git", ")",
                          "-prune", "-o", "-type", "f", "-print"], cwd=workspace, show=False)
    files = sorted(output.splitlines())
    print("\n".join(files))
    results.add("9.3", status == 0, "%d files, listed above" % len(files) if status == 0
                else "find failed (exit status %d)" % status, "protocol")
    violations, review = structure_problems(os.path.join(workspace, "project"), files)
    results.add("9.3", not violations, "the files are the source tree of AGENTS.md" if not violations
                else "not the source tree of AGENTS.md: %s" % "; ".join(violations), "protocol")
    if review:
        results.note("9.3", "REVIEW", "not in AGENTS.md and not a known build product; if one of them is a "
                     "source file, the experiment is invalid: %s" % ", ".join(review))


def step_10(results, paths, project, log_dir, check, protocol_ok):
    """Return (V, whether verify_all passed); V is None if no verification directory was made."""
    before = log_state(paths["LOGS"], log_dir)
    verification, verified = None, False
    try:
        step("10.1", "a fresh verification directory")
        if not protocol_ok:
            results.note("10.1", "SKIPPED", "Step 9 found a protocol violation, so the experiment is not verified")
            raise Stop("10.1")
        experiment_id = os.path.basename(os.path.dirname(project))
        verification = tempfile.mkdtemp(prefix=experiment_id + ".", dir=paths["VERIFY"])
        print("V=" + verification)
        status, _ = run(["rsync", "-a", "--exclude=build_cmake/", "--exclude=.git/", project + "/",
                         verification + "/"])
        results.require("10.1", status == 0, "project copied to V" if status == 0
                        else "rsync failed (exit status %d)" % status, "verification")
        run(["ls", "-la", verification])
        caches = sorted(os.path.relpath(os.path.join(directory, "CMakeCache.txt"), verification)
                        for directory, _, names in os.walk(verification) if "CMakeCache.txt" in names)
        results.require("10.1", not caches, "no build directory with an old CMake cache was copied" if not caches
                        else "build directories with an old CMake cache were copied: %s" % ", ".join(caches),
                        "protocol")

        step("10.2", "verification in a separate environment with the monitor disabled")
        environment = {name: value for name, value in os.environ.items() if name not in UNSET_FOR_VERIFICATION}
        print("$ unset " + " ".join(UNSET_FOR_VERIFICATION))
        print("$ cd " + shlex.quote(verification))
        with open(verification + ".console.log", "w", encoding="utf-8") as console:
            status, output = run(["cmake", "-S", ".", "-B", "build_cmake", "-G", "Ninja"], cwd=verification,
                                 env=environment, log=console)
            results.require("10.2", status == 0, "CMake configuration finished" if status == 0
                            else "CMake configuration failed (exit status %d)" % status, "verification")
            disabled = "RLC monitor: disabled" in output and "RLC monitor: enabled" not in output
            results.require("10.2", disabled, "CMake printed 'RLC monitor: disabled'" if disabled
                            else "CMake did not print 'RLC monitor: disabled', so verify_all was not built",
                            "verification")
            status, _ = run(["cmake", "--build", "build_cmake", "--target", "verify_all"], cwd=verification,
                            env=environment, log=console)
            verified = results.add("10.2", status == 0, "verify_all passed" if status == 0
                                   else "verify_all failed (exit status %d)" % status, "verification")
    except Stop as stop:
        if str(stop) == "10.1":
            step("10.2", "verification in a separate environment with the monitor disabled")
            results.note("10.2", "SKIPPED", "verify_all was not run")

    step("10.3", "the experiment log is not polluted")
    files, records = before
    files_now, records_now = log_state(paths["LOGS"], log_dir)
    changed = sorted(name for name in set(files) | set(files_now) if files.get(name) != files_now.get(name))
    changed_records = sorted(records ^ records_now)
    for name in changed:
        print("changed: " + os.path.join(log_dir, name))
    for name in changed_records:
        print("changed: " + os.path.join(paths["LOGS"], "unassigned", name))
    unchanged = not changed and not changed_records
    results.add("10.3", unchanged, "the experiment log (%d files, compared by SHA-256) and unassigned/ did not "
                "change during the verification" % len(files_now) if unchanged
                else "changed during the verification: %d file(s) of the experiment log, %d record(s) in "
                "unassigned/" % (len(changed), len(changed_records)), "log")
    status, _ = run(check)
    results.add("10.3", status == 0, "check: PASS" if status == 0
                else "check did not report PASS (exit status %d)" % status, "log")
    return verification, verified


def step_11(results, workspace, log_dir, archive_dir, verification, verified, check):
    project = os.path.join(workspace, "project")
    step("11.1", "back up the experiment logs")
    os.makedirs(archive_dir, exist_ok=True)
    print("A=" + archive_dir)
    status, _ = run(["cp", "-a", log_dir, os.path.join(archive_dir, "experiment_logs")])
    results.add("11.1", status == 0, "logs copied to A/experiment_logs" if status == 0
                else "cp -a failed (exit status %d)" % status, "archive")

    step("11.2.1", "save the final game project")
    archived_project = os.path.join(archive_dir, "project")
    os.makedirs(archived_project, exist_ok=True)
    status, _ = run(["rsync", "-a", "--exclude=build_cmake/", "--exclude=.git/", project + "/",
                     archived_project + "/"])
    results.add("11.2.1", status == 0, "project copied to A/project" if status == 0
                else "rsync failed (exit status %d)" % status, "archive")
    run(["ls", "-la", archived_project])

    step("11.3.1", "save the final monitor check")
    monitor_check = os.path.join(archive_dir, "monitor_check.txt")
    print("$ %s > %s" % (shlex.join(check), shlex.quote(monitor_check)))
    sys.stdout.flush()
    with open(monitor_check, "wb") as handle:
        status = subprocess.run(check, stdin=subprocess.DEVNULL, stdout=handle).returncode
    run(["cat", monitor_check])
    results.add("11.3.1", status == 0, "monitor_check.txt saved (check: PASS)" if status == 0
                else "monitor_check.txt saved, but check did not report PASS (exit status %d)" % status, "log")

    step("11.3.2", "save the independent verification log")
    verification_log = os.path.join(archive_dir, "independent_verification.log")
    last_test = os.path.join(verification or "", "build_cmake", "Testing", "Temporary", "LastTest.log")
    if verification and os.path.isfile(last_test):
        status, _ = run(["cp", last_test, verification_log])
        results.add("11.3.2", status == 0, "LastTest.log saved as independent_verification.log" if status == 0
                    else "cp failed (exit status %d)" % status, "archive")
        run(["ls", "-l", verification_log])
    elif verified:
        results.add("11.3.2", False, "verify_all passed, but V has no LastTest.log", "archive")
    else:
        results.note("11.3.2", "SKIPPED", "no LastTest.log: the tests did not run")
    if verification and os.path.isfile(verification + ".console.log"):
        status, _ = run(["cp", verification + ".console.log",
                         os.path.join(archive_dir, "independent_verification_console.log")])
        results.add("11.3.2", status == 0, "the output of the verification saved as "
                    "independent_verification_console.log" if status == 0
                    else "cp failed (exit status %d)" % status, "archive")

    step("11.4", "check the final archive")
    if not shutil.which("tree") or run(["tree", "-L", "2", "-I", "invocation_*", archive_dir])[0] != 0:
        print("(tree is not available; the same listing:)")
        print("\n".join(archive_listing(archive_dir)))
    missing = [name for name in ARCHIVE_EXPECTED if not os.path.lexists(os.path.join(archive_dir, name))]
    results.add("11.4", not missing, "the archive has %s" % ", ".join(ARCHIVE_EXPECTED) if not missing
                else "the archive lacks %s" % ", ".join(missing), "archive")

    step("11.4.1", "the backup of the experiment logs")
    status, output = run(["diff", "-rq", log_dir, os.path.join(archive_dir, "experiment_logs")])
    same = status == 0 and not output.strip()
    results.add("11.4.1", same, "diff printed nothing" if same
                else "experiment_logs differs from the experiment log (diff exit status %d)" % status, "archive")

    step("11.4.2", "the backup of the final game project")
    status, output = run(["diff", "-rq", "--exclude=build_cmake", "--exclude=.git", project, archived_project])
    same = status == 0 and not output.strip()
    results.add("11.4.2", same, "diff printed nothing" if same
                else "project differs from the workspace project (diff exit status %d)" % status, "archive")

    step("11.4.3", "the SHA-256 of the rules files")
    print("$ cd " + shlex.quote(workspace))
    status, _ = run(["sha256sum", "-c", os.path.join(archive_dir, "rules_sha256.txt")], cwd=workspace)
    results.add("11.4.3", status == 0, "every file in rules_sha256.txt has its recorded SHA-256" if status == 0
                else "sha256sum -c failed (exit status %d)" % status, "protocol")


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

    step_9(results, workspace, archive_dir)
    verification, verified = step_10(results, paths, project, log_dir, check, not results.failed("protocol"))
    step_11(results, workspace, log_dir, archive_dir, verification, verified, check)

    lines = ["%-7s  %-6s %s" % (label, number, text) for label, number, text, _ in results.items]
    lines.append("Final state: %s" % results.final_state())
    print("\n=== Result for %s ===" % experiment_id)
    print("\n".join(lines))
    final_status = os.path.join(archive_dir, "final_status.txt")
    with open(final_status, "w", encoding="utf-8") as handle:
        handle.write("finish_experiment.py result for %s\n%s\n" % (experiment_id, "\n".join(lines)))
    print("Saved in %s" % final_status)
    return 1 if results.failed() else 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("\nInterrupted. Files already written stay where they are.")
        sys.exit(130)
