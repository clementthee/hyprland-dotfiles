import subprocess
import json

def get_player_data():
    try:
        # Intentamos obtener la metadata de YouTube Music
        cmd = ["playerctl", "-a", "metadata", "--format", '{"text": "{{artist}} - {{title}}", "alt": "{{status}}", "class": "{{status}}"}']
        result = subprocess.check_output(cmd).decode("utf-8").strip()
        if not result:
            return json.dumps({"text": "", "class": "stopped"})
        return result
    except:
        # Si falla (no hay reproductor), devolvemos texto vacío
        return json.dumps({"text": "", "class": "stopped"})

print(get_player_data())