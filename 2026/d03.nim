# Advent of Code 2026 - Day 3

import std/[strutils,sequtils]
import ../utils/common

type Data = seq[string]


proc parseData: Data =
  readInput().strip.splitLines


func countAlignedSquares(data: Data): int =
  for i, row in data:
    for j, c in row:
      if c != '#': continue
      for size in 1 .. min(data.len-i-1, row.len-j-1):
        if row[j+size] == '#' and data[i+size][j] == '#' and data[i+size][j+size] == '#':
          result.inc


func countRotatedSquares(data: Data): int =
  for i, row in data:
    for j, c in row:
      if c != '#': continue
      for dj in 1 .. min(data.len-i-1, row.len-j-1):
        for di in 0 .. min(data.len-i-1, j):
          if j-di<0 or i+di+dj>=data.len: continue
          if data[i+di][j+dj] == '#' and data[i+dj][j-di] == '#' and data[i+di+dj][j+dj-di] == '#':
            result.inc


let data = parseData()

benchmark:
  echo data.countAlignedSquares
  echo data.countRotatedSquares
