#!/bin/sh
# ==========================================================
# 广商 (GCC) 校园网自动登录脚本 V1.0.0 (2026年3月)
# 功能：自动检测断网并重连，支持动态 IP
# ==========================================================

# 1. 系统默认状态记录
logger "WAN状态:【$1】, 接口:【$2】, IP:【$3】"

# 2. 触发逻辑
if [ "$1" == "up" ] ; then
    sleep 5
    
    # --- 用户配置区（请根据 README 说明进行替换） ---
    # 你的账号密文
    USER="[你的账号密文_从抓包获得]"
    # 你的密码密文
    PASS="[你的密码密文_从抓包获得]"
    
    # 动态获取当前 IP
    IP=$3
    [ -z "$IP" ] && IP=$(ifconfig apcli0 | grep 'inet addr:' | cut -d: -f2 | awk '{ print $1 }')

    # 3. 静默网络检测
    if ping -c 1 -W 2 www.baidu.com > /dev/null 2>&1 ; then
        exit 0
    else
        logger -t "校园网" "检测到断网，正在尝试自动登录..."
        
        # 登录请求 URL（已将 wlan_user_ip 设为变量 $IP）
        # 注意：下方的 program_index 和 page_index 建议也替换为自己最新的抓包结果 (实在不懂就问ai)
        URL="https://wifi.gcc.edu.cn:802/eportal/portal/login?callback=dr1003&login_method=1&is_base64encode=1&user_account=$USER&user_password=$PASS&wlan_user_ip=$IP&wlan_user_ipv6=&wlan_user_mac=000000000000&wlan_vlan_id=0&wlan_ac_ip=10.21.255.254&wlan_ac_name=ME60&authex_enable=&jsVersion=4.1.3&terminal_type=1&lang=zh-cn&program_index=9PMwE51745479032&page_index=P0nh3N1745479149&v=6222&lang=zh"
        
        UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/134.0.0.0 Safari/537.36"
        
        # 执行登录
        RET=$(curl -k -s "$URL" -H "Referer: https://wifi.gcc.edu.cn/" -H "User-Agent: $UA")
        
        # 4. 验证登录结果
        if echo "$RET" | grep -q '"result":1'; then
            logger -t "校园网" "✅ 自动登录成功！"
        else
            logger -t "校园网" "❌ 登录失败，返回: $RET"
        fi
    fi
fi