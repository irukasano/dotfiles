#!/bin/sh
set -eu

project_root=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
source="$project_root/bin/gh"
fake_bin="$project_root/ai/tasks/workspace/gh-no-tty-test-bin"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT
target="$tmp_dir/gh"
sed "s|/usr/bin/gh|$fake_bin/native-gh|g" "$source" > "$target"
cp "$fake_bin/gpg-context" "$tmp_dir/gpg-context"
chmod +x "$target" "$tmp_dir/gpg-context"
unset CODEX_SESSION_ID CODEX_THREAD_ID
export HOME="$tmp_dir/home" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME"

assert_contains() {
    needle=$1
    file=$2

    if ! grep -F -- "$needle" "$file" >/dev/null; then
        echo "expected '$needle' in $file" >&2
        exit 1
    fi
}

assert_not_contains() {
    needle=$1
    file=$2

    if grep -F -- "$needle" "$file" >/dev/null; then
        echo "did not expect '$needle' in $file" >&2
        exit 1
    fi
}

assert_line() {
    expected=$1
    file=$2

    if ! grep -Fx -- "$expected" "$file" >/dev/null; then
        echo "expected line '$expected' in $file" >&2
        exit 1
    fi
}

no_tty_log="$tmp_dir/no-tty.log"
env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=other TEST_LOG="$no_tty_log" \
    PASSWORD_STORE_GPG_OPTS='--trust-model always' PASS_RESULT=success \
    "$target" --ensure-auth >"$tmp_dir/no-tty.out" 2>"$tmp_dir/no-tty.err"
assert_contains '--trust-model always' "$no_tty_log"
assert_not_contains '--batch --pinentry-mode error' "$no_tty_log"
assert_not_contains 'GH_TOKEN を設定してください' "$tmp_dir/no-tty.err"
assert_not_contains 'fake-token' "$tmp_dir/no-tty.out"
assert_not_contains 'fake-token' "$tmp_dir/no-tty.err"

no_tty_command_log="$tmp_dir/no-tty-command.log"
env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=other TEST_LOG="$no_tty_command_log" \
    PASSWORD_STORE_GPG_OPTS='--trust-model always' PASS_RESULT=success \
    "$target" --version >"$tmp_dir/no-tty-command.out" 2>"$tmp_dir/no-tty-command.err"
assert_contains '--trust-model always' "$no_tty_command_log"
assert_not_contains '--batch --pinentry-mode error' "$no_tty_command_log"
assert_contains 'gh version' "$tmp_dir/no-tty-command.out"
assert_not_contains 'fake-token' "$tmp_dir/no-tty-command.out"
assert_not_contains 'fake-token' "$tmp_dir/no-tty-command.err"

no_tty_failure_log="$tmp_dir/no-tty-failure.log"
if env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=other TEST_LOG="$no_tty_failure_log" \
    PASSWORD_STORE_GPG_OPTS='--trust-model always' PASS_RESULT=failure \
    "$target" --ensure-auth >"$tmp_dir/no-tty-failure.out" 2>"$tmp_dir/no-tty-failure.err"; then
    echo 'expected no-tty authentication failure when pass cannot decrypt' >&2
    exit 1
fi
assert_contains '--trust-model always' "$no_tty_failure_log"
assert_not_contains '--batch --pinentry-mode error' "$no_tty_failure_log"
assert_contains 'GPG cache が使えないか、gpg-agent に接続できない可能性があります' "$tmp_dir/no-tty-failure.err"
assert_contains 'fake pass failure' "$tmp_dir/no-tty-failure.err"
assert_not_contains 'fake-token' "$tmp_dir/no-tty-failure.out"
assert_not_contains 'fake-token' "$tmp_dir/no-tty-failure.err"

no_tty_credential_log="$tmp_dir/no-tty-credential.log"
printf 'protocol=https\nhost=github.com\n\n' | \
    env -u GH_TOKEN GPG_TTY='/dev/pts/inherited' PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=other \
    TEST_LOG="$no_tty_credential_log" "$target" auth git-credential get \
    >"$tmp_dir/no-tty-credential.out" 2>"$tmp_dir/no-tty-credential.err"
assert_contains 'GPG_TTY=/dev/pts/inherited' "$no_tty_credential_log"
assert_contains 'PASS_STDIN=not-a-tty' "$no_tty_credential_log"
assert_contains 'password=fake-token' "$tmp_dir/no-tty-credential.out"

token_command_log="$tmp_dir/token-command.log"
env GH_TOKEN='fixture-token' PATH="$fake_bin:$PATH" TEST_LOG="$token_command_log" \
    TEST_PROCESS_KIND=other \
    PASSWORD_STORE_GPG_OPTS='--trust-model always' PASS_RESULT=failure \
    "$target" --version >"$tmp_dir/command.out" 2>"$tmp_dir/command.err"
if [ -e "$token_command_log" ]; then
    echo 'did not expect pass to run when GH_TOKEN is set' >&2
    exit 1
fi
assert_contains 'gh version' "$tmp_dir/command.out"
assert_not_contains 'fake-token' "$tmp_dir/command.out"
assert_not_contains 'fake-token' "$tmp_dir/command.err"

tty_log="$tmp_dir/tty.log"
tty_path="$fake_bin:$PATH"
script -q -e -c "env -u GH_TOKEN PATH='$tty_path' TEST_PROCESS_KIND=other TEST_LOG='$tty_log' PASSWORD_STORE_GPG_OPTS='--trust-model always' PASS_RESULT=success '$target' --ensure-auth" /dev/null >"$tmp_dir/tty.out"
assert_contains '--trust-model always' "$tty_log"

credential_failure_log="$tmp_dir/credential-failure.log"
printf 'protocol=https\nhost=github.com\n\n' | \
    env -u GH_TOKEN GPG_TTY='/dev/pts/inherited' PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=other \
    TEST_LOG="$credential_failure_log" PASS_RESULT=failure \
    "$target" auth git-credential get >"$tmp_dir/credential-failure.out" 2>"$tmp_dir/credential-failure.err"
assert_line 'quit=true' "$tmp_dir/credential-failure.out"
assert_not_contains 'fake-token' "$tmp_dir/credential-failure.out"
assert_contains 'GPG cache が使えないか、gpg-agent に接続できない可能性があります' "$tmp_dir/credential-failure.err"
assert_not_contains '未設定です。これから登録します' "$tmp_dir/credential-failure.err"
assert_contains 'GPG_TTY=/dev/pts/inherited' "$credential_failure_log"
assert_not_contains '--batch --pinentry-mode error' "$credential_failure_log"
if [ "$(grep -c '^PASS_STDIN=not-a-tty$' "$credential_failure_log")" -ne 1 ]; then
    echo 'expected failed git credential to attempt decryption once' >&2
    exit 1
fi

codex_failure_log="$tmp_dir/codex-failure.log"
if env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex-grandparent \
    TEST_PS_STATE="$tmp_dir/codex-ps-state" TEST_LOG="$codex_failure_log" \
    PASSWORD_STORE_GPG_OPTS='--trust-model always' PASS_RESULT=failure \
    "$target" --ensure-auth >"$tmp_dir/codex-failure.out" 2>"$tmp_dir/codex-failure.err"; then
    echo 'expected Codex without GH_TOKEN to fail when pass cannot decrypt' >&2
    exit 1
fi
assert_contains '--trust-model always' "$codex_failure_log"
assert_not_contains '--pinentry-mode error' "$codex_failure_log"
assert_contains 'OPERATION=GitHub トークンの復号' "$codex_failure_log"
assert_contains 'fake pass failure' "$tmp_dir/codex-failure.err"
assert_not_contains 'require_escalated' "$tmp_dir/codex-failure.err"
assert_not_contains 'GH_TOKEN を設定してください' "$tmp_dir/codex-failure.err"

codex_pid1_log="$tmp_dir/codex-pid1.log"
if env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex-pid1 \
    TEST_PS_STATE="$tmp_dir/codex-pid1-ps-state" TEST_LOG="$codex_pid1_log" \
    PASS_RESULT=failure "$target" --ensure-auth \
    >"$tmp_dir/codex-pid1.out" 2>"$tmp_dir/codex-pid1.err"; then
    echo 'expected Codex at PID 1 to attempt contextual pass and fail' >&2
    exit 1
fi
assert_not_contains '--pinentry-mode error' "$codex_pid1_log"
assert_contains 'OPERATION=GitHub トークンの復号' "$codex_pid1_log"
assert_contains 'fake pass failure' "$tmp_dir/codex-pid1.err"
assert_not_contains 'require_escalated' "$tmp_dir/codex-pid1.err"

codex_success_log="$tmp_dir/codex-success.log"
env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex TEST_LOG="$codex_success_log" \
    PASSWORD_STORE_GPG_OPTS='--trust-model always' PASS_RESULT=success \
    "$target" --ensure-auth >"$tmp_dir/codex-success.out" 2>"$tmp_dir/codex-success.err"
assert_contains '--trust-model always' "$codex_success_log"
assert_not_contains '--pinentry-mode error' "$codex_success_log"
assert_contains 'OPERATION=GitHub トークンの復号' "$codex_success_log"
assert_line 'PASS_STDIN=not-a-tty' "$codex_success_log"
test "$(grep -c '^PASS_STDIN=' "$codex_success_log")" -eq 1
assert_not_contains 'fake-token' "$tmp_dir/codex-success.out"
assert_not_contains 'fake-token' "$tmp_dir/codex-success.err"

codex_tty_log="$tmp_dir/codex-tty.log"
if script -q -e -c "env -u GH_TOKEN PATH='$tty_path' TEST_PROCESS_KIND=codex TEST_LOG='$codex_tty_log' PASS_RESULT=failure '$target' --ensure-auth" /dev/null \
    >"$tmp_dir/codex-tty.out" 2>"$tmp_dir/codex-tty.err"; then
    echo 'expected Codex with a TTY and no GH_TOKEN to stop on authentication failure' >&2
    exit 1
fi
assert_not_contains '--pinentry-mode error' "$codex_tty_log"
assert_contains 'OPERATION=GitHub トークンの復号' "$codex_tty_log"
assert_not_contains 'require_escalated' "$tmp_dir/codex-tty.out"

codex_credential_out="$tmp_dir/codex-credential.out"
printf 'protocol=https\nhost=github.com\n\n' | \
    env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex TEST_LOG="$tmp_dir/codex-credential.log" PASS_RESULT=failure \
    "$target" auth git-credential get >"$codex_credential_out" 2>"$tmp_dir/codex-credential.err"
assert_line 'quit=true' "$codex_credential_out"
assert_not_contains 'require_escalated' "$tmp_dir/codex-credential.err"
assert_not_contains '--pinentry-mode error' "$tmp_dir/codex-credential.log"
assert_contains 'OPERATION=GitHub トークンの復号（Git 認証）' "$tmp_dir/codex-credential.log"

codex_token_log="$tmp_dir/codex-token.log"
env GH_TOKEN='fixture-token' PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex TEST_LOG="$codex_token_log" \
    "$target" --version >"$tmp_dir/codex-token.out" 2>"$tmp_dir/codex-token.err"
assert_contains 'gh version' "$tmp_dir/codex-token.out"
if [ -e "$codex_token_log" ]; then
    echo 'did not expect pass to run for Codex with GH_TOKEN' >&2
    exit 1
fi

unknown_process_out="$tmp_dir/unknown-process.out"
if env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=unavailable \
    PASS_RESULT=failure TEST_LOG="$tmp_dir/unknown-process.log" \
    "$target" --ensure-auth >"$unknown_process_out" 2>"$tmp_dir/unknown-process.err"; then
    echo 'expected ancestry lookup failure to fail closed through cache-only pass' >&2
    exit 1
fi
assert_contains '--batch --pinentry-mode error' "$tmp_dir/unknown-process.log"
assert_not_contains 'require_escalated' "$tmp_dir/unknown-process.err"
assert_not_contains 'OPERATION=' "$tmp_dir/unknown-process.log"

# Session environment identifies Codex even when ancestry lookup fails.
session_log="$tmp_dir/session.log"
env -u GH_TOKEN CODEX_SESSION_ID=fixture PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=unavailable \
    TEST_LOG="$session_log" "$target" issue view private-argument \
    >"$tmp_dir/session.out" 2>"$tmp_dir/session.err"
assert_line 'OPERATION=GitHub トークンの復号（gh issue view）' "$session_log"
assert_not_contains 'private-argument' "$session_log"
test "$(grep -c '^PASS_STDIN=' "$session_log")" -eq 1

# Unknown command names and options cannot leak into the display.
generic_log="$tmp_dir/generic.log"
env -u GH_TOKEN CODEX_THREAD_ID=fixture PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=other \
    TEST_LOG="$generic_log" "$target" private-command private-argument
assert_line 'OPERATION=GitHub トークンの復号' "$generic_log"
assert_not_contains 'private-command' "$generic_log"
assert_not_contains 'private-argument' "$generic_log"

# Known OS permission failures alone include the escalation instruction.
permission_status=0
env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex CONTEXT_RESULT=permission \
    TEST_LOG="$tmp_dir/permission.log" "$target" --ensure-auth \
    >"$tmp_dir/permission.out" 2>"$tmp_dir/permission.err" || permission_status=$?
test "$permission_status" -eq 77
assert_contains 'fake agent permission denied' "$tmp_dir/permission.err"
assert_contains '昇格実行で再試行してください（require_escalated）' "$tmp_dir/permission.err"
assert_not_contains 'PASS_STDIN=' "$tmp_dir/permission.log"

cancel_status=0
env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex CONTEXT_RESULT=canceled \
    TEST_LOG="$tmp_dir/cancel.log" "$target" --ensure-auth \
    >"$tmp_dir/cancel.out" 2>"$tmp_dir/cancel.err" || cancel_status=$?
test "$cancel_status" -eq 2
assert_contains 'fake pinentry canceled' "$tmp_dir/cancel.err"
assert_not_contains 'require_escalated' "$tmp_dir/cancel.err"
assert_not_contains '未設定です。これから登録します' "$tmp_dir/cancel.err"
assert_not_contains 'PASS_STDIN=' "$tmp_dir/cancel.log"

# Successful credential lookups preserve the actual pipe protocol and one decryption.
credential_success_log="$tmp_dir/codex-credential-success.log"
printf 'protocol=https\nhost=github.com\n\n' | \
    env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex TEST_LOG="$credential_success_log" \
    "$target" auth git-credential get \
    >"$tmp_dir/codex-credential-success.out" 2>"$tmp_dir/codex-credential-success.err"
assert_line 'password=fake-token' "$tmp_dir/codex-credential-success.out"
assert_line 'OPERATION=GitHub トークンの復号（Git 認証）' "$credential_success_log"
test "$(grep -c '^PASS_STDIN=' "$credential_success_log")" -eq 1

# Multiline password-store entries use the first line only; failed partial
# output is discarded even if it happens to contain a token.
printf 'protocol=https\nhost=github.com\n\n' | \
    env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex PASS_RESULT=multiline \
    TEST_LOG="$tmp_dir/multiline.log" "$target" auth git-credential get \
    >"$tmp_dir/multiline.out" 2>"$tmp_dir/multiline.err"
assert_line 'password=fake-token' "$tmp_dir/multiline.out"
assert_not_contains 'fixture note' "$tmp_dir/multiline.out"
printf 'protocol=https\nhost=github.com\n\n' | \
    env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex PASS_RESULT=partial-failure \
    TEST_LOG="$tmp_dir/partial.log" "$target" auth git-credential get \
    >"$tmp_dir/partial.out" 2>"$tmp_dir/partial.err"
assert_line 'quit=true' "$tmp_dir/partial.out"
assert_not_contains 'fake-token' "$tmp_dir/partial.out"
assert_contains 'fake pass failure' "$tmp_dir/partial.err"

# Explicit manual token updates are still supported. Codex without an existing
# token stops before invoking pass, even with --with-token.
printf '%s\n' 'fixture-updated-token' | \
    env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=other \
    TEST_LOG="$tmp_dir/update.log" "$target" auth update-token --with-token \
    >"$tmp_dir/update.out" 2>"$tmp_dir/update.err"
assert_line 'PASS_COMMAND=insert' "$tmp_dir/update.log"
assert_not_contains 'fixture-updated-token' "$tmp_dir/update.out"
if printf '%s\n' 'fixture-updated-token' | \
    env -u GH_TOKEN PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=codex \
    TEST_LOG="$tmp_dir/update-codex.log" "$target" auth update-token --with-token \
    >"$tmp_dir/update-codex.out" 2>"$tmp_dir/update-codex.err"; then
    echo 'expected Codex token update without GH_TOKEN to stop' >&2
    exit 1
fi
test ! -e "$tmp_dir/update-codex.log"

git_helper_out="$tmp_dir/git-helper.out"
if printf 'protocol=https\nhost=github.com\n\n' | \
    env -u GH_TOKEN GIT_TERMINAL_PROMPT=0 PATH="$fake_bin:$PATH" TEST_PROCESS_KIND=other \
    TEST_LOG="$tmp_dir/git-helper.log" PASS_RESULT=failure \
    git -c "credential.helper=!$target auth git-credential" credential fill \
    >"$git_helper_out" 2>"$tmp_dir/git-helper.err"; then
    echo 'expected git credential fill to fail without prompting' >&2
    exit 1
fi
assert_not_contains 'Username for' "$git_helper_out"
assert_not_contains 'Username for' "$tmp_dir/git-helper.err"
assert_not_contains 'Password for' "$git_helper_out"
assert_not_contains 'Password for' "$tmp_dir/git-helper.err"
assert_not_contains 'terminal prompts disabled' "$tmp_dir/git-helper.err"
assert_not_contains 'could not read Username' "$tmp_dir/git-helper.err"

echo 'gh no-tty authentication tests passed'
