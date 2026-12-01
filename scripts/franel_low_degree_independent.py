#!/usr/bin/env python3
"""Independently check the finite low-degree part of Franel q-log-convexity.

Uses only Python's standard library and exact integer polynomial arithmetic.
For each 1 <= d <= 14, it constructs the coefficients of

  (d!)^3 [q^d](F_(n-1) F_(n+1) - F_n^2),  n = max(9,d) + t,

as a polynomial in t.  Every coefficient is strictly positive.  This is a
finite exact polynomial certificate for ALL n >= max(9,d), not a numerical
test at finitely many values of n.  The d>=15 part is proved separately.
"""

from math import comb


def add(left, right):
    result = [0] * max(len(left), len(right))
    for i, value in enumerate(left):
        result[i] += value
    for i, value in enumerate(right):
        result[i] += value
    return result


def mul(left, right):
    result = [0] * (len(left) + len(right) - 1)
    for i, value in enumerate(left):
        for j, other in enumerate(right):
            result[i+j] += value * other
    return result


def cube(poly):
    return mul(mul(poly, poly), poly)


def falling(base, count):
    """Coefficient vector of (t+base)_(count), in increasing degree."""
    result = [1]
    for j in range(count):
        result = mul(result, [base-j, 1])
    return result


def certificate(d):
    base = max(9, d)
    answer = []
    for k in range(d+1):
        ell = d-k
        positive = cube(mul(falling(base-1, k), falling(base+1, ell)))
        negative = cube(mul(falling(base, k), falling(base, ell)))
        factor = comb(d, k)**3
        answer = add(answer, [factor*(p-m) for p,m in zip(positive, negative)])
    while answer and answer[-1] == 0:
        answer.pop()
    return answer


if __name__ == '__main__':
    print('d  shift  degree  number-of-coefficients  least-coefficient')
    for d in range(1, 15):
        result = certificate(d)
        assert len(result) == 3*d-1
        assert all(value > 0 for value in result)
        print(d, max(9,d), len(result)-1, len(result), min(result))
    print('PASS: all fourteen exact shifted polynomials are coefficient-positive.')
