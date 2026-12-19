#!/bin/sh
# 13일차 리눅스 방화벽 실습 규칙
#
# fw 컨테이너 안에서 실행한다:  sh /lab/fw-rules.sh
# 정책은 13일차 ZFW와 같은 뜻이다.
#   안에서 밖: 허락. 답은 상태 추적으로 허락
#   밖에서 안: 기본 차단. 공개 웹(80번)만 허락
#
# 강사 PC의 fw 컨테이너에서 실행해 확인했다(2026-12-17, Docker Desktop 4.103.0).
# 줄 끝은 LF여야 한다. CRLF면 컨테이너 안에서 실행되지 않는다.

IPT=iptables            # 규칙이 들어가지 않으면 iptables-legacy 로 바꾼다
IN_NET=10.13.2.0/24     # 안쪽 대역
OUT_NET=10.13.1.0/24    # 바깥 대역
WEB=10.13.2.10          # 공개 웹 서버의 진짜 주소
FW_OUT=10.13.1.2        # 방화벽의 바깥 주소

# 1. 기본 정책: 기본 거부. 방화벽이 만든 패킷은 내보낸다
$IPT -F
$IPT -P INPUT DROP
$IPT -P FORWARD DROP
$IPT -P OUTPUT ACCEPT

# 2. 방화벽 자신에게 오는 통신(INPUT)
$IPT -A INPUT -i lo -j ACCEPT
$IPT -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
$IPT -A INPUT -s $IN_NET -j ACCEPT
# 바깥에서 온 것은 기록하고 버린다. LOG를 쓸 수 없는 환경이면 건너뛴다
$IPT -A INPUT -s $OUT_NET -j LOG --log-prefix "FW-INPUT-DROP " \
  || echo "LOG 타깃을 쓸 수 없다. 횟수만 증거로 쓴다."
$IPT -A INPUT -s $OUT_NET -j DROP

# 3. 방화벽을 지나가는 통신(FORWARD). 순서가 뜻을 정한다
$IPT -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
$IPT -A FORWARD -s $IN_NET -m conntrack --ctstate NEW -j ACCEPT
$IPT -A FORWARD -d $WEB -p tcp --dport 80 -m conntrack --ctstate NEW -j ACCEPT
$IPT -A FORWARD -j DROP

# 4. 주소 변환(nat 표). nat 표는 비우지 않는다(도커의 이름 찾기 규칙이 있다)
#    같은 규칙이 이미 있으면(-C) 다시 넣지 않는다
$IPT -t nat -C POSTROUTING -s $IN_NET ! -d $IN_NET -j MASQUERADE 2>/dev/null \
  || $IPT -t nat -A POSTROUTING -s $IN_NET ! -d $IN_NET -j MASQUERADE
$IPT -t nat -C PREROUTING -d $FW_OUT -p tcp --dport 80 -j DNAT --to-destination $WEB 2>/dev/null \
  || $IPT -t nat -A PREROUTING -d $FW_OUT -p tcp --dport 80 -j DNAT --to-destination $WEB

echo "규칙을 넣었다. 확인: $IPT -L -v -n --line-numbers"
