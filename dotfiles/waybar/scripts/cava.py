import subprocess
import os
import re

# 1. Función para encontrar el monitor de Ryzen dinámicamente
def get_ryzen_sink():
    try:
        # Buscamos específicamente tu hardware: pci-0000_04_00.6
        output = subprocess.check_output("pactl list short sources", shell=True).decode()
        for line in output.splitlines():
            if "04_00.6.analog-stereo.monitor" in line:
                return line.split()[1] # Retorna el nombre técnico
    except:
        return "auto"
    return "auto"

ryzen_source = get_ryzen_sink()

# Caracteres de las barras
bars = [" ", "▂", "▃", "▄", "▅", "▆", "▇", "█"]

config_file = os.path.expanduser("~/.cache/cava_config")
with open(config_file, "w") as f:
    f.write(f"[general]\nbars = 8\n"
            f"[input]\nmethod = pipewire\nsource = {ryzen_source}\n"
            f"[output]\nmethod = raw\nraw_target = /dev/stdout\n"
            f"data_format = ascii\nascii_max_range = 7\n")

process = subprocess.Popen(["cava", "-p", config_file], stdout=subprocess.PIPE)

while True:
    line = process.stdout.readline().decode("utf-8").strip()
    if line:
        output = "".join([bars[int(c)] for c in line.split(";") if c.isdigit()])
        print(output, flush=True)