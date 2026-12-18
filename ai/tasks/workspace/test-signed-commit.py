#!/usr/bin/env python3

"""Exercise contextual signing/decryption with temporary keys and a Pinentry stub."""

import concurrent.futures
import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import tempfile


REPO = Path(__file__).resolve().parents[3]
HELPER = REPO / "config/codex/skills/commit/scripts/signed-commit"
GPG_CONTEXT = REPO / "bin/gpg-context"
GPG_FORWARD = REPO / "bin/gpg-forward"
GPG = shutil.which("gpg")
GPGCONF = shutil.which("gpgconf")
GIT = shutil.which("git")
PASSPHRASE = "fixture-passphrase"
SESSION_ID = "fixture-session"
SESSION_TITLE = "Fixture title + 100% 日本語"
FIXTURE_TOKEN = b"fixture-github-token\n"
DECRYPT_OPERATION = "GitHub トークンの復号（gh issue view）"


def run(args, env, cwd=None, data=None, check=True):
    result = subprocess.run(
        args, cwd=cwd, env=env, input=data, capture_output=True, timeout=30
    )
    if check and result.returncode:
        raise AssertionError(
            f"{args!r} exited with {result.returncode}\n"
            f"{result.stdout.decode(errors='replace')}\n"
            f"{result.stderr.decode(errors='replace')}"
        )
    return result


def fixture_environment(root):
    env = {
        key: value for key, value in os.environ.items()
        if not key.startswith(("GIT_", "PASSWORD_STORE_"))
    }
    for name in ("GNUPGHOME", "GPG_AGENT_INFO", "GPG_TTY", "CODEX_SESSION_ID", "CODEX_THREAD_ID",
                 "GH_TOKEN", "GITHUB_TOKEN"):
        env.pop(name, None)
    env.update(
        HOME=str(root),
        CODEX_HOME=str(root / "codex"),
        GIT_CONFIG_GLOBAL=str(root / "gitconfig"),
        GIT_CONFIG_NOSYSTEM="1",
        LC_ALL="C.UTF-8",
        TMPDIR=str(root / "tmp"),
        PASSWORD_STORE_DIR=str(root / "password-store"),
    )
    Path(env["CODEX_HOME"]).mkdir()
    Path(env["TMPDIR"]).mkdir(mode=0o700)
    (Path(env["CODEX_HOME"]) / "session_index.jsonl").write_text(
        json.dumps({"id": SESSION_ID, "thread_name": SESSION_TITLE, "updated_at": "2026-01-01"})
        + "\n",
        encoding="utf-8",
    )
    return env


def make_agent(root, env):
    agent_home = root / "keys"
    agent_home.mkdir(mode=0o700)
    pinentry = root / "pinentry"
    pinentry.write_text(
        f"""#!{shutil.which("python3")}
import json
from pathlib import Path
import sys
from urllib.parse import unquote

root = Path(__file__).parent
description = ""
print("OK fixture pinentry", flush=True)
for raw in sys.stdin:
    command, _, args = raw.rstrip("\\n").partition(" ")
    if command == "SETDESC":
        description = unquote(args)
    elif command == "GETPIN":
        with (root / "prompts").open("a", encoding="utf-8") as stream:
            stream.write(json.dumps(description) + "\\n")
        if (root / "cancel").exists():
            print("ERR 83886179 Operation cancelled <Pinentry>", flush=True)
            continue
        print("D {PASSPHRASE}", flush=True)
    elif command == "GETINFO":
        if args == "flavor":
            print("D gtk2", flush=True)
        elif args == "version":
            print("D 1.3.1", flush=True)
        elif args == "ttyinfo":
            print("D - - -", flush=True)
        else:
            print("ERR 67109144 Unknown IPC command <GPG Agent>", flush=True)
            continue
    print("OK", flush=True)
    if command == "BYE":
        break
""",
        encoding="utf-8",
    )
    pinentry.chmod(0o700)
    config = agent_home / "gpg-agent.conf"
    config.write_text(
        f"pinentry-program {pinentry}\n"
        "ignore-cache-for-signing\nno-allow-external-cache\n",
        encoding="utf-8",
    )
    return agent_home


def socket_for(home, env, kind):
    result = run([GPGCONF, "--homedir", str(home), "--list-dirs", kind], env)
    return Path(result.stdout.decode().strip())


def check_fixture_socket_path(root, path):
    # A nonstandard homedir must use its own directory or a hashed runtime directory.
    assert root in path.parents or path.parent.name.startswith("d."), path


def check_new_fixture_socket(root, path):
    check_fixture_socket_path(root, path)
    assert not path.exists() and not path.is_symlink(), path


def setup_forwarding(root, env, agent_home):
    agent_env = env | {"GNUPGHOME": str(agent_home)}
    run(
        [
            GPG, "--batch", "--pinentry-mode", "loopback", "--passphrase", PASSPHRASE,
            "--quick-generate-key", "Fixture Signing Key <fixture@example.invalid>",
            "ed25519", "sign", "1d",
        ],
        agent_env,
    )
    key_list = run([GPG, "--with-colons", "--list-keys"], agent_env).stdout.decode()
    fingerprint = next(row.split(":")[9] for row in key_list.splitlines() if row.startswith("fpr:"))
    run(
        [GPG, "--batch", "--pinentry-mode", "loopback", "--passphrase", PASSPHRASE,
         "--quick-add-key", fingerprint, "cv25519", "encrypt", "1d"],
        agent_env,
    )
    public_key = run([GPG, "--export", fingerprint], agent_env).stdout

    token_file = Path(env["PASSWORD_STORE_DIR"]) / "github" / "cli-token.gpg"
    token_file.parent.mkdir(parents=True, mode=0o700)
    run(
        [GPG, "--batch", "--trust-model", "always", "--recipient", fingerprint,
         "--output", str(token_file), "--encrypt"],
        agent_env, data=FIXTURE_TOKEN,
    )

    forward_home = root / ".gnupg-forward"
    forward_home.mkdir(mode=0o700)
    (forward_home / "gpg.conf").write_text("no-autostart\n", encoding="utf-8")
    forward_env = env | {"GNUPGHOME": str(forward_home)}
    check_new_fixture_socket(root, socket_for(forward_home, env, "agent-socket"))
    run([GPG, "--batch", "--import"], forward_env, data=public_key)
    extra_socket = socket_for(agent_home, env, "agent-extra-socket")
    if not extra_socket.is_socket():
        raise AssertionError(f"fixture agent did not start its extra socket: {extra_socket}")
    forward_socket = socket_for(forward_home, env, "agent-socket")
    check_new_fixture_socket(root, forward_socket)
    forward_socket.symlink_to(extra_socket)
    return fingerprint, agent_env, forward_env, forward_socket, extra_socket


def create_repo(root, name, env, fingerprint, gpg_program):
    path = root / name
    path.mkdir()
    run([GIT, "init", "-q"], env, path)
    for key, value in (
        ("user.name", "Fixture Author"), ("user.email", "fixture@example.invalid"),
        ("user.signingkey", fingerprint), ("commit.gpgSign", "true"),
        ("gpg.program", str(gpg_program)),
    ):
        run([GIT, "config", key, value], env, path)
    return path


def commit(path, env, check=True, extras=()):
    return run([str(HELPER), "--allow-empty", "-m", path.name, *extras], env, path, check=check)


def assert_signed(path, agent_env):
    run([GIT, "-c", f"gpg.program={GPG}", "verify-commit", "HEAD"], agent_env, path)


def assert_no_commit(path, env):
    result = run([GIT, "rev-parse", "--verify", "HEAD"], env, path, check=False)
    assert result.returncode, f"unexpected commit in {path.name}"


def prompts(root):
    path = root / "prompts"
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines()]


def assert_annotation(prompt, title=None, *, remote=True, operation="コミット署名"):
    assert ("Request from a remote site" in prompt) == remote, prompt
    assert socket.gethostname() in prompt, prompt
    assert f"操作: {operation}" in prompt, prompt
    assert "Fixture Signing Key" in prompt, prompt
    assert len(prompt.splitlines()) > 3, prompt
    if title:
        assert any(title in line for line in prompt.splitlines()), prompt
    else:
        assert SESSION_TITLE not in prompt, prompt


def exercise_decryption(root, env, agent_home, agent_env, forward_env):
    for remote, source_env in ((False, agent_env), (True, forward_env)):
        named_env = source_env | {"CODEX_SESSION_ID": SESSION_ID}
        command = [str(GPG_CONTEXT), "decrypt", DECRYPT_OPERATION]

        # Signing has used the same fixture agent; flush only its own cache.
        run([GPGCONF, "--homedir", str(agent_home), "--reload", "gpg-agent"], env)
        before = len(prompts(root))
        result = run(command, named_env)
        assert result.stdout == FIXTURE_TOKEN, result.stdout
        assert len(prompts(root)) == before + 1
        assert_annotation(prompts(root)[-1], SESSION_TITLE, remote=remote,
                          operation=DECRYPT_OPERATION)
        assert not list(Path(env["TMPDIR"]).iterdir())

        # Consecutive normal decryptions may reuse the fixture agent's cache.
        result = run(command, named_env)
        assert result.stdout == FIXTURE_TOKEN, result.stdout
        assert len(prompts(root)) == before + 1
        assert not list(Path(env["TMPDIR"]).iterdir())

        run([GPGCONF, "--homedir", str(agent_home), "--reload", "gpg-agent"], env)
        before = len(prompts(root))
        (root / "cancel").touch()
        try:
            canceled = run(command, named_env, check=False)
        finally:
            (root / "cancel").unlink()
        assert canceled.returncode and not canceled.stdout, canceled
        assert len(prompts(root)) == before + 1
        assert_annotation(prompts(root)[-1], SESSION_TITLE, remote=remote,
                          operation=DECRYPT_OPERATION)
        assert not list(Path(env["TMPDIR"]).iterdir())


def exercise_credential_helper(root, env, agent_home, agent_env, forward_env):
    bin_dir = root / "fixture-bin"
    bin_dir.mkdir()
    native_gh = bin_dir / "native-gh"
    native_gh.write_text("#!/bin/sh\nset -eu\ncat >/dev/null\n"
                         "printf 'username=x-access-token\\npassword=%s\\n' \"$GH_TOKEN\"\n")
    native_gh.chmod(0o700)
    wrapper = bin_dir / "gh"
    wrapper.write_text((REPO / "bin/gh").read_text().replace("/usr/bin/gh", str(native_gh)))
    wrapper.chmod(0o700)
    (bin_dir / "gpg-context").symlink_to(GPG_CONTEXT)
    command = [GIT, "-c", "credential.helper=", "-c", f"credential.helper=!{wrapper} auth git-credential",
               "credential", "fill"]
    request = b"protocol=https\nhost=github.com\n\n"
    for remote, source_env in ((False, agent_env), (True, forward_env)):
        named_env = source_env | {"CODEX_SESSION_ID": SESSION_ID, "GIT_TERMINAL_PROMPT": "0"}
        run([GPGCONF, "--homedir", str(agent_home), "--reload", "gpg-agent"], env)
        before = len(prompts(root))
        result = run(command, named_env, cwd=root, data=request)
        assert b"password=" + FIXTURE_TOKEN in result.stdout, result.stdout
        assert len(prompts(root)) == before + 1
        assert_annotation(prompts(root)[-1], SESSION_TITLE, remote=remote,
                          operation="GitHub トークンの復号（Git 認証）")
        run([GPGCONF, "--homedir", str(agent_home), "--reload", "gpg-agent"], env)
        before = len(prompts(root))
        (root / "cancel").touch()
        try:
            canceled = run(command, named_env, cwd=root, data=request, check=False)
        finally:
            (root / "cancel").unlink()
        assert canceled.returncode and not canceled.stdout, canceled
        assert len(prompts(root)) == before + 1
        assert not list(Path(env["TMPDIR"]).iterdir())


def exercise(root, env, agent_home):
    fingerprint, agent_env, forward_env, forward_socket, extra_socket = setup_forwarding(
        root, env, agent_home
    )
    named_env = forward_env | {"CODEX_SESSION_ID": SESSION_ID}

    configured = create_repo(root, "configured-forward", env, fingerprint, GPG)
    run([GIT, "config", "gpg.openpgp.program", str(GPG_FORWARD)], env, configured)
    commit(configured, env | {"CODEX_SESSION_ID": SESSION_ID})
    assert_signed(configured, agent_env)
    configured_program = run([GIT, "config", "--get", "gpg.openpgp.program"], env, configured)
    assert configured_program.stdout.decode().strip() == str(GPG_FORWARD)
    assert not list(Path(env["TMPDIR"]).iterdir())
    assert_annotation(prompts(root)[-1], SESSION_TITLE)

    implicit = create_repo(root, "forward-home", env, fingerprint, GPG)
    commit(implicit, forward_env)
    assert_signed(implicit, agent_env)
    assert_annotation(prompts(root)[-1])

    concurrent_repos = [
        create_repo(root, f"parallel-{index}", env, fingerprint, GPG) for index in range(2)
    ]
    before = len(prompts(root))
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        work = [
            pool.submit(commit, path, options)
            for path, options in zip(concurrent_repos, (named_env, forward_env))
        ]
        for task in work:
            task.result()
    for path in concurrent_repos:
        assert_signed(path, agent_env)
    parallel_prompts = prompts(root)[before:]
    assert len(parallel_prompts) == 2, parallel_prompts
    titled = [prompt for prompt in parallel_prompts if SESSION_TITLE in prompt]
    assert len(titled) == 1, parallel_prompts
    for prompt in parallel_prompts:
        assert_annotation(prompt, SESSION_TITLE if prompt in titled else None)

    interrupted = create_repo(root, "canceled", env, fingerprint, GPG)
    (root / "cancel").touch()
    before = len(prompts(root))
    canceled = commit(interrupted, named_env, check=False)
    (root / "cancel").unlink()
    assert canceled.returncode, canceled
    assert_no_commit(interrupted, env)
    assert len(prompts(root)) == before + 1
    assert_annotation(prompts(root)[-1], SESSION_TITLE)
    assert not list(Path(env["TMPDIR"]).iterdir())

    unavailable = create_repo(root, "unavailable", env, fingerprint, GPG)
    forward_socket.unlink()
    before = len(prompts(root))
    failed = commit(unavailable, named_env, check=False)
    assert failed.returncode and failed.stderr, failed
    assert_no_commit(unavailable, env)
    assert len(prompts(root)) == before
    assert not list(Path(env["TMPDIR"]).iterdir())
    commit(unavailable, named_env, extras=("--no-gpg-sign",))
    assert len(prompts(root)) == before
    missing_program = create_repo(root, "missing-program", env, fingerprint, root / "gpg-forward")
    failed = commit(missing_program, named_env, check=False)
    assert failed.returncode and "署名プログラムが見つかりません" in failed.stderr.decode(), failed
    assert_no_commit(missing_program, env)
    commit(missing_program, named_env, extras=("--no-gpg-sign",))
    assert len(prompts(root)) == before
    disabled = create_repo(root, "signing-disabled", env, fingerprint, GPG_FORWARD)
    run([GIT, "config", "commit.gpgSign", "false"], env, disabled)
    commit(disabled, named_env)
    assert len(prompts(root)) == before
    unsigned_commit = run([GIT, "cat-file", "commit", "HEAD"], env, disabled).stdout
    assert b"\ngpgsig " not in unsigned_commit
    unset = create_repo(root, "signing-unset", env, fingerprint, GPG_FORWARD)
    run([GIT, "config", "--unset", "commit.gpgSign"], env, unset)
    commit(unset, named_env)
    assert len(prompts(root)) == before
    unsigned_commit = run([GIT, "cat-file", "commit", "HEAD"], env, unset).stdout
    assert b"\ngpgsig " not in unsigned_commit
    forward_socket.symlink_to(extra_socket)

    standard = create_repo(root, "standard-gpg", env, fingerprint, GPG_FORWARD)
    run([GIT, "config", "gpg.openpgp.program", str(GPG)], env, standard)
    commit(standard, agent_env | {"CODEX_SESSION_ID": SESSION_ID})
    assert_signed(standard, agent_env)
    assert_annotation(prompts(root)[-1], SESSION_TITLE, remote=False)
    assert not list(Path(env["TMPDIR"]).iterdir())

    exercise_decryption(root, env, agent_home, agent_env, forward_env)
    exercise_credential_helper(root, env, agent_home, agent_env, forward_env)
    print("All fixture signing and decryption scenarios passed")


def main():
    if not all((GPG, GPGCONF, GIT, shutil.which("pass"))):
        raise SystemExit("git, gpg, gpgconf and pass are required")
    if not HELPER.is_file():
        raise SystemExit(f"Signing helper does not exist: {HELPER}")
    if not GPG_CONTEXT.is_file():
        raise SystemExit(f"GPG context helper does not exist: {GPG_CONTEXT}")
    with tempfile.TemporaryDirectory(prefix="signed-commit-") as directory:
        root = Path(directory)
        env = fixture_environment(root)
        agent_home = make_agent(root, env)
        for kind in ("agent-socket", "agent-extra-socket"):
            check_new_fixture_socket(root, socket_for(agent_home, env, kind))
        try:
            exercise(root, env, agent_home)
        finally:
            forward_home = root / ".gnupg-forward"
            if forward_home.exists():
                forward_socket = socket_for(forward_home, env, "agent-socket")
                check_fixture_socket_path(root, forward_socket)
                forward_socket.unlink(missing_ok=True)
                run([GPGCONF, "--homedir", str(forward_home), "--remove-socketdir"], env, check=False)
            run([GPGCONF, "--homedir", str(agent_home), "--kill", "gpg-agent"], env, check=False)
            run([GPGCONF, "--homedir", str(agent_home), "--remove-socketdir"], env, check=False)


if __name__ == "__main__":
    main()
