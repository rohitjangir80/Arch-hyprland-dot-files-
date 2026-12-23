"""Stream GPU usage for the desktop widget without waking a suspended GPU."""
import glob
import os
import subprocess
import time


def read(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return ""


def intel_clients():
    # DRM file descriptors are often shared. Count each client only once.
    clients = {}
    for proc in glob.iglob("/proc/[0-9]*"):
        try:
            if os.stat(proc).st_uid != os.getuid():
                continue
            for fd in os.listdir(proc + "/fd"):
                try:
                    if not os.readlink(proc + "/fd/" + fd).startswith("/dev/dri/"):
                        continue
                except OSError:
                    continue
                fields = dict(line.split(":", 1) for line in
                              read(proc + "/fdinfo/" + fd).splitlines() if ":" in line)
                if fields.get("drm-driver", "").strip() != "i915":
                    continue
                key = (fields.get("drm-pdev"), fields.get("drm-client-id"))
                ticks = fields.get("drm-engine-render", "").strip().split()
                if key[1] and ticks and ticks[0].isdigit():
                    clients[key] = int(ticks[0])
        except OSError:
            continue
    return clients


def render_load(previous, current, elapsed):
    shared = previous.keys() & current.keys()
    if not shared or elapsed <= 0:
        return "-"
    busy = sum(max(0, current[k] - previous[k]) for k in shared)
    return str(min(100, round(100 * busy / elapsed)))


def nvidia_load(device):
    if not device:
        return "-"
    if read(device + "/power/runtime_status") in ("suspended", "suspending"):
        return "sleep"
    try:
        value = subprocess.check_output(
            ["nvidia-smi", "--query-gpu=utilization.gpu", "--format=csv,noheader,nounits"],
            stderr=subprocess.DEVNULL, text=True, timeout=1.5).splitlines()[0].strip()
        return value if value.isdigit() and int(value) <= 100 else "-"
    except (IndexError, OSError, subprocess.SubprocessError):
        return "-"


def main():
    device = next((d for d in glob.glob("/sys/class/drm/card[0-9]*/device")
                   if read(d + "/vendor") == "0x10de"), None)
    previous = {}
    last = time.monotonic_ns()
    while True:
        current = intel_clients()
        now = time.monotonic_ns()
        print(render_load(previous, current, now - last), nvidia_load(device), flush=True)
        last, previous = now, current
        time.sleep(2)


if __name__ == "__main__":
    main()
