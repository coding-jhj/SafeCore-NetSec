# 개념: DHCP 스누핑과 동적 ARP 검사 (DAI)

- 요구사항: R2.0, R2.3 ([프로젝트 요구사항](../../01_요구사항/프로젝트_요구사항.md))
- 관련 일차: 8일차
- 작성일: 2026-12-20
- 근거: Cisco DHCP 스누핑 문서, Cisco DAI 설정 안내서 (12절)

## 1. 한 줄 정의

DHCP 스누핑은 신뢰하지 않는 포트에서 오는 DHCP 서버 메시지를 막고 정당한 주소 배정 기록을 쌓는 기능이고, 동적 ARP 검사(DAI)는 그 기록으로 ARP 패킷의 IP와 MAC 짝이 맞는지 검증하는 기능입니다.

## 2. 왜 필요한가

스위치 포트에 누구나 장비를 꽂을 수 있다면 가짜 DHCP 서버가 잘못된 게이트웨이를 나눠 주거나, 가짜 ARP 응답으로 트래픽이 자기 장비를 거치게 만들 수 있습니다. Cisco 안내서는 ARP 스푸핑과 ARP 캐시 오염을 이렇게 설명합니다. 한 호스트가 위조 ARP 응답을 보내 다른 두 호스트 사이의 트래픽 흐름에 자기를 끼워 넣습니다("Host C has inserted itself into the traffic stream from Host A to Host B").

## 3. 핵심 용어

| 용어 | 뜻 | 헷갈리는 점 |
|------|----|------------|
| 신뢰(trusted) 포트 | 합법적인 DHCP 서버 쪽 위쪽 연결 | 기본값은 모든 인터페이스가 신뢰하지 않음(untrusted)입니다 |
| 바인딩 테이블 | 정당한 서버가 배정한 주소 기록. 항목은 IP 주소, MAC 주소, 입력 인터페이스, VLAN | DHCP로 받지 않은 고정 주소 호스트는 기록에 없음 |
| DAI | ARP 요청과 응답을 신뢰하지 않는 포트에서 가로채 검증 | 신뢰 포트로 들어오는 패킷은 검증 없이 통과함 |
| ARP ACL | DHCP 스누핑이 꺼져 있거나 DHCP를 안 쓰는 환경에서 허용과 거부를 정하는 목록 | |

## 4. 동작 원리

DHCP 스누핑 (Cisco 문서의 설명):
- 신뢰하지 않는 포트에서 DHCP 서버가 보내는 메시지(DHCPOFFER, DHCPACK, DHCPNAK, DHCPLEASEQUERY)는 차단됩니다. 가짜 DHCP 서버의 공격을 막는 효과가 있다고 설명합니다.
- 신뢰하지 않는 포트에서 출발지 MAC 주소와 DHCP 클라이언트 하드웨어 주소가 맞지 않는 패킷은 버려집니다.
- 옵션 82 정보를 담은 릴레이 패킷이 신뢰하지 않는 포트로 오면 기본적으로 버려지고, 허용하려면 `allow-untrusted`를 켜야 합니다.

DAI (Cisco 설정 안내서의 설명):
- "Dynamic ARP inspection depends on the entries in the DHCP snooping binding database." 즉 DHCP 스누핑 바인딩에 의존합니다.
- 기본 상태는 모든 VLAN에서 꺼져 있고, 인터페이스는 신뢰하지 않음입니다.
- 신뢰하지 않는 인터페이스의 기본 속도 제한은 초당 15개이고, 넘으면 포트가 error-disabled가 됩니다. 신뢰 인터페이스는 제한이 없습니다.
- 입구에서만 검사하고 출구는 검사하지 않습니다. RSPAN VLAN에서는 켜지 않습니다.
- 호스트가 붙는 접근 포트는 보통 신뢰하지 않고, 스위치 사이 연결은 보통 신뢰합니다.

## 5. 종류와 비교

| 구분 | 기반 | 쓰는 경우 |
|------|------|-----------|
| DHCP 스누핑 바인딩 | 정당한 DHCP 배정 기록 | DHCP 호스트 |
| ARP ACL | 관리자가 정한 목록 | 고정 주소 호스트, DHCP 스누핑이 없을 때 |

## 6. 설정 예

이 노트 작성에서는 직접 설정하지 않았습니다. 8일차 학습문서에 실제 설정과 결과가 있습니다([8일차](../../04_학습문서/08일차_학습문서.md)).

## 7. 공격과 방어

| 공격 | 방어 | 근거 |
|------|------|------|
| 가짜 DHCP 서버 | 신뢰하지 않는 포트에서 서버 메시지 차단 | 4절 |
| ARP 스푸핑으로 중간자 위치 확보 | DAI가 바인딩 테이블과 맞지 않는 ARP를 버림 | 2절과 4절 |
| 위조 클라이언트 MAC으로 DHCP 요청 | 출발지 MAC과 클라이언트 하드웨어 주소가 다르면 버림 | 4절 |

## 8. 실무 점검표

| 점검 | 이유 |
|------|------|
| 합법 서버 쪽 포트만 신뢰로 설정 | 신뢰 포트는 검사를 건너뜀 |
| DAI를 켜기 전에 DHCP 스누핑 바인딩이 쌓였는지 확인 | DAI가 바인딩에 의존 |
| 고정 주소 호스트는 ARP ACL로 따로 허용 | 바인딩에 없으면 차단될 수 있음(판단: 바인딩에 없는 ARP가 검증되지 않는다는 설명에서 나온 해석) |
| 트렁크의 ARP 속도 제한 확인 | 안내서가 "들어오는 트렁크 포트의 ARP 속도를 제한하라"고 함 |

## 9. SafeCore에서의 위치

8일차에서 DHCP 스누핑을 설정하고 가짜 서버(Rogue_DHCP)가 차단되는 것을 확인했습니다. 이 노트는 그 개념을 정리한 것이며 DAI는 SafeCore에 적용하지 않았습니다. 적용 여부는 이 PT 빌드에서 명령 지원부터 확인해야 합니다.

## 10. 한계와 흔한 오해

- 근거로 읽은 DAI 안내서는 Catalyst 9300(IOS XE 17.12)이고 SafeCore의 3560과 PT의 동작은 다를 수 있습니다.
- 읽은 문서에 DHCP 고갈 공격, IP 소스 가드, 바인딩 DB 저장은 없어 다루지 않았습니다. 남은 범위입니다.
- 오해: DHCP 스누핑을 켜면 ARP 공격도 막힌다고 생각하기 쉽습니다. ARP 검증은 DAI가 따로 합니다.

## 11. 면접 질문

1. DHCP 스누핑의 신뢰 포트와 신뢰하지 않는 포트는 무엇이 다릅니까?
2. DAI가 DHCP 스누핑에 의존하는 이유와, DHCP를 쓰지 않는 호스트는 어떻게 처리합니까?
3. DAI 속도 제한을 넘으면 어떤 일이 생깁니까?

## 12. 출처

읽은 날짜는 모두 2026-12-20입니다.

1. Cisco, DHCP 스누핑 운영과 문제 해결: https://www.cisco.com/c/en/us/support/docs/ip/dynamic-host-configuration-protocol-dhcp-dhcpv6/217055-operate-and-troubleshoot-dhcp-snooping.html
2. Cisco Catalyst 9300 IOS XE 17.12 보안 설정 안내서, 동적 ARP 검사: https://www.cisco.com/c/en/us/td/docs/switches/lan/catalyst9300/software/release/17-12/configuration_guide/sec/b_1712_sec_9300_cg/configuring_dynamic_arp_inspection.html
