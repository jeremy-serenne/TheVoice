#!/bin/bash

# care about ignoring huge directories
go-modules() {
  # https://explainshell.com/explain?cmd=find+.+%5C%28+-name+vendor+-o+-name+%27%5B._%5D.*%27+-o+-name+node_modules+%5C%29+-prune+-o+-name+go.mod+-print+%7C+sed+%27s%3A%2Fgo.mod%24%3A%3A%27
  find . \( -name vendor -o -name '[._].*' -o -name node_modules \) -prune -o -name go.mod -print | sed 's:/go.mod$::'
}

for m in $(go-modules); do (cd $m && go mod tidy); done
