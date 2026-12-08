# Advent of Code 2026 - Day 5

import std/[strutils,sequtils,intsets,deques]
import ../utils/common

type
  Button = object
    case
    of Digit: digit: int
    of Mul, Div: val: int
    of Repl: a, b: char
    of Oct, Bksp: discard

  Data = seq[Button]


func parseButton(s: string): Button =
  assert s[0] == '[' and s[^1] == ']'
  if s.len == 3:
    return Digit(digit: parseInt(s[1..1]))
  elif s[1] == '*':
    return Mul(val: parseInt(s[2..2]))
  elif s[1] == '/':
    return Div(val: parseInt(s[2..2]))
  elif s[2..3] == "->":
    return Repl(a: s[1], b: s[4])
  elif s == "[oct]":
    return Oct()
  elif s == "[bksp]":
    return Bksp()
  else:
    assert false


proc parseData: Data =
  readInput().strip.splitWhitespace.map(parseButton)


func press(number: int, button: Button): int =
  case button
  of Digit(digit):
    return number * 10 + digit
  of Mul(val):
    return number * val
  of Div(val):
    return number div val
  of Repl(a, b):
    return ($number).replace(a, b).parseInt
  of Oct:
    # max 3-digits for 64-bit is 22
    return number.toOct(22).parseInt
  of Bksp:
    return number div 10


iterator simLimited(data: Data, number, limit: int): int {.closure.} =
  yield number
  if limit > 0:
    for button in data:
      for num in simLimited(data, press(number, button), limit-1):
        yield num


func simBounded(data: Data, number, bound: int): IntSet =
  var todo = [number].toDeque
  result.incl(number)

  while todo.len > 0:
    let this = todo.popFirst
    for button in data:
      let next = press(this, button)

      if next < bound and next notin result:
        result.incl(next)
        todo.addLast(next)


let data = parseData()

benchmark:
  echo toSeq(simLimited(data, 0, 3)).deduplicate.sum
  echo toSeq(simBounded(data, 0, 10000)).sum
