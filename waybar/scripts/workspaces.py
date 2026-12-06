#!/usr/bin/env python3
import json
import subprocess

def run(cmd):
    result = subprocess.run(cmd, capture_output=True, text=True)
    return json.loads(result.stdout)

def get_data():
    monitors = run(["hyprctl", "monitors", "-j"])
    workspaces = run(["hyprctl", "workspaces", "-j"])

    monitor_map = {}
    monitor_order = []

    for mon in sorted(monitors, key=lambda m: m["id"]):
        name = mon["name"]
        monitor_map[name] = {
            "active": mon["activeWorkspace"]["id"],
            "workspaces": [],
            "index": len(monitor_order) + 1,
        }
        monitor_order.append(name)

    for ws in sorted(workspaces, key=lambda w: w["id"]):
        mon_name = ws["monitor"]
        if mon_name in monitor_map:
            monitor_map[mon_name]["workspaces"].append(ws["id"])

    parts = []
    for mon_name in monitor_order:
        info = monitor_map[mon_name]
        label = f'<span foreground="#2d4a7a">M{info["index"]}:</span>'
        ws_labels = []
        for ws_id in info["workspaces"]:
            if ws_id == info["active"]:
                # Bright white dot + bright blue number, larger
                ws_labels.append(f'<span foreground="#c0caf5" font_weight="bold" font_size="large">●</span><span foreground="#7aa2f7" font_weight="bold">{ws_id}</span>')
            else:
                # Very dim, small hollow dot
                ws_labels.append(f'<span foreground="#2a3a5a" font_size="small">○{ws_id}</span>')
        parts.append(f"{label} " + " ".join(ws_labels))

    text = ' <span foreground="#1e2a3a">│</span> '.join(parts)
    output = {
        "text": text,
        "tooltip": "\n".join(
            f"Monitor {monitor_map[m]['index']} ({m}): active workspace {monitor_map[m]['active']}"
            for m in monitor_order
        ),
    }
    print(json.dumps(output), flush=True)

if __name__ == "__main__":
    get_data()
