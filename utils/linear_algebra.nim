import std/[sequtils,rationals]

# Gaussian elimination, n variables; integer inputs, rational outputs
proc solveLinear*(matrix: seq[seq[int]], n: int): seq[Rational[int]] =
  var a = matrix.mapIt(it.mapIt(it // 1))
  let m = a.len
  var pivots: seq[int]
  var r = 0

  # forward elimination
  for c in 0 ..< n:
    if r == m:
      break
    var p = r
    while p < m and a[p][c].num == 0:
      p.inc

    if p == m:
      continue # free variable

    swap(a[r], a[p])

    for i in r + 1 ..< m:
      if a[i][c].num == 0:
        continue
      let factor = a[i][c] / a[r][c]
      for j in c..n:
        a[i][j] -= factor * a[r][j]

    pivots.add(c)
    r.inc

  # back substitution (free variables = 0)
  result = newSeqWith(n, 0 // 1)

  for i in countdown(pivots.high, 0):
    let c = pivots[i]
    var v = a[i][n]

    for j in c + 1 ..< n:
      v -= a[i][j] * result[j]

    result[c] = v / a[i][c]
