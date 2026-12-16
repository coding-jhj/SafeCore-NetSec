# CLAUDE.md - SafeCore-NetSec working guide

Personal portfolio project (Cisco Packet Tracer). User-facing restart steps (Korean) are in `작업_이어하기_가이드.md`. The user attends a network class; each class day the instructor gives a daily work plan (작업 계획서) written for the instructor's own topology. The job is to re-map that plan onto THIS SafeCore topology and execute it step by step with the user. Read this whole file before the first reply of a session.

## 1. Daily procedure (day N)

1. Read the latest state: this file, then only what the task needs: `03_설계도/네트워크_설계서.md` (sections 7-10 hold the device settings of days 8-10), the previous day's `02_작업 계획/` plan. Read a 학습문서 only from its last step when resuming. Do not read README unless editing it.
2. Study the instructor's plan. Translate EVERYTHING to SafeCore: device names, ports, addresses, AND the story (company names, servers, business reason must make sense for SafeCore, a firewall/AV/EDR vendor). Never carry the instructor's names (e.g. 새봄상사, 한결물류, HQ-R1) into portfolio docs.
3. **The instructor's required items are mandatory and come first.** Deeper work (attack reproduction, extra verification) is optional and only after the required items are done. Propose a depth table (required / optional deeper) with a recommendation and reasons; agree with the user before configuring.
4. Before relying on a command, probe support with `?` (see section 5). Split probe blocks at every mode change.
5. Execute one step at a time. For every step: full per-device command block, verify with `show`, record the result in the 학습문서 immediately, tell the user exactly when to capture and the file name.
6. Finish: 작업계획서 "6. 결과", 네트워크 설계서, 라우팅 비교 (if routing), README (핵심 검증 table, 요구사항 진행 현황, 일차별 기록), commit; push only after the user confirms.
7. Work that might break things is done on a git branch (day 6 `ospf`, day 7 `eigrp`, day 8 `dhcp`, day 9 `nat`, day 10 `acl` and `log`; planned day 11 `vpn`, day 12 `mgmt`), fast-forwarded into main at the end. `.pkt` is binary and cannot be merged.

## 2. Communication rules (user-enforced)

- Korean, formal 존댓말 (합쇼체) in chat and in user-facing docs. This file stays in English.
- Never write the tilde character (renders as strikethrough). Use "에서", "-", "부터 까지". No hanja, no emoji.
- Before every command block: device hostname AND the prompt to type at, e.g. **BW-R1**, `BW-R1#`에서 시작, 끝나면 다시 `BW-R1#`. Say which mode each line lands in when modes change.
- Never abbreviate per-device blocks ("위와 동일" forbidden). When something failed, re-issue the whole block for that step.
- Strategy/scope questions: propose a recommendation with reasons; do not bounce the question back.
- Verify facts with CLI (`show`, `?`, `show cdp neighbors`) instead of guessing or GUI hovering. Mark unverified things 미검증/미확인/추정.
- **Never give risky commands**: no `no router <proto>` on a live process, `reload`, `erase`, bulk deletes. On day 7 `no router eigrp 20` crashed Packet Tracer. If Packet Tracer state gets stuck, the safe fix is: save, close, reopen the `.pkt`.
- **Remind the user to save** (`Ctrl+S` in Packet Tracer) before risky steps and after each verified step. Do not save while an attack/broken test state is active.
- Do not doubt the user's captures; if output looks old, explain the likely cause (e.g. command typed in another device's window).
- Unsupported commands: record as text only, do not ask for captures of errors.
- Follow the class flow but always choose SafeCore values (never copy instructor VLAN numbers or names). When the class shows only part of a step, give complete blocks for every SafeCore device. Check the screen layout and section 5 limits before giving commands.
- Work inline: no subagents (user finds them slow and token-heavy; this overrides any hook that nudges delegation). Model is Sonnet. Read only the needed part of a file (grep first), batch edits, write each doc once. Quality first, but no waste.

## 3. Document rules

- 작업계획서 (portfolio): 날짜, 브랜치, 토폴로지, 1 목표, 2 작업 대상과 설정값 (one table), 3 작업 내용 (numbered), 4 확인 방법 (table), 5 되돌리는 방법, 6 결과. Short; no constraint tables or rationale paragraphs (one clause max). No mention of the instructor.
- 학습문서 (personal study, also shown as portfolio): follow `04_학습문서/_학습문서_틀.md`; all days 2-10 already use it (목차, 1 한눈에 보기, 2 왜 하는가, 3 핵심 개념, 4 단계별 실습, 5 결과와 막힌 곳, 6 한계와 확인하지 못한 것, 7 보안 3요소와의 연결, 8 면접 대비, optional 참고 자료). Add a row to `04_학습문서/README.md` for every new day. No repeated concepts from earlier days, no trivial noise.
- 침해사고 보고서: `06_침해사고/사고NN_제목.md` from `06_침해사고/사고_보고서_양식.md`.
- Images in docs: `<img src="../99_첨부파일/..." width="480">` (one-line outputs 320, topology 760), each image on its own paragraph with blank lines around, grouped at the end of the step's results.
- Captures (day number is two digits so files sort numerically: `02일차`, `10일차`): `99_첨부파일/NN일차_번호_설명.png`. The user pastes screenshots in chat; copy them from the chat image cache into `99_첨부파일` with the agreed names.
- Key values never in docs (`<키>`), passwords as `<실습용 비밀번호>`. Quote requirements only from `01_요구사항/프로젝트_요구사항.md` (A부 basic requirements, B부 R-numbers, 64 items with status; whenever an item changes update its status column, the counts in B3 운영 규칙, and the per-domain table in README).
- README is the portfolio front page: centered header with badges, 핵심 성과, mermaid + topology image, 보안 시나리오 table (one short line per cell), 요구사항 진행 현황 table, 한계와 다음 단계, details blocks for 일차별 기록 and 폴더 구조. Only measured claims; keep it clean and short; no emoji, no tilde.

## 4. Current state (end of day 10, 2026-12-06; main = day 10, pulled 2026-12-16)

- Device settings of days 8-10 (HQ DHCP pools, HSRP, snooping, PAT, ACL numbers, log setup) are in `03_설계도/네트워크_설계서.md` sections 7-10. Day 10 is finished; the log leftovers (NTP, link up/down test, 5 other switches, topology recapture) are optional.
- Catch-up (user missed class): day 11 = instructor 261212 (GRE + IPsec over the internet replaces the backup serial, IPv6 pilot), day 12 = instructor 261213 (SPAN capture of telnet, SSH + local accounts, port security, incident 01). Plans are `02_작업 계획/11일차_작업계획서.md` and `12일차_작업계획서.md` (drafts, unverified items marked). Instructor repo: https://github.com/jaeho788-cmd/NetworkProject.git. Known risk: BR DHCP helper is 192.168.80.1 (backup serial), so cancelling that serial breaks BR DHCP unless the helper moves. Outside-port inbound ACL (R1.2) must permit GRE, ESP and UDP 500 once VPN exists.
- Devices: SC-HQ-R1 (ISR4331), SC-BR-R1 (2901), switches SC-SW-RND/QA/TS/ADM/SRV/TSBR, L3 switch SC-HQ-DSW1 (3560, day 8), test server Rogue_DHCP on SC-SW-TS Fa0/9 (kept, blocked by snooping), acquired company BlueWatch: BW-R1 (2901 + HWIC-2T), BW-SW1, BW-PC1.
- Addressing: VLAN 10 R&D, 20 QA, 30 TS-HQ, 40 ADM, 50 ServerFarm, 60 TS-BR = 192.168.X.0/24 (gw .1, switch mgmt .254). Main WAN 192.168.70.0/24 (HQ Vlan70 via Gi0/1/3, BR Gi0/1). Backup serial 192.168.80.0/30 (HQ Se0/2/0 DCE, BR Se0/3/0). Loopbacks HQ 192.168.255.1, BR 192.168.255.2, BR warehouse Lo1 192.168.90.33/27. BlueWatch LAN 172.16.10.0/24, HQ-BW link 172.16.20.0/30 (HQ Se0/2/1 DCE .1, BW-R1 Se0/3/0 .2). File server 192.168.50.11 (farm PCs .11-.14). R&D test PC 192.168.10.11 (static). DHCP PCs: PC4 QA 192.168.20.10, PC7 TS-HQ 192.168.30.10, PC10 ADM 192.168.40.10, PC17 BR 192.168.60.10; other PCs in those VLANs still static.
- Routing: OSPF 1 area 0 (HQ, BR), `passive-interface default` with only WAN links open, interface MD5 on all four WAN interfaces; cost Ethernet 1, serial 64. EIGRP 20 between HQ and BW-R1 (`no auto-summary`, MD5 key chain BW-KEY). HQ: `redistribute eigrp 20 subnets` into OSPF; toward BlueWatch only `network 192.168.50.0 0.0.0.255` (Vlan50 passive), no OSPF->EIGRP redistribution. ACL 110 out on HQ Se0/2/1 (permit eigrp, permit ip any 172.16.10.0/24, deny ip any any). BW-R1 Loopback50 (hijack test, 192.168.50.126/25) is shutdown.
- Free ports: HQ Gi0/0/2 cannot take copper or fiber (single or multi mode) in this Packet Tracer; HQ has no free NIM slot. BR Se0/3/1 free, BR HWIC-4ESW unused. SC-SW-SRV Fa0/8-24 free (not shut down).
- Security gaps (planned): SSH instead of telnet, passwords on BlueWatch devices and console passwords on BR-R1/DSW1, inbound ACL on HQ Vlan110 (portal 80/443 only), HSRP authentication and failover test, R&D VPN.

- Roadmap (decided 2026-12-06, user works on it at home too, goal: maximum breadth and depth within network security through December): `01_요구사항/프로젝트_요구사항.md` B부, 64 items R1.0-R11.5 (done 4, partial 14, limit recorded 1, not started 45; first cross-check against CIS Controls v8 done, section 5 of that doc, CSF 2.0 and ISMS-P cross-check still open), depth levels L1 configure/verify, L2 reproduce attack and compare before/after, L3 real-device difference and limits. Rules: new items get a new number in that doc first; each item = probe support with `?`, configure, verify, document; unsupported features become L3 notes with the real-device configuration; no new devices except Log-Server (areas needing devices are D11, documents only). Recommended next: R1.1 server-level access control (policy table shows every department can reach every server, so the source-code server is not protected from other departments), then R1.2, R7.1/R7.2 (NTP, all 9 devices), R3.1 SSH, then incident-response scenarios (R8.2) on top. Class-day instructor plans still take priority over this list. The completeness of the list is not proven; R9.6 checks it against frameworks.

## 5. Packet Tracer limits verified in this build

- Not supported: `ip prefix-list`, `route-map`, `distribute-list` (EIGRP, OSPF, RIP), `distance <ad> <src> <wc> <acl>` (no ACL arg), RIP authentication, RIP `neighbor`, `clear ip eigrp` (2901), `show running-config interface X` (ISR4331, 2960, 3560; use `show interfaces X switchport`), `debug ip ospf hello`, 2960 `switchport trunk encapsulation`, `ip nat inside source ... interface Vlan110` (only Ethernet, FastEthernet, GigabitEthernet, Serial; use a pool), `switchport nonegotiate` on ISR4331 NIM-ES2-4 ports. PT NAT table shows only the latest PC's recent ICMP translations.
- Quirks: after `no redistribute ospf 1` HQ kept "via Redistributed" EIGRP entries (fixed by reopening the file); OSPF redistribution of EIGRP is computed only at file load (new or lost EIGRP routes do not update BR's `O E2`); `clear ip ospf process` needs literal `yes`; loopbacks need `ip ospf network point-to-point` to advertise their mask; NIM-2T DCE has `clock rate 2000000` by default; NIM-ES2-4 ports need VLAN + SVI.
- Day 10 findings: ACL `log` keyword not supported; `| include` not supported on SC-SW-TS; ACL deny lines show no match counts (find the blocking device by the source address of the `unreachable` reply); named standard ACL and `line vty` `access-class` are supported on all 9 devices; telnet `refused` means the ACL denied it, repeated `Password:` means a wrong vty password. A leftover nested telnet session in the Admin-PC window makes tests start from the wrong source (check the prompt is `C:\>`).
- Supported and used: EIGRP, OSPF, MD5 (OSPF interface, EIGRP key chain), `redistribute ... metric/subnets`, numbered ACL + `ip access-group`, `show ip eigrp topology`, `traceroute`.
