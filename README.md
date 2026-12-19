# Zero-Trust Two-Tier PKI & Post-Quantum Secure Communication Lab

An isolated 4-VM Public Key Infrastructure (PKI) and defense-in-depth communications lab built for **Dhrubotara Diagnostics Ltd.** (fictional clinical diagnostic network) as part of **CSE487: Cyber Security, Ethics and Law (Fall 2026, Track 2)** at East West University.

> **Demo Video:** [Watch Full Recorded Demonstration](https://drive.google.com/file/d/1x8xideshjRdtira6yjY1v3_wHdF9ea9t/view?usp=sharing)  
> **Final Report:** [CSE487_Team3_Track2_PKI_Final_Report.pdf](docs/CSE487_Team3_Track2_PKI_Final_Report.pdf)

---

## Architecture Overview

All services run inside an isolated VirtualBox NAT Network (`CSE487-Net: 10.10.15.0/24`) using reserved RFC 2606 `.test` domains and synthetic patient data.

![Isolated 4-VM Lab Architecture](docs/diagrams/fig2_lab_arch.png)

| VM | Role | IP / Hostname | Key Controls |
| :--- | :--- | :--- | :--- |
| **VM1** | `Dhrubotara-RootCA` | `10.10.15.5` (Air-gapped) | RSA-4096 offline trust anchor; powered off with NIC disconnected |
| **VM2** | `Dhrubotara-IssuingCA` | `10.10.15.11` (`crl.dhrubotara.test`) | OpenSSL CA, uncached HTTP CRL, root-only zero-port GTK3 `ca-console`, UFW (`22/80` only) |
| **VM3** | `CSE487-Server` | `10.10.15.10` (`portal` / `upload`) | Apache 2.4 TLS 1.3 (`X25519MLKEM768`), mTLS + live CRL, localhost-bound Signer/Verifier (`:8085`/`:8086`), UFW + Fail2Ban |
| **VM4** | `CSE487-Client` | `10.10.15.20` (`client.dhrubotara.test`) | Zero-Trust single-IP client simulating patients, branch staff (`serial=1003`), and Red Team (`http://redteam.org/`) |

---

## Key Features

* **Two-Tier OpenSSL PKI:** Air-gapped Root CA (10-year RSA-4096, `pathlen:1`) + online Issuing CA (5-year, `pathlen:0`) with strict `serverAuth` / `clientAuth` / document-signing KU & EKU profiles.
* **Post-Quantum Hybrid TLS 1.3 (EX3):** Apache 2.4 + OpenSSL 3.5.7 negotiating `X25519MLKEM768` with `TLS_AES_256_GCM_SHA384` and HSTS to mitigate *Harvest-Now, Decrypt-Later* threats.
* **Mutual TLS & Live CRL Revocation:** Replaced shared branch passwords with per-branch client certificates checked live against an uncached CRL (`SSLCARevocationCheck leaf`).
* **Tamper-Evident Pathology PDFs:** Server-isolated `lab-signer.key` (`chmod 600`) creates detached CMS/PKCS#7 (`.p7s`) signatures; the public `/verify/` portal flags even a single-digit PDF edit with a `digest failure`.
* **Zero-Port Native CA Console (`ca-console`):** Root-only GTK3 desktop app on VM2—no web admin panel exposed on the CA, passphrase passed strictly via `stdin`, zero listening network ports.
* **Active Red/Blue Defense:** Default-deny UFW firewalls, `127.0.0.1`-bound Python backends, Fail2Ban `sshd` jail (`maxretry=3`), and a 5-script isolated `redteam.org` attack harness.

---

## Recorded Demonstration Timestamps

| Time | Demonstration / Test Case |
| :--- | :--- |
| `09:44 – 12:28` | **TC-01:** Unified Security Portal & Post-Quantum TLS 1.3 (`X25519MLKEM768`) |
| `16:02 – 17:28` | **TC-11:** Authentic Signed PDF Verification (`/verify/` Green VERIFIED) |
| `17:29 – 18:43` | **TC-12:** Tampered PDF Detection (SHA-256 `digest failure`) |
| `21:30 – 22:19` | **TC-05:** Attack 1 — mTLS No-Cert Request Denied |
| `22:20 – 22:46` | **TC-07:** Attack 2 — Revoked Cert (`serial=1000`) Replay Denied via CRL |
| `22:47 – 23:08` | **TC-09:** Attack 3 — Legacy TLS 1.1 Downgrade Blocked |
| `23:09 – 24:46` | **TC-14:** Attack 4 — UFW Port Probe & Zero-Port CA Console Proof |
| `24:47 – 29:16` | **TC-16:** Attack 5 — SSH Brute-Force Detection & Fail2Ban IP Jail |

---

## Validation Summary (16 / 16 Test Cases Passed)

* **Chain & Trust:** Valid chain + PQ-TLS 1.3 (`TC-01`), untrusted Rogue CA rejected (`TC-02`), hostname/SAN mismatch rejected (`TC-03`).
* **Misissuance & mTLS:** Wrong EKU `clientAuth`-as-`serverAuth` rejected (`TC-04`), missing client cert denied (`TC-05`).
* **Expiry & Revocation:** Expired cert rejected (`TC-06`), revoked `serial=1000` rejected (`TC-07`), 30-day expiry warning triggered (`TC-08`).
* **Downgrade:** TLS 1.1 refused (`TC-09`), weak `AES128-SHA` cipher refused (`TC-10`).
* **Document Signing:** Genuine PDF verified (`TC-11`), altered PDF caught (`TC-12`), revoked signer flagged (`TC-13`).
* **Hardening & AI Threat:** UFW blocked backend/CA ports (`TC-14`), AI voice-impersonation role-play blocked (`TC-15`), Fail2Ban jailed SSH brute-force (`TC-16`).

---

## Team 3 (CSE487 Section 2)

* **Shahil Mahmud Swad** — Lab Lead, 4-VM PKI & Hardening, All Web & Native UIs (`portal`, `/issuer/`, `/verify/`, `redteam.org`, `ca-console`)
* **Shahriar Haque** — Threat Modeling (STRIDE, Attack Trees), Risk Register & Red/Blue Testing
* **Md. Saiful Islam Emon** — Certificate Policy, CRL Lifecycle & QA Verification
* **Robayet Meherab** — Legal Compliance (2026 Bangladesh Acts), Standards Gap Analysis & AI Threat Governance
* **Nasrullah Sijan** — Ethical Analysis (Eid-Eve Key Compromise), Adaptation Plan & Diagrams

---

## Scope & Safety Note

This repository contains **sanitized configurations, source code, documentation, and synthetic test evidence only**. No private keys, passphrases, real personal records, or production certificates are included. All testing was performed solely against self-owned isolated virtual machines using `.test` domains.