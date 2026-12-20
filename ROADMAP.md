# Motocu · Entwicklungsroadmap

**Spielbar ist [Version 0.9.0](build/Motocu-0.9.0.apk).** Auf der Veranda können die Flaums eine Zweierschaukel bauen und gemeinsam ausprobieren. Die [Spielanleitung](Veranda/README.md) beschreibt den Weg vom ersten Handgriff bis zur Einweihung. Als Nächstes sind das Badezimmer und die große Küche vorgesehen.

## Entwicklungsstand und nächste Schritte

Die Etappen unten beschreiben die ursprüngliche Planung. Die Arbeiten an den Laufwegen, eigenen Zimmern, dem Löschen von Spielständen und der erweiterten Persönlichkeit bleiben offen. Der [Ausbauplan](#ausbauplan-für-das-baumhaus) zeigt für jeden Anbau, was die Familie dort gemeinsam tun kann.

| Etappe | Umfang und Stand |
| --- | --- |
| 0.8.0-r4 | Spielstände im Hauptmenü löschen und Flaums über die sichtbaren Ausgänge von Szene zu Szene folgen |
| 0.8.0-r5 | Musikzimmer, Küche und Wintergarten beziehen und die Hintergrundmusik auf die Orte abstimmen |
| 0.8.1 | Teilweise enthalten. Persönlichkeit, Vertrauen, Favoriten und weitere Albumansichten bleiben offen. |
| 0.8.2 | Spielbar. Persönliche Geschenke, kleine Überraschungen, Familientraditionen und ein behutsamer Abschied |
| 0.9.0 | Spielbar. Erster Bauplatz, Holztransport, vier vorführbare Schritte und eine gemeinsam nutzbare Zweierschaukel |
| 0.9.1–0.9.3 | Badezimmer, Werkstatt, Kinderzimmer und erste Erweiterungen von Küche und Wintergarten |
| 0.9.4–0.9.5 | Klangdach, Duette, Atelier, Bibliothek, Spielplatz und Familienfeste |
| 0.9.6–0.9.7 | Über Leitern und Treppen weitere Ebenen erreichen, die Baumkrone erkunden und Nachbarn besuchen |
| 1.0.0 | Ein vollständiges Familienleben vom ersten gemeinsamen Ritual bis zur nächsten Generation durchspielen |

Das [Spielkonzept](Spielkonzept.md) gibt die Richtung für jeden Ausbau vor. **Was kann ich hier zum ersten Mal mit meinem Flaum erleben, und wie kann er mich später damit überraschen?**

## In Version 0.8.0 enthalten

### 0.7.1 · Wischen zwischen den Orten und erstes Tutorial

Wer in der freien Szene nach links wischt, gelangt zum nächsten Ort. Ein Wisch nach rechts führt zum vorherigen. Die Reihenfolge ist Veranda → Baumstube → Garten → Lichtung → Veranda. **Orte**, Zurück-Pfeil und Porträts bleiben erhalten. Die Kamera wechselt unabhängig von den Bewohnern. Ein Wisch öffnet keinen Steckbrief und löst keine Aktion aus. In geöffneten Menüs bleibt die Szene stehen.

**Erstes Tutorial.** Beim ersten Besuch der Veranda streicht eine kleine gezeichnete Hand einmal über eine freie Stelle. Am Bildrand erscheint kurz ein Stück der Baumstube. Wer selbst wischt, sieht sofort den Ortswechsel. Die Hilfe verschwindet auch von allein.

**Jedes Tutorial zeigt genau eine Handlung.** Ein sanft hervorgehobener Gegenstand, eine kurze Geste und die sichtbare Reaktion im Spiel reichen aus. Der Hinweis erscheint erst, wenn die Handlung möglich ist, und lässt sich überspringen. Das Spiel läuft weiter. Wer die Handlung schon selbst ausgeführt hat, bekommt dafür keinen automatischen Hinweis mehr.

**Spieltest.** Ohne Text und Ton im Hoch- und Querformat in den leeren Garten wischen, per Pfeil zurückkehren und einen Flaum antippen. Währenddessen wächst das Beet weiter und der Flaum bleibt an seinem Ort. Beim nächsten Besuch bleibt die Hand ausgeblendet.

### 0.7.2 · Hauptmenü, Spielstände, erster Flaum und Almanach

- Bei jedem App-Start zeigt das Hauptmenü die lokalen Spielstände mit Familienbild, Name und letztem Spielzeitpunkt. **Weiterspielen** öffnet die zuletzt aktive Familie. Durch Antippen eines der drei Plätze lässt sich eine andere Familie laden.
- **Neues Spiel** beginnt auf einem freien Platz. In einer Vorschau wählt der Spieler Name, Fellfarbe und Blattohren des ersten Flaums. Die gewählten Körpermerkmale passen zum Genpool. Kleidung bleibt jederzeit wechselbar.
- Der bisherige Spielstand aus 0.7.0 erhält beim ersten Start einen eigenen Platz. Bewohner, Erbanlagen, laufende Samenkapseln, Vorräte und Lernstände bleiben erhalten. Jede Familie hat ein eigenes Zuhause, Album und später ein eigenes Punktekonto. Überschreiben erfordert eine Bestätigung.

#### Ingame-Almanach

Ein **Buchsymbol** öffnet jederzeit die bebilderte Hilfe. Das Familienalbum erzählt die Geschichte der eigenen Flaums. Der Almanach erklärt die Spielwelt. Über große Bildkacheln lassen sich Orte, Gegenstände, Bedürfnisse, Fertigkeiten und das Familienleben auch ohne Lesen durchstöbern. In einem geöffneten Menü führt das Buch direkt zum passenden Eintrag. Beim Schließen kehrt man an dieselbe Stelle zurück.

Jeder Eintrag zeigt zuerst ein vertrautes Bild aus dem Spiel. Ein bis zwei einfache Sätze erklären, **warum** etwas passiert oder wozu ein Gegenstand dient. Über **Zeig es mir** lässt sich die kurze Geste noch einmal ansehen. Die Vorschau verbraucht keine Vorräte und löst keine Spielaktion aus. Jeder Spielstand merkt sich, welche Hinweise bereits gesehen oder übersprungen wurden.

| Ab Version | Was das Tutorial zeigt | Was der Almanach erklärt |
| --- | --- | --- |
| 0.7.2 · Hochbeet | Bei trockener Erde leuchtet die Gießkanne kurz auf. | „Deine Möhren brauchen Wasser zum Wachsen. Auch Regen gießt das Beet.“ |
| 0.7.2 · Lernen | Eine Hand tippt einmal auf die Schale. Der Flaum schaut hin. | „Ein Flaum lernt durch Zuschauen. Mit Übung spielt er das Lied immer öfter von selbst.“ |
| 0.7.3 · Hygiene | Bei Frust über Krümel führt eine kleine Spur von der Gedankenblase zum Besen. | „Manche Flaums stören sich schon an wenigen Krümeln. Nach dem Fegen fühlen sie sich wieder wohler.“ |
| 0.8.0 · Nachwuchs | Sobald die Punkte reichen, hebt sich das Ei im Nestmenü hervor. | „Mit deinen Punkten kannst du ein Ei bekommen. Im Nest wächst darin ein kleiner Flaum heran.“ |
| 0.8.1 · Lebensphasen | Im Album erscheint neben dem alten Porträt das neue Altersbild. | „Flaums verändern sich beim Älterwerden. Auch als Greis kann ein Flaum den Jungen seine Lieder zeigen.“ |
| 0.8.2 · Abschied | Auf Wunsch zeigt eine Blüte den Weg zur Erinnerungsseite. | „Wenn ein Flaum gestorben ist, darfst du traurig sein. Im Album kannst du seine Bilder wiedersehen.“ |

**Spieltest.** Eine bestehende Familie übernehmen, auf einem zweiten Platz einen kastanienfarbenen Flaum mit grünen Blattohren erstellen und die App neu starten. Beide Familien lassen sich unabhängig mit ihrem jeweiligen Fortschritt laden. Beim ersten trockenen Beet ohne Lesen die Gießkanne finden. Später über das Bild des Hochbeets die Erklärung zum Regen aufrufen und die Geste wiederholen. Dabei bleiben Beet und Vorräte unverändert.

### 0.7.3 · Gefühle, Hygienesinn und Folgen der Arbeit

Ein leerer Bedürfnisbalken verändert Gesicht, Ohrenhaltung und Verhalten. Die Gedankenblase zeigt die Ursache. Im Steckbrief gibt der Flaum einen kurzen Hinweis, was ihm helfen könnte. Die Reaktion soll auch ohne Ton und Lesekenntnisse verständlich sein.

| Auslöser | Sichtbare Reaktion | Was helfen kann |
| --- | --- | --- |
| Hunger oder Müdigkeit | Hängende Ohren, müder Blick, langsame Schritte | Essen oder ein Nickerchen |
| Lange wenig Nähe | Trauriger Blick, der Flaum sucht Gesellschaft | Streicheln oder gemeinsam spielen |
| Störender Schmutz oder wiederholter Misserfolg | Frustriertes Schnauben, gerunzelte Stirn, abgebrochener Versuch | Gemeinsam aufräumen, etwas vormachen oder pausieren |
| Anhaltender Frust und weitere Aufforderungen | Wütender Blick, Aufstampfen, der Flaum zieht sich zurück | Abstand geben und später erneut fragen |

**Hygienesinn ist individuell.** Die Sauberkeit gehört zum Ort, die Empfindlichkeit zum Flaum. Miri kann sich über Krümel ärgern und selbst zum Besen greifen, während Pip im selben Raum noch zufrieden spielt. Nach dem Aufräumen klingt der Frust allmählich ab.

**Arbeit verändert den Tagesablauf.** Beim Gärtnern, Kochen und Putzen steigen Hunger und das Bedürfnis nach Nähe, der Spielspaß sinkt. Dauer und Anstrengung bestimmen die Stärke. Wer nur zuschaut, trägt diese Belastung nicht. Ein Flaum kann die nächste Aufgabe verschieben, essen, spielen oder Nähe suchen. Erholt er sich, entscheidet er erneut, was er tun möchte.

**Spieltest.** Zwei unterschiedlich reinliche Flaums in derselben unordentlichen Stube beobachten. Einer spült ab, der andere schaut zu. Nur der arbeitende Flaum bekommt zusätzlich Hunger und verliert Spaß und Nähe. Nach Essen und gemeinsamem Spiel entspannt er sich und kann wieder helfen.

### 0.8.0 · Fortschrittspunkte, Eier und Familienalbum

1. Wer Bedürfnisse erfüllt, einem Flaum etwas beibringt oder einen gemeinsamen Meilenstein erreicht, erhält **Fortschrittspunkte**. Das Nest zeigt den Punktestand und wie viel bis zum nächsten Ei fehlt. Schon mit einem einzelnen Flaum lässt sich das erste Ei verdienen. Die bisherigen Herzen für Einrichtung und Blumen bleiben erhalten.
2. Der Spieler löst Punkte für ein Ei ein und legt es ins Nest. Das Ei ergänzt die Samenkapsel zweier Eltern. So kann auch eine Familie mit nur einem Flaum wachsen. Bei einem belegten Nest bleiben die Punkte verfügbar.
3. Das Ei wackelt, bekommt erste Risse und nach einer sichtbaren Brutzeit schlüpft der neue Flaum. Zunächst zählt nur aktive Spielzeit. Das Spiel speichert Punkteabzug, Merkmale und Brutfortschritt gemeinsam.
4. Das Familienalbum hält fest, wer geschlüpft ist, wer sich gekümmert und wer wem etwas gezeigt hat. So lässt sich später nachvollziehen, wie aus Miris erster Suppe ein Familienrezept wurde. Die Vererbung von Fell und Blattohren bleibt getrennt vom Lernen durch Beobachtung.

**Spieltest.** Mit einem selbst gestalteten Flaum das erste Ei verdienen. Während der Brut den Spielstand wechseln und die App neu starten. Nach der Rückkehr schlüpft genau ein Junges. Die Punkte wurden einmal abgezogen und der andere Spielstand blieb unverändert.

### 0.8.0-r2 · Musik, Tanz und gemeinsame Gartenarbeit

Regenlied und Sonnentanz bestehen aus acht Tönen beziehungsweise acht Schritten. Ältere Flaums geben gelungene Folgen an Junge weiter. Sie wärmen Eier und pflegen bis zu vier Hochbeete. Junge können beim Gießen zuschauen und später selbst ernten. Die Vorratsleiste führt zu den einzelnen Beständen, zur Lichtung und zu den Beeten.

### 0.8.0-r3 · Tageslauf und ruhigere Spielwelt

Auf einen vollständigen Tag mit Nacht entfallen 15 Minuten aktive Spielzeit. Alle vier Orte zeigen den gleichen Verlauf mit Morgenlicht, Sonne, Abendrot und Mondlicht. Die Uhr und das Wetter gehören zum Spielstand. Die Flaums schlafen nachts länger. Bedürfnisse, Ortswechsel, Wetter und Pflanzenwachstum lassen mehr Zeit zum Beobachten. Ein Nestbesuch verkürzt die 15 Minuten Brutzeit um 15 Sekunden.

## Nächste Etappen

### 0.8.0-r4 · Spielstände verwalten und Flaums folgen

**Spielstand löschen.** Im Hauptmenü öffnet „Verwalten“ an jedem belegten Platz die Option „Spielstand löschen“. Vor der Bestätigung sind Platznummer, Familienname, Porträts und letzter Spielzeitpunkt sichtbar. „Familie behalten“ ist vorausgewählt. Ein zweiter, eindeutiger Tipp löscht diese Familie samt Haus, Album und Vorräten. Zurück und Abbrechen lassen alles unverändert. Bei einem Fehler bleibt der Platz belegt und die Familie ladbar.

**Spieltest.** Bei drei belegten Plätzen erst abbrechen, dann die zuletzt gespielte Familie löschen. Nach einem Neustart ist genau dieser Platz frei. „Weiterspielen“ öffnet die zuletzt aktive verbliebene Familie. Nach dem Löschen des letzten Spielstands bietet das Menü „Neues Spiel“ an.

**Dieselben Wege für Spieler und Flaums.** Zuerst gilt die heutige Folge der vier Orte. Jede sichtbare Verbindung ist in beiden Richtungen begehbar und per Wisch erreichbar. Der Flaum wählt ein Ziel und geht selbst durch **jeden dazwischenliegenden Raum**. Das gilt auch beim Ruf zum Lernen, bei der Nestpflege und auf dem Weg zu einem trockenen Beet.

1. Der Flaum schaut zum Ausgang. Ein kleines Bild des nächsten Raums am Türrahmen und ein kurzer Pfotenabdruck zeigen die Richtung. Der Spieler kann weiter beobachten oder mitwischen.
2. Der Flaum geht mit gleichmäßigen Schritten weiter, bis auch Schwanzspitze, Kleidung und Schatten vollständig hinter dem Türrahmen oder außerhalb des Bildes sind. Eine Berührung des Bildschirmrands löst keinen Ortswechsel aus.
3. Wer einem nach rechts laufenden Flaum folgt, wischt nach links und sieht ihn im rechten Nachbarraum **von links** eintreten. In Gegenrichtung läuft es spiegelbildlich. Beim Wischen mitten im Übergang läuft derselbe Flaum ohne Sprung oder Doppelbild weiter.
4. Die Kamera bleibt beim Spieler. „Orte“, Zurück und Porträts bewegen nur den Blick. Ein Ziel im Steckbrief zeigt den nächsten Ausgang. Wer in einer anderen Szene wartet, sieht den Flaum erst nach der tatsächlichen Wegzeit ankommen.
5. Bei Gegenverkehr weichen Flaums aus. In vollen Räumen bleibt ein Durchgang frei, am belegten Ziel wartet der Flaum oder entscheidet neu. Ein gesperrter Weg ist für beide Seiten gesperrt. Beim Speichern bleiben Weg, Richtung und Fortschritt erhalten.

**Spieltest.** Pip in beiden Richtungen über zwei Übergänge verfolgen. Einmal vorauswischen, einmal erst nach seiner Schwanzspitze wechseln. Dann mitten im Durchgang umdrehen, das Handy drehen und den Spielstand neu laden. Pip bleibt eindeutig auffindbar. Ein Tipp auf sein Porträt verkürzt seinen Weg nicht.

### 0.8.0-r5 · Jedes Zimmer hat eine Aufgabe

**Vorgeschlagene Wischfolge im Erdgeschoss**

```text
Musikzimmer ↔ Baumstube ↔ Veranda ↔ Küche ↔ Wintergarten ↔ Garten ↔ Lichtung
```

Die beiden Enden haben zunächst keinen weiteren Ausgang. Das bisherige direkte Weiterschalten von der Lichtung zur Veranda entfällt. Türen, Wegweiser, Ortsübersicht und die Entscheidung der Flaums über ihren nächsten Schritt verwenden denselben Grundriss.

| Ort | Was der Spieler hier tun kann | Was die Flaums selbst tun |
| --- | --- | --- |
| Musikzimmer | Die acht Musikschalen anschlagen, Regenlied oder Sonnentanz vormachen und gemeinsam üben | Zum Üben herlaufen, einander zuhören und bekannte Folgen vorspielen |
| Baumstube | Einen Rückzugsplatz herrichten, kuscheln und vor dem Schlafen eine Erinnerung ansehen | Sich ausruhen, Nähe suchen und andere trösten |
| Veranda | Das Nest beobachten, Gäste begrüßen und den nächsten Anbau ansehen | Eier wärmen, Besucher empfangen und auf einen Bauplatz aufmerksam machen |
| Küche | Zutaten auswählen, ein Rezept Schritt für Schritt zeigen und Portionen verteilen | Kochen, für andere decken, teilen und abwaschen |
| Wintergarten | Die vier Hochbeete anlegen, säen, gießen und ernten. Eine Regenrinne führt Wasser vom Dach zu den Beeten. | Trockenheit erkennen, Wasser holen, nachsäen und die Ernte in die Küche bringen |
| Garten und Lichtung | Draußen Erdbeeren ernten, turnen, Holz und Saatgut sammeln | Spielen, gemeinsam erkunden und mit Fundstücken heimkehren |

**Musikschalen gibt es ausschließlich im Musikzimmer.** Bild, Berührungsfläche, Klang und freie Spielhandlungen gehören zusammen. Außerhalb des Zimmers weist der Wunsch nach Musik den Weg dorthin. Beim Kochen und Gärtnern gilt dasselbe für Herd und Hochbeete. „Vormachen“ zeigt vor Ort die passenden Handgriffe. Wer eine andere Tätigkeit auswählt, sieht den Weg zum richtigen Zimmer. Essen aus dem Vorrat und unmittelbare Hilfe bei Grundbedürfnissen bleiben überall möglich.

**Übergang für bestehende Familien.** Die drei neuen Arbeitsräume sind in der Grundausstattung zugänglich. Alte Spielstände übernehmen den Aufenthaltsort nach Ortsnamen, alle vier Beetplätze samt Pflanzen, Wasser und Wachstum sowie Rezepte, Portionen, Lieder, Übung und Nestfortschritt. Der Umzug kostet kein Holz. Spätere Ausbauten erweitern diese Räume. Das erste Hochbeet und der Weg zum ersten Ei bleiben mit einem einzigen Flaum erreichbar.

**Hintergrundmusik.** Die [fünf Suno-Beschreibungen](Konzepte/Musik) liegen vor. Sobald die Aufnahmen vorliegen, begleitet das Verandathema auch das ruhende Musikzimmer, das Baumstubenstück die Küche und das Gartenstück den Wintergarten. Die Lichtung erhält ihr eigenes Stück. Nachts klingt das Wiegenlied über Raumgrenzen hinweg. Gleichbleibende Stücke laufen beim Wischen weiter, andere blenden weich über. Beim Vormachen, Nachspielen oder Duett tritt die Begleitung zurück. Musik und Spielgeräusche lassen sich getrennt regeln.

**Spieltest.** Aus der Baumstube zum Musikzimmer wischen, ein Lied zeigen und Pip anschließend bis zum Wintergarten folgen. Unterwegs bleiben die früheren Schalenpositionen stumm. Nach der ersten Ernte geht Pip eine Tür zurück in die Küche. Beim Laden eines älteren Spielstands ist jedes Beet genau einmal vorhanden.

### 0.8.1 · Lebensphasen, Persönlichkeit und persönliche Alben

| Lebensphase | Aussehen und Alltag |
| --- | --- |
| Schlüpfling | Klein und flauschig, bleibt oft am Nest, braucht viel Nähe und schaut zu |
| Jugendlicher | Wächst, erkundet die Orte, spielt viel und probiert erste Aufgaben aus |
| Erwachsener | Übernimmt vertraute Aufgaben, versorgt Nachwuchs und gibt Fertigkeiten weiter |
| Greis | Helleres Fell, ruhigere Bewegungen und längere Pausen, zeigt den Jungen vertraute Rituale |

Das Album zeigt die Übergänge. Persönlichkeit, Beziehungen und erlernte Fähigkeiten begleiten den Flaum durch alle Stufen. Die Lebenszeit läuft nur während des aktiven Spiels der jeweiligen Familie. Vor dem ersten Abschied muss die Familie auch ohne erwachsenen Helfer versorgt werden können.

**Spieltest.** Ein Junges lernt ein Lied, wird erwachsen und führt es als Greis einem Schlüpfling vor. Nach einem Neustart kennt das Album beide Generationen und das Vorbild des Liedes.

#### Persönlichkeit und Beziehung zum Spieler

Neun Eigenschaften beeinflussen, wofür sich ein Flaum entscheidet. **Neugier** und **Mut** führen zu unbekannten Gegenständen und Wegen. **Fürsorglichkeit** und **Geselligkeit** beeinflussen Nestbesuche und die Wahl von Spielpartnern. **Kreativität** und **Verspieltheit** zeigen sich in eigenen Varianten und Spielideen. **Ordnungsliebe**, **Geduld** und **Eigenwilligkeit** bestimmen mit, wann ein Flaum aufräumt, weiterübt oder einen eigenen Vorschlag macht.

Ein kleiner Teil der Veranlagung kann aus der Familie stammen. Erfahrungen und Vorbilder prägen das spätere Verhalten. Am Gesicht erkennt man die momentane Stimmung. Im Steckbrief beschreiben kurze Beobachtungen längerfristige Eigenheiten, etwa „Pip probiert lieber erst allein“. Auch zwei Geschwister mit ähnlicher Veranlagung können verschiedene Gewohnheiten entwickeln.

**Vier mögliche Schwächen mit spürbaren Folgen.** Sie sind unterschiedlich stark ausgeprägt und können neben jeder Stärke auftreten. Ein fürsorglicher Flaum kann zum Beispiel zugleich eifersüchtig sein.

| Eigenschaft und Auslöser | Sichtbare Entscheidung und Folge | Was Spieler und Familie ausprobieren können |
| --- | --- | --- |
| Ungeduld bei einer langen Aufgabe | Der Flaum lässt das Rezept halbfertig stehen. Später ruht auch ein Bau am letzten fertigen Schritt, bis jemand übernimmt. | Einen kurzen Handgriff vormachen, sich abwechseln und die nächste Etappe später gemeinsam abschließen |
| Eifersucht, wenn ein anderer oft im Mittelpunkt steht | Der Flaum zieht sich vom gemeinsamen Spiel zurück und sucht allein Nähe. Beim späteren Duett wartet der Partner kurz und spielt dann solo. | Ein eigenes Begrüßungsritual pflegen oder beide abwechselnd die Melodie beginnen lassen |
| Schreckhaftigkeit bei Lärm oder Gewitter | Der Flaum sucht Schutz in der Baumstube. Die Ernte kommt später in der Küche an. | Eine ruhige Tätigkeit anbieten oder mit einem vertrauten Flaum den Weg gemeinsam gehen |
| Unachtsamkeit bei Ablenkung | Beim Gießen landet Wasser neben dem Beet. Die Erde bleibt trocken, eine Pfütze stört reinliche Mitbewohner. | Gemeinsam aufwischen, langsam nachgießen und den Handgriff wiederholen |

Übung, Ruhe und Vertrauen machen solche Situationen leichter. Materialien, gelernte Fähigkeiten und Beziehungen gehen bei einem Missgeschick nicht verloren. Ein abgelehnter Wunsch und eine längere Spielpause lösen keine Strafe aus. Die Grundversorgung bleibt auch mit einem einzelnen Flaum möglich.

**Wiedererkennen.** Jeder Flaum bekommt einen frei wählbaren Spitznamen, eigene Lieblingsbeschäftigungen und eine Beziehung zum Spieler. Wer wiederholt auf seine Signale eingeht, erlebt neue Reaktionen. Pip winkt beim Wiedersehen, Lio klopft den gemeinsam geübten Takt, ein zurückhaltender Flaum rückt langsam näher. Ein Flaum kann selbst zum Spielen einladen, Blickkontakt suchen oder den Spieler zu einer Entdeckung führen. Ein Tipp nimmt die Einladung an. Wer weiter zuschaut, lässt den Flaum selbst entscheiden.

#### Ein emotionales Album pro Flaum

Ein Tipp auf **Porträt → Mein Album** öffnet die persönliche Geschichte. Das Familienalbum verbindet die Geschichten aller Beteiligten. Jedes Bild zeigt den Flaum in seinem damaligen Alter mit Fell, Kleidung, Ort und Begleitern. Ein kurzer Satz hält fest, was er erlebt hat und wie es ihm damit ging. Nur tatsächlich gespielte Ereignisse erzeugen Erinnerungen.

- **Meine ersten Male** sammelt das erste Lied, die erste Suppe, ein selbst gebautes Möbelstück und das erste Geschenk.
- **Wer mir wichtig ist** zeigt Freundschaften, Geschwister, Vorbilder und gemeinsam bewältigte Erlebnisse. Ein Tipp auf die zweite Figur wechselt zu ihrer Sicht auf denselben Moment.
- **Was mir geholfen hat** verbindet Frust oder Angst mit der späteren Lösung. Wird eine unterbrochene Aufgabe gemeinsam beendet, ergänzt das Album die vorhandene Erinnerung.
- **Meine Lieblingsmomente** lässt Bilder anheften und gelernte Melodien noch einmal anhören. Häufige Wiederholungen fasst das Album zusammen. Favoriten bleiben über Alterswechsel und Abschied hinweg erhalten.

> „Beim Gewitter habe ich mich unter der Decke versteckt. Miri ist zu mir gekommen. Als es leiser wurde, sind wir zusammen in die Küche gelaufen.“ – Pip

**Spieltest.** Zwei Flaums reagieren auf dasselbe Gewitter unterschiedlich. Nach dem Neustart findet sich die Begegnung in beiden Alben mit passendem Gesichtsausdruck und eigener Perspektive. Im Familienalbum erscheint sie einmal. Wer die Einladung verpasst hat, erhält keine erfundene Erinnerung.

### 0.8.2 · Geschenke, Familientraditionen und Abschied

**Stand der ersten Fassung.** Die persönlichen Momente zeigen Geschenk, Ort, Lebensphase und Porträt. Die erste musikalische Tradition ist das achtstufige Regenlied. Auch Kochrezepte und Vorbilder werden festgehalten. Eigene Varianten von Begrüßungen und Schlafritualen sowie weitere Überraschungen in späteren Anbauten bleiben geplant.

**Der Flaum beginnt.** Nach einer gemeinsamen Aktivität kann er etwas Passendes aussuchen und von sich aus vorbeibringen. Pip schenkt dem Spieler eine Blume aus dem Garten, später vielleicht eine Zeichnung oder eine Portion seiner ersten Suppe. Das Geschenk lässt sich annehmen, ausstellen oder teilen. Das Album bewahrt die Geschichte, auch wenn die Suppe längst gegessen ist.

**Kleine Überraschungen im Alltag.** Ein Flaum nickt zwischen den Beeten ein, zwei Junge verstecken sich unter einer Decke oder ein Regentropfen lässt ein Blattohr zucken. Später kommen das eigene Spiegelbild im Bad, eine viel zu große Mütze und heimlich aufgehängte Blumen dazu. Solche Szenen ergeben sich aus Ort, Wetter, Alter und Vorlieben. Wer sie einfach beobachtet, muss keine Aufgabe erledigen.

**Was weiterlebt.** Ein Junges kann ein Lied, Rezept, eine Begrüßung, ein Schlafritual oder einen Handgriff von einem älteren Flaum übernehmen. Eine gelungene eigene Variante bekommt einen Platz neben dem Original. Ein einzelner Patzer beim Üben bleibt ein Patzer. Das Album zeigt, wer es wem beigebracht hat. So kann der Spieler Lios erstes Regenlied mit der späteren Version seiner Enkel vergleichen.

**Spieltest.** Ein Junges übernimmt die acht Töne eines Erwachsenen und entwickelt später eine eigene Schlusswendung. Beide Fassungen bleiben abrufbar. Nach dem Abschied des Vorbilds kann der inzwischen erwachsene Flaum seine Variante weitergeben.

#### Kindgerechter Abschied ohne Neustart

Der Tod am Ende eines langen Lebens kündigt sich behutsam an. Die Familie kann vorher noch einmal zusammenkommen und etwa das Lieblingslied spielen. Der Tod geschieht weder während der Abwesenheit noch durch Hunger, Schmutz oder versäumte Pflege.

> Miri ist sehr alt geworden und gestorben. Du hast nichts falsch gemacht. Im Familienalbum kannst du dich an sie erinnern.

Wer möchte, pflanzt eine Erinnerungsblume. Die anderen Flaums dürfen traurig sein, Nähe suchen und einander trösten. Das Album bewahrt Bilder, Beziehungen und weitergegebene Rituale. Haus, Beete, Vorräte, Punkte und freigeschaltete Inhalte bleiben im Spielstand.

**Wenn der letzte Flaum stirbt, bleibt das Zuhause spielbar.** Liegt bereits ein Ei im Nest, lässt es sich weiter ausbrüten. Ist das Nest leer, steht ein kostenloses Ei bereit. Dafür sind weder Punkte noch die Hilfe eines erwachsenen Flaums erforderlich.

**Spieltest.** Den Abschied zuerst in einer großen Familie und danach mit dem letzten Flaum bei null Punkten testen. In beiden Fällen lässt sich derselbe Spielstand nach dem Neustart fortsetzen. Auch ohne lebenden Bewohner kann ein Junges schlüpfen und im bestehenden Zuhause aufwachsen.

**Für Spieltests offen** bleiben die Höhe der Punktbelohnungen, der Preis eines Eis, die Brutzeit und die Dauer der Lebensphasen. Bei der Abstimmung mit Kindern und Begleitpersonen besonders darauf achten, ob der Abschied verständlich ist und keine Schuldgefühle auslöst.

### 0.9.0 · Sichtbare Bauplätze und selbstständiges Bauen

**Stand in 0.9.0.** Der erste Bauplatz auf der Veranda hat einen frei zugänglichen Plan. Vier Schritte kosten zusammen vier Holz. Der Weg über alle Zwischenräume gilt zunächst für den Holztransport der Schaukel. Die übrigen Ortswechsel, gesperrte Bauplätze, konkurrierende Baupläne und die Materialrückgabe beim Umbau folgen später.

**Wo kann ich bauen?** In der Szene kennzeichnen zwei Holzpflöcke und ein kleines Planschild einen freien Platz. Der Baumodus zeigt dieselbe Stelle im Grundriss und legt die Umrisse des gewählten Anbaus darüber. Freie Plätze zeigen ein Plus, belegte das fertige Zimmer, laufende Arbeiten ein Gerüst. Ein Schloss mit Bildhinweis erklärt, welcher Zugang oder Bauplan noch fehlt. Alle Zustände sind auch ohne Farbe unterscheidbar.

Ein Tipp zeigt **die neue gemeinsame Handlung** als kurze Vorschau, die benötigten und vorhandenen Materialien, die Bauabschnitte und die künftigen Ausgänge. Ein freigeschalteter Bauplan bleibt verfügbar. Wer zuerst die Bühne wählt, kann später auch den Hängegarten bauen. Beim Umbau werden Materialien zurückgegeben und der letzte begehbare Zugang zu einem Raum bleibt erhalten.

**Erster Bau in 0.9.0.** Auf der Veranda ist neben dem Nest ein Platz für eine Zweierschaukel markiert. Der Spieler zeigt, wie man Seile befestigt. Nach dem Bau kann er die Schaukel durch Streichen direkt auf dem Sitz in Bewegung setzen. Ein Wisch auf dem freien Boden wechselt weiter den Raum. Ein Flaum lernt, selbst Schwung zu holen und einen zweiten Flaum einzuladen.

1. **Plan wählen.** Der Spieler bestätigt den Bauplatz. Die Flaums können selbst einen Wunsch äußern und einen Plan vorschlagen. Die Familie entscheidet anschließend, wer wann mitarbeitet.
2. **Material holen.** Ein Flaum trägt Holz von der Lichtung durch die Nachbarräume zur Baustelle. Dort wächst der sichtbare Stapel. Fehlendes Material erscheint als Bild am Schild.
3. **Vormachen.** Der Spieler kann an jeder Baustelle jederzeit den nächsten Handgriff langsam und wiederholt zeigen, auch wenn gerade niemand zuschaut. Die Vorschau kostet kein Material. Ein anwesender Flaum kann zusehen und einen eigenen Versuch starten.
4. **Selbst bauen.** Die Flaums setzen das Gerüst, verbinden Bretter, montieren die Einrichtung und schmücken den Raum. Nur ein tatsächlich von einem Flaum ausgeführter Schritt verändert den Bau. Geübte Flaums beginnen selbst, teilen Aufgaben auf und zeigen sie Jüngeren. Ein einzelner Flaum kann nacheinander alle Schritte lernen und ausführen.
5. **Pausieren und fortsetzen.** Müdigkeit, Hunger oder eine eigene Idee können den Bau unterbrechen. Werkzeug und Gerüst zeigen die erreichte Stufe. Ein anderer Flaum darf übernehmen. Der Spielstand merkt sich, welches Material bereits verbaut wurde. Bei einem zweiten Helfer wird jedes Brett nur einmal verbraucht.
6. **Einweihen.** Die Familie probiert gemeinsam die neue Tätigkeit aus. Das erste fertige Werk erscheint mit den beteiligten Flaums im Album. Beim nächsten Besuch kann ein Flaum den Spieler selbst dorthin einladen.

**Wie neue Pläne ins Spiel kommen.** Wenn ein Flaum erstmals ein Ritual selbst ausführt, kann er einen passenden Bauplan und eine Materialkiste entdecken. Ab 0.9.2 zeigt er etwa nach dem ersten selbstständigen Gießen auf das freie Seitengitter des Wintergartens. Die Vorschau zeigt ein Junges, das dort Samen verschenkt.

**Spieltest.** Einen Bauplatz ohne Lesen entdecken und den gleichen Handgriff zweimal vormachen. Holz und Baufortschritt bleiben dabei unverändert. Ein Flaum setzt das erste Brett und geht essen. Nach einem Neustart macht ein anderer weiter. Beide erscheinen im Einweihungsbild. Den Bau auch mit nur einem unerfahrenen Flaum bis zur ersten neuen Interaktion durchspielen.

### Ausbauplan für das Baumhaus

Jeder Ausbau eröffnet eine Handlung für den Spieler, eine erlernbare Fertigkeit und eine Aktivität, die Flaums später selbst beginnen. Die Plätze sind erste Vorschläge für den Grundriss. Ein Anbau am bestehenden Zimmer bleibt durch dessen Eingang erreichbar. Ein neuer Raum erhält vor der Freigabe einen sichtbaren, in beide Richtungen nutzbaren Zugang.

| Etappe und Bauplatz | Ausbau | Was der Spieler vormachen oder gemeinsam tun kann | Was Flaums später selbst tun |
| --- | --- | --- | --- |
| 0.9.0 · Seitlicher Balken neben dem Nest | Zweierschaukel | Seile befestigen und die Schaukel anschieben | Schwung holen und einen zweiten Flaum einladen |
| 0.9.1 · Nische der Baumstube | Badezimmer | Fell bürsten, baden und aus Kräutern Seife mischen | Sich waschen und einander nach der Gartenarbeit das Fell pflegen |
| 0.9.1 · Zweiter Herdplatz in der Küche | Große Küche | Zutaten frei kombinieren, abschmecken und ein Familienrezept festhalten | Lieblingsgerichte für andere kochen und zu Tisch bitten |
| 0.9.2 · Werkbank am Verandarand | Werkstatt | Bretter verbinden, Spielzeug bauen und einen Hocker reparieren | Möbel entwerfen, Dinge ausbessern und Spielzeug verschenken |
| 0.9.2 · Seitengitter des Wintergartens | Hängegarten | Pflanzen kreuzen, Samen sortieren und aus Früchten Farben gewinnen | Ableger pflegen, Saatgut verschenken und Farben ins Atelier bringen |
| 0.9.3 · Schlafnische neben dem Nest | Kinderzimmer | Vorlesen, ein Mobile bauen und ein Einschlafritual zeigen | Jüngere betreuen, Geschichten weitererzählen und sie in den Schlaf wiegen |
| 0.9.4 · Dachfenster des Musikzimmers | Klangdach und Bühne | Regentropfen auf die Schalen lenken, ein Duett beginnen und zusammen komponieren | Eine zweite Stimme erfinden und zu dritt auftreten |
| 0.9.4 · Fensterplatz der Werkstatt | Atelier | Farben mischen, malen und aus einem Lied ein Stoffmuster gestalten | Porträts malen, Kleidung verzieren und Bilder verschenken |
| 0.9.4 · Lesegalerie der Baumstube | Bibliothek | Ein Bilderbuch aus Albumseiten gestalten und vorlesen | Eigene Geschichten erzählen und Wissen an Junge weitergeben |
| 0.9.5 · Gartenrand | Spielplatz | Gemeinsam rutschen, balancieren und Fangspiele zeigen | Spielpartner rufen, sich abwechseln und gemeinsam trainieren |
| 0.9.5 · Breiter Ast an der Veranda | Festplatz | Einladungen gestalten, schmücken und ein Familienwappen wählen | Geburtstage, Einweihungen und ein Fest mit dem Familienlied vorbereiten |
| 0.9.6 · Bodenluke im Wintergarten | Wurzelkeller | Eine Leiter hinabsteigen, Ernte einlagern und Vorräte einkochen | Vorräte sortieren und Zutaten für die nächste Mahlzeit hinaufbringen |
| 0.9.6 · Treppenansatz in der Baumstube | Baumkrone | Sterne beobachten, Sternbilder verbinden und Waldtiere entdecken | Fundorte merken und den Spieler zu einer Entdeckung führen |
| 0.9.7 · Starker Seitenast der Baumkrone | Hängebrücke | Ein Nachbarhaus besuchen, Gäste einladen und Samen tauschen | Freundschaften schließen, Besuche erwidern und neue Rituale mitbringen |

**Gemeinsam auftreten.** Die Bühne bietet Platz für bis zu drei Mitwirkende. Der Festplatz erhält zusätzlich Sitzplätze für die ganze Familie. Auch ein einzelner Flaum kann über Gäste gemeinsam musizieren. Ab 0.9.4 können auch Tagesgäste über die Veranda zum Musizieren kommen.

### 0.9.6–0.9.7 · Über Leitern, Treppen und Brücken

Eine offene Bodenluke mit sichtbaren Sprossen führt vom Wintergarten in den Wurzelkeller. Eine Wendeltreppe verbindet Baumstube und Baumkrone. An diesen Übergängen führt ein Wisch nach oben zur tieferen Szene und ein Wisch nach unten zur höheren. Ein Tipp auf den Einstieg ist ebenfalls möglich. Die erste Benutzung zeigt eine kurze Handbewegung. Der Grundriss zeigt die Ebenen übereinander.

Flaums laufen zum Einstieg, steigen Sprosse für Sprosse oder Stufe für Stufe und kommen am passenden Absatz an. Wer mitwischt, sieht dieselbe Bewegung weiterlaufen. Auch bei einer Lieferung mit vollem Korb, bei Gegenverkehr oder nach einem Neustart bleibt der Weg nachvollziehbar. Die Hängebrücke verbindet zwei Baumhäuser auf derselben Höhe und lässt sich horizontal überqueren.

**Spieltest ab 0.9.7.** Einem Flaum von der Küche durch den Wintergarten die Leiter hinunter folgen. Beim Aufstieg auf halber Höhe speichern. Nach dem Laden den Korb bis zur Küche verfolgen, anschließend über die Baumstube zur Baumkrone und über die Brücke ins Nachbarhaus gehen. Ohne gebaute Verbindung gelangen weder Flaum noch Spieler auf die andere Seite.

### 1.0.0 · Eine Familiengeschichte durchspielen

**Gemeinsamer Spieltest über mehrere Besuche.** Ein einzelner Flaum lernt ein Lied. Er bittet um ein Klangdach und baut es nach dem Vormachen selbst. Später lädt er den Spieler zum Duett ein. Ein Junges übernimmt die Melodie, verändert sie und spielt sie bei einem Familienfest. Nach dem Abschied des ersten Flaums kann die Familie das Lied im Musikzimmer spielen und im persönlichen Album zu seinem Ursprung zurückkehren.

**Woran wir den Spielspaß prüfen.** Finden Kinder einen freien Bauplatz und einen abwandernden Flaum anhand der Bilder? Können sie erzählen, was ihren Flaum besonders macht und warum er gerade eine Pause braucht? Können sie nach einem Ausbau eine konkrete neue gemeinsame Tätigkeit zeigen? Auch ein kurzer Besuch soll mit einem guten Moment enden können, ohne dass während der Abwesenheit etwas verloren geht.

## Bisherige Entwicklung bis 0.7.0

**0.7.0 bündelt die Etappen 0.6.0 bis 0.6.4 und die erste räumliche Gestaltung.** Die 0.6-Etappen sind Entwicklungsschritte innerhalb dieses Updates. Die [Spielanleitung](Veranda/README.md) beschreibt den Weg vom ersten Hochbeet bis zur Suppe.

Die folgenden Spieltests dienen auch der weiteren Abstimmung. Der Übungsgrad gilt momentan für den Anbau insgesamt und je Kochrezept. Ein feinerer Lernstand pro Handgriff, Lieblingsgerichte im Familienvergleich und eine über mehrere Generationen verfolgbare Geschichte bleiben offen. Die langfristigen Ziele stehen im [Spielkonzept](Spielkonzept.md).

| Etappe | Was sich für Spielende ändert |
| --- | --- |
| 0.6.0 · Orientierung und Bewegung | Jeden Ort direkt besuchen, zurückkehren und den Moosflaums beim Wechseln der Seiten zusehen |
| 0.6.1 · Eigenwille und Übung | Erkennen, warum ein Moosflaum etwas tut, aufschiebt oder ablehnt und wie es Gewohnheiten entwickelt |
| 0.6.2 · Entdecken und Anbauen | Neue Pflanzen und Materialien finden und Hochbeete am Baumhaus anlegen |
| 0.6.3 · Kochen | Mit der eigenen Ernte Gerichte zubereiten und Rezepte weitergeben |
| 0.6.4 · Hygiene | Gemeinsam aufräumen und miterleben, wie die Familie Aufgaben selbst übernimmt |
| 0.7 · Räumliche Tiefe und Gestaltung | Wege vor und hinter Gegenständen, neue Einrichtung, Kleidung und Accessoires |

## 0.6.0 · Szenenwechsel und freie Wege

- **Ortswahl.** Auf jeder Szene ist eine gut erkennbare Taste „Orte“ mit dem aktuellen Ortsnamen sichtbar. Sie öffnet die Bilder von Veranda, Baumstube, Garten und Lichtung. Jeder Ort ist anwählbar, auch wenn dort niemand ist oder bereits zwei Bewohner dort sind. Ein Zurück-Pfeil führt zum zuletzt besuchten Ort.
- **Kamera.** Eine manuell gewählte Szene bleibt geöffnet, wenn der letzte Bewohner geht. Ein Porträt zeigt weiterhin den Aufenthaltsort des jeweiligen Moosflaums. Der Blickwechsel versetzt keine Bewohner und unterbricht weder Wachstum noch laufende Tätigkeiten.
- **Links und rechts.** Jedes Moosflaum darf die Mitte überqueren und jedes nutzbare Ziel von beiden Seiten erreichen. Vor der Schale, dem Korb oder einem Beet wählt es einen freien Platz und dreht sich zum Objekt. Bei Gegenverkehr weicht eines aus oder wartet kurz. Auch nach einem Ortswechsel bleibt die Seite frei wählbar.

**Spieltest.** Im Hoch- und Querformat ohne Porträt von der Veranda über die Baumstube in den leeren Garten wechseln und zurückgehen. Danach Lio und Pip die Plätze tauschen lassen. Beide erreichen nacheinander dasselbe Ziel von links und rechts und bleiben einzeln antippbar.

## 0.6.1 · Eigenwille und Übungsgrad

Ein Vorschlag des Spielers kann drei Antworten auslösen. Das Moosflaum beginnt, verschiebt den Versuch oder lehnt ab. Bedürfnisse, Persönlichkeit, laufende Tätigkeiten und Vorlieben bestimmen die Entscheidung. Ein Symbol und eine kurze Reaktion erklären sie. So gähnt Pip vor dem Training und zeigt auf sein Kissen. Nach dem Schlafen prüft er den Vorschlag erneut. Wiederholtes Tippen erzwingt keine Zusage.

Jedes Moosflaum hat pro Fertigkeit einen eigenen Übungsgrad. Das gilt auch für Regenlied, Sonnentanz, Sport, Anbau, Kochen und Aufräumen.

| Stand | Verhalten im Alltag |
| --- | --- |
| Gesehen | Schaut zu und probiert mit Unterstützung einzelne Schritte aus |
| Geübt | Führt die Handlung zuverlässiger aus und startet sie gelegentlich selbst |
| Vertraut | Erkennt passende Situationen und übernimmt die Aufgabe häufig aus eigenem Antrieb |
| Aus der Übung | Beginnt nach längerer Nichtnutzung seltener von selbst und braucht wieder mehr Versuche |

Eigene Versuche und passende Rückmeldungen stärken die Übung. Selten genutzte Fertigkeiten verlieren langsam an Sicherheit. Das Album behält die bekannte Folge, das Rezept und das Vorbild. Erneutes Üben frischt die Fertigkeit auf. Als Ausgangspunkt für Spieltests zählt nur aktive Spielzeit. Übungsgrad und letzte Nutzung bleiben beim Speichern erhalten.

**Spieltest.** Bei vergleichbaren Bedürfnissen gießt eine geübte Miri ein trockenes Beet häufiger selbst als eine Anfängerin. Nach längerer Spielzeit ohne Gießen sinkt diese Häufigkeit wieder. Ihre Kochfertigkeit bleibt davon unabhängig. Eine Pause bei geschlossener App kostet keine Übung.

## 0.6.2 · Hochbeete am Baumhaus

Der bisherige Erdbeergarten liefert die ersten Früchte. Beim Erkunden neuer Orte lassen sich Samen und Baumaterial sammeln. Am Baumhaus entstehen Hochbeete für unterschiedliche Pflanzen, zunächst etwa Erdbeeren, Kräuter und Möhren.

1. Spielende bauen ein Hochbeet, wählen Saatgut und zeigen einem anwesenden Moosflaum das Säen.
2. Sichtbar trockene Erde zeigt, wann Wasser fehlt. Regen hilft auf offenen Beeten. Geübte Moosflaums erkennen den Bedarf und greifen selbst zur Gießkanne.
3. Reife Pflanzen liefern Zutaten für die Vorratskammer und neues Saatgut. Weitere Beete schaffen Platz für verschiedene Kulturen.

**Spieltest.** Während Miri ein Beet versorgt, kann der Spieler eine andere Szene besuchen. Nach der Rückkehr stimmen Feuchtigkeit, Wachstum und Vorrat. Zwei Bewohner können dieselbe Frucht nur einmal ernten.

## 0.6.3 · Kochen als Fertigkeit

In der Baumstube entsteht eine kleine Küche. Spielende zeigen das Waschen, Vorbereiten, Kombinieren und Garen. Ein Moosflaum kann zuerst Obst schneiden, später selbst Beerenmus zubereiten und schließlich aus Möhren und Kräutern eine Suppe kochen.

- Der Rezeptbereich im Album zeigt Zutaten, bereits beherrschte Schritte, Vorbild und Lieblingsgerichte der Familie.
- Erfahrung verbessert die Reihenfolge und den Garzeitpunkt. Ein misslungener Versuch zeigt, welcher Schritt Übung braucht. Einfache Nahrung bleibt verfügbar.
- Bei Hunger und passenden Vorräten können erfahrene Bewohner selbst kochen, Essen teilen und andere am selben Ort zuschauen lassen.

**Spieltest.** Pip lernt Beerenmus von Miri, bereitet es später selbst zu und teilt es mit Juna. Die nötigen Beeren werden einmal verbraucht. Wer während der Vorführung woanders war, kennt das Rezept noch nicht.

## 0.6.4 · Hygiene und Aufräumen

Jeder Ort hat einen eigenen Sauberkeitszustand. Beim Kochen bleiben Schalen und Krümel zurück, beim Gärtnern Erde und Blätter. Unordnung mindert das Wohlbefinden der dort anwesenden Moosflaums. Ihre Mimik und Gedankenblasen zeigen, was sie stört.

Spielende können selbst fegen, abwaschen oder Dinge wegräumen. Wer zuschaut, kann die Aufgabe nachmachen. Ein geübtes Moosflaum räumt später nach dem Essen von selbst ab. Bei Müdigkeit darf es die Schale zunächst stehen lassen. Während einer Spielpause entsteht kein zusätzlicher Schmutz.

**Spieltest.** Eine schmutzige Baumstube stört die Bewohner dort, während sich Juna im sauberen Garten wohlfühlt. Nach dem gemeinsamen Abwasch erholen sich die anwesenden Moosflaums. Später übernimmt eines den Abwasch ohne Aufforderung.

## 0.7.0 · Vorne und hinten

Nach der freien Bewegung nach links und rechts folgen Wege in die Tiefe. Moosflaums laufen vor und hinter Hochbeeten, Möbeln und anderen Bewohnern entlang. Größe, Schatten und Zeichenreihenfolge machen die Entfernung erkennbar. Hinter einem Möbelstück bleibt ein teilweise verdecktes Moosflaum auswählbar. Auch zusätzliche Landschaften und Tierbegegnungen nutzen diese Wege.

Auf der Waldlichtung wartet ein Eichhörnchen. Holz und Saatgut von dort ermöglichen das zweite Hochbeet. Über **Alltag → Kleidung** bekommt jedes Moosflaum eine eigene Kombination aus Kopfbedeckung und Accessoire.
