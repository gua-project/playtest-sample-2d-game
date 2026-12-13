# 小さな冒険者ギルド

[仕様 issue #1](https://github.com/gua-project/playtest-sample-2d-game/issues/1) の非リアルタイム 2D サンプル。Windows x64、Godot **4.7.stable.official.5b4e0cb0f**、正式 **Gua 1.5.4** を使用する。素材は文字・標準 UI による仮素材。音声は未実装。

## 起動・ビルド・配布

Godot 4.7 stable と同版 Windows export templates を用意する。PowerShell で checkout から実行する。

```powershell
./scripts/bootstrap.ps1
./scripts/build.ps1 -Godot C:/path/to/Godot_v4.7-stable_win64.exe
./output/guild.exe
```

`bootstrap.ps1` は正式 release `gua-v1.5.4` の addon ZIP の SHA256 `bb5091fe455e6c8c877dba5876451699881b0d310ae518acbd468c6dcea5ed56` を照合して checkout 内だけに展開する。Git に DLL やビルド成果物は含めない。配布時は `output/guild.exe` と export が配置した DLL を同じ構成で ZIP にまとめる。EXE は PCK 内蔵で、署名はない。CI artifact `guild-windows` にEXE/DLLと検証ログを保存する。

公開テストSDKは `development` 用途・remote ON・権限上限Debugの明示構成です。通常出荷用Shipping/OFFやPlayer固定のAI-player版とは異なります。DLLの同梱やRelease最適化だけでremote有効とは判断しません。`scripts/gua-dependency.json` のasset/DLL hashとsource/build IDを、`verify-gua.ps1` が実DLLのオフラインbuild-infoと照合します。ビルドは `output/gua-build-manifest.json` に用途・identity・EXE/DLL hashを保存します。

## 遊び方

タイトルから開始 → ミナとの会話で情報を聞く → 店で薬草3個・ロープ2個・水晶2個を購入 → 依頼を受注 → インベントリで品を選択 → 依頼一覧で1個ずつ納品 → 報酬を受領。3件完了すると結果画面から再プレイできる。最初の60Gで必要品を揃えられる。受注前の仕入れも可能。

マウス、Tab／方向キーでフォーカス、Enter／Spaceで決定。Esc は画面の中断・復帰、確認画面ではキャンセル。店と依頼の「戻る」は受付に戻る。確認画面へは内容を切り替えるため背面ボタンは存在しない。スクロールで画面下部へ移動できる。

各品最大9個、鞄は3種類。数量は1〜9、売却は購入価格の半額。失敗取引は正常版では数量・残高・在庫を変更しない。部分納品は取り消さない。報酬受領は1回。

「翌日へ」だけが日付を進める。薬草3日、ロープ5日、水晶7日まで。当日の納品・報酬受領は有効。翌日処理は日付加算 → 未完了依頼の期限切れ → 各在庫を2補充（上限20）。期限切れの依頼は復活しないため、ポーズのリセットで再試行する。納品完了済みの報酬は翌日以降も受領できる。乱数は使わず `guild-v1 / deterministic` と記録する。

ポーズから保存・ロード・初期化・設定。ゲームは自動時間進行しない。保存は状態・会話の既読と分岐・部分納品・報酬・不具合ID・履歴・言語を含む JSON、同ディレクトリの一時ファイルから rename。保存先は `%APPDATA%/GuaSampleGuild2D/guild-save.json`。保存エラーは `save_failed`、不正データは `invalid_save`。画面サイズと画面位置は保存しない。再開は受付または結果、選択品と数量は薬草・1へ戻す。設定は日本語／英語と 880×608、1100×760、1320×912。

## Gua と不具合比較

標準 auto adapter が UI と通常ボタンを収集する。独自の公開フィルタや専用クリア操作は追加しない。Observe v1 の root owner に `state`（JSON文字列）と `selection` を標準既定の profile で登録する。公開可否は Gua の観測プロトコルが処理する。既定 bridge は `ws://127.0.0.1:8793`。`GUA_BRIDGE_PORT` で変更可能。別ゲームと固有ポート・保存先を使う。

```powershell
$env:GUA_BRIDGE_PORT='8793'
./output/guild.exe -- --bug=cancel_charge --save-path=C:/absolute/path/save.json
```

`--bug=` は次のIDを個別指定。指定なしが正常版。開始・リセット・再プレイは現在のフラグを引き継ぐ。ロードは保存したフラグを復元し、画面と実行証拠にIDを残す。テスト用の初期条件変更は引数・新規開始／リセットに限定し、通常納品を迂回しない。

| ID | 再現条件 | 正しい期待結果 | 有効時 |
|---|---|---|---|
| `cancel_charge` | 店で1個の購入確認をキャンセル | 所持金・在庫・品数不変 | 所持金のみ購入額減少 |
| `double_reward` | 納品後に同じ依頼の報酬を再度受領 | 二度目は unavailable、残高不変 | 報酬を再加算 |
| `sort_target` | 2種類以上所持し品を選択、並べ替え、納品 | 品目IDを保持 | 次の品目へ選択がずれ、誤納品または品違い拒否 |

## テストと判定範囲

[テストの責務・実行方法](docs/testing.md) と [テスト契約](docs/test-matrix.md) を参照してください。固定UI回帰は正式NuGet `Gua.Testing.Godot` / `Gua.Testing` **1.5.4** を使い、GDScriptの **source scene** を起動します。CIは公式 `gua-project/gua-tester/godot@v3.1` を使い、addonのtagも `gua-v1.5.4` に固定しています。

```powershell
$env:GODOT_EXECUTABLE='C:/path/to/Godot_v4.7-stable_win64.exe'
$env:DOTNET_GENERATE_ASPNET_CERTIFICATE='false'
dotnet restore tests/Guild.Regression/Guild.Regression.csproj
dotnet test tests/Guild.Regression/Guild.Regression.csproj --filter TestCategory=SourceRegression
./scripts/smoke-exe.ps1
```

最後のsmokeは既にビルドされたEXEの **公式version・タイトルUI・通常の開始操作だけ** を確認し、接続先の所有PIDと起動PIDを照合してから1プロセスを終了します。source回帰と配布smokeの結果は分けて扱います。

配布EXEのlaunch/attach、探索、Scenario、予算、cleanup、Trace/Recording/Replayの統合は **Gua Playtest** 側の責務です。サンプルに第二のE2E実行基盤は設けません。接続条件・期待値・未実行範囲は[Playtest引継ぎ](docs/playtest-handoff.md)を参照してください。[引継ぎJSON](docs/playtest-handoff.json)は未実行のメタデータであり、実行可能Scenario形式や成功結果ではありません。

[検証記録の索引](docs/evidence/README.md) から、対象SHA・日時・ログと意図的な履歴文書を参照できます。最新の実行結果はPR/CIとTRXで確認してください。モデル/source/smokeの成功は GUI の視覚・入力検証やPlaytest E2Eの完了を意味しません。通常入力・実画面JA/EN/resizeは未検証です。複数接続timeoutの根本原因も未確定で、詳細と現在の実行方式はテスト責務文書に記載しています。音、他ハードウェア、オンライン同期、QA全般の網羅は対象外です。


## Gua Playtest で「薬草依頼の報酬」を実行する

> Gua Playtest の記録・再生機能はまだ実装途中です。以下の固定シナリオは実行できますが、ゲーム本編を通して記録したプレイを次のビルドで再生し、回帰テストできるところまでは設定できていません。

日本語・1日目・60Gで開始する。薬草を3個購入し、ミナと話して受注・納品・報酬受領まで進む。依頼が `3/3 | done`、残高68G、鞄が空なら合格だ。

Windows の Gua Playtest Runner にプロファイル `guild-herb` を登録する。Runner がジョブで指定されたプロファイルを選び、ゲームを起動する。

1. [Scenario](playtest/scenario.json) を Runner 管理下の設定ディレクトリに配置する。配布物の `gua-build-manifest.json` と照合し、`guild.exe` と同梱の Gua DLL の SHA256 を確認する。
2. 専用の作業ディレクトリと、その中に `appdata`、`save`、`runs` を用意する。[Environment テンプレート](playtest/environment.template.json) を作業ディレクトリに `environment.json` として保存し、`buildId` を `sha256-<EXEの小文字SHA256>` に設定する。
3. [Runner プロファイルのひな形](playtest/profiles.template.json) の `<CONFIG>`、`<GAME>`、`<RUN>` をそれぞれ設定・配布物・作業ディレクトリの絶対パスに、`<SHA256>` を同じEXEの小文字SHA256に置換する。このプロファイルを Runner 側の `profiles.json` に追加し、`headless --connect` の `--profiles` で指定する。反映には Runner の再起動が必要だ。

Runner はジョブを受け取ると登録済みの引数をそのまま使う。別の実行に保存データを持ち越したくない場合は、新しい作業ディレクトリを割り当てる。RunResult と Trace はその中の `runs/` に保存される。[Gua Playtest の Runner 設定](https://github.com/gua-project/gua-playtest/blob/main/docs/cli.md)

## Gua QA による Visual 回帰テスト

Windows の描画可能なデスクトップで、上記の手順でビルドした `output/guild.exe` を使います。PowerShell 7、.NET 10 SDK、[複数チェックポイントに対応した Gua QA CLI](https://github.com/gua-project/gua-qa/blob/d7fccb30233cd541102ed1053232bd6fcaa5be00/docs/cli.md) が必要です。通常のヘッドレス CI とは別に実行します。

```powershell
pwsh -File ./visual/run.ps1
# PATH にない場合は -Qa C:/path/to/Gua.QA.Cli.exe を追加
```

タイトル（title）→ 開始して道具屋を開く（shop）→ 薬草1個の購入確認（purchase）を1100×760で比較します。

[基準画像](visual/baselines) の SHA256 を照合し、専用のローカルキャッシュに登録します。実行ごとにセーブ領域を分け、Windows GL で全画素を比較します。実行中はゲーム画面にマウスを置いたり操作したりしないでください。フォントや GPU の違いでも差が出る場合があります。

結果は `output/visual-qa/state/runs/<runId>/envelope.json` の `visualCheckpoints` と同じ実行の `visual/` に残ります。画像差分は後続の比較を続け、全体を失敗とします。意図した変更の場合のみ実画像と差分を確認し、対象 PNG と `visual/baselines/sha256.json` を一緒に更新してください。実行結果やローカル設定は Git に含めず、Cloud には送信しません。
