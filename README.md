# Defilade 日本語化MOD macOS 移植プレビュー v0.1.0

**これは試作プレビューです。1台のApple Silicon Macネイティブ版（Steam Early Access）で、DefiladeSEとmesopie/defilade-ja v1.1.1を用いてMODの読み込み、メニューとWikiの日本語表示を確認しました。全機能・全環境の検証は行っていません。** Windows / CrossOverの導入は対象外です。ゲーム本体・既存のMOD・Steam認証・ネットワーク通信には手を加えません。

元の日本語MOD [mesopie/defilade-ja v1.1.1](https://github.com/mesopie/defilade-ja/tree/v1.1.1) の導入方法がmacOSネイティブ版に対応していなかったため、このプレビューを作成しました。元MODの仕組みを参考にし、GDScriptを移植・変更しています。

## 最初に準備するもの

1. Steam版Defiladeを一度起動して終了。
2. [DefiladeSE（Nexus Mods）](https://www.nexusmods.com/defilade/mods/3?tab=files)で **macOS Universal** 版を選びます。2026-12-25時点の資料ではv1.3.0がEarly Access v0.1.261に対応したと作者が報告しています。自分のゲームビルドに合う版を選んでください。
3. DefiladeSEの配布元のMac向け導入説明に従ってローダーを導入し、F9（MacBookではfn+F9）でメニューが出ることを確認してゲームを終了してください。
   - 配布元は、Defilade.app/Contents/Frameworks 内のSentry dylibをMac用のものに置き換え、ユーザーデータの mods にDefiladeSEを配置する方法を案内しています。
   - 元のdylibは必ずバックアップし、他のMODもバックアップしてください。ローダーの導入は本ZIPの範囲外です。署名やGatekeeperの設定変更を自動で行うことはありません。未署名のバイナリは信頼できる配布元からのみ取得してください。
   - 標準の場所は ~/Library/Application Support/Godot/app_userdata/Defilade/mods/DefiladeSE/core です。本スクリプトはこの場所が無ければ中断します。
4. [mesopie/defilade-ja v1.1.1](https://github.com/mesopie/defilade-ja/tree/v1.1.1) の **ソースZIP** をダウンロードします。以下のリンクはGitHubのタグの標準アーカイブURLです。
   - [v1.1.1 ソースZIP](https://github.com/mesopie/defilade-ja/archive/refs/tags/v1.1.1.zip)
   - または上記タグの ja_mod/ja.json の原本をダウンロード。Windows用 install.bat や DLL は実行・導入しないでください。
   - ゲーム原文を含む翻訳ファイルはこの配布物に同梱していません。原作者の配布物を自分のMacに取得する必要があります。

## インストール

1. このZIPを展開する。
2. Defiladeを終了した状態で、展開先の **install.command** をダブルクリックする。
3. ファイル選択ダイアログで手順4のソースZIP（または原本ja.json）を選択する。
4. Installed と表示されたらSteamからDefiladeを起動する。
5. fn+F9 → MOD一覧で Japanese localization (macOS preview) が有効か、ローダーのログに `[ja_mac] loaded ... source messages` があるか確認する。メニューが日本語か確認する。
6. シングルプレイでメニュー、Wiki、ユニット説明、チュートリアル字幕を確認する。F9メニュー自体はこのMODの翻訳対象外です。

ターミナルで実行する場合（展開したディレクトリ内で）:

    /bin/bash install.command "/実際のパス/defilade-ja-1.1.1.zip"

アップデート／再導入時は先にアンインストールしてから導入。翻訳ファイルはGitHubタグのGit blob SHA-1と同一のバイト列のみ受け付けます。配布用ZIPが異なる場合はソースZIPを使用。上流の新バージョンはこの版では受け付けません。

## 削除・復旧

ゲームを終了して **uninstall.command** をダブルクリック、または展開先で:

    /bin/bash uninstall.command

本MODだけを mods からユーザーデータ配下の ja-mac-removed.XXXXXXXX に移します。削除ではなく退避なので、不要なら確認後に手動削除できます。他MOD・ローダー・セーブは変更しません。F9でMODを無効化し再起動するだけでもテストを中断できます。オリジナルの英語/中国語設定は直接書き換えない設計です。ゲーム側の Language.use() が内部で行う処理は未確認です。

異常時は、ゲームを終了 → 本MODを削除 → 再起動。それでも起動できない場合はDefiladeSE側の復旧に従い、必要に応じてSteamの「ゲームファイルの整合性を確認」を使用。Steamの修復はローダーや他MODの変更を戻すことがあるので注意してください。

## 確認済みと未確認

- 確認済み: Defilade-ja v1.1.1 のGDScript、Windows代理DLLのCコード、ライセンス、翻訳JSONのGit blob ID。DefiladeSEの公開配布説明、Mac導入パス、manifest、SDK例、および実在するサードパーティーMODのライフサイクル。
- DefiladeSE本体のGDScript/Cソースは、公開GitHubの参照先で取得できませんでした。Nexus配布アーカイブの内部ソースも未取得。よってローダー本体の内部実装・動的コンパイル環境は未検証です。
- Linux Godot 4.8の自作モック（ゲーム資産なし）で翻訳、フォントfallback、字幕、解除・不正データを10項目確認。導入/削除ヘルパーも8項目確認。tests/にモックと実行ログを収録。
- 未確認: 他のmacOS環境や構成での互換性、Defiladeの現行内部APIの全挙動、フォント描画の全ケース、音声と字幕の同期、全メニュー/ユニット/Wikiの表示、オンライン、ゲーム更新後の動作。オンラインは使用せずオフラインで確認してください。
- 元のMODの日本語言語選択ボタンは移植していません。設定に保存する実装を避け、F9の有効/無効で切り替える方式です。途中でゲームの言語ボタンを押すと英語等に戻る場合があります。その場合ゲームを再起動してください。
- 字幕は元MODの処理を移植していますが、ホットリロード中にゲームが配列を変更した場合の完全な復元は保証できません。解除後は再起動を推奨します。
- Macの日本語フォントが検出できない場合はログに警告し翻訳を適用しません。必要なら自分が使用権を持つ日本語TrueTypeフォントをMODフォルダに japanese.ttf として置きます。
- ローダーが起動しているにもかかわらず日本語にならない場合は、ゲームバージョン、DefiladeSEバージョン、macOSバージョン、F9のエラー、および mods/DefiladeSE/defiladese_runtime.log の該当部分を確認してください。ログ共有時は個人情報・パス等を除いてください。

## ライセンス・クレジット

- mesopie / defilade-ja: 改変元のGDScriptはMIT。原本LICENSEを mod/LICENSE.upstream に収録。改変版プログラムもMITとします。
- 翻訳データは原作者の条件により無償利用・改良可能ですが、英語原文はRBGamesの著作物です。RBGamesの許可なく商用利用しないでください。権利者の削除・変更要請に従ってください。
- DefiladeSE: P3LAY、macOS版 sirsmoustache。配布元はMITと記載しています。ローダーのコード・バイナリは同梱していません。
- Godot Engine、RBGames、Valveとは無関係の非公式・AI支援試作です。フォントやゲーム資産は収録していません。
