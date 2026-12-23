#!/bin/sh
# Session entry point: the forked Umbriel with glass, or the packaged one when the fork cannot run here.
prefix=${UMBRIEL_GLASS_PREFIX:-$HOME/.local/opt/umbriel-glass}
config=${XDG_CONFIG_HOME:-$HOME/.config}/umbriel/glass.toml
fork=$prefix/umbriel

if ! "$fork" --version >/dev/null 2>&1; then
  echo "umbriel-glass: the fork does not start (rebuild it?); using the packaged Umbriel" >&2
elif ! "$fork" config validate -c "$config" >&2; then
  echo "umbriel-glass: $config is not valid; using the packaged Umbriel" >&2
else
  exec "$fork" -c "$config" "$@"
fi
exec /usr/bin/umbriel "$@"
