# 三乗Franel多項式の係数正値性

**xxxxx119 · public-v1 · 2026年12月1日**

**保存版 DOI:** [10.5281/zenodo.24703522](https://doi.org/10.5281/zenodo.24703522)

**[日本語論文（全文）](paper/franel_q_log_convexity_ja.md)** · **[日本語の再現手順](REPRODUCE_JP.md)** · [English README](README.md)

[英語論文PDF](paper/franel_q_log_convexity.pdf) · [英語論文HTML](paper/franel_q_log_convexity.html) · [LaTeX原稿](paper/franel_q_log_convexity.tex)

論文全文と再現手順の日本語訳は、`public-v1`公開後の2026年12月1日にGitHubへ追加しました。上記の保存版DOIは英語論文を含む元の公開版を指し、今回追加した翻訳は本リポジトリで読めます。

本プロジェクトは、Zhi-Wei Sunの論文 *A family of polynomials and related congruences and series*、[arXiv:2505.02767v4](https://arxiv.org/html/2505.02767v4) の **Conjecture 1.1(i)の最初の主張**である、添字8から始まる三乗Franel多項式列の係数ごとの $q$-対数凸性を証明するものです。隣接差の多項式の内部係数がすべて厳密に正であることと、開始条件の鋭さも証明しています。

完全なLean証明を、以下に記載した固定版を用いてWindowsとLinuxの両環境でビルド・検査しました。この公開版には、数学的な証明、Leanソース、有限証明書データ、再現手順を収録しています。学術誌での査読済みという意味ではなく、形式検証のみから文献上の優先権を確定するものでもありません。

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

が成立します。特に、すべての係数が非負です。また、

$$
[q^2]D_8(q)=-84
$$

なので、一様な開始条件 $n\ge9$ は鋭い条件です。原予想の列は添字8から始まるため、隣接する三項の対数凸性不等式では、中心の添字が9以上になります。本結果は、Conjecture 1.1(i)にあるこの最初のFranel多項式に関する主張を対象としています。

[Franel/Main.lean](Franel/Main.lean)にあるLeanの主定理は次のとおりです。

```lean
Franel.franel_q_log_convex (n : ℕ) (hn : 9 ≤ n) (d : ℕ) :
  0 ≤ Franel.c n d

Franel.franel_coeff_pos (n : ℕ) (hn : 9 ≤ n) (d : ℕ)
  (hd : 1 ≤ d) (h₂ : d < 2 * n) :
  0 < Franel.c n d
```

ここで`Franel.c n d`は`(Franel.D n).coeff d : ℤ`です。[Franel/Definitions.lean](Franel/Definitions.lean)では、`Nat.choose n k`から直接、元の整数係数多項式を定義しています。これらの定理には、証明書が正しいという仮定や、未証明の補助予想を仮定する条件はありません。

## 全範囲を覆う証明

| 範囲・段階 | 証明方法 | Leanソース |
|---|---|---|
| $1\le d\le14$、$d\le n$ | $n=\max(9,d)+t$ の任意の変数 $t$ を残し、正の係数を持つ十四個の変数移動後の多項式恒等式を使う | [LowArithmetic](Franel/LowArithmetic.lean)、[LowBridge](Franel/LowBridge.lean)、[LowCertificates](Franel/LowCertificates.lean)、[LowDegrees](Franel/LowDegrees.lean) |
| $15\le d\le n$ | 対称な二項係数核、二つの有限和の相殺恒等式、正の係数を持つ偶数べきへの分解を使う | [KernelDefs](Franel/KernelDefs.lean)、[Kernel](Franel/Kernel.lean)、[Certificates](Franel/Certificates.lean)、[Bulk](Franel/Bulk.lean) |
| $n<d<2n$ | 次数 $2n$ にそろえた係数の対称性を使う | [Symmetry](Franel/Symmetry.lean) |
| 端点・高次数・開始条件の鋭さ | 内部範囲外の係数が零であることと、$(n,d)=(8,2)$ での厳密な計算を使う | [Symmetry](Franel/Symmetry.lean) |
| 主定理全体 | すべての範囲を組み合わせる | [Main](Franel/Main.lean)、[Audit](Franel/Audit.lean) |

証明書の恒等式そのものをLean内で証明しています。PythonとJSONはデータの再現に使用しますが、LeanのビルドはPythonの結果を前提として信頼したり、JSONを公理として読み込んだりしません。低次数の議論は、有限個の数値例だけでなく、すべての適用可能な $n$ を覆います。

## 形式証明を再現する

[elan](https://github.com/leanprover/elan)とGitを用意し、`lakefile.toml`のあるディレクトリで実行します。

```sh
lean --version
lake --version
lake exe cache get
lake build
lake env lean Franel/Audit.lean
```

ツールチェーンとすべての依存コミットは、[lean-toolchain](lean-toolchain)と[lake-manifest.json](lake-manifest.json)で固定しています。上記の全体キャッシュ取得コマンドは、対応するmathlibキャッシュをダウンロードします。[日本語の再現手順](REPRODUCE_JP.md)には、必要なインポートに絞った小規模なキャッシュ取得コマンドも掲載しています。

| 構成要素 | 固定版 |
|---|---|
| Lean | 4.36.0、コミット `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9` |
| mathlib | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |

既定のビルド対象は`Franel.Audit`をインポートし、この監査モジュールが主定理をインポートします。監査では、係数の略記を使わずに、元の多項式の式にも定理を適用しています。

両主定理の公理への依存は、次のとおりです。

```text
[propext, Classical.choice, Quot.sound]
```

これらはLeanの標準的な基盤公理です。完成した定理は、`sorryAx`、独自の数学的公理、ネイティブ評価を認める追加公理には依存しません。

## 検証記録

[verification/windows/](verification/windows/)にはWindowsでの検証記録を、[verification/linux/](verification/linux/)には別のLinux環境での再現記録を収録しています。

両環境で、主定理とその依存宣言をエクスポートし、空の環境から公式Leanカーネルで再検査して受理されました。これはLeanカーネルによる新しい環境での再検査であり、別実装の証明カーネルを使ったという主張ではありません。

Windowsの検査器は、モジュール接頭辞を一括指定した実行で異常終了しました。その後の全12プロジェクトモジュールの個別検査とエクスポート再検査は成功しています。Linuxでのソースビルド、公理監査、エクスポート再検査も成功しました。記録では、これらの結果を区別して残しています。

## ファイル構成と研究の来歴

- [paper/](paper/)：人が読める数学的証明と編集可能な原稿。[日本語論文の全文](paper/franel_q_log_convexity_ja.md)も掲載しています。
- [Franel/](Franel/)：完全なLean形式証明。
- [certificates/](certificates/)：厳密な多項式証明書データ。
- [scripts/](scripts/)：データ生成スクリプトと厳密算術による補助検査。
- [PRIOR_ART.md](PRIOR_ART.md)：実施日を明記した文献・公開リポジトリの調査記録。
- [provenance/](provenance/)：ソースの同一性とログの正規化に関する記録。
- [CITATION.cff](CITATION.cff)：引用情報。
- [AI_DISCLOSURE.md](AI_DISCLOSURE.md)：AIを利用した研究と形式化の進め方。
- [RIGHTS.md](RIGHTS.md)：公開物の権利表示。

本プロジェクトでは、証明の正しさ、再現可能性、文献上の新規性、査読を区別して扱います。定理は形式検証済みであり、優先権は先行文献との比較によって判断する必要があります。

## 参考文献

Zhi-Wei Sun, *A family of polynomials and related congruences and series*, arXiv:2505.02767v4、2026年2月10日、Conjecture 1.1(i)の最初の主張。[原論文](https://arxiv.org/abs/2505.02767v4)。
