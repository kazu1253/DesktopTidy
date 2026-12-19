# DesktopTidy

DesktopTidy は、デスクトップ上のファイルやフォルダのアイコンを一時的に隠せる macOS のメニューバーアプリです。Finder の表示設定を切り替え、Finder を再起動して反映します。ファイルやフォルダの移動・削除は行いません。

## インストール

対応環境は **macOS 26.5 以降**の Apple シリコン搭載 Mac と Intel Mac です。

1. [最新リリース](https://github.com/kazu1253/DesktopTidy/releases/latest)の Assets から、名前が `macOS-universal.zip` で終わるアプリの ZIP をダウンロードします。
2. ZIP を解凍し、`DesktopTidy.app` を「アプリケーション」フォルダへドラッグします。
3. `DesktopTidy.app` を開くと、メニューバーに DesktopTidy のアイコンが表示されます。

配布版はアドホック署名を使用しており、Apple の公証を受けていません。初回に macOS が開くのを止めた場合は、配布元と下記のチェックサムを確認したうえで、[Apple の「Macでアプリを安全に開く」](https://support.apple.com/ja-jp/102445)を参照してください。

チェックサムを照合するには、同じリリースから `.zip.sha256` もダウンロードし、ZIP と同じフォルダで次を実行します。この例のファイル名は v1.0.1 用です。

```sh
shasum -a 256 -c DesktopTidy-1.0.1-macOS-universal.zip.sha256
```

## 使い方

- メニューバーから「デスクトップ項目を隠す」を選び、タイマーなし、または 10・30・60 分後に再表示する設定を選びます。
- 「デスクトップ項目を表示する」で手動で元に戻せます。「再表示タイマーを取り消す」は予定している再表示だけを取り消します。
- 「ログイン時にDesktopTidyを起動」を有効にすると、macOS にログインしたときに起動します。
- 再表示タイマーはアプリの起動中に動作します。隠したままアプリを終了した場合は、アプリを開き直して表示に戻せます。

## ソースからビルド

Xcode 26.5 で `DesktopTidy.xcodeproj` を開き、`DesktopTidy` スキームと `My Mac` を選んで実行します。外部ライブラリは不要です。

```sh
xcodebuild test -project DesktopTidy.xcodeproj -scheme DesktopTidy \
  -destination 'platform=macOS' -parallel-testing-enabled NO
scripts/package.sh
```

配布用 ZIP とチェックサムは `build/release/` に生成されます。
