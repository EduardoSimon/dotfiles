# Loads API tokens from the macOS Keychain into the environment.
# Each token is a generic password with account "$USER" and service "shell-env/<NAME>".
# No secret values live in this file.
#
# Store or rotate a token:  keychain-env-set NAME   (prompts, or reads stdin)
# Reload into this shell:   keychain-env-load

# Token names are set in ~/private_aliases.bash, which then calls keychain-env-load.
__keychain_env_names=()

keychain-env-load() {
  command -v security >/dev/null 2>&1 || return 0
  local name value
  for name in "${__keychain_env_names[@]}"; do
    if value=$(security find-generic-password -a "$USER" -s "shell-env/$name" -w 2>/dev/null); then
      export "$name=$value"
    fi
  done
  # Hook for values derived from the tokens (optional, defined in a private file).
  if declare -F __keychain_env_derive >/dev/null; then
    __keychain_env_derive
  fi
  return 0
}

keychain-env-load
