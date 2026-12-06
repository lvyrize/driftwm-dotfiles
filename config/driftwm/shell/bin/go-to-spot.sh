#!/usr/bin/env bash
# Go to spot N at zoom 1 (sharp text), instead of keeping whatever zoom you were at.
driftwm msg zoom 1 >/dev/null
driftwm msg action go-to-bookmark "$1" >/dev/null
