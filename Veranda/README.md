# Motocu · Auf der Veranda

Lio mit grünen Blattohren und Pip mit goldenen Ohren leben auf der Baumhausveranda. Die Szene beginnt von selbst. Wer eine Weile zusieht, kann beobachten, wann die beiden einander antworten, wann sie den Schmetterling verfolgen und wie sie sich nach dem Spielen ausruhen.

## Spielen

[Android-Spiel 0.3.0 herunterladen](../build/Motocu-0.3.0.apk) · [Version 0.2.0](../build/Motocu-0.2.0.apk) · [Frühere Beobachtungsdemo 0.1.0](../build/Motocu-0.1.0.apk)

### Das erste Regenlied

1. Schalte bei Bedarf rechts oben den Ton ein. Alle Schritte sind auch stumm sichtbar.
2. Tippe auf **Vormachen**, wähle **Lio** und **Regenlied**. Spiele auf den beiden Schalen drei Töne, etwa **Tief · Hoch · Tief**. Die Pausen zwischen den Tönen gehören zum Rhythmus.
3. Schau Lio zu. Nach seinem Versuch hast du neun Sekunden Zeit für **Lio loben**. Das geht einmal pro Aufführung und erhöht die Chance, dass Lio beim nächsten Regen von sich aus spielt.
4. Achte auf Pip. Schaut Pip die ganze Zeit zu und kennt das Ritual noch nicht, probiert Pip es anschließend selbst aus. Im Steckbrief unter **Album** siehst du die Folge, von wem sie stammt, wie oft Pip geübt hat, wie oft Pip von selbst begonnen hat und wie viel Lob es dafür gab.
5. Tippe auf **Sonne** und später auf **Regen**, um das Wetter zu wechseln. Die beiden entscheiden selbst, ob sie spielen. Ein hungriges oder müdes Moosflaum kann zuerst essen oder schlafen. Auch ohne Eingriff wechselt das Wetter.

Beim **Sonnentanz** kombinierst du Hüpfen und Winken. Jedes Moosflaum erinnert sich an ein Regenlied und einen Sonnentanz. Eine neue Vorführung mit anderer Folge oder anderem Tempo ersetzt das bisherige Ritual und dessen Zähler nur beim ausgewählten Moosflaum. Wer bereits eine eigene Version kennt, behält sie beim Zuschauen.

### Pflege und Einrichtung

Tippe auf **Lio oder Pip**, auf das kleine Bild über dem Kopf oder auf ein Porträt oben links. Im Steckbrief erzählt jedes Moosflaum etwas über sich. Solange du liest, bleibt die Zeit stehen. Tippe auf das Kreuz oder neben die Karte, um wieder zuzusehen.

Die vier Balken zeigen, wie gut es dem Moosflaum geht. Fällt ein Wert unter die Hälfte, zeigt eine Gedankenblase den stärksten Wunsch. Im Steckbrief leuchtet die passende Zeile goldgelb. Tippe auf die Zeile, um zu helfen.

| Bild | Wunsch | Deine Aktion |
| --- | --- | --- |
| Erdbeere | Hunger | Mit einer Beere aus dem Korb füttern |
| Mond | Müdigkeit | Zum Schlafplatz begleiten |
| Falter | Spielspaß | Gemeinsam einen Falter jagen |
| Herz | Nähe | Das Moosflaum streicheln |

**Sammelt Herzen für die Veranda.** Erfüllst du einen angezeigten Wunsch, bekommst du ein Herz, sobald die Aktion abgeschlossen ist. Andere Aktionen füllen den jeweiligen Balken ebenfalls. Alle drei Herzen wächst ein neuer Blumenschmuck am Geländer. Bei 15 Herzen blühen alle fünf Stellen. Unter **Veranda** kannst du ab einem gemeinsamen Herz Mooskissen aufstellen. Darauf erholen sich die beiden schneller. Mit drei Herzen kommt eine leuchtende Eichellaterne hinzu. Die Herzen bleiben beim Einrichten erhalten. Mit **Kuscheln** kannst du die beiden zusammenbringen, sobald sie Zeit haben. Manchmal suchen sie auch selbst die Nähe des anderen.

Auch die Veranda reagiert auf Berührungen. Tippe auf den Erdbeerkorb, um das hungrigste verfügbare Moosflaum zu füttern. Der Falter lädt zum Spielen ein. Ein Tipp auf die Schale lässt sie klingen und lädt die beiden zum Trommeln ein.

Rechts oben schaltest du den Ton ein oder pausierst das Spiel. An der Tastatur funktionieren M und die Leertaste. Escape schließt die offene Karte. Beim ersten Start ist der Ton aus.

### Spielstand

Das Spiel übernimmt die Herzen aus 0.2.0. Es speichert Bedürfnisse, Herzen, Vorlieben, Rituale, Lob, gemeinsame Kuschelmomente, Wetter, Einrichtung und Ton lokal in `user://friendship.cfg`. Gespeichert wird bei wichtigen Aktionen, etwa alle zehn Spielsekunden und beim Wechsel in den Hintergrund. Angefangene Bewegungen und das Zeitfenster zum Loben werden beim Neustart nicht fortgesetzt. Während der Abwesenheit sinken keine Werte. Im Browser hängt die Aufbewahrung der Daten vom verwendeten Browserprofil und der Adresse ab.

## Weitere Möglichkeiten zum Starten

- **Film** – [45 Sekunden auf der Veranda](Moosflaum.mp4) zeigen die frühere Demo im Hochformat mit Ton. Für den Film sind die Schalter ausgeblendet.
- **Simulation** – Die erzeugte Datei `build/Moosflaum.html` enthält die Szene einschließlich Engine und Grafiken. Sie benötigt einen aktuellen Browser mit WebGL 2, WebAssembly und DecompressionStream. Die Anwendung braucht keinen Spielserver. Falls der Browser lokale Dateien sperrt, lässt sich die Datei über einen statischen Webserver ausliefern.
- **Godot** – `project.godot` in Godot 4.7.2 öffnen und F5 drücken.

## Was schon lebt

Beide Wesen haben einen eigenen Rhythmus. Bewegung kostet Energie. Hunger führt zum Erdbeerkorb, Müdigkeit zu einem Nickerchen. Pip springt schneller und interessiert sich häufiger für den Falter. Bei einer Begrüßung oder einem ersten Schlag auf die Schale kann das andere Wesen antworten. Beim Schlafen und Essen bleibt es ungestört. Nach der gemeinsamen Anfangsszene entstehen die Abläufe aus den aktuellen Bedürfnissen und Zufallsentscheidungen.

Die Figuren verwenden je neun handlungsabhängige Einzelbilder. `moosflaum.gd` steuert Entscheidungen, Schritte, Blickrichtung und Körperposen. `veranda.gd` platziert die Figuren und Gegenstände, wechselt das Bühnenbild je nach Fensterformat und zeichnet Regen, Tropfen, Lichtpunkte und Blätter. `sounds.gd` erzeugt die kurzen Töne lokal.

`controls.gd` zeichnet die Steckbriefe, Wunschblasen und Schaltflächen und verarbeitet Berührungen. `rituals.gd` koordiniert das Vormachen, Zuschauen, Üben und Loben. Die Eingabe speichert zwei Pausen zwischen 0,35 und 1,3 Sekunden in Schritten von 0,05 Sekunden. Neugier beeinflusst die Wiederholung, Spieltrieb die Falterjagd und Anhänglichkeit den Wunsch nach Nähe. Das Lernen folgt lokalen Regeln. Vererbung und Hausbau sind im [Spielkonzept](../Spielkonzept.md) beschrieben und für spätere Versionen vorgesehen.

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

Der Test simuliert drei Minuten mit festem Zufallsstartwert. Er prüft für beide Figuren alle sieben Verhaltensweisen, die Bühnenpositionen, das Auslösen von Schlägen und die Pause. Ein zweiter Durchlauf prüft die Steckbriefe, alle vier Aktionen, den Speicherstand und die Gegenstände. Die Lerntests prüfen außerdem die Übernahme eines alten Spielstands, das vollständige und unterbrochene Zuschauen, Lob, gemeinsames Kuscheln, Einrichtung und die selbstständige Wiederholung bei Regen. Der normale Webexport beginnt mit `build/index.html`. Das Skript `offline.py` erzeugt zusätzlich die eigenständige HTML-Datei und bindet die Lizenzhinweise der Engine ein.

[Godot-Lizenz](Godot-LICENSE.txt) · [Drittanbieterhinweise](Godot-COPYRIGHT.txt)

## APK für Android erstellen

Das Android-Profil erzeugt die Testversion 0.3.0 mit der Paketkennung `com.jeeickme1.motocu` für ARM-Geräte. In Godot die Exportvorlagen für 4.7.2 installieren und in den Editoreinstellungen den Java- und Android-SDK-Pfad hinterlegen. Der Export verwendet die vorgefertigte Android-Vorlage ohne Gradle.

Für die Signatur einen eigenen Keystore außerhalb des Projekts verwenden. Die Umgebungsvariablen `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` und `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` sicher bereitstellen. Updates über eine vorhandene Installation brauchen denselben Signaturschlüssel.

```sh
mkdir -p build
touch build/.gdignore
godot --headless --import
godot --headless --export-release Android
apksigner verify --verbose build/Motocu-0.3.0.apk
```

Die signierte Test-APK liegt im Ordner `build/` im Stammverzeichnis des Repositorys. Lokale Exporte in `Veranda/build/` und Signaturschlüssel bleiben außerhalb der Versionsverwaltung.
