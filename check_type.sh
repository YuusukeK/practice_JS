#!/bin/bash

# 毎日のGitコミットチェックスクリプト
# 実行時間: 12:00, 18:00, 23:00

check_daily_commits() {
    echo "=== 日次Gitコミットチェック開始 ($(date '+%Y-%m-%d %H:%M:%S')) ==="
    
    # git pullを実行
    echo "Git pullを実行中..."
    git pull origin master
    
    if [ $? -ne 0 ]; then
        echo "警告: Git pullに失敗しました。"
        return 1
    fi
    
    # 本日の日付を取得
    today=$(date '+%Y-%m-%d')
    
    # 本日のコミットがあるかチェック
    commits_today=$(git log --since="$today 00:00:00" --until="$today 23:59:59" --oneline)
    
    if [ -n "$commits_today" ]; then
        echo "✅ 本日($today)のコミットが見つかりました："
        echo "----------------------------------------"
        git log --since="$today 00:00:00" --until="$today 23:59:59" --pretty=format:"%h - %an, %ar : %s"
        echo ""
        echo "----------------------------------------"
    else
        echo "⚠️  警告: 本日($today)のコミットがありません！"
        echo "🚨 早くコミットしなさい！"
        echo "💡 作業内容をコミットすることを忘れずに。"
    fi
    
    echo "=== 日次Gitコミットチェック終了 ==="
    echo ""
}

# メイン実行部分
main() {
    # 現在時刻を取得
    current_hour=$(date '+%H')
    current_minute=$(date '+%M')
    current_time="${current_hour}:${current_minute}"
    
    # 実行時間かどうかチェック
    if [[ "$current_hour" == "12" && "$current_minute" == "00" ]] || \
       [[ "$current_hour" == "18" && "$current_minute" == "00" ]] || \
       [[ "$current_hour" == "23" && "$current_minute" == "00" ]]; then
        check_daily_commits
    else
        # 手動実行の場合
        echo "手動実行モード - 現在時刻: $current_time"
        check_daily_commits
    fi
}

# crontabの設定例（コメント）
# 以下のコマンドでcrontabに追加してください：
# crontab -e
# 
# 以下の行を追加：
# 0 12,18,23 * * * /bin/bash /path/to/check_type.sh >> /path/to/logfile.log 2>&1

# スクリプト実行
main "$@"