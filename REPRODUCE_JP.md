# Franel形式証明の再現手順

[English reproduction guide](REPRODUCE.md) · [日本語README](README_JP.md) · [日本語論文（全文）](paper/franel_q_log_convexity_ja.md)

この日本語版は、`public-v1` の英語版再現手順を翻訳し、2026年12月1日にGitHubへ追加したものです。[保存版DOI](https://doi.org/10.5281/zenodo.24703522)は、英語論文を含む元の公開版を指します。

以下のコマンドは、`lakefile.toml` のあるディレクトリで実行してください。Lean証明は、版を固定したLean・mathlibの依存関係を除いて自己完結しています。形式証明のビルドにPythonは必要ありません。

## 1. 固定した実行環境

[elan](https://github.com/leanprover/elan)とGitをインストールしてください。本プロジェクトは、[lean-toolchain](lean-toolchain)によってLeanの版を選択します。

| 構成要素 | 固定した識別子 |
|---|---|
| Lean | `leanprover/lean4:v4.36.0` |
| Leanのコミット | `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9` |
| mathlibのコミット | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |
| その他のパッケージ | [lake-manifest.json](lake-manifest.json)に記録した正確なリビジョン |

元の検査はWindows x86_64と、それとは別のLinux x86_64環境で行いました。この公開版を再現する際は、ツールチェーンと依存関係のマニフェストを変更せずに使用してください。

## 2. ビルドと定理の確認

```sh
lean --version
lake --version
lake exe cache get
lake build
lake env lean Franel/Audit.lean
```

キャッシュ取得コマンドは、あらかじめビルドされた依存パッケージの生成物を取得します。Franelのソースはローカルでビルドされます。既定のターゲット`Franel`は`Franel.Audit`をインポートし、この監査モジュールは`Franel.Main`をインポートするため、いずれもビルド対象に含まれます。

本プロジェクトで使用する数学のインポートと、その推移的な依存関係だけを取得する場合は、上記の全体キャッシュ取得コマンドを次の1行に置き換えてください。

```sh
lake exe cache get Mathlib.Algebra.BigOperators.Intervals Mathlib.Algebra.BigOperators.NatAntidiagonal Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Algebra.Order.Ring.Int Mathlib.Algebra.Polynomial.Coeff Mathlib.Algebra.Polynomial.Eval.Coeff Mathlib.Algebra.Polynomial.Eval.Defs Mathlib.Algebra.Polynomial.Reverse Mathlib.Data.Nat.Choose.Basic Mathlib.Data.Rat.Cast.Order Mathlib.Tactic.IntervalCases Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum Mathlib.Tactic.Positivity Mathlib.Tactic.Ring
```

監査では、定理の型と公理への依存を出力します。二つの主定理の型は次のとおりです。

```lean
Franel.franel_q_log_convex (n : ℕ) (hn : 9 ≤ n) (d : ℕ) :
  0 ≤ Franel.c n d

Franel.franel_coeff_pos (n : ℕ) (hn : 9 ≤ n) (d : ℕ)
  (hd : 1 ≤ d) (h₂ : d < 2 * n) :
  0 < Franel.c n d
```

公理への依存として出力されるのは、次の三つだけです。

```text
[propext, Classical.choice, Quot.sound]
```

監査では、境界に関する定理と、厳密な反例`Franel.c_eight_two : Franel.c 8 2 = -84`も確認します。

## 3. エクスポートした証明の再検査

ビルドが成功した後、固定したLean配布物に含まれる`leanexport`と`leanchecker`を使用します。主要な七つの宣言とその依存宣言をエクスポートしてください。

```sh
lake env leanexport Franel.Audit -- Franel.franel_q_log_convex Franel.franel_coeff_pos Franel.c_top Franel.c_zero Franel.c_above Franel.c_symmetric Franel.c_eight_two > franel-theorems.ndjson
lake env leanchecker --from-export franel-theorems.ndjson
```

出力のリダイレクトでUTF-8を保持するシェルを使用してください。POSIXシェルやPowerShell 7などが該当します。

再検査に成功すると、次のメッセージが出力されます。

```text
Lean default kernel accepts the solution
```

WindowsとLinuxでの実行では、99,046,861バイトのエクスポートファイルが生成されました。このファイルは再生成できるため、リポジトリにコミットする成果物としては必要ありません。

この手順では、空の環境から公式Leanカーネルを通して宣言を再検査します。エクスポートした証明に対する別の検査であり、別実装のカーネルで検証したという主張ではありません。手順2の公理出力も確認してください。エクスポートが受理されたという事実だけでは、使用した公理が許容された一覧に収まっていることは確認できません。

### Windowsでのモジュール検査

記録されたWindowsでの実行では、`lake env leanchecker -v Franel`は異常終了しました。その後の全12プロジェクトモジュールの個別検査と、エクスポートした証明の検査は、いずれも成功しました。個別のPowerShell検査は次のように再現できます。

```powershell
$env:LEAN_NUM_THREADS = '1'
foreach ($file in (Get-ChildItem Franel -Filter '*.lean' | Sort-Object Name)) {
    lake env leanchecker -v ("Franel." + $file.BaseName)
    if ($LASTEXITCODE -ne 0) { throw $file.Name }
}
```

付属の記録には、一括実行の異常終了と、その後に成功した検査の両方を残しています。一括検査の失敗を成功として報告してはいません。

## 4. 有限証明書のソースの再生成（任意）

通常のLeanビルドでは、`Franel/Certificates.lean`と`Franel/LowCertificates.lean`に既に記載されている明示的なデータを使用します。データの恒等式と符号条件の両方をLeanで証明しています。

[JSONデータ](certificates/franel_positive_certificate.json)からの転記を再現するには、破棄してよいプロジェクトのコピー内でPython 3.10以降を使用してください。

```sh
python scripts/generate_bulk.py certificates/franel_positive_certificate.json
python scripts/generate_low.py certificates/franel_positive_certificate.json Franel/LowCertificates.lean
lake build
lake env lean Franel/Audit.lean
```

最初のコマンドは、生成スクリプト自身の位置を基準とする`Franel/Certificates.lean`に書き込みます。二つ目のコマンドは、明示的に指定した出力パスに書き込みます。両方の生成スクリプトはPythonの標準ライブラリだけを使用します。生成後の差分を確認してください。WindowsとLinuxでは改行コードが異なる場合があります。

低次数用JSONの配列は降べき順であり、分母を払うための係数を伴います。論文に掲載した、階乗の三乗を掛けた係数ベクトルそのものではありません。Leanの述語`Franel.Low.Valid`は、末尾の二つの零係数を含めて、正確な倍率関係の恒等式を検査します。

## 5. 厳密算術による補助検査（任意）

次のプログラムは、代数的な証明書と整合性検査を再現します。Lean証明に必要なプログラムではなく、その計算結果をLean証明の前提として信頼することもありません。

```sh
python scripts/franel_low_degree_independent.py
python scripts/franel_integer_sweep.py
```

両コマンドはPythonの標準ライブラリだけを使用します。最初のプログラムは整数多項式の演算によって、十四個の低次数多項式の証明書を検査します。二つ目は有限範囲での数値的な整合性検査です。

主となる記号計算の検証プログラムにはSymPyが必要です。

```sh
python -m pip install sympy
python scripts/franel_positive_certificate.py
```

このプログラムは、一般帯の多項式恒等式と低次数の恒等式を厳密に再構成します。`--json`オプションを使用すると、計算した証明書データを指定したパスに出力できます。

## 6. 記録された結果

本リポジトリには、[Windowsでの検査記録](verification/windows/)と[Linuxでの再現記録](verification/linux/)を収録しています。両環境で主定理全体のビルドに成功し、標準的な三つの公理への依存だけが出力されることを確認しました。また、両環境でエクスポートした証明が公式Leanカーネルに受理されました。

低次数の係数計算には`decide +kernel`を使用しています。一般帯の恒等式には厳密な環の正規化を使用しています。証明書モジュール内の局所的な資源上限設定は、計算時間や再帰の予算を増やすものです。数学的な主張を変更したり、カーネルによる検査を無効にしたりするものではありません。

各検証手順の意味については、[Lean 4.36リファレンスマニュアル](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/)を参照してください。
