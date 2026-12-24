"""Read physical interface counters without counting VPN traffic twice."""
import json
import re
import subprocess
import time
from pathlib import Path

cpu = next((s.split(':', 1)[1].strip() for s in Path('/proc/cpuinfo').read_text().splitlines()
            if s.startswith('model name')), 'Processor')
cpu = re.sub(r'\d+th Gen |\(R\)|\(TM\)| @ .*', '', cpu)
gpu = 'NVIDIA'
try:
    for line in subprocess.check_output(['lspci'], text=True, timeout=2).splitlines():
        if 'NVIDIA' in line and ('VGA' in line or '3D controller' in line):
            gpu = line.split('[')[-1].split(']')[0].split(' /')[0]
except (OSError, subprocess.SubprocessError):
    pass
previous = None
while True:
    rx = tx = 0
    for line in Path('/proc/net/dev').read_text().splitlines()[2:]:
        name, data = line.split(':', 1)
        if (Path('/sys/class/net') / name.strip() / 'device').exists():
            fields = data.split()
            rx += int(fields[0])
            tx += int(fields[8])
    now = time.monotonic()
    rates = [0, 0] if previous is None else [max(0, (value-previous[i])/(now-previous[2]))
                                             for i, value in enumerate((rx, tx))]
    print(json.dumps([cpu, gpu, rates + [rx, tx]]), flush=True)
    previous = rx, tx, now
    time.sleep(1)
