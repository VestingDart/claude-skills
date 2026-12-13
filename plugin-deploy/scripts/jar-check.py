#!/usr/bin/env python3
"""Prüft eine Plugin-JAR (Paper, Bukkit, Velocity, BungeeCord) vor dem Deploy.

Aufruf:
  jar-check.py <plugin.jar> [--java 21] [--mc 1.21.4] [--name VoidCore]

  --java  Java-Hauptversion auf dem Server (java -version dort). Prüft, ob der Bytecode läuft.
  --mc    Minecraft-Version des Paper-Servers. Prüft api-version aus plugin.yml / paper-plugin.yml.
  --name  erwarteter Plugin-Name. Prüft, ob die richtige JAR gebaut wurde.

Exit 0: keine Fehler (Warnungen möglich), 1: Fehler gefunden, 2: Aufruf falsch / Datei fehlt.
Liest nur, verändert nichts.
"""
import json
import re
import struct
import sys
import zipfile
from pathlib import Path

errors: list[str] = []
warnings: list[str] = []


def usage(msg: str) -> None:
    print(msg, file=sys.stderr)
    print(__doc__.split("\n\n")[1], file=sys.stderr)
    sys.exit(2)


def parse_args(argv: list[str]) -> dict:
    opts = {"jar": None, "java": None, "mc": None, "name": None}
    i = 0
    while i < len(argv):
        a = argv[i]
        if a in ("-h", "--help"):
            print(__doc__)
            sys.exit(0)
        if a in ("--java", "--mc", "--name"):
            if i + 1 >= len(argv):
                usage(f"{a} braucht einen Wert")
            opts[a[2:]] = argv[i + 1]
            i += 2
            continue
        if a.startswith("-"):
            usage(f"Unbekannte Option: {a}")
        if opts["jar"]:
            usage("Nur eine JAR auf einmal")
        opts["jar"] = a
        i += 1
    if not opts["jar"]:
        usage("JAR fehlt")
    return opts


def yaml_value(text: str, key: str) -> str | None:
    """Einfacher Top-Level-Wert aus YAML (reicht für name, version, main, api-version)."""
    m = re.search(rf"^{re.escape(key)}:\s*(.+?)\s*$", text, re.MULTILINE)
    if not m:
        return None
    return m.group(1).strip().strip("'\"")


def version_tuple(v: str) -> tuple:
    return tuple(int(p) for p in re.findall(r"\d+", v)[:3])


def main() -> None:
    opts = parse_args(sys.argv[1:])
    jar = Path(opts["jar"])
    if not jar.is_file():
        usage(f"Datei nicht gefunden: {jar}")

    # Falsches Gradle/Maven-Artefakt erwischt?
    if re.search(r"-(plain|sources|javadoc)\.jar$", jar.name):
        errors.append(f"{jar.name} ist kein lauffähiges Plugin-Artefakt (plain/sources/javadoc). "
                      "Die JAR aus shadowJar bzw. die ohne Zusatz nehmen.")

    try:
        zf = zipfile.ZipFile(jar)
    except zipfile.BadZipFile:
        usage(f"Keine gültige JAR/ZIP-Datei: {jar}")

    names = set(zf.namelist())

    # Plugin-Beschreibung finden
    kind = None
    meta: dict[str, str | None] = {}
    if "paper-plugin.yml" in names:
        kind = "Paper (paper-plugin.yml)"
        txt = zf.read("paper-plugin.yml").decode("utf-8", "replace")
        meta = {k: yaml_value(txt, k) for k in ("name", "version", "main", "api-version")}
        if "plugin.yml" in names:
            warnings.append("Sowohl paper-plugin.yml als auch plugin.yml enthalten. Paper nimmt "
                            "paper-plugin.yml; plugin.yml ist dann überflüssig oder veraltet.")
    elif "plugin.yml" in names:
        kind = "Bukkit/Paper (plugin.yml)"
        txt = zf.read("plugin.yml").decode("utf-8", "replace")
        meta = {k: yaml_value(txt, k) for k in ("name", "version", "main", "api-version")}
    elif "velocity-plugin.json" in names:
        kind = "Velocity (velocity-plugin.json)"
        try:
            data = json.loads(zf.read("velocity-plugin.json"))
        except json.JSONDecodeError as e:
            errors.append(f"velocity-plugin.json ist kein gültiges JSON: {e}")
            data = {}
        meta = {"name": data.get("name") or data.get("id"), "version": data.get("version"),
                "main": data.get("main"), "api-version": None, "id": data.get("id")}
        if data.get("id") and not re.fullmatch(r"[a-z][a-z0-9-_]{0,63}", data["id"]):
            errors.append(f"Velocity-Plugin-ID '{data['id']}' ist ungültig "
                          "(nur Kleinbuchstaben, Ziffern, - und _, beginnt mit Buchstabe).")
    elif "bungee.yml" in names:
        kind = "BungeeCord (bungee.yml)"
        txt = zf.read("bungee.yml").decode("utf-8", "replace")
        meta = {k: yaml_value(txt, k) for k in ("name", "version", "main")}
    else:
        errors.append("Keine Plugin-Beschreibung gefunden (paper-plugin.yml, plugin.yml, "
                      "velocity-plugin.json, bungee.yml). Für Velocity mit Annotation: wurde der "
                      "Annotation-Processor ausgeführt?")

    # Platzhalter, die beim Build nicht ersetzt wurden
    for key, val in meta.items():
        if val and re.search(r"\$\{|@[a-zA-Z.]+@", str(val)):
            errors.append(f"{key} enthält einen nicht ersetzten Platzhalter: {val} "
                          "(processResources / resource filtering prüfen)")

    if meta.get("version") and "SNAPSHOT" in str(meta["version"]).upper():
        warnings.append(f"Version {meta['version']} ist ein SNAPSHOT. Für den Live-Server eine "
                        "feste Version vergeben, damit klar ist, was läuft.")

    if opts["name"] and meta.get("name") and meta["name"] != opts["name"]:
        errors.append(f"Plugin heisst '{meta['name']}', erwartet war '{opts['name']}'.")

    # Main-Klasse vorhanden?
    main_cls = meta.get("main")
    if kind and not main_cls:
        errors.append("Keine main-Klasse angegeben.")
    elif main_cls:
        path = main_cls.replace(".", "/") + ".class"
        if path not in names:
            errors.append(f"main-Klasse {main_cls} ist nicht in der JAR ({path} fehlt).")

    # api-version gegen Server-Version
    if opts["mc"] and meta.get("api-version"):
        api, srv = version_tuple(meta["api-version"]), version_tuple(opts["mc"])
        if api and srv and api > srv[: len(api)]:
            errors.append(f"api-version {meta['api-version']} ist neuer als der Server "
                          f"({opts['mc']}). Paper lädt das Plugin nicht.")
    elif opts["mc"] and kind and kind.startswith(("Paper", "Bukkit")) and not meta.get("api-version"):
        warnings.append("Keine api-version gesetzt: Paper behandelt das Plugin als Legacy-Plugin.")

    # Bytecode-Version
    max_major, max_cls = 0, None
    for n in names:
        if not n.endswith(".class") or n.startswith("META-INF/versions/") or n.endswith("module-info.class"):
            continue
        head = zf.read(n)[:8]
        if len(head) < 8 or head[:4] != b"\xca\xfe\xba\xbe":
            continue
        major = struct.unpack(">H", head[6:8])[0]
        if major > max_major:
            max_major, max_cls = major, n
    java_needed = max_major - 44 if max_major else None
    if opts["java"] and java_needed:
        if java_needed > int(opts["java"]):
            errors.append(f"Bytecode braucht Java {java_needed} ({max_cls}), Server hat Java "
                          f"{opts['java']}. Fehler: UnsupportedClassVersionError beim Start.")

    # Server-API oder Adventure mit eingepackt?
    shaded = {
        "org/bukkit/": "Bukkit-API",
        "io/papermc/paper/": "Paper-API",
        "com/destroystokyo/paper/": "Paper-API",
        "com/velocitypowered/api/": "Velocity-API",
        "net/kyori/adventure/": "Adventure (bringen Paper und Velocity selbst mit)",
        "net/md_5/bungee/api/": "BungeeCord-API",
    }
    for prefix, what in shaded.items():
        if any(n.startswith(prefix) for n in names):
            errors.append(f"{what} ist in die JAR eingepackt ({prefix}). Abhängigkeit als "
                          "compileOnly / provided einbinden, sonst gibt es Klassenkonflikte.")

    # Ausgabe
    size_kb = jar.stat().st_size / 1024
    print(f"JAR:        {jar.name} ({size_kb:,.0f} KB)")
    print(f"Typ:        {kind or '-'}")
    for key in ("name", "id", "version", "main", "api-version"):
        if meta.get(key):
            print(f"{key + ':':<11} {meta[key]}")
    if java_needed:
        print(f"Java:       ab {java_needed} (Bytecode-Version {max_major})")

    if warnings:
        print("\nWarnungen")
        for w in warnings:
            print(f"  - {w}")
    if errors:
        print("\nFehler")
        for e in errors:
            print(f"  - {e}")
        sys.exit(1)
    print("\nKeine Fehler." if not warnings else "\nKeine Fehler, Warnungen ansehen.")


if __name__ == "__main__":
    main()
