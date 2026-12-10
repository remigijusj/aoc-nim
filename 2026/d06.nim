# Advent of Code 2026 - Day 6

import std/[strutils,sequtils,pegs,tables,deques]
import ../utils/common

type
  Data = Table[int, seq[int]] # graph

  XY = tuple[x, y: int]

  Map = Table[int, XY] # coords

  Transform = object
    swap: bool
    sx, sy: int
    dx, dy: int


const controlPts: Map = {1: (47,30), 2: (29,59), 3: (56,35)}.toTable

func `$`(p: XY): string = $p.x & "," & $p.y


proc parseData: Data =
  for line in readInput().strip.splitLines:
    if line =~ peg"{\d+} '-' {\d+ (',' \d+)*} $":
      let this = matches[0].parseInt
      for next in matches[1].split(',').mapIt(it.parseInt):
        result.mgetOrPut(this, @[]).add(next)
        result.mgetOrPut(next, @[]).add(this)
    else:
      assert false


# BFS from multiple points
func distances(data: Data, seeds: seq[int]): CountTable[int] =
  var todo = seeds.toDeque
  result = seeds.toCountTable # seeds at distance 1

  while todo.len > 0:
    let this = todo.popFirst
    for next in data[this]:
      if next notin result:
        result[next] = result[this] + 1
        todo.addLast(next)


func findCorners(data: Data): seq[int] =
  for node, neighbors in data:
    if neighbors.len == 2:
      result.add(node)


# grid coords, using distances from two adjacent corners
func buildMap(data: Data): Map =
  let corners = data.findCorners
  let one = data.distances @[corners[0]]
  let a = corners[1..3].findIt(it != one.largest.key) + 1 # adjacent corner
  let two = data.distances @[corners[a]]
  let size = two[corners[0]]
  assert one[corners[a]] == size and one.largest.val == size * 2 - 1 # square grid

  for node in data.keys:
    let r = (one[node] + two[node] - (size - 1)) div 2 - 1
    let c = (one[node] - two[node] + (size - 1)) div 2
    result[node] = (r, c)


func apply(t: Transform, p: XY): XY =
  let (x, y) = if t.swap: (p.y, p.x) else: p
  (t.sx * x + t.dx, t.sy * y + t.dy)


func findTransform(pairs: openArray[(XY, XY)]): Transform =
  let (a, b) = pairs[0]
  for swap in [false, true]:
    for sx in [-1, 1]:
      for sy in [-1, 1]:
        var t = Transform(swap: swap, sx: sx, sy: sy)
        let p = t.apply(a)
        t.dx = b.x - p.x
        t.dy = b.y - p.y
        if pairs.allIt(t.apply(it[0]) == it[1]):
          return t


func reorientedAt(map: Map, pts: Map, label: int): XY =
  let t = findTransform [(map[1], pts[1]), (map[2], pts[2]), (map[3], pts[3])]
  result = t.apply(map[label])


let data = parseData()

benchmark:
  echo data.distances(data.findCorners).largest.key
  echo data.buildMap.reorientedAt(controlPts, 2026)
