---
icon: lucide/download
---

# セットアップ

## 対応環境

- macOS 15 以降

## JINRAIをインストール

### Homebrew(推奨)

```bash
brew install tadashi-aikawa/tap/jinrai
```

### 手動

1. [Releases](https://github.com/tadashi-aikawa/jinrai/releases/latest)から`JINRAI-x.y.z.zip`をダウンロードします。
2. 展開して`JINRAI.app`を`/Applications`へ移動します。

#### 手動インストールの初回起動 (Gatekeeper対策)

JINRAIは自己署名(未公証)アプリのため、手動インストール時は初回起動がブロックされます。
macOS 15以降は「右クリック → 開く」のバイパスが廃止されているため、以下の手順で許可します。

1. `JINRAI.app`をダブルクリック → 「開けませんでした」ダイアログで「完了」を選びます。
2. システム設定 → プライバシーとセキュリティ → 下部の「"JINRAI" は…」の「**このまま開く**」をクリックします。

代替手段: `xattr -dr com.apple.quarantine /Applications/JINRAI.app`(Homebrew経由なら不要です)

## 権限を許可

初回起動時に**アクセシビリティ権限**を求められます。
システム設定 → プライバシーとセキュリティ → アクセシビリティでJINRAIを許可すると機能が有効になります。

[Window Hints](window-hints.md)で隠れたウィンドウのプレビューを表示する場合は、**画面収録**の許可も必要です。

!!! note "支援機能をお使いの方へ"
    対象アプリのアクセシビリティ属性 `AXEnhancedUserInterface` が有効だと、ウィンドウの配置がずれることがあります。
    この場合、JINRAIは位置とサイズの両方を書き込む直前にこの属性を無効にし、直後に有効に戻します。
    属性は対象アプリ全体に作用します。VoiceOverやスイッチコントロールの使用中も同じ動作です。

!!! note "パスワードの入力中は使えません"
    パスワードの入力欄にフォーカスがある間、macOSはJINRAIがヒントの操作に使うキー入力の捕捉を止めます。
    このときWindow Hints・Area Hints・Application Hints・Window Layoutsのピッカーは起動せず、画面中央に「パスワード入力中は使えません」と表示します。
    ヒントを使わない操作(Window Moverや、レイアウトを直接適用するホットキーなど)はそのまま使えます。
    入力欄から離れても表示が続くときは、ほかのアプリがパスワード入力の状態を保ったままになっています。

## 初期設定

初回起動時に`~/.config/jinrai/config.jsonc`へ次の内容が自動生成されます(`$XDG_CONFIG_HOME`を設定している場合はその配下)。
JSONC形式のため、コメントと末尾カンマを使用できます。

全機能が有効な状態で始まり、ホットキーは設定に書いたものだけが登録されます。

```json
{
    "$schema": "https://tadashi-aikawa.github.io/jinrai/schemas/config.schema.json",

    // Jinrai 設定ファイル(JSONC: コメント・末尾カンマ可)
    // 各機能はセクションが存在するときだけ有効になり、書いていない項目にはデフォルト値が使われます
    // ホットキーは設定に書いたものだけが登録されます

    // フォーカス移動時にウィンドウを枠線で強調
    "focusBorder": {},

    // alt+w で直前のウィンドウへ戻る
    "focusBack": {
        "hotkey": { "modifiers": ["alt"], "key": "w" }
    },

    // ウィンドウヒント: ctrl+alt+f でヒントを表示し、キー入力でウィンドウを選択
    "windowHints": {
        "hotkey": { "modifiers": ["ctrl", "alt"], "key": "f" },
        "navigation": {
            // 表示中に space で Area Hints(移動先選択)へ切り替え
            "areaHints": { "key": "space" },
            // 表示中に tab で Application Hints(アプリランチャー)へ切り替え
            "applicationHints": { "key": "tab" }
        }
    },

    // ウィンドウ移動コマンド
    "windowMover": {
        "commands": {
            // 左/右半分に配置(繰り返すと幅が切り替わる)
            "cycleLeft": { "hotkey": { "modifiers": ["ctrl", "alt"], "key": "h" } },
            "cycleRight": { "hotkey": { "modifiers": ["ctrl", "alt"], "key": "l" } },
            // 最大化
            "maximizeWindow": { "hotkey": { "modifiers": ["ctrl", "alt"], "key": "return" } },
            // 次のディスプレイへ移動
            "moveToNextDisplay": { "hotkey": { "modifiers": ["ctrl", "alt"], "key": "m" } }
        }
    },

    // エリア選択画面: ctrl+alt+s で開き、キー入力でウィンドウを配置
    "areaHints": {
        "hotkey": { "modifiers": ["ctrl", "alt"], "key": "s" },
        // 全ディスプレイ共通のエリア(ディスプレイごとに変えるには "screens" を使う)
        "defaultScreen": { "halfLeft": "H", "halfRight": "L", "full": "F", "freeArea": "V" },
        "navigation": {
            // 表示中に space で Window Hints へ切り替え
            "windowHints": { "key": "space" }
        }
    },

    // アプリランチャー: Window Hints から tab で開く。
    // 起動済みアプリは新規ウィンドウ(既定 cmd+n)、未起動なら起動する
    "applicationHints": {
        "apps": [
            { "bundleID": "com.apple.Safari", "key": "S" },
            { "bundleID": "com.apple.finder", "key": "F" },
            // 例:
            // { "bundleID": "com.google.Chrome", "key": "E" },
            // { "bundleID": "md.obsidian", "key": "O", "name": "Obsidian",
            //   "newWindow": { "url": "obsidian://open?path=/path/to/vault" } },
        ]
    },

    // JINRAI Mode: ヒント表示中に return で開始し、ウィンドウ選択→配置を連続操作
    "jinraiMode": {
        "triggers": {
            "windowHints": { "key": "return" },
            "areaHints": { "key": "return" }
        }
    },

    // ctrl+alt+p でミラーリングと拡張表示を切り替え
    "displayMirroring": {
        "hotkey": { "modifiers": ["ctrl", "alt"], "key": "p" }
    },

    // ディスプレイUUIDに別名を付けると、profiles / areaHints.screens / windowLayouts の screen で使えます
    // 例:
    // "displayAliases": {
    //     "desk": "DISPLAY_UUID"
    // },

    // 特定のディスプレイが接続されているときだけ設定を上書き
    // 例:
    // "profiles": [
    //     {
    //         "displays": ["desk"],
    //         "overrides": {
    //             "jinraiMode": {
    //                 "combo": {
    //                     "character": { "enabled": false },
    //                     "text": { "enabled": false }
    //                 }
    //             }
    //         }
    //     }
    // ],
}
```

`$schema`によりJSON Schema対応エディタで補完と静的チェックが有効になります([全設定](configuration.md#editor-completion)参照)。

### 初期キーマップ

| キー | 動作 |
| --- | --- |
| `ctrl+alt+f` | [Window Hints](window-hints.md)を開く |
| `ctrl+alt+s` | [Area Hints](area-hints.md)を開く |
| `ctrl+alt+h` / `ctrl+alt+l` | ウィンドウを左/右半分に配置(繰り返しで幅切替) |
| `ctrl+alt+return` | ウィンドウを最大化 |
| `ctrl+alt+m` | ウィンドウを次のディスプレイへ移動 |
| `alt+w` | 直前のウィンドウへ戻る([Focus Back](focus-back.md)) |
| `ctrl+alt+p` | ミラーリングと拡張表示を切り替え([Display Mirroring](display-mirroring.md)) |

ヒント表示中のキー:

| キー | 動作 |
| --- | --- |
| `space` | Window Hints ⇄ Area Hints を切り替え |
| `tab` | Window Hints から[Application Hints](application-hints.md)を開く |
| `return` | [JINRAI Mode](jinrai-mode.md)を開始 |

設定ファイルは、メニューバーのJINRAIアイコンの`設定ファイルを開く`から開けます。
設定を変更したら、同じメニューの`設定を再読込`を実行してください。

同じメニューの`ドキュメントを開く`を選ぶと、既定のブラウザで[ドキュメントのトップページ](index.md)が開きます。

`focusBorder`、`windowHints`、`focusBack`、`windowMover`、`areaHints`、`applicationHints`、`displayMirroring`は、それぞれ設定を記述した機能だけが有効になります。

すべての設定項目、デフォルト値、各項目の概要は[全設定](configuration.md)を参照してください。
値の選択肢や機能固有の制約は各機能ページに記載しています。

## アップデート {#update}

JINRAIを起動すると、macOSのメニューバーに稲妻アイコンが表示されます。アイコンをクリックすると、現在のバージョンを確認できます。

1. `アップデートを確認…`を選びます。
2. 新しいバージョンがある場合は、インストール方法に応じた更新の手順が表示されます。JINRAIが自動で更新することはありません。

Homebrew経由でインストールした場合は、次のコマンドで更新してください。
確認画面の`コマンドをコピーして終了`を押すと、このコマンドがコピーされ、JINRAIが終了します。
コマンドを直接実行するときは、先にJINRAIを終了してください。
コマンドの実行が終わると、新しいバージョンのJINRAIが起動します。

```bash
brew update && brew upgrade --cask jinrai && open -a JINRAI
```

手動でインストールした場合は、次の順で新しいバージョンに入れ替えてください。

1. 確認画面の`リリースページを開く`でリリースページを開き、`JINRAI-x.y.z.zip`をダウンロードします。
2. JINRAIを終了します。
3. 展開した`JINRAI.app`で、`/Applications`の`JINRAI.app`を置き換えます。
4. JINRAIを起動します。
