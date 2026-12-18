#!/usr/bin/env bash
set -euo pipefail

project_root=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
target="$project_root/config/tmux/bin/codex-pane.sh"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

export HOME="$tmp_dir/home"
export PATH="$tmp_dir/bin:$PATH"
export GNUPGHOME="$HOME/.gnupg-forward"
export TEST_DIR="$tmp_dir"
mkdir -p "$HOME/dotfiles/bin" "$tmp_dir/bin"
unset GH_TOKEN

cat > "$tmp_dir/bin/git" <<'EOF'
#!/bin/sh
[ "$*" = 'remote get-url origin' ] || exit 1
[ -n "${TEST_ORIGIN:-}" ] || exit 1
printf '%s\n' "$TEST_ORIGIN"
EOF

cat > "$tmp_dir/bin/codex" <<'EOF'
#!/bin/sh
if [ "$#" -gt 0 ]; then
    printf '%s\0' "$@" > "$TEST_DIR/actual-args"
else
    : > "$TEST_DIR/actual-args"
fi
printf '%s\n%s\n' "$GNUPGHOME" "${GH_TOKEN-unset}" > "$TEST_DIR/actual-env"
exit "$TEST_EXIT"
EOF

cat > "$HOME/dotfiles/bin/codex-with-gh" <<'EOF'
#!/bin/sh
touch "$TEST_DIR/unexpected-auth"
exit 1
EOF
cp "$HOME/dotfiles/bin/codex-with-gh" "$tmp_dir/bin/gh"
cp "$HOME/dotfiles/bin/codex-with-gh" "$tmp_dir/bin/pass"
chmod +x "$tmp_dir/bin/"* "$HOME/dotfiles/bin/codex-with-gh"

check_launch() {
    local origin=$1 expected_status=$2
    shift 2
    local -a expected=()
    if [[ "$origin" == *github.com* ]]; then
        expected+=(--no-daemon)
    fi
    expected+=("$@")
    if [[ ${#expected[@]} -gt 0 ]]; then
        printf '%s\0' "${expected[@]}" > "$tmp_dir/expected-args"
    else
        : > "$tmp_dir/expected-args"
    fi
    printf '%s\n%s\n' "$GNUPGHOME" unset > "$tmp_dir/expected-env"

    local status=0
    TEST_ORIGIN="$origin" TEST_EXIT="$expected_status" "$target" "$@" > "$tmp_dir/output" || status=$?
    test "$status" -eq "$expected_status"
    grep -Fx "[codex pane] codex exited with status $expected_status." "$tmp_dir/output"
    cmp "$tmp_dir/expected-args" "$tmp_dir/actual-args"
    cmp "$tmp_dir/expected-env" "$tmp_dir/actual-env"
    test ! -e "$tmp_dir/unexpected-auth"
}

check_launch 'https://github.com/example/repo.git' 0
check_launch 'git@github.com:example/repo.git' 7 resume --model 'fixture model' ''
check_launch 'https://git.example.invalid/repo.git' 0
check_launch '' 0 resume --model 'fixture model' ''

echo 'codex-pane tests passed'
