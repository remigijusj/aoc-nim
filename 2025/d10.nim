# Advent of Code 2025 - Day 10

import std/[strutils,sequtils,algorithm,tables]
from std/math import `^`
import ../utils/common
import memo

type
  Vec = seq[int] # "fixed len"

  Item = tuple
    lights1: string         # len <= 10
    lights2: int            # low-first
    buttons1: seq[seq[int]] # len < 15
    buttons2: seq[int]
    buttons3: seq[Vec]
    joltage: seq[int]       # sum < 1600

  Data = seq[Item]


func zero(size: int): Vec = repeat(0, size)

func `+`(a, b: Vec): Vec = zip(a, b).mapIt(it[0] + it[1])

# [.#.#] (1) (1,3) (2) (0) {1,2,3,4}
#   lights1: "0101"
#   lights2: 10
#   buttons1: @[@[1], @[1, 3], @[2], @[0]]
#   buttons2: @[2, 10, 4, 1]
#   buttons3: @[@[0, 1, 0, 0], @[0, 1, 0, 1], @[0, 0, 1, 0], @[1, 0, 0, 0]]
#   joltage: @[1, 2, 3, 4]
func parseItem(line: string): Item =
  let parts = line.split(' ')

  result.lights1 = parts[0][1..^2].multiReplace([(".","0"),("#","1")])
  result.lights2 = result.lights1.reversed.join.parseBinInt
  result.buttons1 = parts[1..^2].mapIt(
    it[1..^2].split(',').map(parseInt)
  )
  result.buttons2 = result.buttons1.mapIt(
    it.foldl(a or (1 shl b), 0)
  )
  result.joltage = parts[^1][1..^2].split(',').map(parseInt)
  result.buttons3 = result.buttons2.mapIt(
    it.toBin(result.joltage.len).toSeq.reversed.mapIt(it.ord - '0'.ord)
  )

  assert result.lights1.len == result.joltage.len
  for button in result.buttons1:
    assert button.allIt(it in 0..<result.lights1.len)


proc parseData: Data =
  readInput().strip.splitLines.map(parseItem)


# dynamic programming
proc minSubsetSize(values: seq[int], lights2: int, bits: int): int =
  const INF = int.high
  let maxState = 1 shl bits
  var this = repeat(INF, maxState)
  this[0] = 0

  for val in values:
    let prev = this
    for x in 0..<maxState:
      if prev[x] < INF:
        let nx = x xor val
        if this[nx] > prev[x] + 1:
          this[nx] = prev[x] + 1

  result = this[lights2]


func fewestPressesLights(item: Item): int =
  minSubsetSize(item.buttons2, item.lights2, item.lights1.len)


# 10, 4 -> [0, 1, 0, 1] -- see also buttons3 <<< improve?
iterator binProduct(size: int): Vec =
  for n in 0 ..< 2^size:
    yield n.toBin(size).toSeq.reversed.mapIt(it.ord - '0'.ord)


# 0..<n => k element subsets
# 4, 3 => 012 013 023 123
iterator combinations(m, n: int): seq[int] =
  var result = newSeq[int](n)
  if n == 0:
    yield result
  else:
    var stack = @[0]
    while stack.len > 0:
      var index = stack.high
      var value = stack.pop
      while value < m:
        result[index] = value
        inc value
        inc index
        stack.add value
        if index == n:
          yield result
          break


proc patterns(coeffs: seq[Vec]): Table[Vec, Table[Vec, int]] =
  let num_buttons = coeffs.len
  let num_variables = coeffs[0].len # == joltage.len

  # result = {parity_pattern: {} for parity_pattern in product(range(2), repeat=num_variables)}
  for parity_pattern in binProduct(num_variables):
    result[parity_pattern] = initTable[seq[int], int]()

  for num_pressed_buttons in 0..num_buttons:
    for buttons in combinations(num_buttons, num_pressed_buttons):
      # tuple(map(sum, zip((0,) * num_variables, *(coeffs[i] for i in buttons))))
      let pattern = buttons.mapIt(coeffs[it]).foldl(a + b, zero(num_variables))
      let parity_pattern = pattern.mapIt(it mod 2)
      if pattern notin result[parity_pattern]:
        result[parity_pattern][pattern] = num_pressed_buttons


# See https://commutativewith.one/blog-posts/bifurcation-algorithm
proc fewestPressesJoltage(item: Item): int =
  let pattern_costs = patterns(item.buttons3)
  # debugecho (item.buttons3, item.joltage, pattern_costs); debugecho ()

  # <<< Error: unhandled exception: over- or underflow [OverflowDefect]
  proc helper(goal: seq[int]): int {.memoized.} =
    if goal.allIt(it == 0): return 0
    result = int.high

    let parity_pattern = goal.mapIt(it mod 2)
    for pattern, pattern_cost in pattern_costs[parity_pattern]:
      let pairs = zip(pattern, goal)
      if pairs.allIt(it[0] <= it[1]):
        let new_goal = pairs.mapIt((it[1] - it[0]) div 2)
        let new_cost = pattern_cost + 2 * helper(new_goal) # <<<
        result = min(result, new_cost)

  return helper(item.joltage)


let data = parseData()

benchmark:
  echo data.map(fewestPressesLights).sum
  echo data.map(fewestPressesJoltage).sum
