import re

with open("StationCircle.unity", "r", encoding="utf-8") as f:
    content = f.read()

names = dict(re.findall(r"--- !u!1 &(\d+).*?m_Name: ([^\n]+)", content, re.S))
transform_to_go = dict(
    re.findall(r"--- !u!4 &(\d+).*?m_GameObject: \{fileID: (\d+)\}", content, re.S)
)
go_to_parent_transform = dict(
    re.findall(
        r"--- !u!4 &\d+.*?m_GameObject: \{fileID: (\d+)\}.*?m_Father: \{fileID: (\d+)\}",
        content,
        re.S,
    )
)

prefab_names = {}
prefab_parent_transform = {}

for b in content.split("--- !u!"):
    if b.startswith("1001 "):
        pid_match = re.match(r"1001 &(\d+)", b)
        if not pid_match:
            continue
        pid = pid_match.group(1)

        parent_match = re.search(
            r"m_TransformParent: \{fileID: (\d+)\}", b
        )
        if parent_match and parent_match.group(1) != "0":
            prefab_parent_transform[pid] = parent_match.group(1)

        name_mods = re.findall(
            r"propertyPath: m_Name\s+value: ([^\n]+)", b
        )
        for val in name_mods:
            val = val.strip()
            if val and not val.lower().startswith("npc_core"):
                prefab_names[pid] = val
                break
        if pid not in prefab_names and name_mods:
            prefab_names[pid] = name_mods[0].strip()


def resolve_name(block):
    go_match = re.search(r"m_GameObject: \{fileID: (\d+)\}", block)
    if go_match:
        go_id = go_match.group(1)
        if go_id in names:
            npc = names[go_id].strip()
            if npc.lower().startswith("npc_core") and go_id in go_to_parent_transform:
                parent_t = go_to_parent_transform[go_id]
                parent_go = transform_to_go.get(parent_t)
                if parent_go in names:
                    return f"{names[parent_go].strip()} ({npc})"
            return npc

    prefab_match = re.search(r"m_PrefabInstance: \{fileID: (\d+)\}", block)
    if prefab_match:
        pid = prefab_match.group(1)
        npc = prefab_names.get(pid, f"Prefab_{pid}")
        if npc.lower().startswith("npc_core") and pid in prefab_parent_transform:
            parent_t = prefab_parent_transform[pid]
            parent_go = transform_to_go.get(parent_t)
            if parent_go in names:
                return f"{names[parent_go].strip()} ({npc})"
        return npc

    return "Unknown"


with open("dialogue_dump.txt", "w", encoding="utf-8") as out:
    for b in content.split("--- !u!"):
        if "AmyMessage:" in b or "CreamMessage:" in b:
            npc = resolve_name(b)
            out.write(f"=== {npc} ===\n")

            for key in ("AmyMessage", "CreamMessage"):
                sec = re.search(rf"  {key}:\n(.*?)(?=\n  [a-zA-Z_]+:|\Z)", b, re.S)
                if sec:
                    msgs = re.search(
                        r"    messages:\n(.*?)(?=\n    [a-zA-Z_]+:|\Z)",
                        sec.group(1),
                        re.S,
                    )
                    if msgs and msgs.group(1).strip() != "[]":
                        out.write(f"  [{key}]\n")
                        out.write(msgs.group(1) + "\n")

print("Done! Saved to dialogue_dump.txt")
