# Advent of Code 2026 - Day 1

import std/[strutils,sequtils,tables]
import ../utils/common

type Data = seq[int]


proc parseData: Data =
  readInput().strip.splitLines.map(parseInt)


func sortedByFreq(data: Data): seq[int] =
  var freq = data.toCountTable
  freq.sort
  result = toSeq(freq.keys)


let data = parseData()

benchmark:
  let sorted = data.sortedByFreq
  echo sorted[0..2].prod
  echo sorted[^3..^1].prod
