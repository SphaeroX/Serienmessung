# Task_52: Lokaler MCP-Server für KI-Agenten, Version 1.12.0

## Ziel

In den Einstellungen lässt sich ein lokaler MCP-Server (Model Context Protocol) starten, der läuft, solange die App offen ist. Ein KI-Agent wie Claude Code auf einem PC im selben Netzwerk kann damit Studien (einfach/„normal“, Zeitaufnahme/„detailliert“, Schritt-Timer, mit Schritten und Wartemerkern) anlegen, ändern, kopieren und löschen sowie Gruppen als Linien aufbauen: Bereiche, Reihenfolge, Stationen (parallel, „jedes Teil“, ×n), Puffer und Transportbänder. Der Zugriffstoken lässt sich kopieren und als Text teilen (Adresse, Token und fertiger `claude mcp add`-Befehl), damit er auf dem PC gesetzt werden kann.

## Entscheidungen

- Nutzerwunsch, Vorbild ist sein Projekt InfluxDBWidget: Kern, HTTP-Transport, LAN-Adresse und Controller von dort übernommen (nur `dart:io`, keine neue Abhängigkeit). Token liegt statt in `flutter_secure_storage` in der App-Datenbank (`settings`, Schlüssel `mcpToken`), um keine Abhängigkeit hinzuzufügen; Einstellungen sind nicht Teil von Backups.
- Nur Android (`PlatformFeatures.mcpServer`), wie im Vorbild: iOS hält Sockets im Hintergrund nicht offen und verlangt eine Freigabe für das lokale Netzwerk.
- Grenze „keine Netzwerkaufrufe“ bleibt für ausgehende Verbindungen; der lokale Server ist die dokumentierte Ausnahme (`AGENTS.md`, `docs/project-brief.md`, Datenschutzerklärung). `INTERNET`-Berechtigung im Manifest.
- Zeiten werden über MCP weder gemessen noch bearbeitet. Video-Studien lassen sich nicht anlegen (Videodatei nötig), nicht im Modus ändern und nicht löschen; laufende Aufnahmen auch nicht löschen/umstellen. Moduswechsel einer Studie mit Zeiten braucht `deleteTimes: true` (der Agent soll den Nutzer fragen).
- `appVersion` stand noch auf 1.9.2 (in 1.10/1.11 vergessen); jetzt mit `pubspec.yaml` auf 1.12.0.

## Erkenntnisse für Folge-Agenten

- Code: `lib/mcp/` (domain: `mcp_server_core.dart`; data: `mcp_http_server.dart`, `lan_address.dart`, `mcp_token_store.dart`, `cyclescope_mcp_tools.dart`; platform: `screen_awake.dart`; presentation: `mcp_server_controller.dart`, `mcp_server_section.dart`). Tests spiegeln das unter `tests/mcp/`.
- Neue App-Funktionen, die ein Agent nutzen soll, als Tool in `buildCycleScopeMcpTools` ergänzen (über die Repositories, damit deren Regeln gelten) und die Kurzbeschreibung `cycleScopeMcpInstructions` aktuell halten.
- Nach einer Änderung werden nur `studyListProvider` und `groupListProvider` invalidiert; offene Detailbildschirme laden ihre Daten selbst und zeigen Änderungen erst nach erneutem Öffnen.
- Nicht am Gerät geprüft: Verbindung von Claude Code über WLAN zum Handy (Ende-zu-Ende), Verhalten in Netzen mit Client-Isolation (Gast-WLAN), Wakelock während des Servers.
