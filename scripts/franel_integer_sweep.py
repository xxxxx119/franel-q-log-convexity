#!/usr/bin/env python3
"""Supplementary integer checks; the all-n proof is in the other certificates."""
from math import comb


def convolution(left, right):
    out = [0] * (len(left) + len(right) - 1)
    for i, x in enumerate(left):
        for j, y in enumerate(right):
            out[i + j] += x * y
    return out


def main():
    rows = [[comb(n, k)**3 for k in range(n + 1)] for n in range(152)]
    total = 0
    for n in range(9, 151):
        cross = convolution(rows[n - 1], rows[n + 1])
        square = convolution(rows[n], rows[n])
        diff = [a - b for a, b in zip(cross, square)]
        assert diff[0] == diff[-1] == 0
        assert diff == diff[::-1]
        assert all(c > 0 for c in diff[1:-1])
        assert diff[1] == 6*n
        assert diff[2] == 3*n*(n-1)*(n*n-9*n+6)//4
        assert diff[3] == n*(n-1)**3*(2*n**3+n*n+20*n-24)//6
        total += len(diff) - 2
    cross8 = convolution(rows[7], rows[9])
    square8 = convolution(rows[8], rows[8])
    assert cross8[2] - square8[2] == -84
    assert total == 22436
    print('PASS: n=9,...,150; 22,436 internal coefficients strictly positive.')
    print('Zero endpoints, reciprocity, and the first three formulas agree exactly.')
    print('The n=8, d=2 obstruction is exactly -84.')
    print('These are supplementary checks; they do not replace the all-n proof.')


if __name__ == '__main__':
    main()
