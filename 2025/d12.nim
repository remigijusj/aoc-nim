# Advent of Code 2025 - Day 12

import std/[strutils,sequtils,algorithm]
import ../utils/common
import bitty

type
  XY = tuple[x, y: int]

  Tile = seq[XY]

  Shape = tuple
    grid: seq[string]
    orientations: seq[Tile]

  Region = tuple
    size: XY
    shapes: seq[int]

  Data = tuple
    shapes: seq[Shape]
    regions: seq[Region]


# const gridLocations1 = [(0,0), (1,0), (2,0), (0,1), (1,1), (2,1), (0,2), (1,2), (2,2)]
# const gridLocations2 = [(0,0), (0,1), (0,2), (1,0), (1,1), (1,2), (2,0), (2,1), (2,2)]
# 
# const gridPermutations: array[4, array[9, int]] = [
#   [0, 1, 2, 3, 4, 5, 6, 7, 8],
#   [2, 5, 8, 1, 4, 7, 0, 3, 6],
#   [8, 7, 6, 5, 4, 3, 2, 1, 0], # rev
#   [6, 3, 0, 7, 4, 1, 8, 5, 2], # rev
# ]
# 
# func `<`(a, b: XY): bool = a.x < b.x or (a.x == b.x and a.y < b.y)
# 
# # TODO: sets instead of sorted and deduplicate?
# iterator orientations(grid: string): Tile =
#   let indices = toSeq(0..<9).filterIt(grid[it] == '#')
#   for perm in gridPermutations:
#     yield indices.mapIt(gridLocations1[perm[it]]).sorted
#     yield indices.mapIt(gridLocations2[perm[it]]).sorted


func parseShape(data: string): Shape =
  result.grid = data.split("\n")[1..^1]
  assert result.grid.len == 3
  assert result.grid.allIt(it.len == 3)
#   result.orientations = orientations(result.grid.join).toSeq.deduplicate


func parseRegion(line: string): Region =
  let halves = line.split(": ", 2)
  let first = halves[0].split("x", 2).map(parseInt)
  result.size = (first[0], first[1])
  result.shapes = halves[1].split(" ").map(parseInt)


proc parseData: Data =
  let parts = readInput().strip.split("\n\n")
  result.shapes = parts[0..^2].map(parseShape)
  result.regions = parts[^1].split("\n").map(parseRegion)
  assert result.regions.allIt(it.shapes.len == result.shapes.len)


func fitsSimple(region: Region, shapes: seq[Shape]): bool =
  let total = region.shapes.sum
  let size = region.size
  total <= (size.x div 3) * (size.y div 3)


let data = parseData()

benchmark:
  echo data.regions.countIt(it.fitsSimple(data.shapes))
