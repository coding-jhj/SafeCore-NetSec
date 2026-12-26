# 심화 실습: 방화벽 OVA의 맥(arm64) 에뮬레이션 준비

- 요구사항: R13.10 ([프로젝트 요구사항](../01_요구사항/프로젝트_요구사항.md))
- 관련 일차: 13일차
- 날짜: 2026-12-20
- 상태: 한계 기록 (부팅과 연결까지 확인, 로그인 이후는 하지 않음)
- 깊이: L3

## 1. 가설과 목표

x86_64용 VirtualBox OVA 4개(pfSense 1대, Rocky Linux 3대)를 arm64 맥에서 에뮬레이션으로 부팅하고, remote - pfSense - inner 3대를 가상 케이블로 이어 콘솔과 SSH 배너까지 나오는지 확인합니다. 성공 기준은 세 가상 머신이 부팅되고 inner의 SSH 배너가 호스트 포트로 보이는 것입니다. 방화벽 정책 시험은 이 문서의 범위가 아닙니다.

## 2. 환경

| 항목 | 내용 |
|------|------|
| 호스트 | Apple M5 Pro (arm64), macOS 27.2.1 |
| 가상화 | QEMU 11.1.3 `qemu-system-x86_64`를 직접 실행 (UTM 4.7.5가 같이 설치되어 있으나 이 실습에서는 쓰지 않음) |
| 도구 | `qemu-img` 11.1.3 (명령으로 확인) |
| 이미지 | `pfsense292-demo-14.ova`, `rocky99-remote-14.ova`, `rocky99-inner-14.ova`, `rocky99-fwdemo-13.ova` (수업 제공, SHA-256 파일과 대조해 4개 모두 OK) |
| 네트워크 | 호스트 안의 unix 소켓 2개로만 연결, 외부 주소로 나가지 않음. inner에만 사용자 모드 NIC 1개를 더 붙여 `127.0.0.1:2214`를 게스트 22번으로 전달 |

OVF 주석(압축을 풀어 읽은 값): pfSense는 WAN em0 `pfs-wan-14` 10.14.14.10/24와 LAN em1 `pfs-lan-14` 192.168.10.193/26, remote Rocky는 OpenVPN 클라이언트이며 10.14.14.20/24, inner Rocky는 `pfs-lan-14` 192.168.10.200/26(+.201)과 호스트 전용 192.168.56.14/24입니다. 카드는 e1000(82540EM)이고 CPU와 메모리는 pfSense 2개와 2048MB, remote 1개와 1024MB, inner 2개와 2048MB입니다.

OVF 메타데이터(압축을 풀어 읽은 값): 4개 모두 VirtualBox 내보내기이고 디스크는 AHCI입니다. pfSense는 `FreeBSD_64`, Rocky들은 `RedHat_64`입니다. Rocky 설명란에 사용자 이름 `student`가 적혀 있으나 비밀번호는 알 수 없고 추측하지 않았습니다.

## 3. 방법

| 단계 | 명령 또는 동작 | 이유 |
|------|----------------|------|
| 1 | `shasum -a 256 -c *.sha256` | 원본이 전송 중 변하지 않았는지 확인. 원본은 읽기 전용으로 두고 수정하지 않음 |
| 2 | OVA는 tar 묶음이므로 풀어서 `.ovf`와 `.vmdk`를 분리 | 실행 전에 메타데이터부터 읽기 위해 |
| 3 | `qemu-img convert -O qcow2 <vmdk> <qcow2>` | 디스크 형식만 바꿈. CPU 명령어 집합은 바뀌지 않으므로 x86 게스트는 여전히 에뮬레이션이 필요 |
| 4 | `qemu-img create -f qcow2 -b <변환본> -F qcow2 <차분본>` | 변환본을 건드리지 않고 차분 이미지에만 쓰게 함 |
| 5 | `-machine pc -cpu Nehalem -accel tcg` 로 부팅 | 가상화가 아닌 에뮬레이션(`-accel tcg`)으로 실행. CPU는 이 실습에서 Nehalem 모델로 고정 |
| 6 | `-netdev stream,...,addr.type=unix,addr.path=...` 두 쌍 | pfSense가 `server=on`으로 소켓을 열고, remote와 inner가 `server=off`로 접속하게 해 WAN과 LAN 케이블을 흉내냄 |
| 7 | QEMU 모니터로 `screendump`, `nc 127.0.0.1 2214` | 로그인 없이 화면과 SSH 배너만 기록 |

스크립트는 호스트의 `VMs/SafeCore/scripts/` (홈 폴더 아래) (`boot-test.sh`, `boot-all.sh`, `wire-test.sh`)에 있고, 저장소에는 올리지 않았습니다. OVA와 변환본도 저장소 밖에 있으며 `.gitignore`가 `*.ova`, `*.vmdk`, `*.qcow2`, `*.utm`을 막습니다.

## 4. 기대 결과와 실제 결과

| 시험 | 기대 | 실제 | 일치 |
|------|------|------|------|
| OVA 해시 대조 | 4개 OK | 4개 OK | 일치 |
| 변환본 크기 | 가상 크기 유지 | pfSense 16 GiB, Rocky 10 GiB (qemu-img info) | 일치 |
| Rocky 3대 단독 부팅 (300초) | 로그인 화면 | 3대 모두 부팅. remote 콘솔에 `Rocky Linux 9.9 (Blue Onyx)`, 커널 `5.14.0-741.22.1.el9_9.x86_64` | 일치 |
| pfSense NIC 없이 부팅 | 부팅 | `pfSense cannot continue without at least one Network Interface Card` 로 멈춤 | 불일치 |
| pfSense e1000 NIC 2개 부팅 | 콘솔 메뉴 | `pfSense 2.9.2-RELEASE amd64`, WAN em0 10.14.14.10/24, LAN em1 192.168.10.193/26 | 일치 |
| 3대 연결 상태 부팅 (450초) | inner 응답 | inner 화면은 로그인 대기, `127.0.0.1:2214` 배너 `SSH-2.0-OpenSSH_9.9` | 일치 |

<img src="../99_첨부파일/VM준비_01_pfsense_콘솔.png" width="480">

<img src="../99_첨부파일/VM준비_02_inner_로그인화면.png" width="480">

## 5. 방어 전후 비교 (공격을 재현했을 때)

해당 없음. 이 문서는 실행 환경 준비 기록이며 공격이나 정책 시험을 하지 않았습니다.

## 6. 한계와 확인하지 못한 것

| 항목 | 내용 |
|------|------|
| 로그인 | 계정 정보가 제공되지 않아 어느 가상 머신에도 로그인하지 않았습니다 (비밀번호 추측 금지) |
| VM 간 통신 | 소켓은 연결했으나 remote에서 pfSense를 지나 inner로 가는 트래픽은 시험하지 못했습니다 |
| 속도 | 에뮬레이션이라 부팅에 수 분이 걸렸습니다. UTM 공식 문서는 약한 호스트에서 강한 구조를 흉내낼 때(arm64에서 x86_64) 기본 코어 수가 1이며, 여러 코어를 강제하면 QEMU가 정확성을 보장하지 않는다고 설명합니다 |
| CPU 모델 | `Nehalem`은 이 실습에서 Rocky 3대가 부팅된 값입니다. 다른 모델과의 비교나 최소 요구 수준은 확인하지 않았습니다 |
| UTM | UTM 앱 화면으로는 실행하지 않았고 QEMU를 직접 실행했습니다 |
| 스크립트 | `boot-test.sh`가 과거 `boot-all` 실행에서 `line 29: unexpected EOF`를 한 번 냈습니다. 이후 단독 실행은 성공했습니다 |

## 7. 재현 방법

1. 맥에 QEMU 11.1.3과 `qemu-img`를 설치합니다.
2. OVA를 풀어 vmdk를 `qemu-img convert -O qcow2`로 변환하고, 차분 이미지를 만듭니다.
3. 3절 5-6단계의 옵션으로 pfSense를 먼저 띄우고 remote와 inner를 접속시킵니다 (pfSense는 NIC가 최소 1개 필요).
4. 화면은 QEMU 모니터의 `screendump`로, SSH는 `nc 127.0.0.1 2214`로 확인합니다.

## 8. 매핑

| 체계 | 항목 |
|------|------|
| 해당 없음 | 환경 준비 기록이며 통제나 기법을 시험하지 않았습니다 |

## 9. 정리와 되돌리기

- 실행한 QEMU 프로세스는 스크립트가 모니터의 `quit`로 종료했습니다.
- 차분 이미지(`VMs/SafeCore/실행/` 폴더의 차분 qcow2 파일 (홈 폴더 아래))와 소켓 파일은 삭제해도 변환본과 원본에 영향이 없습니다.
- 원본 OVA는 읽기 전용으로 보관합니다.

## 참고 자료

읽은 날짜는 모두 2026-12-20입니다.

1. UTM 문서, QEMU 시스템 설정: https://docs.getutm.app/settings-qemu/system/ (CPU 모델은 고급 용도 외에는 기본값 권장, 약한 호스트에서 강한 구조 에뮬레이션 시 기본 코어 1개)
2. QEMU 문서, qemu-img: https://www.qemu.org/docs/master/tools/qemu-img.html (`convert`의 `-O`는 출력 형식, `create -b`는 백업 파일과의 차이만 기록)
3. QEMU 문서, 실행 옵션: https://www.qemu.org/docs/master/system/invocation.html (`-netdev stream,...,addr.type=unix,addr.path=...`, `server=on|off`, `reconnect-ms`)
4. Netgate pfSense 문서, 최소 요구사항: https://docs.netgate.com/pfsense/en/latest/hardware/minimum-requirements.html (64비트 amd64 CPU, 호환되는 NIC 하나 이상)
