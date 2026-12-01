# 三乗Franel多項式の係数正値性

**xxxxx119 · public-v1 · 2026年12月1日**

**保存版 DOI:** [10.5281/zenodo.24703522](https://doi.org/10.5281/zenodo.24703522)

[English](README.md) · [論文PDF](paper/franel_q_log_convexity.pdf) · [論文HTML](paper/franel_q_log_convexity.html) · [LaTeX原稿](paper/franel_q_log_convexity.tex) · [再現手順](REPRODUCE.md)

本プロジェクトは、Zhi-Wei Sunの論文 *A family of polynomials and related congruences and series*、[arXiv:2505.02767v4](https://arxiv.org/html/2505.02767v4) の **Conjecture 1.1(i)の最初の主張**である、三乗Franel多項式列の q-対数凸性を証明するものです。差の多項式の内部係数がすべて厳密に正であることと、開始条件の鋭さも証明しています。

全主定理のLean形式証明を構築し、固定した同じ版を使ってWindowsとLinuxでビルド・公理監査・カーネルによる再検査を実施しました。論文の査読済みという意味ではなく、形式検証のみから文献上の優先権を主張するものでもありません。

## 証明した命題

$$
F_n(q)=\sum_{k=0}^{n}\binom nk^3q^k,\qquad
D_n(q)=F_{n-1}(q)F_{n+1}(q)-F_n(q)^2
$$

とすると、すべての自然数 $n\ge9$ について、

$$
[q^d]D_n(q)>0\quad(1\le d<2n),\qquad
[q^d]D_n(q)=0\quad(d=0\ \text{または}\ d\ge2n)
$$

が成立します。特に、すべての係数が非負です。

また、

$$
[q^2]D_8(q)=-84
$$

なので、一様な開始条件 $n\ge9$ は鋭い条件です。原予想の「添字8から始まる列の q-対数凸性」は、隣接差の中心添字では $n\ge9$ の主張になります。

[定義](Franel/Definitions.lean)は通常の二項係数 `Nat.choose n k` に基づく整数係数多項式です。[主定理](Franel/Main.lean)は、すべての自然数次数 `d` を量化しています。

```lean
Franel.franel_q_log_convex (n : ℕ) (hn : 9 ≤ n) (d : ℕ) :
  0 ≤ Franel.c n d
```

未証明の補題や、証明書が正しいという仮定は残していません。

## 全範囲を覆う証明

| 範囲 | 証明方法 |
|---|---|
| $1\le d\le14$、$d\le n$ | $n=\max(9,d)+t$ と置き、変数 $t$ を残した十四個の多項式恒等式と正係数証明を使う |
| $15\le d\le n$ | 二項係数の重み付き和を、有限和の相殺と分母を払った恒等式により非負項の和に変換する |
| $n<d<2n$ | 次数 $2n$ にそろえた係数の対称性を使う |
| 端点・範囲外 | 係数が零であることを原定義から示す |

JSONの数値の符号だけでなく、そのデータと元の係数和を結ぶ恒等式もLean内で検査しています。低次数の議論は有限個の $n$ の検算ではなく、すべての適用可能な $n$ を覆います。

## 再現する

[elan](https://github.com/leanprover/elan) とGitを用意し、`lakefile.toml` のあるディレクトリで実行します。

```sh
lean --version
lake --version
lake exe cache get
lake build
lake env lean Franel/Audit.lean
```

固定版はLean **4.36.0**、mathlib **`fc4f59e577feb1a4956671bc04ac18aaaf8cd842`**です。依存コミットは [lake-manifest.json](lake-manifest.json) に収録しています。キャッシュを必要なimportに絞る方法、証明のエクスポートと再検査、証明書の再生成は [REPRODUCE.md](REPRODUCE.md) を参照してください。

両主定理の公理依存は、Leanの標準的な基盤公理

```text
[propext, Classical.choice, Quot.sound]
```

だけです。`sorryAx`、独自の数学的公理、ネイティブ評価を認める追加公理には依存しません。

## 確認記録と公開範囲

[Windowsの記録](verification/windows/)と[Linuxでの別環境再現記録](verification/linux/)を収録しています。主要定理と依存証明をエクスポートし、空の環境から公式Leanカーネルで再検査して受理されました。これは別実装の証明カーネルを使ったという主張ではありません。

Windowsではモジュール接頭辞を一括指定した検査が異常終了しました。その後の全12モジュールの個別検査とエクスポート再検査は成功しています。Linuxでのソースビルド、公理監査、エクスポート再検査も成功しました。

AIの利用方法は [AI_DISCLOSURE.md](AI_DISCLOSURE.md)、権利に関する公開方針は [RIGHTS.md](RIGHTS.md) に記載しています。元の証明の成立、再現可能性、文献上の新規性、専門家による査読は区別して扱います。
