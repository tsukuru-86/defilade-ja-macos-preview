# 技術メモ 2026-12-25

## 調査
- https://github.com/mesopie/defilade-ja/blob/v1.1.1/ja_mod/ja_mod.gd
  - Git blob 1ac2cd4e63310966a9435a70387e7b25dea11c1b
  - Languageの静的テーブル、LangTranslation、Dossier、フォントfallback、字幕配列を使用。
- https://github.com/mesopie/defilade-ja/blob/v1.1.1/proxy/proxy.c
  - Git blob f7591c172394150668fc6f91625688268d1e5940
  - Windows GodotSteamの代理DLL。元のSteam初期化を中継しSCENE段でautoloadを登録。
  - MacへCコード自体は移植せず、既存Macローダーの入口を利用。
- https://github.com/mesopie/defilade-ja/blob/v1.1.1/LICENSE
  - Git blob bff40ca2c243bbda47708ed87647f55e8ef34a6e
- https://github.com/mesopie/defilade-ja/blob/v1.1.1/ja_mod/ja.json
  - Git blob 52fb4e1e87672420a0722ed9a428edde4cbca1f8
  - messages を含むJSON。タグのファイルメタデータと冒頭行を取得。翻訳全文は取得・同梱せず、ユーザーの取得したファイルをローカルで読み込む。
- https://www.nexusmods.com/defilade/mods/3?tab=description
  - DefiladeSE公式コミュニティ配布元。mod.json、entry、_mod_init(api)、_mod_unload()、Macユーザーデータ配置を確認。v1.2.1以降に言語再同期機能の記載あり。v1.3.0はMacで単一プロセスが既定との記載。
- https://github.com/UBERCOW123/defilade-mods/tree/main/mods/hello_defilade
  - mod.json と main.gd の実コードを確認。vendor/DefiladeSEは取得不可(404)。
- https://github.com/QuantumSyncBot/defilade-mod-starter-mac
  - READMEから過去のMacでのローダー導入実例確認。対象は旧Demoで今回の実機検証ではない。

## 設計
DefiladeSE macOS loader → mod.json → main.gd → user://mods/defilade_ja_mac/ja.json → Language / Dossier → runtime UI。
Windows DLL、PCK、Steam認証処理の改変は一切不要（DefiladeSEは別途導入）。
プログラムは上流の日本語化パターンを維持。独自のバイナリをコンパイルしない。
mod_initで1フレーム待機。Languageと基本メソッド、JSON、フォントを検証してから適用。実ゲームと完全に同じAPIを保証するものではない。
設定の永続化処理、上流の開発用環境変数による抽出・終了コード、言語選択ボタンを省略。字幕差し替えは元配列を覚え、変更が競合しない場合だけ戻す。無効化時に前の言語をL.useで復元する。
ローダーが遅延ロードした外部スクリプトから既存グローバルクラスを解決できること、L.useの引数が従来通りであることを仮定。実機チェックが必要。

## ローカル試験
- Godot 4.8/Linux、モックのLanguage、Dossier、LanguageRow、Voice（ゲームコードではない）、Noto CJKフォントを環境から読み込み。
- tests/run-mock.sh をLinuxで実行（Godot、Noto CJKフォントが必要）。
- tests/test-install.sh はbash、zip、unzip、shasumを用い、架空のデータと一時プロファイルに対して実施。
- MacのTerminal、Finder、AppleScriptファイル選択、実機フォント、ローダー、ゲーム本体は未検証。
