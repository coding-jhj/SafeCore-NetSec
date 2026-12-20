# 리눅스 방화벽 컨테이너 실습 파일

[13일차 학습문서 단계 10](../../04_학습문서/13일차_학습문서.md)의 실습에 쓴 파일을 두는 폴더입니다. 파일은 수업에서 제공받은 것이라 이 저장소에는 올리지 않고 내 컴퓨터에만 둡니다(`.gitignore`로 제외).

## 필요한 파일 (저장소에 없음)

| 파일 | 역할 |
|------|------|
| `compose.yaml` | 컨테이너 3개(fw, web, attacker)와 네트워크 2개(outside, inside) 정의 |
| `fw-rules.sh` | fw 컨테이너에 넣는 `iptables` 규칙 |
| `fwlab-images.tar` | 이미지 2개(`fwlab:13`, `nginx:1.28-alpine`), linux/amd64 |
| `SHA256SUMS.txt` | 위 파일들의 SHA256 |

## 실행과 정리

```bash
cd configs/linux-fw
docker load -i fwlab-images.tar
docker compose up -d
docker compose ps
# 실습 후
docker compose down
```

## 재현할 때 알아둘 것

- 이미지가 linux/amd64라 arm64 맥에서는 Docker Desktop이 에뮬레이션으로 실행합니다. 실제 실행 결과와 관찰은 학습문서에 기록했습니다.
- 실행 전에 `shasum -a 256 -c SHA256SUMS.txt`로 파일이 바뀌지 않았는지 확인합니다.
