# 収録中のイベントタグ。events.jsonl の 1 行に対応する
# (shasou-core の schemas/events.py EventTag と同じ契約)。
# events.jsonl は bag からの派生物で、正は bag 側。

std_msgs/Header header   # stamp がイベント発生時刻。frame_id は未使用 (空文字)

string type              # 分類。shasou-core の EventType と同じ語彙:
                         # "interesting" / "marker" / "incident" / "takeover" / "system"
string label             # 具体的な中身 (例 "cut-in", "construction zone")。自由記述
string source            # 誰が付けたか (例 "driver_button", "tablet", "carla_scenario")
                         # 小文字 snake_case
