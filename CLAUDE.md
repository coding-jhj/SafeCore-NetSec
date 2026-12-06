# CLAUDE.md - SafeCore-NetSec working guide

Personal portfolio project (Cisco Packet Tracer). User-facing restart steps (Korean) are in `작업_이어하기_가이드.md`. The user attends a network class; each class day the instructor gives a daily work plan (작업 계획서) written for the instructor's own topology. The job is to re-map that plan onto THIS SafeCore topology and execute it step by step with the user. Read this whole file before the first reply of a session.

## 1. Daily procedure (day N)

1. Read the latest state: this file, `README.md`, `03_설계도/네트워크_설계서.md`, the previous day's `02_작업 계획/` plan and `04_학습문서/` doc.
2. Study the instructor's plan. Translate EVERYTHING to SafeCore: device names, ports, addresses, AND the story (company names, servers, business reason must make sense for SafeCore, a firewall/AV/EDR vendor). Never carry the instructor's names (e.g. 새봄상사, 한결물류, HQ-R1) into portfolio docs.
3. **The instructor's required items are mandatory and come first.** Deeper work (attack reproduction, extra verification) is optional and only after the required items are done. Propose a depth table (required / optional deeper) with a recommendation and reasons; agree with the user before configuring.
4. Before relying on a command, probe support with `?` (see section 5). Split probe blocks at every mode change.
5. Execute one step at a time. For every step: full per-device command block, verify with `show`, record the result in the 학습문서 immediately, tell the user exactly when to capture and the file name.
6. Finish: 작업계획서 "6. 결과", 네트워크 설계서, 라우팅 비교 (if routing), README (핵심 성과, 보안 시나리오, 일차별 기록), commit; push only after the user confirms.
7. Work that might break things is done on a git branch (day 6 `ospf`, day 7 `eigrp`, day 8 `dhcp`), fast-forwarded into main at the end. `.pkt` is binary and cannot be merged.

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

## 3. Document rules

- 작업계획서 (portfolio): 날짜, 브랜치, 토폴로지, 1 목표, 2 작업 대상과 설정값 (one table), 3 작업 내용 (numbered), 4 확인 방법 (table), 5 되돌리는 방법, 6 결과. Short; no constraint tables or rationale paragraphs (one clause max). No mention of the instructor.
- 학습문서 (personal study): per step 목적 (one line), command block, short "왜 넣는가" table only for new commands, 결과 as dense bullets, 막힌 곳 as a compact table if needed. No repeated concepts from earlier days, no trivial noise. End with a short 면접 대비.
- Images in docs: `<img src="../99_첨부파일/..." width="480">` (one-line outputs 320, topology 760), each image on its own paragraph with blank lines around, grouped at the end of the step's results.
- Captures: `99_첨부파일/N일차_번호_설명.png`. The user pastes screenshots in chat; copy them from the chat image cache into `99_첨부파일` with the agreed names.
- Key values never in docs (`<키>`), passwords as `<실습용 비밀번호>`. Quote requirements only from `01_요구사항/프로젝트_계획서.md`.
- Only measured claims in README; keep 한계와 다음 단계 honest.

## 4. Current state (end of day 9, 2026-12-06)

- Branch `nat` = latest during day 9 (fast-forward into main when done). Day 8 state on main. Devices: SC-HQ-R1 (ISR4331), SC-BR-R1 (2901), switches SC-SW-RND/QA/TS/ADM/SRV/TSBR, L3 switch SC-HQ-DSW1 (3560, day 8), test server Rogue_DHCP on SC-SW-TS Fa0/9 (kept, blocked by snooping), acquired company BlueWatch: BW-R1 (2901 + HWIC-2T), BW-SW1, BW-PC1.
- Addressing: VLAN 10 R&D, 20 QA, 30 TS-HQ, 40 ADM, 50 ServerFarm, 60 TS-BR = 192.168.X.0/24 (gw .1, switch mgmt .254). Main WAN 192.168.70.0/24 (HQ Vlan70 via Gi0/1/3, BR Gi0/1). Backup serial 192.168.80.0/30 (HQ Se0/2/0 DCE, BR Se0/3/0). Loopbacks HQ 192.168.255.1, BR 192.168.255.2, BR warehouse Lo1 192.168.90.33/27. BlueWatch LAN 172.16.10.0/24, HQ-BW link 172.16.20.0/30 (HQ Se0/2/1 DCE .1, BW-R1 Se0/3/0 .2). File server 192.168.50.11 (farm PCs .11-.14). R&D test PC 192.168.10.11 (static). DHCP PCs: PC4 QA 192.168.20.10, PC7 TS-HQ 192.168.30.10, PC10 ADM 192.168.40.10, PC17 BR 192.168.60.10; other PCs in those VLANs still static.
- Routing: OSPF 1 area 0 (HQ, BR), `passive-interface default` with only WAN links open, interface MD5 on all four WAN interfaces; cost Ethernet 1, serial 64. EIGRP 20 between HQ and BW-R1 (`no auto-summary`, MD5 key chain BW-KEY). HQ: `redistribute eigrp 20 subnets` into OSPF; toward BlueWatch only `network 192.168.50.0 0.0.0.255` (Vlan50 passive), no OSPF->EIGRP redistribution. ACL 110 out on HQ Se0/2/1 (permit eigrp, permit ip any 172.16.10.0/24, deny ip any any). BW-R1 Loopback50 (hijack test, 192.168.50.126/25) is shutdown.
- Free ports: HQ Gi0/0/2 cannot take copper or fiber (single or multi mode) in this Packet Tracer; HQ has no free NIM slot. BR Se0/3/1 free, BR HWIC-4ESW unused. SC-SW-SRV Fa0/8-24 free (not shut down).
- Security gaps (planned): R&D isolation ACL (DSW1 now also routes between VLAN 20/30/40), BlueWatch per-server ACL (they can reach the whole server farm /24), SSH instead of telnet, passwords on BR and BlueWatch devices, inbound ACL on HQ Vlan110 (portal 80/443 only), R&D VPN.

- Day 8 (DHCP, HSRP, snooping): HQ DHCP pools QA/TS_HQ/ADMIN/TS_BRANCH/BLUEWATCH (exclude .1-.9 and .21-.254, hand out .10-.20). BR Gi0/0 helper 192.168.80.1 (backup serial, user choice). New SC-HQ-DSW1 (3560) Gi0/1 trunk to SC-SW-TS Fa0/24; SC-SW-TS Fa0/23 - SC-SW-ADM Fa0/24, Fa0/22 - SC-SW-QA Fa0/24 trunks (allowed VLAN lists, nonegotiate, native 999, VTP transparent). VLAN 100 NetMgmt (DSW1 192.168.100.1). HSRP groups 20/30/40: virtual .1, HQ-R1 .2 (Gi0/0/1, Vlan30, Vlan40), DSW1 .3; group 30 active on HQ-R1, 20/40 on DSW1, all preempt; DSW1 default routes to .20.2/.30.2/.40.2. DHCP snooping on TS/ADM/QA (vlan 20,30,40, trust Fa0/4, Fa0/4, Fa0/1) and TSBR (vlan 60, trust Fa0/1), `no ip dhcp snooping information option`. Rogue_DHCP server kept on SC-SW-TS Fa0/9 (blocked). Carried over (not done on day 8): BlueWatch relay (BW-R1 Gi0/0 helper 172.16.20.1, pool exists) and BW-SW1 snooping, HSRP authentication (top-level `standby ?` has no authentication; check `standby 30 ?`) and HSRP failover test, DSW1 passwords, unused-port check on RND/SRV/TSBR/BW-SW1, `show ip dhcp snooping` on ADM/QA/TSBR.
- Day 9 (internet, PAT, port forwarding): no HQ port for the ISP, so the server farm link (HQ Gi0/1/2 - SC-SW-SRV Fa0/5) is a trunk (VLAN 50,110, native 999; HQ side has no `nonegotiate`) and the internet circuit rides VLAN 110: ISP-R1 (2901, Gi0/0 203.0.113.1/28 on SC-SW-SRV Fa0/6, Gi0/1 198.51.100.1/24) and Customer-PC 198.51.100.10; HQ Vlan110 203.0.113.2/28 (`ip nat outside`). HQ: default route 203.0.113.1, Null0 routes for 192.168.0.0/16 and 172.16.0.0/16, OSPF `default-information originate` (BR got `O*E2 0.0.0.0/0`). PAT: ACL 30 (192.168.10/20/30/40/60.0/24) with pool OUT 203.0.113.2; inside Gi0/0/0, Gi0/0/1, Vlan30/40/50/70, Se0/2/0 (not BlueWatch Se0/2/1). Portal: Server-PT `Portal` 192.168.50.15 on SC-SW-SRV Fa0/7 (VLAN 50, existing farm PCs untouched), static NAT TCP 80 and 443 to 203.0.113.10. Verified: five department PCs ping 198.51.100.10, external http and https work, ftp/ping fail, tracert shows no 192.168 address. Found and fixed a day 8 miss: HQ Gi0/0/1 had stayed 192.168.20.1 (should be .2), which blackholed one of DSW1's three default routes. Not done: inbound ACL on the outside port, internet test during main WAN failure.
- Day 8 rules from the user: follow the class flow but always choose SafeCore values (never copy instructor VLAN numbers/names); when the class shows only part of a step, give complete blocks for every SafeCore device; check the screen layout and this file's limits before giving commands; study docs = concept + command + result, no filler.

## 5. Packet Tracer limits verified in this build

- Not supported: `ip prefix-list`, `route-map`, `distribute-list` (EIGRP, OSPF, RIP), `distance <ad> <src> <wc> <acl>` (no ACL arg), RIP authentication, RIP `neighbor`, `clear ip eigrp` (2901), `show running-config interface X` (ISR4331, 2960, 3560; use `show interfaces X switchport`), `debug ip ospf hello`, 2960 `switchport trunk encapsulation`, `ip nat inside source ... interface Vlan110` (only Ethernet, FastEthernet, GigabitEthernet, Serial; use a pool), `switchport nonegotiate` on ISR4331 NIM-ES2-4 ports. PT NAT table shows only the latest PC's recent ICMP translations.
- Quirks: after `no redistribute ospf 1` HQ kept "via Redistributed" EIGRP entries (fixed by reopening the file); OSPF redistribution of EIGRP is computed only at file load (new or lost EIGRP routes do not update BR's `O E2`); `clear ip ospf process` needs literal `yes`; loopbacks need `ip ospf network point-to-point` to advertise their mask; NIM-2T DCE has `clock rate 2000000` by default; NIM-ES2-4 ports need VLAN + SVI.
- Supported and used: EIGRP, OSPF, MD5 (OSPF interface, EIGRP key chain), `redistribute ... metric/subnets`, numbered ACL + `ip access-group`, `show ip eigrp topology`, `traceroute`.
