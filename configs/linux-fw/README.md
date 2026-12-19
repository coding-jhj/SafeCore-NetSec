# 13일차 리눅스 방화벽 실습 파일 (fwlab)

이 폴더를 그대로 USB 메모리에 복사해 학생에게 나눠 준다.

## 1. 파일

| 파일 | 크기 | 내용 |
|------|------|------|
| `fwlab-images.tar` | 38,918,144바이트 (37.12MiB) | 이미지 둘(`fwlab:13`, `nginx:1.28-alpine`), linux/amd64 |
| `compose.yaml` | 2,022바이트 | 컨테이너 셋(fw, web, attacker)과 네트워크 둘. 강의 저장소 원본과 같다 |
| `fw-rules.sh` | 2,241바이트 | fw 컨테이너에 넣는 `iptables` 규칙. 강의 저장소 원본과 같고 줄 끝은 LF다 |
| `SHA256SUMS.txt` | | 위 세 파일의 SHA256 |

## 2. 학생 사용법

(1) `compose.yaml`과 `fw-rules.sh`를 자기 저장소의 `configs/linux-fw/`로 복사하고, 그 폴더에서 아래를 입력한다.

```bash
docker load -i fwlab-images.tar
docker compose up -d
docker compose ps
```

(2) 끝나면 `docker compose down`을 입력한다.

(3) 그 사이의 절차는 작업 카드 작업 13-4, 13-5를 따른다.

## 3. 만든 정보

- 만든 날: 2026-12-19 02:05 KST. forge(Windows 11, x86_64)에서 강의 저장소 `docker/README.md` 3절대로 만들었다.
- 엔진: Docker Desktop 4.103.0, Engine 29.10.2(linux/amd64), Compose v5.8.1.
- 이미지 ID(sha256)와 아키텍처:
  - `fwlab:13`: `1c99c47035ecb269fb2dc6ad7e84bce349e6ca5288bbd216d167e11c0947242b`, amd64.
    - 들어간 것: Alpine 3.20.10, iptables v1.8.10 (nf_tables), Nmap 7.95.
  - `nginx:1.28-alpine`: `a8b39bd9cf0f83869a2162827a0caf6137ddf759d50a171451b335cecc87d236`, amd64.
  - 바탕 이미지 `alpine:3.20`: `d9e853e87e55526f6b2917df91a2115c36dd7c696a35be12163d44e6e2a4b6bc`, amd64.
    - tar에는 넣지 않았다. `fwlab:13` 안에 들어 있다.

## 4. 확인한 것(forge, 2026-12-19)

(1) 빠진 것 없이 들어 있는지: `docker save`로 만든 tar를 확인했다.
- 크기는 37.12MiB로, 12/17 강사 PC 실측 37.1MiB와 같다.
- 두 이미지 모두 linux/amd64다.

(2) 다시 넣어지는지: 이미지 둘을 지운 뒤 `docker load -i fwlab-images.tar`로 넣었다.
- 1.6초 걸렸다.
- 두 이미지가 같은 ID로 들어왔다.

(3) 컨테이너가 뜨는지: `compose.yaml`과 `fw-rules.sh`만 있는 사본 폴더에서 `docker compose up -d`를 입력했다.
- 2.2초 만에 컨테이너 셋(fw, web, attacker)이 모두 running이었다.
- fw 안에서 `/lab/fw-rules.sh`가 보였다.
- fw의 주소는 10.13.1.2와 10.13.2.2였다.

(4) 정리되는지: `docker compose down` 뒤 컨테이너와 fwlab 네트워크 둘이 남지 않았다.

## 5. 확인하지 못한 것

- 교실 PC와 다른 PC에서 `docker load`가 되는지.
- 이번에 다시 실행해 보지 않은 것: 규칙 넣기, 스캔, 순서 실험. 12/17 실측은 강의 저장소 `docker/README.md` 6절에 있다.
