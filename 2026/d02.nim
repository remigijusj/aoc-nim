# Advent of Code 2026 - Day 2

import std/[strutils,sequtils,tables]
import ../utils/common

const pattern = "roygbv"

type Data = string


proc parseData: Data =
  readInput().strip


func runOriginal(data: Data): int =
  var this = 0
  for c in data:
    let next = pattern.find(c)
    assert next >= 0
    result.inc(next - this)
    if next <= this:
      result.inc(6)
    this = next


proc goFarthest(repo: var CountTable[char], this: int): int =
  for i in 0..<6:
    let next = (this - i + 6) mod 6
    let c = pattern[next]
    if repo[c] > 0:
      repo.inc(c, -1)
      return next
  return -1


func runModified(data: Data): int =
  var repo = data.toCountTable
  var this = 0
  while true:
    let next = repo.goFarthest(this)
    if next < 0: break
    result.inc(next - this)
    if next <= this:
      result.inc(6)
    this = next


let data = parseData()

benchmark:
  echo data.runOriginal
  echo data.runModified
