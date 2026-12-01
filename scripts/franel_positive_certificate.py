#!/usr/bin/env python3
"""Exact certificate for q-log-convexity of cubic Franel polynomials.

F_n(q)=sum_k binom(n,k)^3 q^k. The certificate proves every internal
coefficient of F_{n-1}F_{n+1}-F_n^2 is positive for n>=9.
Reciprocity reduces to 1<=d<=n. Fixed d=1,...,14 are certified by
positive coefficients after n=max(9,d)+t. For d>=15 a cubic finite
telescoper gives a pointwise nonnegative kernel Q4*x^4+Q6*x^6+Q8*x^8.
No floating-point arithmetic or finite-n extrapolation is used.

Requires Python 3 and SymPy. Optional --json PATH exports every
coefficient of the finite algebraic certificates for independent use.
"""
from fractions import Fraction
from math import comb
import argparse
import json
import sympy as S

n,d,x,k,t,a,b = S.symbols('n d x k t a b')
half = S.Rational(1,2)
r=d/2
u=n+1-r

# The symmetric kernel, with weights z_k=C(n+1,k)^3*C(n+1,d-k)^3.
C=n**3*(n+1)**6
P=(n+1)**3*((u-x)**3*(u-x-1)**3
            +(u+x)**3*(u+x-1)**3)/2-n**3*(u*u-x*x)**3
flux_A=(u-x)**3*(r-x)**3
flux_B=(r+x)**3*(u+x)**3
T1=flux_A*(x+half)-flux_B*(x-half)
T3=flux_A*(x+half)**3-flux_B*(x-half)**3

L=2*(n+1)*(d-2)-d*d
G=(3*d**3*n+2*d**3-8*d**2*n**2-7*d**2*n
   -2*d*n**3-6*d*n**2-4*d*n+12*n**4+24*n**3+12*n**2)
F=(3*d**2*n**2+3*d**2*n+d**2-12*d*n**3
   -18*d*n**2-6*d*n+12*n**4+24*n**3+12*n**2)
beta=-8*(n+1)*G/(d**3*L)
alpha=F/d**2-beta/4
Q=S.Poly(S.cancel(P+alpha*T1+beta*T3),x)
assert {monomial[0] for monomial,coefficient in Q.terms()} == {4,6,8}
q={i:S.factor(Q.nth(i)) for i in (4,6,8)}
assert S.cancel(P+alpha*T1+beta*T3-sum(q[i]*x**i for i in q))==0

# On d=15+a, n=d+b, a,b>=0 the common denominator and all numerators
# are positive-coefficient polynomials. This is an all-parameter proof.
positive_den=2*d**3*L
bulk={}
for name,expr in [('denominator',positive_den)]+[
        ('Q'+str(i),S.cancel(positive_den*q[i])) for i in (4,6,8)]:
    assert S.denom(S.cancel(expr))==1
    shifted=S.Poly(S.expand(expr.subs({d:a+15,n:a+b+15},simultaneous=True)),a,b)
    assert all(c>0 for c in shifted.coeffs()),name
    bulk[name]=[[int(i),int(j),str(c)] for (i,j),c in shifted.terms()]
print('Bulk d>=15: exact kernel identity and four positive polynomial certificates PASS.')

# Short human-readable sign proof, using b=n-d. Coefficient j is a
# positive prefactor times the polynomial with the listed descending
# coefficients. Dropping positive lower terms, and replacing d^{-i}
# by 15^{-i} (respectively 2^{-i}) in the negative terms gives the
# exact positive leading-term margin checked below.
atable={
 6:(48,[2,-7,2]),
 5:(8,[48,-183,-74,48]),
 4:(4,[156,-705,-830,100,144]),
 3:(2,[264,-1479,-3008,-676,696,192]),
 2:(2,[123,-861,-2548,-1458,492,448,48]),
 1:(d,[60,-519,-2041,-1930,24,640,160]),
 0:(d**2*(d+1),[6,-69,-242,-176,64,64]),
}
btable={
 7:(48,[1]),
 6:(8,[59,3]),
 5:(4,[415,168,-78]),
 4:(2,[1441,1291,-380,-300]),
 3:(2,[1373,2023,-125,-904,-204]),
 2:(2,[730,1545,318,-943,-504,-48]),
 1:(d,[406,1141,575,-790,-778,-160]),
 0:(d**2*(d+1),[46,117,18,-126,-64]),
}
gtable={4:12,3:2*(23*d+12),2:2*(29*d*d+33*d+6),
        1:d*(29*d*d+53*d+20),0:d*d*(d+1)*(5*d+8)}

def compact(table):
    return sum(factor*S.Poly.from_list(coefficients,d).as_expr()*b**j
               for j,(factor,coefficients) in table.items())

Ap=compact(atable)
Bp=compact(btable)
Gp=sum(value*b**j for j,value in gtable.items())
assert S.cancel(positive_den*q[4]-(n+1)*(2*n+2-d)*Ap.subs(b,n-d))==0
assert S.cancel(positive_den*q[6]-8*(n+1)*Bp.subs(b,n-d))==0
assert S.cancel(positive_den*q[8]-48*(n+1)*(2*n+1)*Gp.subs(b,n-d))==0
for table,cutoff in [(atable,15),(btable,2)]:
    for j,(factor,coefficients) in table.items():
        margin=coefficients[0]+sum(S.Rational(value,cutoff**i)
                for i,value in enumerate(coefficients[1:],1) if value<0)
        assert margin>0,(cutoff,j)
print('Compact coefficient table and elementary leading-term positivity margins PASS.')

# The Pearson balance relation is z_k*A_k=z_{k+1}*B_{k+1}.
Ak=(n+1-k)**3*(d-k)**3
Bk=k**3*(n+1-d+k)**3
ratio=((n+1-k)*(d-k)/((k+1)*(n+2-d+k)))**3
assert S.cancel(Ak-ratio*Bk.subs(k,k+1))==0
assert Ak.subs(k,d)==0 and Bk.subs(k,0)==0
print('Full finite interval: Pearson balance and both zero boundary fluxes PASS.')

# Direct definition of the fourteen coefficient polynomials.
binoms={}
for shift in (-1,0,1):
    row=[S.Integer(1)]
    for kk in range(1,15):
        row.append(S.expand(row[-1]*(n+shift-kk+1)/kk))
    binoms[shift]=row
low={}
for dd in range(1,15):
    polynomial=S.expand(sum(binoms[-1][kk]**3*binoms[1][dd-kk]**3
                           -binoms[0][kk]**3*binoms[0][dd-kk]**3
                           for kk in range(dd+1)))
    base=max(9,dd)
    shifted=S.Poly(S.expand(polynomial.subs(n,t+base)),t)
    assert shifted.degree()==3*dd-2
    assert all(c>0 for c in shifted.all_coeffs()),dd
    denominator,integer_poly=shifted.clear_denoms(convert=True)
    low[str(dd)]={'shift':base,'denominator':str(denominator),
                 'coefficients_descending':[str(c) for c in integer_poly.all_coeffs()]}
print('Fixed d=1,...,14: all shifted exact coefficient polynomials are strictly positive.')

# These checks audit the binomial convolution identity independently.
def original(nn,dd):
    cross=sum(comb(nn-1,kk)**3*comb(nn+1,dd-kk)**3
              for kk in range(max(0,dd-nn-1),min(dd,nn-1)+1))
    square=sum(comb(nn,kk)**3*comb(nn,dd-kk)**3
               for kk in range(max(0,dd-nn),min(dd,nn)+1))
    return cross-square

def as_fraction(v):
    p,q=S.fraction(v)
    return Fraction(int(p),int(q))

for nn,dd in [(15,15),(16,15),(20,16),(30,20),(50,50)]:
    qq={i:as_fraction(v.subs({n:nn,d:dd}))for i,v in q.items()}
    weight_sum=Fraction(0)
    for kk in range(dd+1):
        xx=Fraction(2*kk-dd,2)
        zz=comb(nn+1,kk)**3*comb(nn+1,dd-kk)**3
        weight_sum+=zz*sum(qq[i]*xx**i for i in qq)
    weight_sum/=nn**3*(nn+1)**6
    assert weight_sum==original(nn,dd)>0
print('Independent integer convolution versus exact positive kernel: five checks PASS.')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--json')
    args=parser.parse_args()
    if args.json:
        with open(args.json,'w',encoding='utf-8') as file:
            json.dump({'bulk_shift':{'d':'15+a','n':'15+a+b'},
                       'bulk':bulk,'low':low},file,indent=2)
        print('Finite certificate coefficients exported.')
    print('PASS: finite exact certificates cover every n>=9 and 1<=d<=n.')
