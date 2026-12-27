<div align="center">

# SafeCore-NetSec

**보안 솔루션 기업의 본사, 지사, 인수 회사 망을 설계하고, 공격을 재현하고, 방어를 검증한 네트워크 보안 포트폴리오**

![Cisco Packet Tracer](https://img.shields.io/badge/Cisco-Packet%20Tracer%209.0.1-1BA0D7?style=flat-square)
![Routing](https://img.shields.io/badge/OSPF%20%7C%20EIGRP-0E7C86?style=flat-square)
![Security](https://img.shields.io/badge/ACL%20%7C%20IPsec%20%7C%20Zone%20Firewall-0B2A4A?style=flat-square)
![Lab](https://img.shields.io/badge/Docker-iptables%20lab-2496ED?style=flat-square)

| 402-475초 → 9-14초 | 11개 → 1개 | 4/4 → 전부 손실 |
|:---:|:---:|:---:|
| 주 회선 장애 복구 시간<br>(RIPv2 대비 OSPF) | 인수 회사에 노출되는<br>내부 경로 | 밖에서 내부 PC ping<br>(구역 방화벽 적용 후) |

[구성도](#구성도) · [검증 결과](#검증-결과) · [방어 계층](#방어-계층) · [진행 현황](#진행-현황) · [한계](#한계) · [문서](#문서)

</div>

## 이 프로젝트는

가상의 보안 솔루션 기업 세이프코어(본사, 지사, 인수한 보안관제 기업 블루워치)의 망을 Cisco Packet Tracer로 구성했습니다. 구성하고 끝내지 않고, **위협이나 장애를 먼저 재현한 뒤 대책을 적용하고 같은 시험을 다시 실행해** 전후 출력과 캡처를 남겼습니다.

| | |
|---|---|
| 범위 | 라우터 4대, 스위치 8대, 구역 방화벽 시범 장비 1대, 가상 방화벽 랩(pfSense, firewalld), 리눅스 방화벽 컨테이너 실습 |
| 다룬 기술 | VLAN, OSPF/EIGRP 인증, ACL, DHCP 스누핑, SSH, 포트 보안, 포트 미러링, PAT/NAT, GRE와 IPsec, IPv6 ACL, 구역 기반 방화벽, OpenVPN, firewalld, syslog |
| 재현 | 시뮬레이션 파일 [`00_구축결과/SafeCoreNetSec.pkt`](00_구축결과/), 컨테이너 실습 [`configs/linux-fw/`](configs/linux-fw/README.md), 가상 방화벽 랩 [14일차](02_작업%20계획/14일차_작업계획서.md) |

## 구성도

<div align="center">
<img src="99_첨부파일/구성도_패킷트레이서.png" alt="SafeCore 전체 토폴로지(Packet Tracer 화면)" width="900">
</div>

## 검증 결과

<div align="center">
<img src="99_첨부파일/검증결과_v2.svg" alt="측정한 검증 결과" width="900">
</div>

19건 전체 목록은 [검증 요약](04_학습문서/검증_요약.md)에 있습니다.

## 방어 계층

<div align="center">
<img src="99_첨부파일/방어계층_v2.svg" alt="적용한 방어 계층" width="900">
</div>

## 진행 현황

203개 요구사항 항목 중 완료 17, 부분 40, 한계 기록 1, 미착수 145입니다. 항목은 CIS Controls v8과 대조해 만들었고, 깊이는 L1 구성과 확인, L2 공격 재현과 전후 비교, L3 실제 장비와의 차이 분석입니다. 일차별로는 1-5일차 기초 구축, 6-7일차 라우팅 보안, 8-10일차 스위칭과 경계와 로그, 11일차 암호화, 12일차 관리 접속, 13-14일차 방화벽과 원격 접속입니다.

<div align="center">
<img src="99_첨부파일/진행현황_v2.svg" alt="요구사항 진행 현황" width="900">
</div>

## 한계

- 시뮬레이터가 인터페이스를 끄면 OSPF 이웃을 즉시 내려, 터널 전환 시간은 측정하지 못했습니다.
- 시뮬레이터가 지원하지 않는 기능이 있습니다: ACL `log`, 경로 필터, 본사 인터넷 쪽 가상 인터페이스의 `crypto map`, 터널의 OSPF 비용과 인증, L3 스위치(3560)의 IPv6 설정. 실제 장비 설정은 학습문서에 따로 적었습니다.
- 관리 접속은 본사, 지사 9대와 인수 회사(블루워치) 2대를 SSH로 바꿨습니다. 포트 보안은 경영지원팀 PC 포트 8개에만 걸었습니다. HSRP 장애 전환 시간은 측정하지 않았습니다.
- 중앙 로그에는 스위치의 SSH 접속 실패가 남지 않고 DHCP 스누핑 로그는 확인하지 못했으며, NTP 인증은 적용하지 않았습니다.
- 가상 방화벽 랩은 Packet Tracer 망과 분리되어 있고, 스캔과 로그인 시도 탐지는 하지 않았습니다.

## 문서

| 읽는 목적 | 문서 |
|-----------|------|
| 요구사항과 진행 | [프로젝트 요구사항](01_요구사항/프로젝트_요구사항.md) |
| 일차별 작업과 개념, 결과 | [작업 계획서](02_작업%20계획/), [학습 문서](04_학습문서/README.md) |
| 설계와 정책 | [네트워크 설계서](03_설계도/네트워크_설계서.md), [ACL 정책표](05_보안정책/ACL_정책표.md), [가상 방화벽 정책표](05_보안정책/가상_방화벽_정책표.md), [원격 접속 정책표](05_보안정책/원격_접속_정책표.md), [로그 관리 정책](05_보안정책/로그_관리_정책.md) |
| 사고 대응 | [침해사고 대응 계획](06_침해사고/침해사고_대응_계획.md) |
| 개념과 심화 | [개념 정리](07_개념정리/README.md), [심화 실습](08_심화실습/README.md) |
