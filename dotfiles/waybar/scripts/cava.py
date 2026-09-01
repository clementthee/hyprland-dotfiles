import subprocess
import os
import time
import sys

bars = [" ", "▂", "▃", "▄", "▅", "▆", "▇", "█"]

def is_playing():
    try:
        status = subprocess.check_output(
            ["playerctl", "status"], stderr=subprocess.DEVNULL
        ).decode().strip()
        return status == "Playing"
    except (subprocess.CalledProcessError, FileNotFoundError):
        return False

def get_ryzen_sink():
    try:
        output = subprocess.check_output("pactl list short sources", shell=True).decode()
        for line in output.splitlines():
            if "04_00.6.analog-stereo.monitor" in line:
                return line.split()[1]
    except subprocess.CalledProcessError:
        pass
    return "auto"

config_file = os.path.expanduser("~/.cache/cava_config")
process = None

while True:
    if not is_playing():
        if process:
            process.terminate()
            process = None
        print(" ", flush=True)
        time.sleep(2)
        continue

    if process is None or process.poll() is not None:
        ryzen_source = get_ryzen_sink()
        with open(config_file, "w") as f:
            f.write(f"[general]\nbars = 8\n"
                    f"[input]\nmethod = pipewire\nsource = {ryzen_source}\n"
                    f"[output]\nmethod = raw\nraw_target = /dev/stdout\n"
                    f"data_format = ascii\nascii_max_range = 7\n")
        process = subprocess.Popen(["cava", "-p", config_file], stdout=subprocess.PIPE)

    line = process.stdout.readline().decode("utf-8").strip()
    if line:
        output = "".join([bars[int(c)] for c in line.split(";") if c.isdigit()])
        print(output, flush=True)
    elif process.poll() is not None:
        process = None
