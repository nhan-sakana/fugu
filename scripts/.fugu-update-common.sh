#!/usr/bin/env bash

fugu_ask_choice() {
  local prompt="$1"; shift
  local -a opts=("$@"); local i r
  printf '%s\n' "$prompt" >&2
  for i in "${!opts[@]}"; do printf '  %d) %s\n' "$((i + 1))" "${opts[$i]}" >&2; done
  printf 'Choose [1-%d] (default %d): ' "${#opts[@]}" "$SAFE_IDX" >&2
  if IFS= read -r r; then :; else r=""; fi
  case "$r" in
    ''|*[!0-9]*) REPLY_IDX="$SAFE_IDX" ;;
    *) if [ "$r" -ge 1 ] && [ "$r" -le "${#opts[@]}" ]; then REPLY_IDX="$r"; else REPLY_IDX="$SAFE_IDX"; fi ;;
  esac
}

fugu_check_due() {
  [ "$3" = 1 ] && return 0
  [ -f "$1" ] || return 0
  local last now interval="$2"
  last="$(cat "$1" 2>/dev/null || echo 0)"; now="$(date +%s 2>/dev/null || echo 0)"
  case "$last" in ''|*[!0-9]*) return 0 ;; esac
  case "$interval" in ''|*[!0-9]*) interval=3600 ;; esac
  [ "$((now - 10#$last))" -ge "$((10#$interval))" ]
}

fugu_install_update_helpers() (
  local src="$1" dest="$2/.fugu-update-common.sh" tmp
  mkdir -p "$2" || exit 1
  tmp="$(mktemp "$2/.fugu-update-common.XXXXXX")" || exit 1
  trap 'rm -f "$tmp"' EXIT
  cat "$src" > "$tmp" && chmod 644 "$tmp" && mv -f "$tmp" "$dest"
)
