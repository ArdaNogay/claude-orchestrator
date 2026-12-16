#!/usr/bin/env bash
# fleet worker adapter: run one task on an external model CLI with a uniform interface.
#
#   run-worker.sh list                      # installed providers + their models
#   run-worker.sh run <provider> <model|-> <read|write> <workdir> <prompt-file> <out-file>
#
# provider: opencode | codex      model "-" = provider default
# env: WORKER_TIMEOUT (seconds, default 540), OPENCODE_BIN, CODEX_BIN
# Exit code is the worker's; 142 = killed by timeout.
set -uo pipefail

find_opencode() {
  if [[ -n "${OPENCODE_BIN:-}" && -x "$OPENCODE_BIN" ]]; then echo "$OPENCODE_BIN"; return; fi
  if command -v opencode >/dev/null 2>&1; then command -v opencode; return; fi
  local c
  c=$(ls -1d "$HOME/Library/Application Support/rune-opencode/cli/"*/opencode-cli 2>/dev/null | sort -V | tail -1)
  if [[ -n "$c" && -x "$c" ]]; then echo "$c"; return; fi
  [[ -x "$HOME/.opencode/bin/opencode" ]] && { echo "$HOME/.opencode/bin/opencode"; return; }
  return 1
}

find_codex() {
  if [[ -n "${CODEX_BIN:-}" && -x "$CODEX_BIN" ]]; then echo "$CODEX_BIN"; return; fi
  command -v codex 2>/dev/null || return 1
}

with_timeout() {  # with_timeout <secs> cmd...   (perl alarm survives exec; macOS has no `timeout`)
  local secs=$1; shift
  perl -e 'alarm shift @ARGV; exec @ARGV or die "exec failed: $!\n"' "$secs" "$@"
}

cmd_list() {
  local oc cx
  if oc=$(find_opencode); then
    echo "## opencode  ($oc)"
    "$oc" models 2>&1 | sed 's/^/  /'
  else
    echo "## opencode  NOT INSTALLED"
  fi
  if cx=$(find_codex); then
    echo "## codex  ($cx, $("$cx" --version 2>/dev/null))"
    echo "  models: account-dependent; default from ~/.codex/config.toml (pass -m to override)"
  else
    echo "## codex  NOT INSTALLED"
  fi
  command -v gemini >/dev/null 2>&1 && echo "## gemini  installed (adapter not implemented yet)" || echo "## gemini  NOT INSTALLED"
}

cmd_run() {
  [[ $# -eq 6 ]] || { echo "usage: run-worker.sh run <provider> <model|-> <read|write> <workdir> <prompt-file> <out-file>" >&2; exit 2; }
  local provider=$1 model=$2 mode=$3 workdir=$4 prompt=$5 out=$6
  local t=${WORKER_TIMEOUT:-540} log="${out%.*}.log" rc bin
  [[ "$mode" == read || "$mode" == write ]] || { echo "mode must be read|write" >&2; exit 2; }
  [[ -d "$workdir" ]] || { echo "workdir not found: $workdir" >&2; exit 2; }
  [[ -f "$prompt" ]] || { echo "prompt file not found: $prompt" >&2; exit 2; }
  mkdir -p "$(dirname "$out")"

  case "$provider" in
    opencode)
      bin=$(find_opencode) || { echo "opencode not installed" >&2; exit 3; }
      local args=(run --archived --title "fleet-worker")
      [[ "$model" != "-" ]] && args+=(-m "$model")
      [[ "$mode" == write ]] && args+=(--auto)   # read mode: no auto-approve (prompt-level only, no hard sandbox)
      ( cd "$workdir" && with_timeout "$t" "$bin" "${args[@]}" "$(cat "$prompt")" ) >"$out" 2>"$log"
      rc=$?
      ;;
    codex)
      bin=$(find_codex) || { echo "codex not installed" >&2; exit 3; }
      local sandbox=read-only; [[ "$mode" == write ]] && sandbox=workspace-write
      local args=(exec -s "$sandbox" -C "$workdir" --skip-git-repo-check --ephemeral --color never -o "$out")
      [[ "$model" != "-" ]] && args+=(-m "$model")
      with_timeout "$t" "$bin" "${args[@]}" - <"$prompt" >"$log" 2>&1
      rc=$?
      ;;
    *) echo "unknown provider: $provider (supported: opencode, codex)" >&2; exit 2 ;;
  esac

  echo "provider=$provider model=$model mode=$mode exit=$rc$([[ $rc -eq 142 ]] && echo ' (TIMEOUT after '"$t"'s)')"
  echo "output=$out"
  echo "log=$log"
  if git -C "$workdir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "--- git status --short"
    git -C "$workdir" status --short | head -50
    echo "--- git diff --stat"
    git -C "$workdir" diff --stat | tail -20
  fi
  return $rc
}

case "${1:-}" in
  list) cmd_list ;;
  run)  shift; cmd_run "$@" ;;
  *)    sed -n '2,10p' "$0"; exit 2 ;;
esac
