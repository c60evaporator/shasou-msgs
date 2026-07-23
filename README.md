# shasou_msgs

shasou エコシステムの **ROS インターフェース契約** を定義する ROS 2 メッセージ定義パッケージ。

shasou は End-to-end 自動運転向けのデータ収集エコシステムで、以下のリポジトリから成る:

| リポジトリ | 役割 |
| --- | --- |
| `shasou-core` | Pydantic によるスキーマ・規約定義 (ROS 非依存) |
| `shasou-recorder` | ROS 2 トピックを MCAP に収録するツールキット |
| **`shasou_msgs`** | 本リポジトリ。ROS メッセージ/サービス定義 |

CARLA ブリッジ (別リポジトリ、データ生成側) が収録の開始・終了を recorder に要求するため、
両者はこのパッケージのサービス定義を共有する。`shasou_msgs` は ROS の型定義だけを持ち、
`vision_msgs` 等の追加パッケージには依存しない (CARLA 側の環境を汚さないため)。

対象 ROS ディストリビューション: **Humble (主) / Jazzy (将来対応)**。
メッセージ定義に非互換は無いため、標準的な rosidl の書き方で両対応する。

## 定義一覧

### `srv/StartRecording.srv`
収録開始を要求するサービス。recorder がサーバー、データ生成側 (CARLA ブリッジ等) がクライアント。
応答が返った時点で bag は開いており、以降の publish は記録される。
リクエストには「recorder が知り得ない情報」(source / location / route_id / scenario / weather)
のみを載せる。platform / vehicle / calib_id は recorder の設定が持つため含めない。
レスポンスで採番された `drive_id` を返す。

### `srv/StopRecording.srv`
収録終了を要求するサービス。応答が返った時点で bag はクローズ済みで、
manifest / events.jsonl / topic_stats.json も書き出されている。クライアントはこの応答を
待ってから次のルートへ進む。`completed` は正常完走したかを示し、`false`
(衝突・タイムアウト等の異常終了) は manifest の tags に残り、studio 側で
「異常終了ドライブを除外する」フィルタに使える。レスポンスで総メッセージ数と収録時間を返す。

### `msg/EventTag.msg`
収録中のイベントタグ。`events.jsonl` の 1 行に対応する。`events.jsonl` は bag からの
派生物であり、正は bag 側。`header.stamp` がイベント発生時刻 (`frame_id` は未使用)。

## shasou-core との対応関係

バージョンは shasou-core とは **独立**。対応関係はこの README で示し、自動連動はしない。

- **`msg/EventTag.msg`** ↔ shasou-core `schemas/events.py` の `EventTag`。
  - `type` の語彙は core の `EventType` enum と同じ:
    `"interesting"` / `"marker"` / `"incident"` / `"takeover"` / `"system"`。
  - core は timestamp を **ns 整数** で持ち、ROS 側は **`Header.stamp`** で持つ。
    両者の相互変換は **recorder の責務**。
- **`srv/StartRecording.srv` の `source`** ↔ core の `DataSource` と同じ語彙
  (`"carla"` / `"real"` 等)。

## サービス名の規約

recorder が以下の名前でサービスを提供する:

- `/shasou/recorder/start_recording` — `shasou_msgs/srv/StartRecording`
- `/shasou/recorder/stop_recording` — `shasou_msgs/srv/StopRecording`

## ビルド方法

ワークスペースの `src/` にこのパッケージを置いてビルドする:

```bash
cd <ros2_ws>
colcon build --packages-select shasou_msgs
source install/setup.bash
```

生成された型が利用できるか確認:

```bash
ros2 interface show shasou_msgs/srv/StartRecording
ros2 interface show shasou_msgs/srv/StopRecording
ros2 interface show shasou_msgs/msg/EventTag
```
