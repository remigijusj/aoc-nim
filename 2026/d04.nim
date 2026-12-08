# Advent of Code 2026 - Day 4

import std/[strutils,sequtils]
import ../utils/common

type Data = seq[string]


proc parseData: Data =
  readInput().strip.splitLines


func minInstructions(code: string): int =
  for size in 1..code.len:
    var ok = true
    for offset in 0..<size:
      var symbol = '?'
      for i in countup(offset, code.len-1, size):
        if symbol == '?':
          symbol = code[i]
        elif code[i] != '?' and code[i] != symbol:
          ok = false
    if ok:
      return size


let data = parseData()

benchmark:
  echo data.map(minInstructions).sum
  echo data.join.minInstructions
