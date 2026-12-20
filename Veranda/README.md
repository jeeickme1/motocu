# Motocu · Auf der Veranda

Lio mit grünen Blattohren und Pip mit goldenen Ohren leben auf der Baumhausveranda. Die Szene beginnt von selbst. Wer eine Weile zusieht, kann beobachten, wann die beiden einander antworten, wann sie den Schmetterling verfolgen und wie sie sich nach dem Spielen ausruhen.

## Spielen

[Android-Spiel 0.2.0 herunterladen](../build/Motocu-0.2.0.apk) · [Frühere Beobachtungsdemo 0.1.0](../build/Motocu-0.1.0.apk)

Tippe auf **Lio oder Pip**, auf das kleine Bild über dem Kopf oder auf ein Porträt oben links. Im Steckbrief erzählt jedes Moosflaum etwas über sich. Solange du liest, bleibt die Zeit stehen. Tippe auf das Kreuz oder neben die Karte, um wieder zuzusehen.

Die vier Balken zeigen, wie gut es dem Moosflaum geht. Fällt ein Wert unter die Hälfte, zeigt eine Gedankenblase den stärksten Wunsch. Im Steckbrief leuchtet die passende Zeile goldgelb. Tippe auf die Zeile, um zu helfen.

| Bild | Wunsch | Deine Aktion |
| --- | --- | --- |
| Erdbeere | Hunger | Mit einer Beere aus dem Korb füttern |
| Mond | Müdigkeit | Zum Schlafplatz begleiten |
| Falter | Spielspaß | Gemeinsam einen Falter jagen |
| Herz | Nähe | Das Moosflaum streicheln |

**Sammelt Herzen für die Veranda.** Erfüllst du einen angezeigten Wunsch, bekommst du ein Herz, sobald die Aktion abgeschlossen ist. Andere Aktionen füllen den jeweiligen Balken ebenfalls. Alle drei Herzen wächst ein neuer Blumenschmuck am Geländer. Bei 15 Herzen blühen alle fünf Stellen. Die Herzen bleiben pro Moosflaum auf dem Gerät gespeichert. Die Bedürfnisse beginnen beim nächsten Start wieder mit den Anfangswerten.

Auch die Veranda reagiert auf Berührungen. Tippe auf den Erdbeerkorb, um das hungrigste verfügbare Moosflaum zu füttern. Der Falter lädt zum Spielen ein. Ein Tipp auf die Schale lässt sie klingen und lädt die beiden zum Trommeln ein.

Rechts oben schaltest du den Ton ein oder pausierst das Spiel. An der Tastatur funktionieren M und die Leertaste. Escape schließt den Steckbrief. Das Spiel startet stumm.

## Weitere Möglichkeiten zum Starten

- **Film** – [45 Sekunden auf der Veranda](Moosflaum.mp4) zeigen die frühere Demo im Hochformat mit Ton. Für den Film sind die Schalter ausgeblendet.
- **Simulation** – Die erzeugte Datei `build/Moosflaum.html` enthält die Szene einschließlich Engine und Grafiken. Sie benötigt einen aktuellen Browser mit WebGL 2, WebAssembly und DecompressionStream. Die Anwendung braucht keinen Spielserver. Falls der Browser lokale Dateien sperrt, lässt sich die Datei über einen statischen Webserver ausliefern.
- **Godot** – `project.godot` in Godot 4.7.2 öffnen und F5 drücken.

## Was schon lebt

Beide Wesen haben einen eigenen Rhythmus. Bewegung kostet Energie. Hunger führt zum Erdbeerkorb, Müdigkeit zu einem Nickerchen. Pip springt schneller und interessiert sich häufiger für den Falter. Bei einer Begrüßung oder einem ersten Schlag auf die Schale kann das andere Wesen antworten. Beim Schlafen und Essen bleibt es ungestört. Nach der gemeinsamen Anfangsszene entstehen die Abläufe aus den aktuellen Bedürfnissen und Zufallsentscheidungen.

Die Figuren verwenden je neun handlungsabhängige Einzelbilder. `moosflaum.gd` steuert Entscheidungen, Schritte, Blickrichtung und Körperposen. `veranda.gd` platziert die Figuren und Gegenstände, wechselt das Bühnenbild je nach Fensterformat und zeichnet Regen, Tropfen, Lichtpunkte und Blätter. `sounds.gd` erzeugt die kurzen Töne lokal.

`controls.gd` zeichnet die Steckbriefe, Wunschblasen und Schaltflächen und verarbeitet Berührungen. Unterrichten, Vererbung und Hausbau sind im [Spielkonzept](../Spielkonzept.md) beschrieben und für spätere Versionen vorgesehen.

## Simulation testen und Webversion bauen

Im Ordner `Veranda` mit Godot 4.7.2 arbeiten. Für den Export werden die passenden Web-Exportvorlagen ohne Threads benötigt. Das optionale Verpackungsskript nutzt Python 3 mit der Standardbibliothek.

```sh
godot --headless --import
godot --headless --script res://test_veranda.gd
mkdir -p build
godot --headless --export-release Web
python3 offline.py
python3 -m http.server 8765 --directory build --bind 127.0.0.1
```

Der Test simuliert drei Minuten mit festem Zufallsstartwert. Er prüft für beide Figuren alle sieben Verhaltensweisen, die Bühnenpositionen, das Auslösen von Schlägen und die Pause. Ein zweiter Durchlauf prüft die Steckbriefe, alle vier Aktionen, den Speicherstand und die Gegenstände. Der normale Webexport beginnt mit `build/index.html`. Das Skript `offline.py` erzeugt zusätzlich die eigenständige HTML-Datei und bindet die Lizenzhinweise der Engine ein.

[Godot-Lizenz](Godot-LICENSE.txt) · [Drittanbieterhinweise](Godot-COPYRIGHT.txt)

## APK für Android erstellen

Das Android-Profil erzeugt die Testversion 0.2.0 mit der Paketkennung `com.jeeickme1.motocu` für ARM-Geräte. In Godot die Exportvorlagen für 4.7.2 installieren und in den Editoreinstellungen den Java- und Android-SDK-Pfad hinterlegen. Der Export verwendet die vorgefertigte Android-Vorlage ohne Gradle.

Für die Signatur einen eigenen Keystore außerhalb des Projekts verwenden. Die Umgebungsvariablen `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` und `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` sicher bereitstellen. Updates über eine vorhandene Installation brauchen denselben Signaturschlüssel.

```sh
mkdir -p build
touch build/.gdignore
godot --headless --import
godot --headless --export-release Android
apksigner verify --verbose build/Motocu-0.2.0.apk
```

Die signierte Test-APK liegt im Ordner `build/` im Stammverzeichnis des Repositorys. Lokale Exporte in `Veranda/build/` und Signaturschlüssel bleiben außerhalb der Versionsverwaltung.
