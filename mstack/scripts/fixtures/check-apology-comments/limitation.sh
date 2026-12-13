#!/usr/bin/env bash
# Pins the documented limitation: heredoc bodies are not stripped, so
# the line inside the heredoc below flags today. If stripping learns
# heredocs, this fixture flips and the header note changes with it.
cat <<EOF
# hacky but works
EOF
