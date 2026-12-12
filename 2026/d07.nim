# Advent of Code 2026 - Day 7

import std/[strutils,sequtils,strscans,tables,rationals]
import ../utils/[common,linear_algebra]

type
  XY = tuple[x, y: int]

  Instruction = object
    name: string
    case
    of At:
      x, y: int
    of From:
      src: string
      dx, dy: int
    of Between:
      a, b: string

  Data = seq[Instruction]

  Index = Table[string,Instruction]

  Labels = Table[string,int]

  # matrices m * (n+1) where m instructions, n labels
  System = object
    xm: seq[seq[int]]
    ym: seq[seq[int]]
    labels: Labels # len = n


func parseInstruction(line: string): Instruction =
  var a, b, src, name: string
  var x, y: int
  if line.scanf("$w is at $i,$i$.", name, x, y):
    result = At(name: name, x: x, y: y)
  elif line.scanf("$w is $i,$i from $w$.", name, x, y, src):
    result = From(name: name, src: src, dx: x, dy: y)
  elif line.scanf("$w is between $w and $w$.", name, a, b):
    result = Between(name: name, a: a, b: b)


proc parseData: Data =
  readInput().strip.splitLines.map(parseInstruction)


func buildIndex(data: Data): Index = data.mapIt((it.name, it)).toTable

func `$`(p: XY): string = $p.x & "," & $p.y

func `+`(p: XY, d: XY): XY = (p.x + d.x, p.y + d.y)

func `%`(p: XY, q: XY): XY = ((p.x + q.x) div 2, (p.y + q.y) div 2)

func locate(index: Index, target: string): XY =
  case index[target]
  of At(x, y):
    result = (x, y)
  of From(src, dx, dy):
    result = index.locate(src) + (dx, dy)
  of Between(a, b):
    result = index.locate(a) % index.locate(b)


func buildLabels(data: Data): Labels =
  var n: int
  for it in data:
    if it.name notin result:
      result[it.name] = n; n.inc
    case it
    of At(_, _):
      discard
    of From(src, _, _):
      if src notin result:
        result[src] = n; n.inc
    of Between(a, b):
      if a notin result:
        result[a] = n; n.inc
      if b notin result:
        result[b] = n; n.inc


# linear equations as extended matrices for x,y and labels list
func buildSystem(data: Data): System =
  result.labels = data.buildLabels
  let n = result.labels.len
  result.xm = newSeqWith(data.len, newSeq[int](n+1))
  result.ym = newSeqWith(data.len, newSeq[int](n+1))
  for j, it in data:
    let i = result.labels[it.name]
    case it
    of At(x, y):
      result.xm[j][i] = 1; result.ym[j][i] = 1
      result.xm[j][n] = x; result.ym[j][n] = y
    of From(src, dx, dy):
      let s = result.labels[src]
      result.xm[j][i] = 1;  result.ym[j][i] = 1
      result.xm[j][s] = -1; result.ym[j][s] = -1
      result.xm[j][n] = dx; result.ym[j][n] = dy
    of Between(a, b):
      let c = result.labels[a]
      let d = result.labels[b]
      result.xm[j][i] = 2;  result.ym[j][i] = 2
      result.xm[j][c] = -1; result.ym[j][c] = -1
      result.xm[j][d] = -1; result.ym[j][d] = -1
      result.xm[j][n] = 0;  result.ym[j][n] = 0


func solve(s: System): Table[string,XY] =
  let xs = solveLinear(s.xm, s.labels.len)
  let ys = solveLinear(s.ym, s.labels.len)
  for name, i in s.labels:
    result[name] = (xs[i].toInt, ys[i].toInt)


let data = parseData()

benchmark:
  echo data.buildIndex.locate("SHOVEL")
  echo data.buildSystem.solve["X"]
