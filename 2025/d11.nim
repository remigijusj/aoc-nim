# Advent of Code 2025 - Day 11

import std/[strutils,tables,deques,algorithm]
import ../utils/common

type
  Data = Table[string, seq[string]]


proc parseData: Data =
  for line in readInput().strip.splitLines:
    let key = line[0..2]
    assert line[3] == ':'
    let values = line[5..^1].split(' ')
    result[key] = values


func countPathsDFS(data: Data, this, stop: string): int =
  if this == stop:
    return 1
  for next in data.getOrDefault(this):
    result += data.countPathsDFS(next, stop)


proc topoSort(data: Data): seq[string] =
  var indeg: CountTable[string]
  for key, values in data:
    for val in values:
      indeg.inc(val)

  var queue: Deque[string]
  for key in data.keys:
    if not indeg.hasKey(key):
      queue.addLast(key)

  while queue.len > 0:
    let this = queue.popFirst
    result.add(this)

    for next in data.getOrDefault(this):
      indeg.inc(next, -1)
      if indeg[next] == 0:
        queue.addLast(next)


func countPathsDP(data: Data, order: seq[string], start, stop: string): int =
  var count: CountTable[string]
  count[start] = 1

  for this in order:
    for next in data.getOrDefault(this):
      count.inc(next, count[this])

  result = count[stop]


func countPathsVia(data: Data, this, stop: string, via: seq[string]): int =
  let order = data.topoSort
  assert via.len > 0
  var via = via
  while true:
    var count = data.countPathsDP(order, this, via[0])
    for i in 0..(via.len-2):
      count *= data.countPathsDP(order, via[i], via[i+1])
    count *= data.countPathsDP(order, via[^1], stop)
    result += count
    if not via.nextPermutation():
      return


let data = parseData()

benchmark:
  echo data.countPathsDFS("you", "out")
  echo data.countPathsVia("svr", "out", via = @["fft", "dac"])
