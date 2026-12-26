# 심화 실습: UTM으로 방화벽 가상 머신 3대 구성하기 (맥 준비)

- 요구사항: R13.10 ([프로젝트 요구사항](../01_요구사항/프로젝트_요구사항.md))
- 관련 일차: 14일차
- 날짜: 2026-12-20
- 상태: 한계 기록 (공식 문서 기준 설정 정리까지, UTM 화면에서의 시험은 수업 때)
- 깊이: L3

## 1. 가설과 목표

수업 자료의 가상 머신 3대(외부 Rocky, pfSense 방화벽, 내부 Rocky)를 맥의 UTM에서 같은 구조로 연결할 수 있는지 설정 항목을 공식 문서로 정리합니다. 성공 기준은 UTM 화면에서 항목마다 어디에 무엇을 입력하는지 문서 근거와 함께 적혀 있고, 문서로 정할 수 없는 부분이 따로 분리되어 있는 것입니다.

## 2. 환경

| 항목 | 내용 |
|------|------|
| 호스트 | Apple M5 Pro (arm64), macOS 27.2.1 |
| UTM | 4.7.5 (앱 정보에서 읽은 값) |
| UTM 안의 QEMU | 10.0.2. 앱 안의 `qemu-x86_64-softmmu` 실행 파일에서 읽은 값이며 `-netdev stream`의 unix 소켓 형식이 들어 있음 |
| 이미지 | [OVA 준비 기록](방화벽_OVA_맥_에뮬레이션_준비.md)에서 변환한 qcow2 4개 |
| 수업 자료의 구성 | pfSense 2.9.2 (NIC0 WAN, NIC1 LAN), 외부 Rocky 1대는 WAN 쪽, 내부 Rocky 1대는 LAN 쪽. 원래 VirtualBox 설정이며 WAN은 NAT 네트워크, LAN은 내부 네트워크 |

## 3. 공식 문서에서 읽은 설정 항목

읽은 날짜는 모두 2026-12-20이며 출처는 문서 끝 참고 자료에 있습니다.

| 주제 | UTM 문서의 내용 | 이 실습에서 쓰는 곳 |
|------|----------------|-------------------|
| 새 VM | 왼쪽 위 "+" 버튼으로 마법사를 엽니다 | 3대를 각각 만듭니다 |
| 드라이브 가져오기 | 드라이브 설정에서 가져오면 이미지가 `.utm` 묶음 안으로 복사되고 QCOW2로 변환됩니다 (이동식이 아니고 원본 raw가 아닐 때) | 이미 변환한 qcow2를 쓰는 경우에도 복사본이 생겨 원본은 안 바뀝니다 |
| 드라이브 추가와 삭제 | 맥에서는 왼쪽 "Drives" 아래 "New…"로 추가하고, 드라이브를 우클릭해 "Delete"로 지웁니다. 이동식이 아닌 드라이브를 지우면 데이터도 같이 지워집니다 | 마법사가 만든 기본 드라이브를 지우고 가져온 qcow2를 넣을 때 |
| 드라이브 인터페이스 | "기본값에서 바꿀 필요가 없다"고 안내합니다 | 수업 자료의 원본 디스크가 AHCI였으나 UTM 기본값을 먼저 시험해 봅니다 |
| 네트워크 모드 | Emulated VLAN은 새 VLAN을 만들어 이 VM을 연결, Shared Network는 호스트가 경로를 잡고 게스트가 호스트와 같은 VLAN을 씀(새 VM에 권장), Host Only는 공유 네트워크에서 인터넷만 막은 형태, Bridged는 호스트가 지정한 인터페이스와 2계층 브리지(고급 사용자용) | WAN 쪽과 LAN 쪽을 어떤 모드로 나눌지 아래 4절에서 정합니다 |
| 네트워크 카드 | 게스트가 보는 장치입니다. `virtio-net-pci`가 권장이지만 게스트에 드라이버가 더 필요할 수 있습니다 | 이 실습에서 부팅된 카드는 e1000입니다 (아래 4절) |
| 포트 포워딩 | QEMU 백엔드이고 Emulated VLAN일 때만 쓸 수 있습니다. 프로토콜, 게스트 포트, 호스트 포트를 넣고 주소는 비워 두는 것이 권장입니다 (비우면 호스트는 루프백 주소) | 호스트에서 내부 VM 22번에 접속할 때 |
| CPU 모델과 코어 | CPU 모델은 고급 용도 외에는 기본값을 권장합니다. 약한 호스트에서 강한 구조를 에뮬레이션할 때 기본 코어는 1개이고, 여러 코어를 강제하면 정확성이 보장되지 않습니다 | OVA 준비 때 Nehalem으로 Rocky 3대가 부팅되었으므로 그 값이 기록으로 남아 있습니다 |
| 사용자 지정 인수 | "디버깅 전용이며 앞으로 버전과의 호환은 보장하지 않는다"고 합니다. 맥에서는 "New…"로 한 줄에 인수 하나씩 넣습니다 | 4절의 예비안에서만 사용 |
| 시리얼 | 내장 터미널, TCP 클라이언트, TCP 서버, 맥 Pseudo-TTY 모드가 있습니다 | 콘솔 로그가 필요할 때 |

## 4. 연결 방식: 문서로 정할 수 있는 것과 없는 것

수업 자료의 가상 머신은 VirtualBox 설정이며 WAN은 NAT 네트워크, LAN은 내부 네트워크입니다. OVA 안 주석에 적힌 연결은 아래와 같습니다 (압축을 풀어 읽은 값).

| 가상 머신 | 네트워크 카드 | 연결 |
|-----------|--------------|------|
| pfSense | em0 (WAN) | NAT 네트워크 `pfs-wan-14` 10.14.14.10/24 |
| pfSense | em1 (LAN) | 내부 네트워크 `pfs-lan-14` 192.168.10.193/26 |
| remote Rocky | enp0s3 | `pfs-wan-14` 10.14.14.20/24 |
| inner Rocky | enp0s3 | `pfs-lan-14` 192.168.10.200/26 (+.201) |
| inner Rocky | enp0s8 | 호스트 전용 192.168.56.14/24 |

UTM 문서에서 읽은 네트워크 모드의 성격입니다.

| 모드 | 문서의 설명 | 이 랩에서의 쓰임 |
|------|-------------|-----------------|
| Emulated VLAN | VM마다 각자의 VLAN을 만듭니다 ("Different VMs will each have their own VLAN") | 서로 다른 VM을 같은 선에 이을 수 없으므로 WAN과 LAN에는 쓰지 않습니다 |
| Shared Network | 호스트가 경로를 잡고 게스트가 호스트와 같은 VLAN을 씁니다 | 맥과 같은 선이라 격리가 되지 않습니다 |
| Host Only와 호스트 네트워크 | 호스트 네트워크를 만들면 같은 네트워크를 고른 VM끼리 서로 보이고 맥과는 격리됩니다. QEMU 백엔드에서만 되며 DHCP는 없습니다 (환경설정의 Network, Host Networks) | WAN 선 `sc-wan`과 LAN 선 `sc-lan`을 각각 하나씩 만들어 씁니다 |
| Bridged | 호스트가 지정한 인터페이스와 2계층 브리지 | 집 네트워크에 노출되므로 쓰지 않습니다 |

정리한 구성입니다.

| 호스트 네트워크 | 연결하는 카드 |
|-----------------|---------------|
| `sc-wan` | pfSense 첫 번째 카드, remote |
| `sc-lan` | pfSense 두 번째 카드, inner 첫 번째 카드 |
| 관리용 | inner 두 번째 카드. 방식은 화면에서 정합니다 |

예비안은 사용자 지정 인수의 `-netdev stream` 소켓입니다. UTM 안 QEMU 10.0.2에 형식이 있고, 독립 QEMU 11.1.3에서 세 대 연결과 inner SSH 배너까지 확인했습니다([준비 기록](방화벽_OVA_맥_에뮬레이션_준비.md)). UTM 문서는 사용자 지정 인수를 디버깅 전용이라고 합니다.

독립 QEMU 시험에서 부팅된 장치 구성입니다: 머신 `pc`, CPU Nehalem, AHCI 디스크, NIC `e1000`. 가상 머신별 CPU와 메모리는 pfSense 2개와 2048MB, remote 1개와 1024MB, inner 2개와 2048MB입니다.

pfSense 콘솔의 주소 설정 메뉴(2번)가 보였으므로(OVA 준비 기록의 캡처), WAN 주소가 맞지 않으면 그 메뉴로 바꿉니다.

## 5. 기대 결과와 실제 결과

| 시험 | 기대 | 실제 | 일치 |
|------|------|------|------|
| UTM 안 QEMU의 `-netdev stream` unix 형식 | 있음 | 실행 파일에서 형식 문자열 확인 | 일치 |
| UTM 화면에서 마법사로 VM 생성 | 문서의 절차대로 | Emulate, 운영체제 기타, 부팅 장치 없음, 빈 디스크를 지우고 qcow2 가져오기로 3대 생성 | 일치 |
| 가져온 qcow2로 부팅 | 부팅 | 3대 부팅. 첫 부팅에서 Architecture 설정이 잘못되어 `requires an x86-64 CPU, but only detected an i686 CPU`가 나왔고 x86_64로 바꾸자 부팅 | 일치(설정 정정 후) |
| 호스트 네트워크로 VM 간 통신 | 같은 호스트 네트워크의 VM끼리 통신 | `sc-wan`: 재택 PC와 방화벽 WAN이 이웃 표에서 REACHABLE. `sc-lan`: 시험 서버에서 방화벽 LAN 192.168.10.193 ping 응답 | 일치 |
| 호스트 네트워크의 맥 격리 | 맥에서 닿지 않음 | 맥 브라우저에서 192.168.10.193 접속이 `ERR_ADDRESS_UNREACHABLE` | 일치 |
| Shared Network 카드 추가 | 맥과 같은 네트워크, DHCP | 카드에 192.168.64.x를 받고 맥에서 SSH 접속 | 일치 |
| 머신 종류별 NIC 이름 | OVA의 `enp0s3`와 같음 | Q35는 `enp0s1`, i440FX(`pc`)는 `ens2`. 저장된 프로필이 붙지 않아 프로필의 NIC 이름을 고침 | 불일치 |

## 6. 한계와 확인하지 못한 것

| 항목 | 내용 |
|------|------|
| 마법사 세부 화면 | 공식 문서의 마법사 설명은 Ubuntu 안내서 한 편뿐이며 "Virtualize"를 고르는 경로입니다. 이 실습은 x86을 에뮬레이션하는 "Emulate" 경로이고, 그 화면 순서는 실제 조작으로 확인했으나 공식 문서에는 없습니다 |
| 사용자 지정 인수 | `-netdev stream` 소켓 예비안은 사용하지 않았고 UTM 안에서는 시험하지 않았습니다. 문서가 디버깅 전용이라고 하므로 버전이 바뀌면 달라질 수 있습니다 |
| 성능 | x86 에뮬레이션이라 부팅이 느립니다. 속도는 측정하지 않았습니다 |

## 7. 재현 방법

1. UTM 4.7.5를 설치하고 변환한 qcow2를 준비합니다([준비 기록](방화벽_OVA_맥_에뮬레이션_준비.md)).
2. 환경설정에서 호스트 네트워크 `sc-wan`과 `sc-lan`을 만듭니다.
3. 3절 표의 순서대로 VM 3개를 만들고 4절의 연결표대로 카드를 붙입니다.
4. 통신이 안 되면 사용자 지정 인수의 `-netdev stream` 소켓으로 이어 봅니다.

## 8. 매핑

해당 없음 (환경 준비 기록).

## 9. 정리와 되돌리기

UTM에서 만든 VM은 목록에서 삭제하면 `.utm` 묶음과 복사된 디스크가 함께 지워지고, 저장소 밖의 변환본과 원본 OVA는 영향을 받지 않습니다.

## 참고 자료

읽은 날짜는 모두 2026-12-20입니다.

1. UTM 문서, 네트워크: https://docs.getutm.app/settings-qemu/devices/network/network/
2. UTM 문서, 포트 포워딩: https://docs.getutm.app/settings-qemu/devices/network/port-forwarding/
3. UTM 문서, 드라이브: https://docs.getutm.app/settings-qemu/drive/drive/
4. UTM 문서, QEMU 설정: https://docs.getutm.app/settings-qemu/qemu/
5. UTM 문서, 시리얼: https://docs.getutm.app/settings-qemu/devices/serial/
6. UTM 문서, 시스템: https://docs.getutm.app/settings-qemu/system/
7. UTM 문서, 기본: https://docs.getutm.app/basics/basics/ (새 VM 마법사는 "+" 버튼으로 연다)
8. UTM 문서, Ubuntu 안내서: https://docs.getutm.app/guides/ubuntu/ (Virtualize 경로의 마법사 순서)
9. UTM 문서, 환경설정(macOS): https://docs.getutm.app/preferences/macos/ (Host Networks)
10. UTM 문서, 스크립팅: https://docs.getutm.app/scripting/reference/ (`utmctl`과 AppleScript로 VM 생성과 시작이 가능함)
11. QEMU 문서, 실행 옵션: https://www.qemu.org/docs/master/system/invocation.html (`-netdev stream`)
