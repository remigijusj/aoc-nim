# Advent of Code 2026 - Day 8

import std/[strutils,sequtils,bitops]
import ../utils/common

type Data = tuple
  seed: string
  start, length: int


proc parseData: Data =
  let pairs = readInput().strip.splitLines.mapIt(it.split(": "))
  result.seed = pairs[0][1]
  result.start = pairs[1][1].parseInt
  result.length = pairs[2][1].parseInt


# Exact integer square root
func isqrt(n: int): int =
  if n <= 1:
    return n
  let bits = sizeof(int) * 8
  let shift = (bits - countLeadingZeroBits(n) + 1) shr 1
  var r = 1 shl shift
  while true:
    let next = (r + n div r) shr 1
    if next >= r:
      return r
    r = next


# Smallest m such that m*(m+1)/2 == n+d, where d >= 0
func triangularRoot(n: int): tuple[m, d: int] =
  let root = isqrt(1 + 8 * (n-1))
  let m = (root-1) div 2 + 1
  result = (m, m*(m+1) div 2 - n)


# The letter at position n (1-based) is the same as at f(n) where
#   f(s + m(m+1)/2 - d) = m + d -- where s is seed length
#   m(m+1)/2 is the next triangular number bigger than n - s
func findPassword(data: Data, offset = 0): string =
  for i in 0..<data.length:
    var n = data.start + offset + i # 1-based
    while n > data.seed.len:
      let (tr, d) = triangularRoot(n - data.seed.len)
      n = tr + d
    result &= data.seed[n-1]


let data = parseData()

benchmark:
  echo data.findPassword
  echo data.findPassword(100000000000000)
