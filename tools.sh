# Secrets: decrypt gopass bundle to tmpfs cache (7-day TTL), source on hit.
# Cold start (cache absent/expired): ~1.3s. Warm hit: <5ms.
# Run "shell-env build" once to populate; "eval $(shell-env reload)" to refresh in-session.
() {
  # zstat needs zsh/stat and EPOCHSECONDS needs zsh/datetime; today both happen
  # to be loaded by .zshrc's __cache_eval before this file sources, but that is
  # an ordering accident — make the dependency explicit.
  zmodload zsh/stat zsh/datetime 2>/dev/null
  # XDG_RUNTIME_DIR is a per-user tmpfs on Linux; /tmp there is often the root
  # disk, which would leave decrypted secrets in every VM snapshot. Unset on macOS.
  local cache="${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-secrets-${UID}"
  local now=0 mtime=0
  (( now = EPOCHSECONDS ))
  local -A _cs
  zstat -H _cs "$cache" 2>/dev/null && mtime=${_cs[mtime]}
  if [[ "$OSTYPE" == darwin* ]]; then
    # ~/.run isn't tmpfs on macOS, so a hard restart leaves the gopass
    # age-agent socket file behind after its process is gone. The agent then
    # fails to rebind on it ("address already in use") until it's cleared.
    # Any socket older than boot is guaranteed stale.
    local sock="$HOME/.run/gopass/gopass-age-agent.sock" sock_mtime=0 boot_time=0
    local -A _sk
    zstat -H _sk "$sock" 2>/dev/null && sock_mtime=${_sk[mtime]}
    # Only pay the sysctl+sed fork when a socket actually exists.
    if (( sock_mtime > 0 )); then
      boot_time=$(sysctl -n kern.boottime 2>/dev/null | sed -n 's/.*{ sec = \([0-9]*\).*/\1/p')
      (( boot_time > 0 && sock_mtime < boot_time )) && command rm -f "$sock"
    fi
  fi
  if (( now - mtime >= 604800 )); then
    # Subshell: umask change must not leak into the interactive session.
    # Atomic write: write to .tmp then rename so a failed decrypt never leaves
    # a fresh-mtime empty file that suppresses retries for the whole TTL.
    # `command mv -f`: bypass any interactive mv alias (safe-ops mv -i) so a
    # cache refresh never blocks the shell on an overwrite prompt.
    (umask 077; gopass show -f creds/shell-env >"${cache}.tmp" 2>/dev/null) \
      && command mv -f "${cache}.tmp" "$cache" \
      || command rm -f "${cache}.tmp"
  fi
  [[ -s "$cache" ]] && source "$cache"
}

# Claude Code MCPs
export MCP_PROXY_HOST="https://mcp.dhruv.cc"

# Claude Code OTEL telemetry
export CLAUDE_CODE_ENABLE_TELEMETRY=1
export CLAUDE_CODE_NO_FLICKER=1
export OTEL_METRICS_EXPORTER=otlp
export OTEL_LOGS_EXPORTER=otlp
export OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
export OTEL_EXPORTER_OTLP_ENDPOINT=https://otel.dhruv.cc
export OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer ${OTEL_BEARER_TOKEN}"
export OTEL_RESOURCE_ATTRIBUTES=plan=claude-max
export OTEL_METRIC_EXPORT_INTERVAL=10000
export OTEL_LOGS_EXPORT_INTERVAL=5000

# Opencode
export OPENCODE_ENABLE_TELEMETRY=1
export OPENCODE_OTLP_ENDPOINT="https://otel.dhruv.cc"
export OPENCODE_OTLP_HEADERS="Authorization=Bearer ${OTEL_BEARER_TOKEN}"
export OPENCODE_OTLP_PROTOCOL=http/protobuf
export OPENCODE_OTLP_METRICS_INTERVAL=5000

# Codex
export OTEL_EXPORTER_OTLP_AUTHORIZATION="Bearer ${OTEL_BEARER_TOKEN}"

# RTK
export RTK_TELEMETRY_DISABLED=1

# opencode OTEL telemetry (separate namespace from Claude Code)
export OPENCODE_ENABLE_TELEMETRY=1
export OPENCODE_OTLP_ENDPOINT="${OTEL_EXPORTER_OTLP_ENDPOINT}"
export OPENCODE_OTLP_PROTOCOL="${OTEL_EXPORTER_OTLP_PROTOCOL}"
export OPENCODE_OTLP_HEADERS="${OTEL_EXPORTER_OTLP_HEADERS}"
export OPENCODE_RESOURCE_ATTRIBUTES="service.name=opencode,service.namespace=cli-agents,plan=opencode-go"

# Keyring (Linux, headless): gnome-keyring's Secret Service on the user D-Bus
# session. ~/.local/share/keyrings/login.keyring is encrypted with a password
# typed at unlock time and never stored, so a disk snapshot holds ciphertext
# only. Locked after every reboot: run `keyring-unlock` once, `keyring-lock`
# when done. Non-interactive shells never source this file.
if [[ "$OSTYPE" == linux* ]] && (( $+commands[gnome-keyring-daemon] && $+commands[secret-tool] )); then
  # Returns 0 when the login keyring is locked, missing or unreachable.
  _keyring_locked() {
    local out
    out=$(busctl --user get-property org.freedesktop.secrets \
      /org/freedesktop/secrets/collection/login \
      org.freedesktop.Secret.Collection Locked 2>/dev/null) || return 0
    [[ "$out" != "b false" ]]
  }
  # Load the git signing key, kept only in the keyring, into the RAM-only agent
  # (devserver-ssh-agent.service) unless it is already there. Lookups never
  # prompt: on a locked keyring they fail fast (no display for the prompter).
  _keyring_load_env() {
    _keyring_locked && return 0
    local agent="${XDG_RUNTIME_DIR:-/run/user/$UID}/ssh-agent.socket"
    [[ -S "$agent" ]] || return 0
    SSH_AUTH_SOCK="$agent" ssh-add -L 2>/dev/null | grep -q " pastel-agents$" && return 0
    secret-tool lookup service pastel-agents account ssh-signing-key 2>/dev/null \
      | SSH_AUTH_SOCK="$agent" ssh-add -q - 2>/dev/null
  }
  keyring-unlock() {
    _keyring_locked || { print "keyring: already unlocked"; _keyring_load_env; return 0; }
    local pw pw2
    read -rs "pw?Keyring password: " || return 1; print
    if [[ ! -f "${XDG_DATA_HOME:-$HOME/.local/share}/keyrings/login.keyring" ]]; then
      read -rs "pw2?New keyring - repeat password: " || return 1; print
      [[ "$pw" == "$pw2" ]] || { print -u2 "keyring: passwords differ"; return 1; }
    fi
    # --replace: --unlock only takes effect on a freshly started daemon.
    # print is a builtin, so the password never appears in argv or ps.
    print -rn -- "$pw" | gnome-keyring-daemon --replace --daemonize --unlock --components=secrets >/dev/null 2>&1
    pw= pw2=
    sleep 0.5
    _keyring_locked && { print -u2 "keyring: unlock failed (wrong password?)"; return 1; }
    print "keyring: unlocked"
    _keyring_load_env
  }
  keyring-lock() {
    secret-tool lock --collection=login && print "keyring: locked"
  }
  _keyring_load_env
fi
