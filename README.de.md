![Fury's Quality of Life](docs/images/banner.png)

# Fury's Quality of Life

[English](README.md) | **Deutsch** | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Website:** Anleitungen, Videos und Neuigkeiten. [toolset.furyous.me](https://toolset.furyous.me/addons/qol.html) (Englisch)

*Maschinelle Übersetzung des englischen README. Bei Abweichungen gilt das englische Original. Das Addon zeigt seine Texte in der Sprache deines Spielclients.*

*Dies ist die vollständige Anleitung. Die [ESOUI-Seite](https://www.esoui.com/downloads/info5115.html) hat die Kurzfassung. Lade es dort oder in Minion herunter.*

## Downloads

Hol es dir auf [ESOUI](https://www.esoui.com/downloads/info5115-FurysQualityofLife.html) oder in Minion: Suche nach "Fury's Quality of Life". Dieselben Dateien liegen hier in [`FurysQualityOfLife/`](FurysQualityOfLife/) und als [FurysQualityOfLife-2026.12.27.01.zip](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life/raw/main/downloads/FurysQualityOfLife-2026.12.27.01.zip).



**KI-Hinweis:** Der Code dieses Addons wurde mit Hilfe eines KI-Programmierassistenten (Claude von Anthropic) nach meinen Entwürfen und Anweisungen geschrieben. Ich teste jede Version im Spiel mit meinen eigenen Charakteren, bevor sie erscheint, und ich pflege sie. Bitte melde jedes Problem in den Kommentaren.  

**Danksagungen**

- Die Einstellungsseite nutzt **LibAddonMenu-2.0** von Seerah und sirinsidiator.
- Funktioniert zusammen mit **FCO ItemSaver** von Baertram und **Item Saver** von Randactyl: Was sie schützen, bleibt unberührt. Keines davon wird benötigt.
- Die Addons unten sind großartig, und Quality of Life verdankt ihnen seine Ideen. Ich habe viele davon nebeneinander benutzt, und mit Einstellungen an so vielen Orten wurde es zu viel, sie alle eingerichtet und aktuell zu halten. Mit so vielen Addons wurden auch die Ladebildschirme lang. Deshalb habe ich Quality of Life gemacht: ein Addon zum Laden, Verwalten und Aktualisieren statt mehrerer, mit Einstellungen, die alle Accounts auf dem PC teilen, dazu ein paar Anpassungen, die ich wollte. Danke an ihre Autoren. Der Code hier ist von Grund auf neu geschrieben. Manche davon können viel mehr als das Stück, das hier übernommen wurde, also behalte sie, wenn du den Rest nutzt.
- Die Addons: [DungeonOrder](https://www.esoui.com/downloads/info3701-DungeonOrder-AlphabeticalorderforDungeons.html) von KrykiZZ (Verliese von A bis Z), [Easy Stalking](https://www.esoui.com/downloads/info2332-EasyStalking-Encounterlog.html) von muh (Kampfprotokoll), [Group User ID](https://www.esoui.com/downloads/info2589-GroupUserID.html) von @Jarva und @Masteroshi430 (@Namen in Gruppen), [Lockpick Notifier](https://www.esoui.com/downloads/info3085-LockpickNotifier.html) von Rednas (Truhen-Ansage), **Who Pulled** von @Duesentrieb (Wer hat gepullt), [Fancy Action Bar+](https://www.esoui.com/downloads/info3938-FancyActionBar.html) von Incanus, dack_janiels, nogetrandom und andy.s (beide Leisten, Crux auf Fertigkeiten sowie Fähigkeitenstile und Umschalter auf der Leiste), [Combat Metronome](https://www.esoui.com/downloads/info3987-CombatMetronomeGCDTrackerbeta.html) von Darianopolis und barny (Stapelanzeige), [Armory Style Manager](https://www.esoui.com/downloads/info3949-ArmoryStyleManagerforUpdate44.html) von @CyberOnEso, @Dekakaruk und loosej (Arsenal-Stil, Symbole für gespeichertes Aussehen und Zusammenstellungs-Sperre), [AutoBind](https://www.esoui.com/downloads/info3217-AutoBind.html) von ShinyBones (Stickerbuch binden), [Advanced Game Settings](https://www.esoui.com/downloads/info3173-AdvancedGameSettings.html) von @code65536 (versteckte Spieleinstellungen), [Auto-Claim or Hide Tome Challenges](https://www.esoui.com/downloads/info4484.html) von @code65536 (Tome-Herausforderungen), [Mass Deconstructor](https://www.esoui.com/downloads/info1118-MassDeconstructor.html) von ahmetertem und sinnereso (Alle veredeln, Auto-Verwerten, ein Haken pro Bildschirm, mehr Arten zum Auslassen und höchste Qualität pro Art bei Alles auswählen), [PersonalAssistant](https://www.esoui.com/downloads/info3512-PersonalAssistantBankingConsumeJunkLootRepairWorkerMasteroshi430sbranch.html) von Klingo und Masteroshi430 (die Prüfungen, die Auto-Veredeln und Auto-Verwerten vor dem Start machen), [Bandits User Interface](https://www.esoui.com/downloads/info1643-BanditsUserInterface.html) von secretrob und Hoft (Gruppenrahmen und ihr Horn-Symbol, Gruppengefährten, das Aussehen der Schnellzugriffsauswahl, Verschieben der Abfragen des Spiels, Ressourcenleisten, Seitenleiste, Bereitschaftscheck annehmen; Nachrichten löschen, Gruppe verlassen, große Gruppe, zum Anführer reisen, Meldungen zu Freunden, Wegschreinen und gesperrten Gegenständen, Plündern beim Schleichen, Bücher schließen, Alle öffnen und Alle filetieren sowie der Zusatz „(täglich)“ bei den heutigen Gelöbnissen), [Wizard's Wardrobe](https://www.esoui.com/downloads/info3170-WizardsWardrobe.html) von STUDLETON, ownedbynico und JN_Slevin (Auto-Essen, Auto-Reparatur mit Sets und bei Händlern), [Auto Recharge (and repair)](https://www.esoui.com/downloads/info1091-AutoRecharge.html) von XanDDemoX und Baertram (Waffen automatisch aufladen), [Dungeon Queue 4 Stickerbook](https://www.esoui.com/downloads/info3254-DungeonQueue4Stickerbook.html) von tim99, votan und Antisenil (Stickerbuch-Warteschlange), [Lock Weapon Swap](https://www.esoui.com/downloads/info2865-LockWeaponSwap.html) von andy.s und Immortalized007 (Wolkenruh-Leistenwechsel), [Survey Zone List](https://www.esoui.com/downloads/info2797-SurveyZoneList.html) von bulton-fr (Fundberichte), [Kyzderp's Derps](https://www.esoui.com/downloads/info2427-KyzderpsDerps.html) von Kyzeragon (Bonus-Behälter, Ausrüstungsprüfung, Questverfolgung in Prüfungen, Schnellzugriffsauswahl, Beziehung der Gefährten), [pChat](https://www.esoui.com/downloads/info93-pChat.html) von Puddy, Ayantir, DesertDwellers und Baertram (Chatzeiten und Kopieren), [PerfectPixel](https://www.esoui.com/downloads/info2103-PerfectPixel.html) von KL1SK, Baertram und DakJaniels (UI-Anpassungen: höhere Listen, schmalere Zeilen, schnelle Menüs), **LeadList** von Irhak (Spuren), **WritWorthy** von ziggr (die Liste der Event-Schriebe bei Event-Schriebe zerstören) und **GroupFinder+** von @Atharti (das Fenster der Gruppensuche).
- Die Essensfunktionen nutzen **LibFoodDrinkBuff** von Scootworks und Baertram (erforderlich seit 1.0.40).
- Details zur Spiel-API aus dem ESOUI-Wiki und dem ESO-UI-Quellcode von ZeniMax.
- Lizenz: PolyForm Noncommercial 1.0.0. Frei zu nutzen und weiterzugeben; für den Verkauf ist eine eigene Lizenz des Autors nötig.

*Kleine Annehmlichkeiten für das tägliche Spiel. Schalte nur ein, was du willst.*  
FURY'S ADDONS   [Account Sync](https://www.esoui.com/downloads/info5106.html)   |   [Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html)   |   [Character Toolset](https://www.esoui.com/downloads/info5078.html)   |   [Command Center](https://www.esoui.com/downloads/info5131.html)   |   [Guild Toolset](https://www.esoui.com/downloads/info5063.html)   |   [Inventory Toolset](https://www.esoui.com/downloads/info5099.html)   |   **Quality of Life**   |   [Tank Toolset](https://www.esoui.com/downloads/info5134-FurysTankTools.html)  

**Keine Lust mehr, vierzig Gegenstände einzeln in den Verwertungsplatz zu klicken oder auf einen Schwimmer zu starren?** Dieses Addon sammelt kleine Annehmlichkeiten wie diese. Jede ist ein Schalter auf der Einstellungsseite, und du schaltest nur die ein, die du willst.  

### Deine ersten fünf Minuten

1. Installiere das Addon und seine vier Bibliotheken (siehe **Benötigt** unten) und starte dann das Spiel.
2. Gib `/fqol` im Chat ein und drücke Enter. Beim ersten Mal öffnet sich die Anleitung **Hier starten**.
3. Folge der Anleitung Schritt für Schritt. Jeder Schritt enthält die echten Schalter. Schalte ein paar Dinge ein, die dir gefallen.
4. Klicke in der Anleitung auf **Meine Fenster verschieben** und ziehe alles, was du eingeschaltet hast (Fertigkeitsleisten, Gruppenrahmen und so weiter), dorthin, wo du es haben willst. Klicke **Fertig** oder drücke Esc.
5. Gib später wieder `/fqol` ein. Das Hauptfenster öffnet sich mit jeder Funktion und allen ihren Optionen.

### Geführte Einrichtung: Hier starten

Hier starten ist eine kurze Anleitung mit den echten Schaltern des Addons. Was du in der Anleitung einstellst, ist wirklich eingestellt. Sie hat 8 Schritte und dauert etwa 2 Minuten.

- Sie öffnet sich von selbst, wenn du zum ersten Mal `/fqol` eingibst.
- **Zurück**, **Weiter** und **Überspringen** sind unten. **Überspringen** schließt die Anleitung für immer, das X nur für jetzt. Klicke einen Punkt an, um zu einem Schritt zu springen.
- Nichts schaltet sich von selbst ein. Ein paar Schalter sind als guter erster Versuch mit **(empfohlen)** markiert; jeder bleibt aus, bis du ihn anklickst.
- Der erste und der letzte Schritt haben einen Knopf für das Einführungsvideo.
- Der letzte Schritt zeigt, was an und was aus ist.
- Noch einmal? Klicke **Hier starten** in der Titelleiste des Hauptfensters oder gib `/fqol start` ein.

Die 8 Schritte:

1. **Willkommen bei Fury's Quality of Life**: Quality of Life ist eine Kiste voller kleiner Helfer. Jeder spart dir einen Klick oder eine Sorge.
2. **Aufgeräumte Taschen, schnelles Handwerk**: Weniger Klicks, wenn du Ausrüstung verwertest oder Beute öffnest.
3. **Bereit für Gruppen**: Helfer für Verliese, Prüfungen und die Gruppensuche.
4. **Mit deiner Gruppe teilen**: Wenn alle teilen, siehst du, wie die ganze Gruppe war, nicht nur du.
5. **Bleib satt und repariert**: Starte nie einen Kampf hungrig oder mit kaputter Ausrüstung.
6. **Weniger Nachfragen**: Das Spiel stellt viele Fragen. Diese Schalter beantworten einige für dich.
7. **Dein eigener Bildschirm**: Füge eigene Leisten und Fenster hinzu und stelle sie hin, wo du willst.
8. **Alles bereit**: Gut gemacht. Das hast du eingeschaltet.

Die Anleitung zeigt zuerst die Schalter, die die meisten wollen, nicht jeden. Alles andere steht im Hauptfenster (`/fqol`).

### Die wichtigste Annehmlichkeit: Alles auswählen beim Verwerten
Ein Knopf **Alles auswählen** neben dem großen Gegenstandsplatz legt mit einem Klick jeden Gegenstand der Liste, die du gerade ansiehst, in den Platz. Er lässt deine gesperrten Gegenstände, Set-Gegenstände und analysierbaren Gegenstände in Ruhe, und er wählt nur aus: Verwerten drückst du weiterhin selbst.  

- **Alles startet ausgeschaltet.**  Das Addon tut nichts, bis du eine Funktion einschaltest.
- **Es wählt nur aus.**  Nichts wird verwertet, bis du die Verwerten-Taste des Spiels selbst drückst, und das Spiel fragt weiterhin nach einer Bestätigung.
- **Anfangs vorsichtig.**  Set-Gegenstände, Ausrüstung, die du noch analysieren kannst, hergestellte Ausrüstung, Arsenal-Ausrüstung und alles über Überragend (blau) bleiben außen vor, bis du sie erlaubst.
- **Sperren werden beachtet.**  Gegenstände, die du im Spiel gesperrt hast, werden nie ausgewählt. Ebenso wenig Gegenstände, die FCO ItemSaver oder Item Saver schützen, falls du eines davon nutzt.

### Fenster platzieren: Meine Fenster verschieben

Oben in den Einstellungen (oder `/fqol move`): Jedes Quality-of-Life-Fenster, das du eingeschaltet hast, erscheint auf einmal und entsperrt, sodass du sie aneinander ausrichten kannst. Die Gruppenrahmen zeigen 12 Beispielspieler und die Gefährten 3 Beispiele, wie in einer vollen Prüfung. Die Abfragen des Spiels (Bereitschaftschecks, Abstimmungen, Gruppeneinladungen, Wiederbeleben), seine Wiederbelebungsleiste und sein Todesfenster, die in Prüfungen unten auftauchen, erscheinen ebenfalls als Felder, die du ziehen kannst. Fenster deiner anderen Fury-Addons (Tank Toolset, die Leiste von Command Center) werden mit ihnen entsperrt. Ebenso alle eigenen Fenster des Spiels, die sein HUD-Editor (Esc-Menü) verschiebt: Kompass, Questverfolgung, Verbesserungen, Synergie, Warnungen, Ankündigungen und mehr. Ein Ablegen speichert über den HUD-Editor des Spiels, sodass beide immer übereinstimmen; Rechtsklick auf ein Spielfeld setzt es zurück. **Spielfenster** auf dem Banner zeigt oder verbirgt die Felder des Spiels. Fertig oder Esc sperrt sie und öffnet wieder die Einstellungen. **Positionen zurücksetzen** setzt sie dorthin zurück, wo sie anfangs waren.  

**Tastatur und Maus:** gemacht für die Tastatur- und Maus-Oberfläche. Es ist nicht für den Gamepad-Modus gebaut oder getestet.  

**Benötigt:** [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (Version 43 oder neuer). Installiere es separat, über den Link oder indem du in Minion nach LibAddonMenu suchst. Ohne es lädt dieses Addon nicht.  
**Benötigt außerdem:** [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.21.07 oder neuer), die gemeinsame Bibliothek aller Fury-Addons: ihr Aussehen, ihre Fenster und Einstellungsseiten; und [LibFoodDrinkBuff](https://www.esoui.com/downloads/info1902-LibFoodDrinkBuff.html) von Scootworks und Baertram (Version 19 oder neuer), damit die Essensfunktionen jedes Essen und Getränk kennen. Suche in Minion nach LibFury und LibFoodDrinkBuff. Ohne sie lädt dieses Addon nicht.  
**Benötigt außerdem:** [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 oder neuer), eine Bibliothek von votan, Sharlikran und Dack. LibFury braucht sie, also auch jedes Fury-Addon. Suche in Minion nach LibAsync. Ohne sie lädt dieses Addon nicht.  

## Erste Schritte

1. Gib `/fqol` im Chat ein. Beim ersten Mal nach einer neuen Installation öffnet sich eine kurze Anleitung **Hier starten**: ein Schritt für jede Sache, die du vielleicht willst, mit den echten Schaltern. Danach öffnet sich das Hauptfenster: links die Funktionen in sechs Gruppen (Kampf, Ausrüstung und Inventar, Gruppen und Verliese, Pop-ups und Nachfragen, Instandhaltung, Welt und Spiel), jede als An oder Aus markiert, mit einer Übersicht zuerst. Wähle eine aus, und rechts steht zuerst, was sie tut, mit ihren Einstellungen direkt darunter.
2. Zu viele Funktionen zum Scrollen? **Springen zu** unter dem Suchfeld bringt die Liste zu einer Gruppe. **Nach oben** an jeder Gruppenüberschrift bringt sie wieder nach oben.
3. Wähle links **Verwerten** und schalte **Knöpfe Alles auswählen und Nichts auswählen** ein.
4. Öffne den Reiter Verwerten einer Handwerksstation und klicke **Alles auswählen**.

## Verwerten

*Ein Schalter schaltet es überall ein. Es startet ausgeschaltet. Entferne in den Einstellungen den Haken bei einem Bildschirm, um es dort auszublenden.*  

- **Handwerksstationen:**  Der Reiter Verwerten der Schmiede-, Schneider-, Schreiner- und Schmuckhandwerksstationen.
- **Verzauberungstische:**  Der Reiter Extraktion, für Glyphen.
- **Verwertungs-Gehilfe:**  Der Alles-verwerten-Bildschirm von Giladil dem Lumpensammler.

- Ein Klick wählt jeden Gegenstand der Liste auf dem Bildschirm aus. Der Reiter, auf dem du bist, und "Gegenstände in der Bank einbeziehen" zählen beide, also wählst du die Liste und der Knopf füllt den Platz.
- Das Spiel nimmt bis zu 100 Gegenstände auf einmal. Bei mehr verwerte und klicke erneut Alles auswählen.
- Nach jedem Klick sagt eine Chatzeile, wie viele Gegenstände ausgewählt wurden und warum die anderen ausgelassen wurden, zum Beispiel: 31 Gegenstände ausgewählt. Ausgelassen wurden 6: 4 Set-Gegenstände, 2 mit analysierbarer Eigenschaft.
- **Nichts auswählen**, direkt darunter, leert den Platz wieder. Du kannst weiterhin jeden Gegenstand von Hand hinzufügen oder entfernen.
- **Ausgewähltes im Chat listen** (eigener Schalter, startet ausgeschaltet): Chatzeilen mit einem Link zu jedem Gegenstand, der hineinkam.
- **Platz gefüllt halten** (eigener Schalter, startet ausgeschaltet): Nach Alles auswählen folgt auf jedes Verwerten der nächste Stapel, sodass ein volles Inventar nur ein paar Druck auf die Verwerten-Taste braucht. Es stoppt, wenn die Liste leer ist, wenn du Nichts auswählen klickst oder wenn du die Station verlässt.

## Was Alles auswählen in Ruhe lässt

**Immer**

- Gegenstände, die du im Spiel gesperrt hast.
- Gegenstände, die FCO ItemSaver oder Item Saver vor dem Verwerten schützen.

**Bis du es in den Einstellungen erlaubst**

- **Set-Ausrüstung:** Ausrüstung, die zu einem Gegenstandsset gehört.
- **Setteile, die du noch nicht gesammelt hast:** bleiben außen vor, auch wenn Set-Gegenstände erlaubt sind, damit du sie zuerst binden kannst.
- **Ausrüstung mit einer Eigenschaft, die du** mit diesem Charakter **noch analysieren kannst**.
- **Hergestellte Ausrüstung und Glyphen:** von einem Spieler hergestellte Ausrüstung und Glyphen, damit Glyphen für einen Schrieb bleiben, bis du sie abgibst.
- **Ausrüstung in einer Arsenal-Zusammenstellung.**
- **Höchste Qualität zum Auswählen:** Gegenstände über dieser Qualität bleiben außen vor. Sie beginnt bei Überragend (blau). Rüstung und Waffen, Schmuck und Glyphen haben jeweils ihre eigene; Schmuck und Glyphen folgen Rüstung und Waffen, bis du sie einstellst.

**Wenn du sie einschaltest (jede startet ausgeschaltet)**

- Ausrüstung, die du noch mit deiner Gruppe handeln kannst.
- Gebundene Ausrüstung.
- Transmutierte Ausrüstung.
- Rekonstruierte Ausrüstung.
- Ausrüstung mit einer Eigenschaft, die du unter **Zu behaltende Eigenschaften** anhakst (wähle so viele, wie du willst: Verziert, Nirngeschliffen, Intrikat oder jede andere; anfangs ist nichts angehakt).

**Auto-Verwerten (eigener Schalter, startet ausgeschaltet)**

- Wenn du einen angehakten Verwertungsbildschirm öffnest, wird alles, was Alles auswählen aus deinem Inventar nehmen würde, für dich verwertet, ein Stapel nach dem anderen, und eine Chatzeile sagt, was verwertet wurde.
- Ein Fenster fragt zuerst und listet jeden Gegenstand mit Namen, Art, Eigenschaft und Set. Fahre mit der Maus über einen, um seinen Tooltip zu sehen, und entferne den Haken bei allem, was du behalten willst (du kannst das Fenster ausschalten). Es hat seine eigene höchste Qualität, anfangs Erlesen (grün), und geht nie über die von Alles auswählen hinaus.
- Hergestellte Ausrüstung bleibt immer außen vor (eigene Prüfung), damit Gegenstände, die für einen Schrieb hergestellt wurden, erhalten bleiben. **Auch aus meiner Bank verwerten** (aus) nimmt deine Bank dazu.
- Es wartet, solange Meticulous Disassembly nicht voll ausgebaut ist, die Extraktions-Passive des Handwerks nicht voll ausgebaut ist oder dein Inventar keinen Platz hat. Jede Prüfung lässt sich ausschalten. Ein Schrieb für dieses Handwerk geht immer vor: Solange er noch Gegenstände herzustellen hat, wartet es an der Station, bis sie hergestellt sind. Wenn eine Prüfung es aufhält, sagt eine rote Chatzeile „lief nicht“, welche. Jeder Besuch endet mit einer Zeile, die sagt, ob es gelaufen ist.

## Alle veredeln

*Zwei Schalter. Beide starten ausgeschaltet.*  

- Ein Knopf **Alle veredeln** auf dem Reiter Veredeln der Schmiede-, Schneider-, Schreiner- und Schmuckhandwerksstationen. Ein Klick legt jedes Rohmaterial, von dem du 10 oder mehr hast, in den Platz, sodass ein Druck auf Veredeln alle erledigt.
- Es wählt nur aus: Nichts wird veredelt, bis du Veredeln selbst drückst. Gegenstände, die du gesperrt hast, bleiben außen vor. **Nichts auswählen**, direkt darunter, leert den Platz wieder.
- **Auto-Veredeln** (eigener Schalter, startet ausgeschaltet): Wenn du eine dieser Stationen selbst öffnest, werden die Rohmaterialien dieses Handwerks für dich veredelt, ein Stapel nach dem anderen, und eine Chatzeile sagt, was veredelt wurde.
- Auto-Veredeln wartet, solange Meticulous Disassembly nicht voll ausgebaut ist, die Extraktions-Passive des Handwerks nicht voll ausgebaut ist oder dein Inventar keinen Platz hat. Jede Prüfung lässt sich ausschalten. Ein Schrieb für dieses Handwerk geht immer vor: Solange er noch Gegenstände herzustellen hat, wartet es an der Station, bis sie hergestellt sind. Wenn eine Prüfung es aufhält, sagt eine rote Chatzeile „lief nicht“, welche. Jeder Besuch endet mit einer Zeile, die sagt, ob es gelaufen ist.
- **Schmuckkörner auslassen** (startet ausgeschaltet): Terne-, Iridium-, Zirkon- und Chromkörner bleiben übrig, damit du sie von Hand veredelst.
- Wenn du ein Addon hast, das dies tut, schalte es dort aus, damit sie sich nicht in die Quere kommen.

## Angeln

*Sechs Schalter. Alle starten ausgeschaltet.*  

- **Anbiss-Alarm:**  Ein Ton und ein Aufblitzen über den Bildschirm, sobald ein Fisch anbeißt, sodass du beim Warten wegschauen kannst. Einholen musst du weiterhin selbst. Wähle den Ton oder keinen, und probiere ihn mit einem Knopf in den Einstellungen aus.
- **Richtigen Köder wählen:**  Wenn du einen Fischgrund ansiehst, wird der Köder gewählt, der zu seinem Wasser passt. Wenn du beide Köder für dieses Wasser dabeihast, wird der benutzt, von dem du am meisten hast.
- **Warnung bei fast vollem Inventar:**  Wenn ein Fisch anbeißt und dein Inventar 5 oder weniger freie Plätze hat, sagen es eine Chatzeile und ein kurzer Ton.
- **Ansage für seltene Fische:**  Wenn ein seltener Fisch (die Art, die die Angel-Errungenschaften zählen) in deinem Inventar landet, blitzt sein Name über den Bildschirm, und eine Chatzeile verlinkt ihn.
- **Knopf Alle filetieren:**  Ein Eintrag in der Tastenleiste unten im Inventarbildschirm, der jeden Fisch in deinem Inventar filetiert. Drücke ihn erneut, um zu stoppen. Außerdem `/fqol fillet` und eine Taste, die du belegen kannst.
- **Auto-Filetieren:**  Jeder Fisch wird filetiert, sobald er in deinem Inventar landet, ohne Knopf, sobald du mit dem Angeln aufhörst und nicht im Kampf bist. Beide stoppen bei den freien Inventarplätzen, die unter Behälter eingestellt sind.

- **Brackwasser:** Krabbler oder Fischrogen. **Flüsse:** Insektenteile oder Alse. **Seen:** Innereien oder Elritze. **Salzwasser:** Würmer oder Döbel.
- Ist keiner der beiden Köder im Inventar, wird Einfacher Köder benutzt, falls du welchen hast. Eine Chatzeile sagt, was gewählt wurde.
- Der Köder wird jedes Mal einmal gewählt, wenn du einen Fischgrund ansiehst. Ein Köder, den du danach von Hand wählst, bleibt, bis du wegschaust.
- Das Wasser wird aus dem englischen Namen des Fischgrunds gelesen, daher braucht die Köderwahl das Spiel auf Englisch.

## Warteschlangen-Alarm

*Ein Schalter. Startet ausgeschaltet.*  
Wenn die Verliessuche, eine Schlachtfeld-Warteschlange oder eine andere Gruppensuche-Warteschlange fragt, ob du bereit bist, sagen es dir ein Ton und **Deine Warteschlange ist bereit!** über den Bildschirm, damit du es nicht verpasst, während du wegschaust. Annehmen musst du weiterhin selbst, es sei denn, Bereitschaftscheck annehmen ist an. Es hat seine eigene Tonwahl und einen Knopf zum Ausprobieren.  

**Bereitschaftscheck für mich annehmen** (eigener Schalter): Wenn die Warteschlange aufgeht, wird sie nach einer kurzen Wartezeit für dich angenommen, 3 Sekunden, wenn du es nicht änderst (0 bis 10). Lehne in dieser Zeit ab, um draußen zu bleiben. Es wartet, solange du im Kampf bist, und eine Chatzeile sagt, wann es angenommen hat. Funktioniert mit oder ohne den Alarm. Startet ausgeschaltet. Wenn andere Addons ein automatisches Annehmen eingeschaltet haben, schalte es dort aus, damit nur eines davon annimmt.  

## Rüstungssperre

- **Getragenes sperren** setzt die Sperre des Spiels auf jedes Ausrüstungsteil, das der Charakter trägt, beide Waffenleisten eingeschlossen. Ein gesperrter Gegenstand kann nicht verwertet, verkauft, gehandelt oder zerstört werden, und Alles auswählen nimmt ihn nie.
- **Getragenes entsperren** nimmt die Sperren wieder ab.
- Beides sind Knöpfe in den Einstellungen, `/fqol lock` und `/fqol unlock`, sowie Tasten, die du belegen kannst.
- Schalte **Knöpfe im Inventarbildschirm** ein, dann sitzen beide auch nebeneinander unter deiner Ausrüstung und deinen Werten, links im Inventarbildschirm. Startet ausgeschaltet.
- Es sperrt, was in diesem Moment getragen wird. Nachdem du die Ausrüstung gewechselt hast, klicke es erneut.

## Verliesliste der Verliessuche

*Zwei Schalter. Beide starten ausgeschaltet.*  

- **Verliese von A bis Z:** die normalen und Veteranen-Verlieslisten der Verliessuche in der Reihenfolge von A bis Z, nach den eigenen Namen des Spiels, sodass es in jeder Sprache funktioniert. Zufälliges Verlies bleibt oben.
- **DLC-Verliese in Gold:** Verliese, die mit einem DLC oder Kapitel kommen, heben sich in Gold ab.
- **Heutige Gelöbnisse markieren:** „(täglich)“ hinter den drei heutigen Gelöbnissen der Unerschrockenen, sodass du sie siehst, bevor du sie annimmst. `/fqol pledges` nennt die heutigen und morgigen im Chat. Die Reihenfolge stammt von der [Seite Undaunted Pledges auf UESP](https://en.uesp.net/wiki/Online:Undaunted_Pledges) (CC BY-SA 2.5). Englische Verliesnamen.

## Stickerbuch-Warteschlange

*Ein Schalter. Startet ausgeschaltet.*  

- Ein Auswahlmenü neben dem Filter der Verliesliste der Verliessuche (Bestimmtes Verlies). Wähle eine oder mehrere Listen, und die Verliese, die sie abdecken, werden angehakt. Beitreten drückst du selbst.
- Die Listen: fehlende Setteile (normal), fehlende Monsterhelme (Veteran), offene Verliesquests (normal oder Veteran) und heutige Gelöbnisse (normal oder Veteran).
- Es liest die Setsammlung des Spiels und deine abgeschlossenen Quests, sodass neue Verliese ohne Update zählen. Die heutigen Gelöbnisse kommen aus dem Gelöbniskalender (Heutige Gelöbnisse markieren). `/fqol stickerdebug` zeigt, was es für jedes Verlies findet.

## Wolkenruh-Leistenwechsel

*Ein Schalter. Startet ausgeschaltet.*  

- In Wolkenruh verletzt dich Voltaic Overload bei jedem Leistenwechsel, solange es anhält. Wenn es dich trifft, wechsle einmal auf deine weniger wichtige Leiste. Nach diesem einen Wechsel ist der Leistenwechsel gesperrt, bis Voltaic Overload endet, damit ein zweiter Wechsel aus Gewohnheit nicht passieren kann.
- Es hört nur in Wolkenruh zu. Überall sonst tut es nichts.

## Kampfprotokoll

*Ein Schalter pro Ort. Alle starten ausgeschaltet.*  
Das eigene Kampfprotokoll des Spiels (`/encounterlog`) schreibt jeden Treffer, jede Heilung und jede Verbesserung eines Kampfes nach Documents\Elder Scrolls Online\live\Logs\Encounter.log, für Kampfprotokoll-Webseiten. Wähle die Orte: Gruppenverliese, Prüfungen, Arenen, das Endlose Archiv, Häuser, Schlachtfelder, Cyrodiil, Kaiserstadt. Das Protokoll schaltet sich ein, wenn du ankommst, und wieder aus, wenn du gehst.  

- Nur ein Protokoll, das dieses Addon gestartet hat, wird ausgeschaltet. Ein Protokoll, das du selbst gestartet hast, bleibt unberührt.
- **Normal oder Veteran:** Gruppenverliese, Prüfungen und Arenen haben jeweils ihre eigene Wahl: beides, Nur Veteran oder Nur normal.
- **Beim Ankommen:** Automatisch oder Jedes Mal fragen (ein kleines Fenster fragt „Kampfprotokoll hier starten?“).
- **LOG-Markierung:** eine kleine verschiebbare Markierung auf dem Bildschirm, solange das Protokoll aufzeichnet.
- `/fqol log` und eine Taste schalten es von Hand ein oder aus. Die eigene Einstellung „In Kampfprotokollen anonym erscheinen“ des Spiels ist dort auch.
- Die Datei wächst schnell, Hunderte MB an einem Abend mit Prüfungen. Lösche ab und zu alte Protokolle.

## @Namen

*Drei Schalter. Alle starten ausgeschaltet.*  
Zeigt @Namen statt Charakternamen im **Gruppenfenster**, in den **Bestenlisten** und in der **Kaiserliste**. Fahre mit der Maus über einen Namen, um den Charakternamen zu sehen.  

## Ansagen für Truhe und schweren Sack

*Zwei Schalter. Beide starten ausgeschaltet.*  
Addons können nicht von selbst im Chat schreiben, daher füllen diese nur das Gruppenchat-Feld: Drücke Enter, um es zu senden, oder Escape, um es zu verwerfen. Nur solange du in einer Gruppe bist, nie während du schon tippst und nie mitten in einem Kampf.  

- **Truhen:** Wenn du in einem Gruppenverlies oder einer Prüfung das Schloss einer Truhe geknackt hast, öffnet sich das Feld mit „Truhe gefunden (Fortgeschritten)“. Es wartet, bis der Schlossknack-Bildschirm zu ist. Ein eigener Schalter fügt Truhen in Gewölben und draußen in der Welt hinzu.
- **Schwere Säcke:** Wenn du einen schweren Sack plünderst, öffnet sich das Feld mit "Heavy sack here", einmal für jeden Sack. Braucht das Spiel auf Englisch.
- Ändere beide Texte in den Einstellungen. Im Truhentext steht %s für das Schloss: Einfach, Mittel, Fortgeschritten oder Meister.

## Wer hat gepullt

*Startet ausgeschaltet.*  
Wenn du in Gruppenverliesen, Prüfungen und Arenen in den Kampf gehst, nennt eine Zeile in deinem eigenen Chatfenster, wer gepullt hat, mit seiner Rolle und dem Boss, falls es einen gibt. Es richtet sich nach dem ersten Schadensbericht, den ein Gruppenmitglied über LibGroupCombatStats teilt (optionale Bibliothek; die meisten Prüfungsspieler nutzen ein Addon, das sie verwendet, und wenn du dies einschaltest, teilst du darüber auch deine eigenen Schadenszahlen). Kommt kein Bericht rechtzeitig, sagt es, dass es unklar ist. Niemand sonst sieht es. Schalter: Weglassen, wenn ein Tank gepullt hat, Nur Bosskämpfe, „Unklar“ ausblenden. Es kann auch auf dem Bildschirm aufblitzen oder nach dem Kampf ins Gruppenchat-Feld gehen, damit du es sendest. Berichte kommen etwa alle zwei Sekunden, es ist also eine gute Annäherung, kein Schiedsrichter.  

## Gruppensuche

*Startet ausgeschaltet.*  
Ein kleines Fenster auf deinem Bildschirm, das Gruppen aus der Gruppensuche auflistet, sobald sie erscheinen, damit du beitreten kannst, ohne die Gruppensuche zu öffnen. Doppelklicke eine Gruppe, um dich zu bewerben, Rechtsklick für mehr.

- Die obere Zeile: die Kategorie (Klick für die Liste), Normal oder Veteranen (Klick zum Umschalten), deine Rolle (Klick zum Ändern) und wie viele Gruppen gefunden wurden. Die Symbole für Verteidigung, Heilung und Schaden stehen über den Zählspalten; eine volle Rolle ist ausgegraut.
- Grün ist deine eigene Gruppe, gelb eine Gruppe, bei der du dich beworben hast. Rechtsklick auf eine Gruppe, um den Anführer anzuflüstern, den Ort zu beobachten (ein Ton und ein Hinweis, wenn eine neue Gruppe erscheint), ihn auszublenden oder den Anführer auf die schwarze Liste zu setzen.
- **Eintrag-Werkzeuge**: Eine kleine Leiste links vom Erstellen-Bereich der Gruppensuche: dein letzter Eintrag und gespeicherte Einträge, Eintragen, Neu einstellen sowie Titel- und Beschreibungsfarben. Füllt das Formular des Spiels mit dem gewählten Eintrag. Ändere, was du willst, und stelle ihn dann ein.
- In der Steuerung des Spiels: Fenster zeigen oder verbergen, nächste Kategorie, Normal oder Veteranen und letzten Eintrag neu einstellen. /fgroupfinder zeigt oder verbirgt das Fenster ebenfalls.

## Lauf-Punktekarte

*Startet ausgeschaltet.*  
Am Ende eines Verlieses, einer Prüfung, einer Arena oder einer anderen Instanz eine Punktekarte für den Lauf: Abschlusszeit, Kampfzeit, Kills, Tode jeder Person und wo sie starben, Schaden und Heilung jeder Person mit ihrem Anteil an der Gruppe, ein Abschnitt für jeden Bosskampf und deine eigenen Werte (größter Treffer, kritische Treffer, erlittener und geblockter Schaden).  

- **Bosskämpfe:** Jeder Boss bekommt einen eigenen Abschnitt. Ein Kampf endet erst als Wipe, wenn die ganze Gruppe gleichzeitig tot ist; einzelne Tode, kurz endender Kampf oder ein Boss, der für eine Phase verschwindet, bleiben ein Versuch. Jeder Wipe ist ein eigener Versuch.
- **Werte der Gruppe:** Schaden und Heilung der anderen erscheinen nur, wenn sie ein Addon nutzen, das sie über LibGroupCombatStats teilt (optionale Bibliothek). Deine eigenen Werte erscheinen immer.
- **Anzeigen:** am Ende des Laufs einblenden oder nur, wenn du sie öffnest. `/fqol lastrun` oder die Taste öffnet das Fenster jederzeit mit deinem letzten Lauf. Im Drop-down **Lauf** wählst du einen älteren; **Behaltene Läufe** legt fest, wie viele bleiben.
- **Kopieren** zeigt die ganze Punktekarte als Text mit Tabs, schon markiert: Strg+C drücken und einfügen, wo du willst.
- Das Fenster lässt sich an jeder Kante und Ecke ziehen und merkt sich Größe und Platz.
- Außerhalb von Instanzen läuft nichts.

## Fertigkeitsleisten

*Startet ausgeschaltet.*  

- Unsere eigene Aktionsleiste in zwei Reihen: deine vordere Leiste oben, deine hintere Leiste darunter und ein grüner Pfeil an der Leiste, auf der du bist.
- Dein Schnellzugriff links und beide ultimativen Fähigkeiten rechts, die vordere oben und die hintere darunter.
- Jeder Platz zeigt, wie lange seine Wirkung noch dauert. Deine ultimative Kraft kann einmal angezeigt werden, rechts von den beiden ultimativen Fähigkeiten, und bei jeder ultimativen Fähigkeit ihre Kosten: grün, wenn du genug dafür hast, gelb ab 90 %, rot darunter. Eine bereite ultimative Fähigkeit bekommt einen dickeren Rahmen.
- Mit eigenen Schaltern zeigen Fertigkeiten das Symbol des Fähigkeitenstils, den du ausgerüstet hast, und ein eingeschalteter Umschalter (etwa ein Banner oder eine Aura) bekommt einen dicken goldenen Rahmen mit Leuchten und dem animierten goldenen Wirbel des Spiels. Eine bereite ultimative Fähigkeit kann auch die eigene grüne Bereit-Animation des Spiels abspielen. Timer-Aussehen wählt, wie die verbleibende Zeit angezeigt wird: Aktuell, Hell, Groß oder Kleine Ecke.
- In Werwolfgestalt (oder mit Volendrung, der Irrlichtgestalt in Lucent Citadel oder jeder anderen Leiste, die das Spiel einwechselt) erscheint diese Leiste in der oberen Reihe, solange sie aktiv ist.
- Die Leiste, auf der du nicht bist, ist abgedunkelt, die ultimative Fähigkeit eingeschlossen. Tastenbeschriftung, der Schnellzugriff und ultimative Kraft mit Kosten haben jeweils einen eigenen Schalter. Stelle die Größe in den Einstellungen ein, verschiebe sie mit **Meine Fenster verschieben** und blende die Aktionsleiste des Spiels aus, wenn du willst.
- Mit dem Mauszeiger ziehst du eine Fertigkeit von einem Platz herunter oder auf einen anderen, ein Rechtsklick entfernt sie. **Fertigkeiten auf den Leisten sperren** in den Einstellungen schaltet das ab.
- Deine Tasten lösen weiterhin die Knöpfe des Spiels aus, daher braucht eine Fertigkeit oder die ultimative Fähigkeit der hinteren Leiste zuerst einen Leistenwechsel.

## Gruppenrahmen

*Startet ausgeschaltet.*  
Unsere eigenen Gruppenrahmen: eine Reihe pro Mitglied, zuerst Tanks, dann Heiler, dann Schaden. Jede Reihe hat das Rollensymbol in der Farbe der Rolle (sodass es nie nur von der Farbe abhängt), den @Namen, CP (oder Stufe), maximales Leben (etwa 46.8k) und den Prozentwert, und die Leiste füllt sich in der Farbe der Rolle. Bis zu 4 Mitglieder stehen in einer Spalte; in einer Prüfung (5 bis 12) zwei Spalten zu je 6. Mit eigenen Schaltern verblasst ein Mitglied außerhalb der Unterstützungsreichweite, ein Tod spielt einen Ton, und die Rahmen bleiben auf dem Bildschirm, wenn du nicht in einer Gruppe bist (deine eigene Reihe). Die Leiste eines toten Mitglieds wird schwarz, mit einem Totenkopf und „Tot“. Die Reihe des Gruppenleiters hat einen Stern, und ein Mitglied, das gerade eine Horn-Verbesserung hat (War Horn, Sturdy Horn oder Aggressive Horn), zeigt das Horn-Symbol, sodass du auch siehst, wer außer Reichweite war. Fahre mit der Maus über eine Reihe für Charaktername, Klasse, Rolle, genaues Leben und Zone. Rechtsklick auf eine Reihe öffnet das Gruppenmitglied-Menü des Spiels (flüstern, zum Spieler reisen, Freund hinzufügen, rauswerfen, zum Anführer befördern und der Rest, wie im Gruppenfenster). „Gruppenrahmen des Spiels ausblenden“ lässt nur unsere auf dem Bildschirm, solange du in einer Gruppe bist. Verschiebbar.  

## Gruppenrahmen: Gruppenbegleiter

*Startet ausgeschaltet.*  
Jeder Gefährte in deiner Gruppe, deiner auch, jeweils mit dem @Namen seines Besitzers neben seinem Namen, seiner Stufe und seinem Leben. Allein dein eigener Gefährte. Die Leiste eines niedergestreckten Gefährten wird schwarz, mit einem Totenkopf und „Am Boden“. „Gefährtenrahmen des Spiels ausblenden“ lässt nur unseren auf dem Bildschirm. Verschiebbar.  

## Ressourcenleisten

*Startet ausgeschaltet.*  
Dein eigener Rahmen: Klassensymbol, Name und Championpunkte in Gold oben, dann Leben, Magicka und Ausdauer (immer in dieser Reihenfolge), jeweils mit aktuellem und maximalem Wert links und dem Prozentwert rechts. Darunter zeigt eine dünne Leiste, wie nah dein nächster Championpunkt ist (unter Stufe 50 deine nächste Stufe); fahre mit der Maus darüber für die Zahlen. „Ressourcenleisten des Spiels ausblenden“ lässt nur unsere auf dem Bildschirm. Verschiebbar.  

## Seitenleiste

*Startet ausgeschaltet.*  
Eine kleine aufrechte Leiste mit sechs Knöpfen auf dem Spielbildschirm, von A bis Z. Gehilfe: Klicke für ein Menü der Arten, die du besitzt (Bankier, Händler, Lumpensammler zum Verwerten, Rüstmeister, Schmuggler), und wähle einen aus, um ihn zu rufen; welcher Bankier, Händler und so weiter, wird in den Einstellungen gewählt, sonst der erste, den du besitzt. Gefährte: Klicke für ein Menü der Gefährten, die du besitzt. Jeder zeigt den, den du draußen hast, und wenn du diesen erneut wählst, wird er weggeschickt. Schwierigkeit: zeigt normal oder Veteran; klicke zum Wechseln, wenn das Spiel es zulässt (allein oder als Gruppenleiter, nicht in einem Verlies). Aktionen: Klicke für deine Lieblingsaktionen, von A bis Z, und Alle Aktionen, das das Aktionen-Fenster des Spiels öffnet; klicke dort mit rechts auf eine Aktion und wähle Zu Favoriten der Seitenleiste hinzufügen, und klicke mit rechts auf einen Favoriten im Menü, um ihn zu entfernen. Rolle: zeigt deine Rolle in der Gruppensuche; klicke, um eine andere zu wählen. Werkzeuge: Klicke für ein Menü der Werkzeuge, die du aus Sammlungen > Werkzeuge besitzt (wie das Auge des Antiquars), von A bis Z; wähle eines, um es zu benutzen. Die Knöpfe brauchen den Mauszeiger. Jeder Knopf hat einen Tooltip. Verschiebbar.  

## Stapelanzeige: Crux-Zahl auf Fähigkeiten (Arkanist)

*Startet ausgeschaltet.*  
Für Arkanisten: die Zahl deiner Crux (1 bis 3), unten rechts auf jeder ausgerüsteten Fertigkeit, die Crux verwendet, etwa Fatecarver und Remedy Cascade, auf der Aktionsleiste des Spiels und auf Fertigkeitsleisten. Grün bei 3.  

## Stapelanzeige

*Startet ausgeschaltet.*  

- Eine kleine Reihe für jeden Klassenstapel, den du einschaltest: Arkanist-Crux, Zauberer Bound Armaments, Drachenritter Molten Whip (Seething Fury), Nachtklinge Grim Focus und seine Veränderungen, Totenbeschwörer Flame Skull und seine Veränderungen sowie Hüter Fetcher Infection.
- Jede Reihe hat ein Feld pro Stapel, das mit dem Symbol der Fertigkeit aufleuchtet und sich von unten füllt, während der Stapel kommt, mit goldenem Rahmen, wenn alle voll sind. Eine Reihe erscheint, solange ihre Fertigkeit auf einer der beiden Leisten ausgerüstet ist oder solange du Stapel hast.
- Eigene Schalter fügen hinzu: die verbleibende Zeit als Zahl, eine Timer-Leiste, eine Warnung, wenn die Stapel bald auslaufen (rot, pulsierend und auf Wunsch mit Ton), ein Pulsieren oder einen Ton, wenn sie voll sind, und nur im Kampf. Stelle die Größe in den Einstellungen ein und verschiebe sie mit **Meine Fenster verschieben**.

## Arsenal-Stil

*Startet ausgeschaltet.*  

- Arsenal-Stil gehört hierher, zu Quality of Life. [Fury's Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html) hatte im Dezember 2026 ein paar Tage lang eine eigene Kopie und hat sie nicht mehr: Wenn du es dort genutzt hast, kommen deine Einstellungen und gespeicherten Aussehen von selbst zurück, sobald beide Addons zum ersten Mal an sind. Solange Fury's Armory Toolset ein Aussehen mit jeder seiner Varianten speichert, sind „Mein Aussehen speichern“ und seine Schalter hier ausgegraut; die Extras im Arsenal-Bildschirm gehen weiter.
- Das Arsenal des Spiels speichert deine Ausrüstung, Fertigkeiten und Championpunkte, aber nicht dein Aussehen. Ist dies an, speichert das Speichern einer Zusammenstellung auch, was du draußen hast: Kostüm, Kopfbedeckung, Frisur, Erscheinung, Verwandlung, Bemalung, Verzierungen, Persönlichkeit, Reittier und Begleiter. Dein Titel, deine Rolle in der Gruppensuche und die Fähigkeitenstile auf deinen ausgerüsteten Fertigkeiten haben eigene Schalter.
- Das Laden der Zusammenstellung setzt sie einzeln zurück, wartet jeweils, bis das Spiel es bestätigt, und nie im Kampf. Ein Begleiter oder Reittier, den du dort, wo du bist, nicht benutzen kannst (ein Haus, Cyrodiil), kommt zurück, wenn du das nächste Mal an einem Ort ankommst, wo es geht. Eine Zusammenstellung, die gespeichert wurde, wo das Spiel deinen Begleiter ausblendet, behält diesen Begleiter trotzdem.
- Der Titel wird über seinen Namen gespeichert, sodass das Freischalten eines neuen Titels ihn nicht ändern kann. Eine Chatzeile sagt, was gespeichert oder wiederhergestellt wurde, und `/fqol styles` listet auf, was jede Zusammenstellung behält.
- Mit eigenem Schalter zeigen kleine Symbole rechts in der Kopfzeile der geöffneten Zusammenstellung im Arsenal-Bildschirm, was diese Zusammenstellung behält (fahre mit der Maus über eines für seinen Namen und den gespeicherten Titel).
- Mit eigenem Schalter schützt ein Schloss neben dem Pfeil der geöffneten Zusammenstellung diese Zusammenstellung davor, versehentlich überschrieben zu werden (Speichern ist ausgegraut); Laden funktioniert weiterhin.
- Mit eigenem Schalter listet „Sortieren:“ oben rechts im Arsenal-Bildschirm deine Zusammenstellungen in der Reihenfolge des Spiels, nach Name, zuerst gespeichert, zuletzt gespeichert, zuletzt geladen oder Gruppenrolle. Nur die Reihenfolge der Liste ändert sich; das Spiel speichert keine Daten zu Zusammenstellungen, daher zählen die Zeiten ab dem ersten Speichern oder Laden mit eingeschalteter Funktion.
- Mit eigenem Schalter füllt „Namen vorschlagen“ im Fenster Zusammenstellung anpassen des Arsenals einen kurzen Namen aus der Rolle der Zusammenstellung (Tank, Heal, DPS), den Klassen, aus denen seine Fertigkeiten stammen (Arc, DK, NB, Sorc, Plar, Den, Necro), und bis zu drei Ausrüstungssets mit ihren üblichen Spitznamen, zum Beispiel "Tank Arc/DK/NB Null/Spat/Slime", gekürzt auf die Namensgrenze des Spiels.
- Ein eigener Schalter zeigt „Aktuell:“ mit dem Symbol und Namen der Zusammenstellung oben im Arsenal-Bildschirm (Tastaturmodus): die Zusammenstellung, deren Fertigkeiten auf beiden Leisten und Ausrüstung zu dem passen, was du gerade trägst, oder UNK, wenn keine passt.

## Stickerbuch binden

*Startet ausgeschaltet.*  

- Ausrüstung, die beim Anlegen gebunden wird, kommt erst in deine Setsammlung, wenn sie gebunden ist. Ein Klick (Knopf in den Einstellungen, Taste oder `/fqol bind`) bindet jedes solche Teil in deinem Inventar, das du noch nicht gesammelt hast, nach einem Fenster, das sagt, wie viele.
- Gesperrte und gestohlene Gegenstände bleiben unberührt, ebenso in einer Gruppe erbeutete Gegenstände, die noch gehandelt werden können, es sei denn, du schaltest „Auch noch handelbare Gruppenbeute binden“ ein (startet ausgeschaltet). Nur die niedrigste Qualität jedes Teils wird gebunden, und nichts über Episch, wenn du es nicht änderst.
- Gebundene Gegenstände können nicht mehr gehandelt oder an andere Spieler verkauft werden. „Beim Erbeuten binden“ tut es, sobald neue Teile in deinem Inventar landen, ohne zu fragen, und sieht nach Alle öffnen noch einmal das Inventar durch. „Binden, wenn ein Händler öffnet“ sieht jedes Mal das Inventar durch, wenn du einen Händler öffnest, sodass auch Teile, die schon in deinem Inventar sind, gebunden werden. Beide starten ausgeschaltet.

## Essen

*Startet ausgeschaltet.*  

- **Auto-Essen:** Wenn dein Essens- oder Getränkebuff noch 5 Minuten oder weniger hat (du wählst 1 bis 30) oder abgelaufen ist, wird das Essen, das diesen Buff gibt, erneut aus deinem Inventar gegessen. Iss ein anderes Essen, und es folgt dem neuen. Ohne Essensbuff, oder wenn dieses Essen aus ist, isst es die Standardspeise, die du für deine Rolle gewählt hast. Ohne Standardspeise erinnert dich eine Chatzeile ans Essen, höchstens 3 Mal nach jedem Ladebildschirm. Beim Betreten oder Verlassen eines Verlieses oder einer Prüfung vergisst es, was du vorher gegessen hast, sodass jeder Durchlauf neu beginnt. `/fqol fooddebug` listet deinen Essensbuff, den, den Auto-Essen aufrechterhält, und was jedes Essen in deinem Inventar gibt.
- **Standardspeise je Rolle:** Wähle je eine Speise für Tank, Heiler und Schaden aus einer Liste der Speisen und Getränke in deinem Inventar. Es gilt deine Rolle in der Gruppensuche.
- Addons können Gegenstände nur außerhalb des Kampfes benutzen, daher isst es nie im Kampf oder wenn du tot bist: Es isst, sobald der Kampf vorbei ist. Eine Chatzeile sagt, was es gegessen hat oder dass das Essen ausgegangen ist. Erfahrungsgetränke wie Psijik-Ambrosia zählen nie als Essen: Auto-Essen lässt sie in Ruhe.
- „Wo gegessen wird“: ein Häkchen je Ort (Gruppenverliese, Prüfungen, Arenen, das Endlose Archiv, Schlachtfelder, überall sonst). „Wenn ein Kampf ohne Nahrung beginnt“ gilt an jedem Ort: Die Standardspeise deiner Rolle liegt 5 Sekunden lang auf deinem Schnellzugriff, und ein Hinweis nennt die Taste zum Essen. Danach, oder sobald du gegessen hast, ist dein eigener Schnellzugriff wieder da. Drückst du sie nicht, isst es, sobald dieser Kampf vorbei ist. Dafür kommt die Standardspeise außerhalb des Kampfes von selbst auf einen freien Platz deines Schnellzugriffsrads; was du dort hast, bleibt unverändert, und die Einstellungen sagen, wenn das Rad voll ist.
- **Warnung ohne Nahrung** (eigener Schalter): Wenn du an einem dieser Orte ohne Essens- oder Getränkebuff ankommst, blitzt **Kein Essensbuff!** eine Sekunde lang mit einem Ton auf, und eine Chatzeile sagt es. Es kommt alle 3 Minuten wieder (du wählst 1 bis 15, oder 0 für nur einmal), höchstens 3 Mal nach jedem Ladebildschirm, bis du isst, aber nie im Kampf.
- Es kennt fast jedes Essen und Getränk vom ersten Bissen an, über [LibFoodDrinkBuff](https://www.esoui.com/downloads/info1902-LibFoodDrinkBuff.html).
- Wenn ein anderes deiner Addons für dich isst, schalte das dort aus, damit sie sich nicht in die Quere kommen.

## Auto-Reparatur

*Startet ausgeschaltet.*  

- Wenn ein Ausrüstungsteil, das du trägst, auf 25 % Haltbarkeit fällt (du wählst 1 bis 99), wird es mit einem Reparaturset aus deinem Inventar repariert: von den gewöhnlichen Sets das günstigste, das es wieder auf 100 % bringt. Eine Chatzeile sagt, was repariert wurde und wie viele Reparatursets übrig sind.
- Ein Kronen-Reparaturset (aus dem Kronen-Shop) repariert alles, was du trägst, auf einmal. „Kronen-Reparatursets zuerst“ benutzt sie vor den gewöhnlichen Sets; sonst werden sie nur benutzt, wenn die gewöhnlichen Sets aufgebraucht sind. Gruppen-Reparatursets werden nie benutzt.
- Es wartet, solange du im Kampf oder tot bist. „Wo repariert wird“: Nur Instanzen oder Überall.
- **Auch Ausrüstung im Inventar** (eigener Schalter): Beschädigte Ausrüstung in deinem Inventar, etwa Ausrüstung, die du abgelegt hast, wird ebenfalls mit gewöhnlichen Sets repariert. Ein Kronen-Reparaturset repariert nur, was du trägst.
- **Bei Händlern reparieren** (eigener Schalter, funktioniert für sich allein): Wenn du mit einem Händler sprichst, der repariert, wird alles, was du trägst und im Inventar hast, für Gold repariert, und eine Chatzeile sagt, was es gekostet hat.
- **Warnung ohne Sets** (eigener Schalter): Wenn Ausrüstung eine Reparatur braucht und du keine Sets hast oder du ohne welche in einer Instanz ankommst, blitzt **Keine Reparatursets mehr!** eine Sekunde lang mit einem Ton auf, und eine Chatzeile sagt es.
- Wenn ein anderes deiner Addons mit Sets repariert, schalte das dort aus, damit sie sich nicht in die Quere kommen.

## Waffen automatisch aufladen

*Startet ausgeschaltet.*  

- Wenn eine verzauberte Waffe, die du trägst, auf der Vorder- oder Hinterleiste, auf 20 % Ladung fällt (du wählst 1 bis 99), wird sie mit einem gefüllten Seelenstein aus deinem Inventar aufgeladen: von den gewöhnlichen gefüllten Seelensteinen der kleinste, der sie füllt. Eine Chatzeile sagt, was aufgeladen wurde und wie viele Seelensteine übrig sind.
- **Kronen-Seelensteine zuerst** (eigener Schalter): Kronen-Seelensteine (aus dem Kronen-Shop, aus Kronenkisten und Belohnungen) kommen vor den gewöhnlichen. Ausgeschaltet werden sie nur benutzt, wenn die gewöhnlichen aufgebraucht sind.
- Es wartet, solange du im Kampf oder tot bist, und lädt auf, sobald der Kampf vorbei ist. „Wo aufgeladen wird“: Nur Instanzen (zu Beginn) oder Überall.
- `/fqol chargedebug` listet die Ladung deiner Waffen und deine Seelensteine auf und sagt, warum es aufgeladen hat oder nicht.
- `/fqol writcheck` listet jeden Schritt deiner Handwerksschriebe auf und zeigt, auf welchen Auto-Veredeln und Auto-Verwerten warten.
- **Warnung ohne Seelensteine** (eigener Schalter): Wenn eine Waffe Ladung braucht und du keine gefüllten Seelensteine hast, oder wenn du mit verzauberten Waffen und ohne Seelensteine in einer Instanz ankommst, blinkt **Keine Seelensteine mehr!** eine Sekunde lang mit einem Ton auf, und eine Chatzeile sagt es.
- Wenn ein anderes Addon von dir Waffen auflädt, schalte das dort aus, damit sie sich nicht in die Quere kommen.

## Erinnerungen: Analyseerinnerung

*Startet ausgeschaltet.*  

- Ein paar Sekunden nach dem Einloggen sagt es dir, wenn dieser Charakter einen leeren Analyseplatz hat und in diesem Handwerk noch Eigenschaften zu lernen hat (Schmiedekunst, Schneiderei, Schreinerei, Schmuckhandwerk). Ein Handwerk mit allen gelernten Eigenschaften wird nie genannt. Wenn während des Spielens eine Analyse fertig wird, sagt es, welche, und was jetzt leer ist.
- Jede erscheint als kleines Fenster mit einer OK-Schaltfläche („Als Fenster auf dem Bildschirm zeigen“, zu Beginn an) oder als Chatzeile, wenn der Haken fehlt. Nie während eines Kampfes: Es wartet, bis der Kampf vorbei ist. Beim Einloggen teilen sich beide ein Fenster. Testen zeigt es sofort.
- Fury's Character Toolset hat eigene Analyse- und Reitwarnungen für alle deine Charaktere. Wenn beide an sind, bekommst du zwei Erinnerungen.

## Erinnerungen: Reittraining-Erinnerung

*Startet ausgeschaltet.*  

- Ein paar Sekunden nach dem Einloggen, und noch einmal in dem Moment, in dem die Wartezeit während des Spielens abläuft, sagt es dir, wenn dieser Charakter Reitunterricht nehmen kann. Sobald Geschwindigkeit, Ausdauer und Tragkraft alle ausgebaut sind, bleibt es für immer still.
- Fenster oder Chatzeile, genau wie bei der Analyseerinnerung.

## Haustiere und Begleiter wegschicken

*Startet ausgeschaltet.*  

- In Prüfungen (und, wenn du sie anhakst, in Gruppenverliesen, Arenen und dem Endlosen Archiv) werden dein Begleiter und dein Gefährte weggeschickt, wenn du ankommst. Einer, den du danach rufst, bleibt draußen. Begleiter und Gefährte haben jeweils einen eigenen Schalter.
- In einer vollen Gruppe versteckt das Spiel deinen Gefährten nur, und er taucht wieder auf, wenn jemand wegfällt (zum Beispiel die Verbindung verliert), und spottet dann oder greift das Falsche an. Dies schickt ihn wirklich weg, ob versteckt oder nicht, sodass er nicht wieder auftauchen kann. Wenn du während eines Kampfes ankommst, wartet es, bis der Kampf vorbei ist. Es kann nur deinen eigenen Gefährten wegschicken, nicht den anderer Spieler.
- Wenn du an einen anderen Ort gehst, kommen der Begleiter und der Gefährte, die du bei der Ankunft draußen hattest, wieder heraus (sobald du an einem Ort bist, an dem sie erlaubt sind, und nicht im Kampf). Einer, den du selbst weggeschickt hast, bleibt weg. Begleiter warten, bis ein Kampf vorbei ist. Eine Chatzeile sagt, was weggeschickt oder zurückgeholt wurde.

## Nachrichten ohne Nachfrage löschen

*Startet ausgeschaltet.*  

- Eine Nachricht ohne Anhang wird sofort gelöscht, ohne das Feld „Diese Nachricht löschen?“. Nachrichten, die noch Gegenstände oder Gold enthalten, behalten die eigene Warnung des Spiels.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## Pop-ups: Gruppe verlassen und große Gruppe

*Startet ausgeschaltet.*  

- **Gruppe verlassen:** Gruppe verlassen, aus dem Gruppenfenster oder einem Menü, verlässt sofort ohne das Feld „Gruppe verlassen?“.
- Wer in einem Verlies, einer Prüfung oder einem Schlachtfeld die Gruppe verlässt, wird hinausgeworfen, daher fragt es dort weiterhin, solange „In Verliesen, Prüfungen und Schlachtfeldern weiter fragen“ an ist (zu Beginn ist es an).
- Eine Taste für Gruppe verlassen unter Steuerung > Fury's Addons > Fury's Quality of Life, unbelegt, bis du sie setzt.
- **Große Gruppe:** Das Einladen eines fünften Spielers sendet die Einladung sofort, ohne das Feld „Umwandlung in große Gruppe“.
- Ein eigener Schalter blendet die Chatzeilen „Your group is now a large group.“ und „...a small group.“ aus.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## Zum Gruppenanführer reisen

*Startet ausgeschaltet.*  

- Wenn du einer Gruppe beitrittst, deren Gruppenleiter woanders ist, wird die Abfrage „Zum Anführer reisen?“ ausgeblendet. Gruppen aus der Gruppensuche nutzen den eigenen Sprung des Spiels und bleiben unberührt. Du kannst weiterhin aus dem Gruppenfenster reisen.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## Online-Zeilen von Freunden

*Startet ausgeschaltet.*  

- Blendet die Chatzeilen aus, die sagen, dass sich ein Freund ein- oder ausgeloggt hat. Deine Freundesliste zeigt weiterhin, wer online ist.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## Wegschrein-Reise ohne Nachfrage

*Startet ausgeschaltet.*  

- An einem Wegschrein bringt dich die Wahl eines Ortes auf der Karte sofort dorthin, ohne das Feld „Reisen nach ...?“.
- Reisen von der Karte fern von einem Wegschrein kostet Gold, daher fragt es dort weiterhin, außer du schaltest „Auch überall von der Karte“ ein. Bei einer Reiseabklingzeit oder zu wenig Gold erscheint wie immer das eigene Feld des Spiels.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## BESTÄTIGEN für mich tippen

*Startet ausgeschaltet.*  

- Wenn du einen gesperrten Gegenstand verbesserst, umwandelst oder verzauberst, lässt dich das Spiel BESTÄTIGEN tippen. Dies tippt es für dich ein. Akzeptieren drückst du weiterhin selbst. Nur Tastatur-Oberfläche.
- **ZERSTÖREN für mich eintippen:** Trägt das Wort ein, wenn das Spiel es vor dem Zerstören eines wertvollen Gegenstands verlangt. Den Knopf drückst du weiterhin selbst. Zerstörte Gegenstände sind endgültig weg.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## Schleichen-Auto-Plündern

*Startet ausgeschaltet.*  

- Solange du verborgen bist (geduckt mit geschlossenem Auge oder unsichtbar), wird die Einstellung „Gestohlenes automatisch plündern“ des Spiels eingeschaltet, gestohlene Gegenstände werden also so geplündert, wie das Spiel automatisch plündert. Sobald du gesehen wirst oder aufstehst, wird sie wieder ausgeschaltet. Sie wird auch beim Ausloggen und beim Ausschalten hiervon ausgeschaltet, kann also nie an hängen bleiben. „Automatisch plündern“ des Spiels muss an sein, damit es funktioniert. Gestohlenes zu nehmen kann ein Kopfgeld bringen, wenn dich jemand sieht.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## Chatzeiten und Kopieren

*Startet ausgeschaltet.*  

- Setzt vor jede Zeile deines Chats die Uhrzeit und hebt die Zeilen 14 Tage auf, für jeden Account einzeln. Die letzten 24 Stunden sind nach dem Einloggen oder Neuladen wieder in deinem Chat. Rechtsklick auf die Uhrzeit oder den Text einer Zeile kopiert die Nachricht, die ganze Zeile oder alles in dem Reiter, den du gerade siehst.
- Dein Chat bekommt Uhrzeiten, einen Verlauf und ein Rechtsklickmenü zum Kopieren. Mitten im Spiel eingeschaltet, kommt der Verlauf ab dem nächsten Einloggen oder Neuladen zurück.
- **Vom Chat-Addon übernehmen:** Erscheint nur, solange ein Chat-Addon an ist, dessen Einstellungen dieses Addon lesen kann. Kopiert dessen Einstellungen und gespeicherten Chat. Drücke es, bevor du das Addon ausschaltest. Daran ändert sich nichts.
- **Chat kopieren:** Öffnet deinen ganzen gespeicherten Chat als Text. Wähle Account, Kanäle, Zonensprachen und Gilden, suche darin, markiere und drücke Strg+C. Rechtsklick auf die Zeit oder die Wörter einer Zeile > Diesen Chatreiter kopieren öffnet es mit den Kanälen dieses Reiters.
- **Der Chat verschwindet nie von selbst:** Das Spiel klappt den Chat im Esc-Menü, in den Einstellungen und auf anderen großen Bildschirmen ein. An: Er bleibt dort offen, deine Chatfenster auch. Er kann einen Teil eines großen Bildschirms verdecken.
- **Gleicher Chat auf allen Charakteren:** Das Spiel merkt sich Platz, Größe, Reiter, Kanäle und Farben des Chats für jeden Charakter einzeln. An: Sie sind auf allen Charakteren dieses Accounts gleich. Der Charakter, auf dem du gerade bist, gibt sie vor. Was du später auf einem Charakter änderst, bekommen die anderen beim nächsten Einloggen.
- **Reisen im Menü eines Namens:** Rechtsklick auf einen Namen im Chat: Die Reise zum Spieler steht im Menü, wenn er online ist und zu deiner Gruppe, deiner Freundesliste oder einer deiner Gilden gehört.
- **Zeigen, wenn unten neue Zeilen kommen:** Wenn du nach oben gescrollt hast, sagt dir ein kleines Schild unten im Hauptchat, dass neue Zeilen da sind. Klick darauf, um zu ihnen zu kommen.
- **Webadressen anklickbar:** Eine Webadresse im Chat leuchtet hellblau. Klick darauf, und das Spiel fragt, bevor es deinen Browser öffnet. Rechtsklick kopiert weiterhin die Zeile.
- **Wiederholte Zonennachrichten verbergen:** Dieselbe Nachricht desselben Spielers erscheint im Zonenchat nur einmal alle 3 Minuten. Die Wiederholungen werden auch nicht gespeichert.
- **Jeder Reiter merkt sich seinen Kanal:** Klick auf einen Reiter, und du schreibst in dem Kanal, den du dort zuletzt benutzt hast, für jeden Account einzeln. Wähle den Kanal einmal in jedem Reiter.
- **Wörter, die aufleuchten:** Zum Beispiel dein Name. Trenne Wörter mit einem Komma. Sie leuchten in dem auf, was andere Spieler schreiben, egal ob groß oder klein geschrieben, und nur als ganze Wörter.
- **Ein Zeichen vor deinen Wörtern:** Vor jedem deiner Wörter, das aufleuchtet, steht ein gelber Kreis mit Ausrufezeichen, damit du es schnell findest.
- **Farbe deiner Wörter:** Öffnet die Farbauswahl des Spiels. Neue Zeilen bekommen die neue Farbe.
- **Ton für deine Wörter:** Erklingt, wenn eines deiner Wörter aufleuchtet.
- **Ton beim Flüstern:** Erklingt, wenn dir jemand eine Flüsternachricht schickt.
- **Spielernamen:** Wie Spieler in Sagen, Rufen, Zone, Gruppe und Flüstern heißen. Der Gildenchat zeigt Accountnamen, außer bei Gilden, für die in den übernommenen Einstellungen etwas anderes gewählt war. Nur neue Zeilen.
- **Klammern um Namen:** [@Name] oder @Name. Nur neue Zeilen.
- **Gildennummern:** Setzt die Nummer der Gilde vor ihren Namen, zum Beispiel [1-Meine Gilde]. Nur neue Zeilen.
- **Kurze Zeilen:** Lässt die Wörter um einen Namen in Sagen, Rufen, Zone, Gruppe und Flüstern weg, zum Beispiel "sagt" und [Zone]. Nur neue Zeilen.
- **Von einem anderen Chat-Addon kommend:** Wenn du deine Einstellungen übernimmst, werden die Kanalfarben des Spiels auf die des Addons geändert, einmal für jeden Charakter; danach änderst du sie in den Einstellungen des Spiels oder hier.
- **Dunkelheit des Hintergrunds:** Macht den Hintergrund des Hauptchats dunkler, in Prozent. 0 = wie ohne diese Einstellung, 100 = ganz schwarz. Über 0 bleibt er immer so dunkel, auch solange du den Chat nicht benutzt. Zu Beginn 0.
- **Alte Zeilen ausblenden:** Zeilen verschwinden nach einer Weile, wie im Chat des Spiels, und kommen zurück, wenn die Maus über dem Chat ist. Aus: Jede Zeile bleibt. Chatfenster, die bei Inaktivität ausblenden, richten sich auch danach.
- **Sekunden, die eine Zeile bleibt:** Wie lange eine Zeile bleibt, bevor sie verblasst. Im Spiel sind es 25.
- **Sekunden, bis eine Zeile verblasst ist:** Wie lange es dauert, bis die Zeile weg ist. 0: sofort. Im Spiel sind es 2.
- **Der Hintergrund verblasst:** Der Hintergrund des Chats wird wieder so hell wie in Ruhe, nachdem die Maus weg ist, wie im Spiel. Aus: Er bleibt dunkel. Steht die Dunkelheit des Hintergrunds über 0, verblassen nur die Reiter und Knöpfe.
- **Sekunden, die der Hintergrund dunkel bleibt:** Wie lange der Hintergrund des Chats dunkel bleibt, nachdem die Maus weg ist. Im Spiel sind es 3.
- **Die eigenen Chat-Einstellungen des Spiels:** Das sind die eigenen Einstellungen des Spiels, dieselben wie unter Einstellungen > Soziales. Eine Änderung hier gilt auch dort.
- **Kanal zum Einfärben:** Wähle einen Kanal und drücke dann den Knopf, um ihm eine andere Farbe zu geben. Die Liste zeigt jeden Kanal in seiner Farbe. Zeilen, die schon im Chat stehen, behalten die alte bis zum nächsten Login oder Neuladen.
- Solange diese Funktion an ist, kannst du den Chat so groß ziehen wie deinen Bildschirm.

## Chatprotokoll

*Startet ausgeschaltet.*  

- Das Spiel kann deinen ganzen Chat in eine Datei schreiben, live\Logs\ChatLog.log. In dieser Datei fehlt, zu welchem Account und welcher Gilde eine Zeile gehört, wie verlinkte Gegenstände heißen, und jede Systemnachricht. Das wird hier 14 Tage lang aufgehoben, zusammen mit den Ereignissen, die du unten anhakst.
- **Chatprotokoll des Spiels einschalten:** Schaltet das eigene Chatprotokoll des Spiels beim Einloggen ein, falls es aus ist. Mit /chatlog schaltest du es von Hand ein oder aus.
- **Diesen Account auslassen:** Speichert nichts, solange du diesen Account spielst, nur dass Chat ausgelassen wurde, ohne den Namen des Accounts. Die Datei des Spiels bekommt seinen Chat trotzdem, solange das Chatprotokoll des Spiels an ist.
- **Errungenschaften, Sammlungsstücke, Spuren und Stile:** Jede Errungenschaft, jedes Sammlungsstück, jede Antiquitätenspur und jede Stilseite, die du bekommst.
- **Tode:** Jedes Mal, wenn du stirbst, und was dich getötet hat.
- **Verliese und Prüfungen:** Wann du ein Verlies, eine Prüfung oder eine Arena betrittst und verlässt, normal oder Veteran, dazu Punkte und Zeit einer Prüfung.
- **Gruppenmitglieder:** Wer zu deinen Gruppen kommt und sie verlässt, und wer schon vor dir da war.
- **Gildenereignisse:** Wer deinen Gilden beitritt und sie verlässt, und Rangänderungen, solange du online bist.
- **Stufen, Championpunkte und Analysen:** Jede neue Stufe, jeder Championpunkt und jede Eigenschaft, deren Analyse fertig wird.
- **Beute und Gold:** Was du plünderst, und Gold und andere Währungen, die du bekommst oder ausgibst. Ein- und Auszahlungen bei der Bank bleiben außen vor.
- **Post:** Absender, Betreff, Gold und Anhänge jeder Nachricht, die du öffnest, und wem du Post schickst. Verkäufe im Gildenladen kommen per Post, also stehen sie auch hier. Der Text einer Nachricht wird nicht gespeichert.
- **Orte:** Jedes Gebiet, in das du gehst.
- **Quests:** Jede Quest, die du annimmst und abschließt, auch Gelöbnisse.
- **Systemnachrichten:** Die Zeilen in deinem Chat vom Spiel selbst und von deinen Addons.
- Das Spiel schreibt all das auf die Festplatte, wenn du dich ausloggst, das Spiel beendest oder die Oberfläche neu lädst. Aufgehoben werden die neuesten 25.000 Zeilen, alle Accounts zusammen.

## Chatfenster

*Startet ausgeschaltet.*  

- Zusätzliche Fenster, die je einen deiner Chat-Reiter zeigen und die du verschieben und in der Größe ändern kannst. Behalte zum Beispiel Gilde und Flüstern neben deinem Hauptchat auf dem Bildschirm.
- **Einen Reiter abziehen:** Zieh einen Reiter von deinem Hauptchat weg, und er wird ein Fenster: Er verschwindet aus dem Hauptchat und behält seine Kanäle. Der erste Reiter bleibt: Zieh an ihm, um den ganzen Chat zu verschieben. Zurück geht es so: Zieh den Reiter des Fensters auf den Hauptchat, bis dieser aufleuchtet, oder Rechtsklick darauf > Zurück in den Hauptchat. Ein Fenster, das du unten wählst, ist dagegen eine Kopie: Sein Reiter bleibt auch im Hauptchat.
- Wähle den Reiter für jedes Fenster. Das Fenster zeigt die Kanäle, die du für diesen Reiter in den eigenen Chatoptionen des Spiels gewählt hast.
- **Erstelle zuerst die Reiter:** Ein Fenster kann nur einen Chat-Reiter kopieren, den du schon hast. Rechtsklicke einen Reiter deines Chats > Neuen Reiter erstellen, benenne ihn, rechtsklicke ihn dann > Optionen und hake die Kanäle an, die er zeigt.
- Jedes Fenster ist eine Kopie: Der Reiter bleibt auch in deinem Hauptchat, und im Hauptchat ändert sich nichts, sodass Chat-Addons weiter funktionieren und ihr Aussehen (Farben, Zeitstempel) mitkommt.
- Gegenstands-, Errungenschafts- und Namenslinks funktionieren. Du schreibst wie gewohnt im Hauptchat.
- Die Fenster sehen aus wie von deinem Hauptchat abgerissen: derselbe Reiter, dieselbe Hintergrundfarbe, Deckkraft und Schriftgröße. Rechtsklicke den Reiter eines Fensters für das eigene Reitermenü des Spiels (Optionen wählt seine Kanäle).
- Ziehe den Reiter, um ein Fenster zu verschieben, und einen Rand, um die Größe zu ändern, oder sperre sie. Jedes Fenster hat die Bildlaufleiste des Hauptchats mit einem Pfeil, der ans Ende springt. Wie der Hauptchat bleiben sie hinter anderen Fenstern (Inventar, Karte, Einstellungen) sichtbar. Wie der Chat des Spiels verblassen Hintergrund und Zeilen, wenn nichts passiert (ein Schalter).
- **An den Hauptchat anpassen:** der Hintergrund sieht aus wie der deines Hauptchats, auch wenn ein Addon diesen ändert, und folgt ihm (zu Beginn aus).
- **Dunkelheit des Hintergrunds:** ein Regler vom durchscheinenden Look des Spiels (0, so beginnt es) bis ganz schwarz (100). Die Dunkelheit bleibt, wenn das Fenster verblasst.
- **Verlauf:** Zeilen der letzten 3 Stunden (du wählst 0 bis 48) kommen nach einem Neuladen oder Einloggen zurück, höchstens 1.000 Zeilen pro Reiter, für jeden Account getrennt gespeichert.
- Wenn du ein Addon hast, das das macht, schalte es aus, damit sie sich nicht in die Quere kommen.

## Bücher schließen

*Startet ausgeschaltet.*  

- Bücher, Notizen und Briefe, die du in der Welt öffnest, schließen sich sofort. Du lernst sie trotzdem: Überlieferungsbücher und Fertigkeitslinien-Bücher zählen in dem Moment, in dem sie sich öffnen.
- Öffne dasselbe Buch innerhalb von 10 Sekunden erneut, dann bleibt es offen. Bücher, die du aus der Bibliothek oder deinem Inventar liest, bleiben unberührt.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## Bücher schließen: Stilbücher schließen

*Startet ausgeschaltet.*  

- Wenn du einen Handwerksstil aus deinem Inventar lernst, schließt sich seine Buchseite sofort, und du bist wieder in deinem Inventar. Du lernst den Stil trotzdem.
- Jedes andere Buch, das du aus deinem Inventar liest, öffnet sich weiterhin, sodass du Überlieferungsbücher lesen kannst, wann du willst.
- Wenn du ein Addon hast, das das macht, schalte es aus, damit sie sich nicht in die Quere kommen.

## Behälter

*Startet ausgeschaltet.*  

- Ein Eintrag in der Tastenleiste unten im Inventarbildschirm: Alle öffnen öffnet jeden Behälter in deinem Inventar, einen nach dem anderen, und nimmt, was darin ist. Die Zahl darauf sagt, wie viele in deinem Inventar sind.
- Drücke erneut, um anzuhalten. Es hält von selbst an, im Kampf oder wenn dein Inventar 5 oder weniger freie Plätze hat (du wählst die Zahl). Gesperrte Gegenstände werden übersprungen. Ein Gegenstand, der sich nicht öffnet, wird nach ein paar Sekunden übersprungen, und die letzte Chatzeile nennt ihn. Runenkisten für Sammlungsstücke, die du schon besitzt, bleiben unberührt und werden nicht mitgezählt. Eine Chatzeile am Ende sagt, was erledigt wurde.
- Auch `/fqol openall` und eine Taste, die du belegen kannst. Alle filetieren und Auto-Filetieren sind unter Angeln.
- **Bonusbehälter beim Erhalt öffnen** (eigener Schalter): Crow-Touched Clockwork Coffers, Mirri's Hidden Treasure Bags, Pelinal's Boon Boxes, Toxin Satchels, Wet Gunny Sacks, Zenithar's Bounty und Zenithar's Delightful Parcels öffnen sich etwa eine Sekunde, nachdem sie in deinem Inventar landen, außerhalb des Kampfes, jeder mit eigenem Haken. Braucht das Spiel auf Englisch.
- Wenn andere Addons das eingeschaltet haben, schalte es dort aus, damit nur eines davon es macht.

## Handwerksauftrag

Ein Fenster, das einen Handwerksauftrag des Bots Fury's Crafting auf Discord liest und seine Teile in die Warteschlange von Dolgubon's Lazy Set Crafter legt. Kopiere den ganzen Auftrag in Discord und füge ihn mit Strg+V in das Fenster ein. Jedes Teil erscheint als Gegenstandslink mit Eigenschaft, Glyphe und Stil (oder was nicht stimmt). Hinzufügen legt alle in die Warteschlange von Lazy Set Crafter; stelle sie wie gewohnt an den Stationen her. Teile mit dem Stil „Wahl des Handwerkers“ nutzen die freie Stilwahl von Lazy Set Crafter. Braucht Dolgubon's Lazy Set Crafter. Angenommene Aufträge merkt sich jeden Auftrag: Rechtsklick verschickt seine fertigen Teile (sie werden für dich angehängt, 6 pro Brief; du drückst Senden), markiert ihn als erledigt oder entfernt ihn.  
Öffne es mit `/fcraftorder`, dem Knopf in seinem Einstellungsfeld oder einer Taste.

## Event-Schriebe zerstören

*Startet ausgeschaltet.*  

- Schalte **Quality of Life-Einstellungen > Event-Schriebe zerstören** ein. Ein Eintrag erscheint in der Tastenleiste unten im Inventarbildschirm, neben Alle öffnen und Alle filetieren, mit der Anzahl der Event-Schriebe in deinem Inventar. Du kannst auch eine Taste dafür belegen.
- Ein Druck zerstört jeden Event-Schrieb in deinem Inventar: die Wohltätigkeitsschriebe von Tiefwinter, dem Kaiserlichen Event, dem Neujahrsfest und dem Hexenfest. Ein Fenster listet sie vorher auf und fragt.
- Gesperrte Gegenstände bleiben unberührt, und ebenso deine Bank. Eine Chatzeile am Ende sagt, wie viele weg sind.
- Auch **Event-Schriebe jetzt zerstören** in den Einstellungen und `/fqol destroywrits`.

## Ausrüstungsprüfung

*Startet ausgeschaltet.*  

- Wenn du in einem Gruppenverlies, einer Prüfung oder einer Arena ankommst, listet ein kleines Fenster alles an deiner Ausrüstung auf, was falsch aussieht: ein leerer Platz, ein Set, dem Teile zum Bonus fehlen (2 bis 4 von 5, oder 1 von 2, außer du hakst Ein Monsterteil ist in Ordnung an; mit einem mythischen Gegenstand ist ein Set mit einem fehlenden Teil normal) oder das zu viele hat (6 von 5), kein Mundusstein. Wenn nichts falsch ist, siehst du nichts.
- **Rüstungsgewicht für meine Rolle** (eigener Schalter): Als Tank warnt es, wenn weniger als 4 deiner 7 Rüstungsteile schwer sind; als Schadensverursacher oder Heiler, wenn 4 oder mehr schwer sind, und sonst will es überwiegend mittlere Teile, wenn Ausdauer dein höchster Wert ist, und leichte, wenn es Magicka ist.
- Auch wenn die Warteschlange aufgeht, im Chat mit einem kurzen Aufblinken. Es wartet bis zum Ende eines Kampfes. `/fqol gearcheck` prüft, wo immer du bist. Die Mundus-Prüfung braucht das Spiel auf Englisch.

## Questtracker in Prüfungen

*Startet ausgeschaltet.*  

- Blendet den Questtracker aus, solange du in einer Prüfung bist, und mit einem eigenen Schalter auch in Gruppenverliesen und Arenen. Er kommt zurück, sobald du sie verlässt.

## Schnellzugriff-Auswahl

*Startet ausgeschaltet.*  

- Kleine Kästchen auf dem Spielbildschirm, eines für jeden Platz deines Schnellzugriffsrads, mit dem Symbol und der Anzahl des Gegenstands. Klicke ein Kästchen an, um es zu deinem Schnellzugriff zu machen. Es wählt ihn nur aus: Benutzen tust du ihn weiterhin mit deiner eigenen Taste.
- Zwei pro Zeile: untereinander (2 breit) oder nebeneinander (2 hoch). Größe, leere Plätze ausgeblendet, nur in Gruppenverliesen, Prüfungen und Arenen. Verschiebbar.

## Begleiter-Zuneigung

*Startet ausgeschaltet.*  

- Eine Chatzeile jedes Mal, wenn deinem Gefährten etwas, das du getan hast, gefällt oder missfällt: „Mirri gefiel das: Beziehung steigt um 45 (1.250, Freundlich).“

## Tomes-Herausforderungen

*Startet ausgeschaltet.*  

- Wenn eine Herausforderung der Tamriel Tomes (wöchentlich oder saisonal) erledigt ist, werden ihre Tome Points sofort eingelöst, so bleibt die Abfrage „Belohnung einlösen“ nicht auf dem Bildschirm. Was beim Einloggen noch einzulösen ist, wird auch eingelöst. Eine Chatzeile sagt, was eingelöst wurde, zum Beispiel „2 Tome-Herausforderungen eingelöst: 300 Tome Points.“

## Ersten Dialog überspringen

*Jeder Schalter startet ausgeschaltet.*  

- Ein Gespräch mit einem Bankier, Händler, Stallmeister und so weiter öffnet sofort, was er anbietet, ohne seine Begrüßung. Ein Schalter pro Dienst: Arsenal, Bank, Verwerten, Hehler, Schieben, Händler, Stall. Gehilfen zählen auch.
- Halte Umschalt, wenn du das Gespräch beginnst, um den vollen Dialog zu sehen. Jemand mit einer Quest für dich zeigt immer den Dialog.
- Wenn eine Person mehr als einen Dienst anbietet, den du eingeschaltet hast, kommt Bank zuerst, dann Händler, Hehler, Schieben, Arsenal, Verwerten und Stall.
- Wenn du ein Addon hast, das das macht, schalte es aus, damit sie sich nicht in die Quere kommen.

## UI-Anpassungen

*Zu Beginn aus.*  

- **Höhere Listen:** Die Fenster des Spiels mit einer Liste nutzen die ganze Höhe des Bildschirms: Inventar, Bank, Händler, Handwerk, Fertigkeiten, Tagebuch, Charakter, Sammlungen, Gilde, Post und mehr. Sie beginnen unter dem oberen Menü, oder nahe dem oberen Bildschirmrand, wo es kein oberes Menü gibt, und enden an der Tastenleiste. Die Fenstergrafik des Spiels wird passend gestreckt.
- **Schmalere Zeilen:** die Zeilen in diesen Listen werden niedriger, mit kleinerem Symbol und Namen. Ein Regler stellt die Höhe ein (im Spiel: 52).
- **Kürzerer Kopf im Inventar:** die Zeile mit INVENTAR und den Reitern rückt knapp über das Fenster, die Liste beginnt weiter oben.
- **Symbole behalten ihre Größe:** das Symbol eines Gegenstands wächst nicht mehr, solange die Maus auf seiner Zeile ist.
- **Schnelle Menüs:** Menüs öffnen und schließen sich fast sofort statt mit dem Einblenden des Spiels. Ein Regler stellt die Zeit ein.
- **Listen ganz offen:** alle Überschriften in den Listen des Questtagebuchs und im Fertigkeitenfenster sind gleichzeitig offen, auch bei den Fertigkeiten deines Gefährten.
- **Kleinere Tastenleiste:** Die Tastenleiste am unteren Bildschirmrand ist etwa halb so hoch und ihre Schrift kleiner. Höhere Listen nutzt den Platz, der dadurch frei wird.
- **Kompass im Kampf rot:** Der Rahmen des Kompasses ist rot, solange du im Kampf bist.
- **Dunkle Hintergründe:** Tooltips, Dialogfenster, die Anzeige für Bildrate und Latenz und die Listenfenster bekommen einen dunklen Hintergrund.
- **Kurze Zahlen unter der Tasche:** Platz in Tasche und Bank als Symbol mit Zahlen, der Feilschbonus beim Hehler als Prozentzahl.
- **Beutefenster passt zur Beute:** Das Beutefenster ist so hoch wie seine Beute, und jede Zeile zeigt ihren Verkaufswert. Es öffnet sich sofort, und Fenster verschieben hat ein Kästchen dafür, damit du es hinstellen kannst, wo du willst.
- **Keine Kameradrehung in Menüs:** Die Kamera bleibt, wo sie ist, wenn du die Tasche, die Fertigkeiten oder das Tagebuch öffnest.
- **Menüs unterbrechen nicht, was du tust:** Ein Menü zu öffnen beendet Angeln, Sammeln oder eine Belagerungswaffe nicht mehr.
- **Höhere Add-Ons-Liste:** Die Add-Ons-Liste im Esc-Menü nutzt die ganze Höhe des Bildschirms und zeigt mehr Addons.
- Jedes hat seinen eigenen Schalter; Ausschalten stellt Größen und Zeiten des Spiels wieder her. Wenn ein anderes Addon dieselben Fenster ändert, schalte es dort oder hier aus, damit sie sich nicht in die Quere kommen.

## Auto-Einladung

Schalte zuerst den Schalter ein (Hauptfenster > Auto-Einladung). Bis dahin sagt `/fautoinvite` nur, dass die Funktion ausgeschaltet ist.  

Einladen per Code, in einem kleinen Fenster. Jeder, der deinen Code in einem Chat schreibt, in dem du mithörst (deine Gilden, und der öffentliche Chat, wenn du ihn anhakst), oder ihn dir zuflüstert, bekommt eine Gruppeneinladung, solange du die Gruppe leitest oder allein bist. Auffüllen bis sagt, wie weit es geht: Dynamische Gruppe hält die Gruppe voll, oder IA, Gruppe oder Prüfung füllen bis 2, 4 oder 12 und schalten es dann aus. Offline-Mitglieder entfernen macht den Platz von jedem frei, der zu lange offline ist. Es startet bei jedem Einloggen ausgeschaltet und schaltet sich aus, wenn du die Gruppe verlässt. Wenn du auch Fury's Guild Toolset nutzt, ist dessen Reiter Auto-Einladung dasselbe: eine Einstellung für beide. `/fautoinvite` oder eine Taste öffnet es.  

## Hinweise

Schalte zuerst den Schalter ein (Hauptfenster > Hinweise). Bis dahin sagt `/fqol leads` nur, dass die Funktion ausgeschaltet ist.  

*Startet ausgeschaltet.*  

- Ein Fenster mit jeder Antiquitäten-Spur: Zone, noch fehlende Kodex-Einträge, wie oft gegraben, Typ und wann die Spuren, die du hast, ablaufen.
- Zeige, was du noch finden kannst, die Spuren, die du hast, nie gegrabene, fehlendes Wissen oder alle; eine Zone, die Zone, in der du bist, oder alle; hake die Typen an, die du sehen willst (keiner angehakt zeigt alle), oder oben eine ganze Gruppe: Antike Karten, Einrichtung, Beleuchtung, Optik, Stile, Reittiere, Mythische, Begleiter, Schatz.
- **Schätze ausblenden** blendet jede Schatz-Spur aus (Einrichtungsgegenstände und Stilkapitel bleiben), **Fertige Kodizes ausblenden** blendet Spuren aus, deren Kodex vollständig ist, und **Ausgegrabene Einmal-Spuren ausblenden** blendet aus, was nicht noch einmal fallen kann.
- **Wo die Spur zu finden ist:** wo jede Spur fällt, aus den [Seiten „Antiquities by Zone“ auf UESP](https://en.uesp.net/wiki/Online:Antiquities_by_Zone) (CC BY-SA 2.5; die Liste in LeadSources.lua wird unter derselben Lizenz geteilt). Englischer Text.
- Das Fenster merkt sich deine Auswahl. Klicke eine Spaltenüberschrift an, um zu sortieren; fahre mit der Maus über eine Zeile für ihre Details. Eine Spur, die einen Gegenstand gibt, etwa einen mythischen, zeigt dafür den eigenen Tooltip des Spiels. `/fqol leads` oder eine Taste öffnet es.
- Alles kommt aus dem Spiel, daher funktioniert es in jeder Sprache.

## Beuteverlauf

*Startet ausgeschaltet.*  

- **Fury's Loot History:** ein kleines Fenster, das auflistet, was du bekommst, wie ein Chat-Reiter. Das Neueste unten, das Mausrad scrollt zurück, und Gegenstandsnamen sind Links (mit der Maus darüberfahren für den Tooltip).
- **Was es zeigt:** Gegenstände, die du bekommst (Inventar, Handwerksbeutel und Questgegenstände), sowie Gold und andere Währungen, beides zu Beginn an. **Was Gruppenmitglieder erbeuten** fügt hinzu, was die Leute in deiner Gruppe erbeuten, mit ihrem @Namen (zu Beginn aus).
- **Wann es erscheint:** immer (hinter Menüs, wie der Chat) oder nur draußen in der Welt.
- **Beuteliste des Spiels ausblenden:** Schaltet die Beuteliste des Spiels rechts auf dem Bildschirm aus. Das ist eine Einstellung des Spiels (Einstellungen > Spielablauf > Gegenstände > Beuteverlauf), sie bleibt also auch bei ausgeschaltetem Addon aus. Haken entfernen, um sie zurückzuholen.
- **Aussehen:** Zeilen, die behalten werden (zu Beginn 200), Textgröße, die Uhrzeit auf jeder Zeile, Hintergrunddunkelheit, Fenster sperren und Fensterposition zurücksetzen.
- **An den Hauptchat anpassen:** der Hintergrund sieht aus wie der deines Hauptchats, auch wenn ein Addon diesen ändert, und folgt ihm (zu Beginn aus).
- Wenn du ein Addon hast, das das macht, schalte es aus, damit sie sich nicht in die Quere kommen.

## Fundberichte

*Startet ausgeschaltet.*  

- Eine kleine Liste auf dem Bildschirm mit jeder Zone, für die du Fundberichte oder Schatzkarten hast: Arten von Fundberichten - Fundberichte / Schatzkarten, in deinem eigenen Zeilenformat.
- Zu Beginn dein Inventar. Die Bank und deine anderen Charaktere sind eigene Schalter, und jede Zone sagt dann, wo sie sind (andere Charaktere erscheinen, nachdem du sie einmal mit diesem Schalter an gespielt hast).
- Die Zone, in der du bist, zuerst, zwei Sortierungen, Filter für Fundberichte und Karten, auch mit der Weltkarte gezeigt, verschieben und sperren, `/fqol surveys` und eine Taste.
- An einer Fundstelle: ein Knotenzähler (von 6), wie viele Fundberichte für diese Stelle übrig sind, und eine Warnung bei deinem letzten (auf dem Bildschirm und/oder als Ton, beim ersten oder letzten Knoten).
- Braucht das Spiel auf Englisch.

## Haus-Editor

*Startet ausgeschaltet.*  
Verschiebt platzierte Einrichtung genau: einen Gegenstand per Zahlen oder kleinen Schritten, eine Gruppe von Gegenständen gemeinsam, eine Gruppe in einem Muster (Boden, Wand, Raum, Reihe, Treppe, Kreis und mehr), deine Assistenten und Lager vor dir aufgestellt, Sicherungen davon, wo alles steht, und Kopien einer Gruppe oder eines ganzen Hauses für ein anderes Haus. Funktioniert in deinen eigenen Häusern und dort, wo du Dekorateur bist.  

- Gegenstand: Wählt den Gegenstand, den du im Wohnungseditor ansiehst, oder den, den du hältst. Wo der Gegenstand steht, in cm. Y ist die Höhe. Gib eine Zahl ein und drücke Übernehmen.
- Gruppe: Fügt jede platzierte Kopie des Gegenstands hinzu, den du ansiehst, etwa alle gleichen Wandteile. Fügt jeden platzierten Gegenstand hinzu, dessen Name die Wörter im Feld enthält, etwa Mundus.
- Muster: Boden, Wand, Raum, Reihe, Treppe, Kreis, Spirale, Stapel, Verstreuen, Bogen, Brücke, Würfel, Pyramide, Kegel, Kuppel, Kugel. Welcher Gegenstand wohin kommt: in der Reihenfolge, in der du sie gewählt hast, von A bis Z nach Name (gut für Mundussteine) oder zufällig.
- Helfer: Ein Druck stellt deine Assistenten (Bankier, Händler, Hehler, Waffenkammer und die übrigen), Lagertruhen und -kisten und das Einrichtungsgewölbe in einem Hufeisen um dich auf, zu dir gerichtet. Sie bleiben dort. Stell dich vorher dorthin, wo du sie willst, und schau zur Mitte.
- Sicherungen: Eine Sicherung hält fest, wo jeder Gegenstand in diesem Haus steht. Vor jeder Gruppenverschiebung, jedem Muster, Aufstellen oder Wiederherstellen wird von selbst eine gespeichert (höchstens eine alle 5 Minuten; die letzten 3 bleiben). Speichere eigene mit Namen, um sie dauerhaft zu behalten.
- Anderes Haus: Speichere die Gruppe oder alles in diesem Haus als Kopie mit einem Namen. Geh dann in ein anderes Haus, wähle die Kopie hier und drücke Platzieren. Eine Kopie merkt sich, wo alles steht, nicht die Gegenstände selbst: Die kommen aus deinen Taschen, der Bank, Lagertruhen, der Einrichtungskammer oder deinen Sammlungen.
- Öffnet das Haus-Editor-Fenster neben dem Wohnungseditor des Spiels und schließt es wieder, wenn du den Wohnungseditor verlässt. Öffnet das Haus-Editor-Fenster. Auch /fhouseeditor und eine Taste unter Steuerung.
- Neu in 2026.12.23.01: der Reiter Wie geht das, Tasten im Wohnungseditor (Wählen, Andocken, Rückgängig, Schieben), Ringe und Nummern an gewählten Gegenständen, eine Vorschau für Muster, Muster direkt aus deinen Taschen, Ausrichten / Gleichmäßig verteilen / Spiegeln / Zu mir holen, ein kleines Fenster und Sicherungen, die aufgehobene Gegenstände neu platzieren.

## Lichter im Haus

*Zwei Schaltflächen und zwei Tasten. Nichts läuft, bis du eine drückst.*  
Ein Druck schaltet jedes Licht und jedes andere Einrichtungsstück mit An/Aus im Haus, in dem du bist, ein: Lampen, Kerzen, Kohlebecken, Laternen und Ähnliches. Der andere schaltet alle wieder aus. Funktioniert in deinen eigenen Häusern und dort, wo du Dekorateur bist.  

- Lichter mit mehreren Stufen (wie die Null Arca) gehen auf ihre erste leuchtende Stufe und wieder aus. Eine Duellmatte geht beim Ausschalten auf inaktiv und beim Einschalten auf die Reichweite, die du in den Einstellungen wählst (alle, nahe, mittlere oder weite; alle, bis du es änderst). Eine Matte auf einer anderen Reichweite zählt beim Lichtschalter als aus.
- Spieluhren werden auch geschaltet. Einrichtungsstücke mit anderen Zuständen, wie farbige Banner, Wetter oder Tageszeit, gehen auf ihren ersten Zustand.
- Sie wechseln eins nach dem anderen, ein großes Haus dauert also ein paar Sekunden. Eine Chatzeile sagt, wie viele umgeschaltet wurden und warum welche nicht. Bei höchstens 10 nennt sie auch die Namen.
- **Lichtschalter in der Seitenleiste:** Ist die Seitenleiste an, zeigt sie in Häusern, in denen du die Lichter ändern darfst, einen Lichtschalter. Hebel oben und hell: alle Lichter sind an; unten und matt: einige sind aus. Klick schaltet alle ein, oder alle aus, wenn sie schon an sind. Beim Darüberfahren steht, wie viele an sind.
- `/fqol lights` und `/fqol lightsoff` tun dasselbe. `/fqol lightsdebug` listet jedes Einrichtungsstück hier mit Zuständen und deren Namen.

## Versteckte Spieleinstellungen

Ein paar der eigenen Einstellungen des Spiels, die seine Menüs nicht zeigen: die Bildratenbegrenzung (wirkt voll nach dem Ausloggen zur Charakterauswahl), das Überspringen der Logos beim Start, Detail-Texturkarten und die Spielsprache (fragt zuerst, dann wird die Oberfläche neu geladen). Sie werden vom Spiel für jeden Charakter gespeichert und bleiben, wie du sie gesetzt hast, auch ohne dieses Addon. Nichts ändert sich, bis du es änderst.  

## Addon-Checker (umgezogen)

Der Addon-Checker gehört nicht mehr zu Quality of Life. Er ist jetzt ein eigenes Addon, **Fury's Addon Test Bench**: Suche in Minion nach Fury's Addon Test Bench oder hole es von [ESOUI](https://www.esoui.com/downloads/info5329-FurysAddonTestBench.html). Beim ersten Einloggen damit übernimmt es deine Einstellungen und Aufzeichnungen. `/fchecker` öffnet es weiterhin, `/fbench` ebenso.

Der Ordner `FurysQualityOfLifeChecker` bleibt in diesem Download, aber nichts darin läuft. Er bewahrt nur auf, was der Checker gespeichert hat, damit das neue Addon es übernehmen kann. Danach kannst du ihn in der Addon-Liste des Spiels ausschalten.

## Einstellungen, Befehle und Tasten

**Hauptfenster:** `/fqol` oder seine Taste. Die Funktionen stehen links in sechs Gruppen (Kampf, Ausrüstung und Inventar, Gruppen und Verliese, Pop-ups und Nachfragen, Instandhaltung, Welt und Spiel), jede als An oder Aus markiert; wähle eine, und zuerst steht, was sie macht, mit ihren Einstellungen direkt darunter. Ein Suchfeld findet eine Funktion über jedes Wort in ihrem Text, ihren Einstellungen oder Tipps. **Springen zu**, unter dem Suchfeld, bewegt die Liste zu einer Gruppe, und **Nach oben** an jeder Gruppenüberschrift bewegt sie wieder hinauf. **Einstellungsseite:** Das Zahnrad oben rechts im Fenster, oder `/fqol settings`, öffnet dieselben Einstellungen unter Einstellungen > Erweiterungen > Fury's Quality of Life. Eine Änderung an einer Stelle zeigt sich auch an der anderen. Oben auf dieser Seite bringen dich **Springen zu**-Links direkt zu einer Gruppe, und jede Gruppenüberschrift hat einen **Nach oben**-Link.  
**Taste:** Drücke Esc, klicke auf **Steuerung**, dann auf **Fury's Addons**. Unter **Fury's Quality of Life** gibt es Tasten für das Hauptfenster, Alles auswählen, Getragenes sperren, Getragenes entsperren, Kampfprotokoll an/aus, Setteile binden, Alle Behälter öffnen, Alle Fische filetieren und Gruppe verlassen. Sie starten unbelegt.  

- `/fqol` öffnet oder schließt das Hauptfenster
- `/fqol start` die Anleitung „Hier starten“ (auch die Schaltfläche Hier starten in der Titelleiste des Hauptfensters)
- `/fqol settings` die Einstellungen unter Einstellungen > Erweiterungen des Spiels
- `/fqol move` Meine Fenster verschieben: jedes eingeschaltete Fenster platzieren
- `/fqol select` Alles auswählen im geöffneten Verwerten-Bildschirm
- `/fqol lock` und `/fqol unlock` sperren oder entsperren alles, was du trägst
- `/fqol gearcheck` prüft deine Ausrüstung jetzt, egal wo du bist
- `/flinkgear` setzt einen Link zu je einem getragenen Teil jedes Sets (beide Waffenleisten, auch Monsterset und mythischer Gegenstand) ins Chatfeld, im aktuellen Kanal; Eingabe sendet. Etwa vier Links passen in eine Nachricht; bei mehr Sets steht der Rest nach jeder Eingabe im Chatfeld: Drücke weiter Eingabe, bis alles gepostet ist. Auch **Meine Ausrüstung verlinken** über den Knopf QoL-Funktionen der Seitenleiste und eine Taste unter Steuerung
- `/fqol log` schaltet das Kampfprotokoll ein oder aus
- `/fqol bind` bindet deine nicht gesammelten Setteile (fragt zuerst)
- `/fqol openall` und `/fqol fillet` öffnen jeden Behälter oder filetieren jeden Fisch in deinem Inventar
- `/fqol destroywrits` zerstört jeden Event-Schrieb in deinem Inventar (kein Fenster)
- `/fqol lights` und `/fqol lightsoff` alle Lichter im Haus ein- oder ausschalten
- `/fqol lastrun` das Fenster der Lauf-Punktekarte mit deinem letzten Lauf öffnen oder schließen
- `/fgroupfinder` das Fenster der Gruppensuche zeigen oder verbergen
- `/fqol styles` listet das Aussehen auf, das mit jeder Arsenal-Zusammenstellung gespeichert ist
- `/fqol surveys` zeigt oder verbirgt die Liste der Fundberichte
- `/fqol leads` öffnet oder schließt das Spuren-Fenster
- `/fautoinvite` öffnet oder schließt das Fenster Auto-Einladung (`/fautoinvite on`, `/fautoinvite off`)
- `/fcraftorder` öffnet oder schließt das Fenster Handwerksauftrag
- `/fqol pledges` die heutigen und morgigen Gelöbnisse der Unerschrockenen
- `/fqol stickerdebug` listet auf, was die Stickerbuch-Warteschlange für jedes Verlies findet
- `/fqol armorycheck` sagt, warum jede Arsenal-Zusammenstellung zu dem passt, was du trägst, oder nicht
- `/fqol help` listet die Befehle auf
- `/furyqol` macht dasselbe, falls ein anderes Addon /fqol nutzt

## Fragen

**Kann es selbst etwas verwerten?**  
Alles auswählen kann das nicht. Es füllt nur den Platz: Du drückst Verwerten, und das Spiel bittet dich um Bestätigung, wenn mehr als ein Gegenstand im Platz liegt. Auto-Verwerten kann es, aber nur, wenn du es einschaltest (es startet ausgeschaltet), und ein Fenster listet zuerst jeden Gegenstand auf, außer du schaltest auch das aus.  

**Warum wurde ein Gegenstand ausgelassen?**  
Die Chatzeile nach jedem Klick sagt, warum. Der Tooltip der Schaltfläche listet auf, was mit deinen aktuellen Einstellungen ausgelassen wird.  

**Holt der Anbiss-Alarm für mich ein?**  
Nein. Er sagt dir, dass ein Fisch angebissen hat; du drückst deine Interaktionstaste.  

**Brauche ich FCO ItemSaver?**  
Nein. Wenn du es nutzt, bleibt unberührt, was es vor dem Verwerten schützt. Ohne es übernimmt die eigene Gegenstandssperre des Spiels die Aufgabe.  

**Schreibt es für mich in den Chat?**  
Nein. Addons können das nicht. Die Ansagen für Truhen, schwere Säcke und wer gepullt hat füllen nur das Gruppenchat-Feld; du drückst Enter.  

**Ich nutze DungeonOrder, Armory Style Manager, AutoBind oder eines der anderen. Brauche ich beide?**  
Nein. Schalte hier den passenden Schalter ein und das andere Addon aus, damit sich die beiden nicht in die Quere kommen.  

**Was kommt als Nächstes?**  
Weitere kleine Annehmlichkeiten, jede mit eigenem Schalter, der ausgeschaltet startet. Ideen sind in den Kommentaren willkommen.  

## Mehr von Fury

- [**Fury's Account Sync**](https://www.esoui.com/downloads/info5106.html): Bring deine anderen Accounts auf diesem PC auf den Stand deines Hauptaccounts: Einstellungen, Tastenbelegung, Addon-Einstellungen und Builds.
- [**Fury's Armory Toolset**](https://www.esoui.com/downloads/info5236-FurysArmory.html): mehr Zusammenstellungen, als das Arsenal Plätze hat: unbegrenzte Varianten von Fertigkeiten, Leisten, Attributen, Ausrüstung und Championpunkten, geladen mit einer Schritt-für-Schritt-Checkliste.
- [**Fury's Character Toolset**](https://www.esoui.com/downloads/info5078.html): Jeder Charakter auf einer Tafel: Fertigkeitslinien, Handwerk, Analyse, tägliche Schriebe, Geldbörse und Ausrüstung.
- [**Fury's Command Center**](https://www.esoui.com/downloads/info5131.html): eine kleine Leiste mit Live-Zählern aus all deinen Fury-Addons (Bewerbungen, Bankwarnungen, Schriebe, Inventarplatz und mehr) und ein Fenster mit einer Karte für jedes.
- [**Fury's Guild Toolset**](https://www.esoui.com/downloads/info5063.html): Ein Werkzeugkasten für Offiziere: Bankwarnungen, Mitglieder- und Inaktivitätsberichte, Händler-Wochensummen, Verlosungen, Event-Anmeldungen und Anwerbung.
- [**Fury's Inventory Toolset**](https://www.esoui.com/downloads/info5099.html): Jeder Gegenstand, den du besitzt, in einer Liste, über alle Charaktere, die Bank und deine Häuser, mit Export nach Excel.
- [**Fury's Tank Toolset**](https://www.esoui.com/downloads/info5134-FurysTankTools.html): Für Tanks: eine Warnung, wenn dein Ziel nicht verspottet ist, eine Spott-Liste mit Timern, ein Messgerät, eine Seite mit deiner Schadensminderung gegen die Obergrenzen und eine vollständige Auswertung jedes Kampfes, die du speichern kannst.

Alle kostenlos hier auf ESOUI und in Minion.  

## Fehler, Ideen und Quellcode

Fehlerberichte und Ideen sind in den Kommentaren willkommen.  
Quellcode: [GitHub](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life)  

FURY'S ADDONS   [Account Sync](https://www.esoui.com/downloads/info5106.html)   |   [Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html)   |   [Character Toolset](https://www.esoui.com/downloads/info5078.html)   |   [Command Center](https://www.esoui.com/downloads/info5131.html)   |   [Guild Toolset](https://www.esoui.com/downloads/info5063.html)   |   [Inventory Toolset](https://www.esoui.com/downloads/info5099.html)   |   **Quality of Life**   |   [Tank Toolset](https://www.esoui.com/downloads/info5134-FurysTankTools.html)

## Was in diesem Repository ist

| Ordner | Was er enthält |
| --- | --- |
| `FurysQualityOfLife/` | Das Addon, genau so, wie es im Ordner AddOns installiert wird. |
| `downloads/` | Eine fertige Zip-Datei für jede Version. |
| `FurysQualityOfLifeChecker/` | Der Rest des Addon-Checkers, der zu Fury's Addon Test Bench umgezogen ist: kein Code, er bewahrt nur auf, was der Checker gespeichert hat. |

## Lizenz

Lizenz: kostenlos zu nutzen und zu teilen für nichtkommerzielle Zwecke unter der [PolyForm Noncommercial License 1.0.0](LICENSE). Verkauf oder jede andere kommerzielle Nutzung braucht eine eigene Lizenz von mir: Eröffne hier auf GitHub ein Issue oder schick mir eine private Nachricht auf ESOUI.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
