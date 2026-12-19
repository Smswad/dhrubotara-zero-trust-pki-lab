#!/bin/bash
PASS="${1:-WrongPass123}"
TARGET="10.10.15.10"
USER="fakeattacker"
echo "[*] Target: ${USER}@${TARGET}:22"
echo "[*] Password payload: '${PASS}' (4 rapid attempts to trigger Fail2Ban maxretry=3)"
echo "------------------------------------------------------------"
python3 - "$USER" "$TARGET" "$PASS" << 'PYEOF'
import os, pty, select, subprocess, sys, time

user, host, pwd = sys.argv[1], sys.argv[2], sys.argv[3]
for i in range(1, 5):
    print(f"[Attempt {i}/4] Connecting to {user}@{host} ...", flush=True)
    master, slave = pty.openpty()
    cmd = [
        "ssh", "-o", "StrictHostKeyChecking=no", "-o", "UserKnownHostsFile=/dev/null",
        "-o", "PreferredAuthentications=password", "-o", "PubkeyAuthentication=no",
        "-o", "NumberOfPasswordPrompts=1", "-o", "ConnectTimeout=3",
        f"{user}@{host}", "exit"
    ]
    proc = subprocess.Popen(cmd, stdin=slave, stdout=slave, stderr=slave, close_fds=True)
    os.close(slave)
    out = b""
    sent = False
    deadline = time.time() + 5
    while time.time() < deadline:
        r, _, _ = select.select([master], [], [], 0.3)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                out += chunk
                if not sent and b"password:" in out.lower():
                    os.write(master, (pwd + "\n").encode())
                    sent = True
            except OSError:
                break
        elif proc.poll() is not None:
            break
    os.close(master)
    proc.wait()
    text = out.decode(errors="replace").strip().replace("\r", "")
    lines = [l for l in text.splitlines() if "Warning: Permanently added" not in l and "password:" not in l.lower()]
    summary = " | ".join(lines[-2:]) if lines else f"Exit code {proc.returncode}"
    print(f"    -> {summary}", flush=True)
    time.sleep(0.5)
PYEOF
