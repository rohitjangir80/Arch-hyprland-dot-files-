#!/usr/bin/env bash

if qs -n -c bar >/dev/null 2>&1; then
    qs kill -c bar
else
    qs -n -d -c bar
fi
