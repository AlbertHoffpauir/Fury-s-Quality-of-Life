![Fury's Quality of Life](docs/images/banner.png)

# Fury's Quality of Life

[English](README.md) | [Deutsch](README.de.md) | **Français** | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Site web :** guides, vidéos et nouveautés. [toolset.furyous.me](https://toolset.furyous.me/addons/qol.html) (en anglais)

*Traduction automatique du README anglais. En cas de différence, l'original anglais fait foi. L'addon affiche ses textes dans la langue de votre client de jeu.*

*Ceci est le guide complet. La [page ESOUI](https://www.esoui.com/downloads/info5115.html) en donne la version courte. Téléchargez-le là-bas ou dans Minion.*

## Téléchargements

Obtenez-le sur [ESOUI](https://www.esoui.com/downloads/info5115-FurysQualityofLife.html) ou dans Minion : cherchez « Fury's Quality of Life ». Les mêmes fichiers sont ici dans [`FurysQualityOfLife/`](FurysQualityOfLife/), et sous forme de [FurysQualityOfLife-2026.12.27.01.zip](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life/raw/main/downloads/FurysQualityOfLife-2026.12.27.01.zip).



**À propos de l'IA :** le code de cet addon a été écrit avec l'aide d'un assistant de programmation IA (Claude d'Anthropic), à partir de mes conceptions et de mes instructions. Je teste chaque version en jeu sur mes propres personnages avant sa sortie, et je la maintiens. Signalez tout problème dans les commentaires.  

**Crédits**

- La page de paramètres utilise **LibAddonMenu-2.0** de Seerah et sirinsidiator.
- Fonctionne avec **FCO ItemSaver** de Baertram et **Item Saver** de Randactyl : ce qu'ils protègent n'est pas touché. Aucun des deux n'est nécessaire.
- Les addons ci-dessous sont excellents, et Quality of Life leur doit ses idées. J'en utilisais beaucoup côte à côte, et avec des paramètres répartis à autant d'endroits, les garder tous réglés et à jour devenait ingérable. Les écrans de chargement s'allongeaient aussi avec autant d'addons. J'ai donc créé Quality of Life : un seul addon à charger, gérer et mettre à jour au lieu de plusieurs, avec des paramètres partagés par tous les comptes du PC, plus quelques ajustements que je voulais. Merci à leurs auteurs. Le code ici est écrit de zéro. Certains font bien plus que la partie reprise ici, alors gardez-les si vous utilisez le reste.
- Les addons : [DungeonOrder](https://www.esoui.com/downloads/info3701-DungeonOrder-AlphabeticalorderforDungeons.html) de KrykiZZ (Donjons de A à Z), [Easy Stalking](https://www.esoui.com/downloads/info2332-EasyStalking-Encounterlog.html) de muh (journal de combat), [Group User ID](https://www.esoui.com/downloads/info2589-GroupUserID.html) de @Jarva et @Masteroshi430 (@noms dans les groupes), [Lockpick Notifier](https://www.esoui.com/downloads/info3085-LockpickNotifier.html) de Rednas (annonce de coffre), **Who Pulled** de @Duesentrieb (qui a engagé), [Fancy Action Bar+](https://www.esoui.com/downloads/info3938-FancyActionBar.html) d'Incanus, dack_janiels, nogetrandom et andy.s (les deux barres, les crux sur les compétences, et les styles de compétence et compétences activables sur la barre), [Combat Metronome](https://www.esoui.com/downloads/info3987-CombatMetronomeGCDTrackerbeta.html) de Darianopolis et barny (suivi des cumuls), [Armory Style Manager](https://www.esoui.com/downloads/info3949-ArmoryStyleManagerforUpdate44.html) de @CyberOnEso, @Dekakaruk et loosej (style d'armurerie, icônes des apparences enregistrées et verrou d'archétype), [AutoBind](https://www.esoui.com/downloads/info3217-AutoBind.html) de ShinyBones (liaison Stickerbook), [Advanced Game Settings](https://www.esoui.com/downloads/info3173-AdvancedGameSettings.html) de @code65536 (paramètres cachés du jeu), [Auto-Claim or Hide Tome Challenges](https://www.esoui.com/downloads/info4484.html) de @code65536 (défis des Tomes), [Mass Deconstructor](https://www.esoui.com/downloads/info1118-MassDeconstructor.html) d'ahmetertem et sinnereso (Tout raffiner, déconstruction auto, une case à cocher par écran, plus de types à laisser de côté et meilleure qualité par type dans Tout sélectionner), [PersonalAssistant](https://www.esoui.com/downloads/info3512-PersonalAssistantBankingConsumeJunkLootRepairWorkerMasteroshi430sbranch.html) de Klingo et Masteroshi430 (les vérifications que font le raffinage auto et la déconstruction auto avant de démarrer), [Bandits User Interface](https://www.esoui.com/downloads/info1643-BanditsUserInterface.html) de secretrob et Hoft (cadres de groupe et leur icône de cor, compagnons du groupe, l'aspect du sélecteur de raccourcis, le déplacement des demandes du jeu, barres de ressources, panneau latéral, accepter la vérification de statut ; suppression du courrier, quitter le groupe, grand groupe, voyager vers le chef, notifications d'amis, d'oratoires et d'objets verrouillés, ramassage en étant furtif, fermer les livres, Tout ouvrir et Tout fileter, et la mention « (quotidien) » sur les engagements du jour), [Wizard's Wardrobe](https://www.esoui.com/downloads/info3170-WizardsWardrobe.html) de STUDLETON, ownedbynico et JN_Slevin (repas auto, réparation auto avec des nécessaires et chez les marchands), [Auto Recharge (and repair)](https://www.esoui.com/downloads/info1091-AutoRecharge.html) de XanDDemoX et Baertram (recharge auto des armes), [Dungeon Queue 4 Stickerbook](https://www.esoui.com/downloads/info3254-DungeonQueue4Stickerbook.html) de tim99, votan et Antisenil (file Stickerbook), [Lock Weapon Swap](https://www.esoui.com/downloads/info2865-LockWeaponSwap.html) d'andy.s et Immortalized007 (changement de barre à Cloudrest), [Survey Zone List](https://www.esoui.com/downloads/info2797-SurveyZoneList.html) de bulton-fr (cartes de repérage), [Kyzderp's Derps](https://www.esoui.com/downloads/info2427-KyzderpsDerps.html) de Kyzeragon (conteneurs bonus, vérification de l'équipement, suivi de quêtes dans les épreuves, sélecteur de raccourcis, relation du compagnon), [pChat](https://www.esoui.com/downloads/info93-pChat.html) par Puddy, Ayantir, DesertDwellers et Baertram (heures et copie de la discussion), [PerfectPixel](https://www.esoui.com/downloads/info2103-PerfectPixel.html) par KL1SK, Baertram et DakJaniels (retouches d'interface : listes plus hautes, lignes plus fines, menus rapides), **LeadList** d'Irhak (pistes), **WritWorthy** de ziggr (la liste des commandes d'événement dans Détruire les commandes d'événement), et **GroupFinder+** de @Atharti (la fenêtre de Recherche de groupe).
- Les fonctions de nourriture utilisent **LibFoodDrinkBuff** de Scootworks et Baertram (requise depuis la 1.0.40).
- Détails de l'API du jeu tirés du wiki ESOUI et du code source de l'interface d'ESO de ZeniMax.
- Licence : PolyForm Noncommercial 1.0.0. Libre d'utilisation et de partage ; la vente nécessite une licence séparée de l'auteur.

*De petits conforts pour le jeu de tous les jours. N'activez que ce que vous voulez.*  
ADDONS DE FURY   [Account Sync](https://www.esoui.com/downloads/info5106.html)   |   [Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html)   |   [Character Toolset](https://www.esoui.com/downloads/info5078.html)   |   [Command Center](https://www.esoui.com/downloads/info5131.html)   |   [Guild Toolset](https://www.esoui.com/downloads/info5063.html)   |   [Inventory Toolset](https://www.esoui.com/downloads/info5099.html)   |   **Quality of Life**   |   [Tank Toolset](https://www.esoui.com/downloads/info5134-FurysTankTools.html)  

**Fatigué de placer quarante objets un par un dans l'emplacement de déconstruction, ou de fixer un bouchon ?** Cet addon rassemble de petits conforts de ce genre. Chacun est un interrupteur sur la page de paramètres, et vous n'activez que ceux que vous voulez.  

### Vos cinq premières minutes

1. Installez l'addon et ses quatre bibliothèques (voir **Nécessite** ci-dessous), puis lancez le jeu.
2. Tapez `/fqol` dans la discussion et appuyez sur Entrée. La première fois, le guide **Commencer ici** s'ouvre.
3. Suivez le guide, étape par étape. Chaque étape contient les vrais interrupteurs. Activez quelques fonctions qui vous plaisent.
4. Dans le guide, cliquez sur **Déplacer mes fenêtres** et faites glisser ce que vous avez activé (barres de compétences, cadres de groupe, etc.) où vous voulez. Cliquez sur **Terminé** ou appuyez sur Échap.
5. Plus tard, tapez de nouveau `/fqol`. La fenêtre principale s'ouvre avec chaque fonction et tous ses choix.

### Configuration guidée : Commencer ici

Commencer ici est un petit guide avec les vrais interrupteurs de l'addon. Ce que vous réglez dans le guide est vraiment réglé. Il a 8 étapes et prend environ 2 minutes.

- Il s'ouvre tout seul la première fois que vous tapez `/fqol`.
- **Retour**, **Suivant** et **Passer** sont en bas. **Passer** ferme le guide pour de bon, le X seulement pour l'instant. Cliquez sur un point pour aller à une étape.
- Rien ne s'active tout seul. Quelques interrupteurs portent la mention **(conseillé)** comme bon premier essai ; chacun reste désactivé tant que vous ne cliquez pas dessus.
- La première et la dernière étape ont un bouton pour la vidéo d'introduction.
- La dernière étape montre ce qui est activé et ce qui ne l'est pas.
- Vous le voulez de nouveau ? Cliquez sur **Commencer ici** dans la barre de titre de la fenêtre principale, ou tapez `/fqol start`.

Les 8 étapes :

1. **Bienvenue dans Fury's Quality of Life** : Quality of Life est une boîte de petites aides. Chacune vous évite un clic ou un souci.
2. **Sacs rangés, artisanat rapide** : Moins de clics pour déconstruire l'équipement ou ouvrir le butin.
3. **Prêt pour les groupes** : Des aides pour les donjons, les épreuves et la recherche de groupe.
4. **Partager avec votre groupe** : Quand tout le monde partage, vous voyez les résultats de tout le groupe, pas seulement les vôtres.
5. **Restez nourri et réparé** : Ne commencez jamais un combat le ventre vide ou avec un équipement cassé.
6. **Moins de questions** : Le jeu pose beaucoup de questions. Ces réglages répondent à certaines pour vous.
7. **Votre écran à vous** : Ajoutez vos propres barres et fenêtres, puis placez-les où vous voulez.
8. **C'est prêt** : Bravo. Voici ce que vous avez activé.

Le guide montre d'abord les interrupteurs que la plupart des joueurs veulent, pas tous. Tout le reste est dans la fenêtre principale (`/fqol`).

### Le confort phare : Tout sélectionner quand vous déconstruisez
Un bouton **Tout sélectionner** à côté du grand emplacement d'objet place en un clic chaque objet de la liste que vous regardez dans l'emplacement. Il laisse de côté vos objets verrouillés, d'ensemble et à rechercher, et il ne fait que sélectionner : c'est toujours vous qui appuyez sur Démonter.  

- **Tout est désactivé au départ.**  L'addon ne fait rien tant que vous n'activez pas une fonction.
- **Il ne fait que sélectionner.**  Rien n'est déconstruit tant que vous n'appuyez pas sur la touche Démonter du jeu, et le jeu vous demande toujours de confirmer.
- **Prudent au départ.**  Les objets d'ensemble, l'équipement que vous pouvez encore rechercher, l'équipement fabriqué, l'équipement de l'armurerie et tout ce qui est meilleur que Supérieur (bleu) sont laissés de côté tant que vous ne les autorisez pas.
- **Les verrous sont respectés.**  Les objets que vous avez verrouillés dans le jeu ne sont jamais sélectionnés. Ni les objets que protège FCO ItemSaver ou Item Saver, si vous utilisez l'un d'eux.

### Placer les fenêtres : Déplacer mes fenêtres

En haut des paramètres (ou `/fqol move`) : chaque fenêtre de Quality of Life que vous avez activée s'affiche en même temps, déverrouillée, pour que vous puissiez les placer les unes par rapport aux autres. Les cadres de groupe montrent 12 joueurs d'exemple et les compagnons 3 exemples, comme une épreuve complète. Les demandes du jeu (vérifications de statut, votes, invitations de groupe, réanimation), sa barre de réanimation et son panneau de mort, qui apparaissent en bas dans les épreuves, s'affichent sous forme de cadres que vous pouvez aussi faire glisser. Les fenêtres de vos autres addons de Fury (Tank Toolset, la bande de Command Center) se déverrouillent avec elles. De même que toutes les fenêtres du jeu que déplace son mode Modifier l'ATH (menu Échap) : boussole, suivi de quêtes, bonus, synergie, alertes, annonces et plus. Un dépôt est enregistré via le mode Modifier l'ATH du jeu, les deux sont donc toujours d'accord ; clic droit sur un cadre du jeu pour le remettre en place. **Fenêtres du jeu** sur la bannière affiche ou masque les cadres du jeu. Terminé ou Échap les verrouille et rouvre les paramètres. **Réinitialiser les positions** les remet là où elles étaient au départ.  

**Clavier et souris :** conçu pour l'interface clavier et souris. Il n'est ni conçu ni testé pour le mode manette.  

**Nécessite :** [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (version 43 ou plus récente). Installez-la séparément, depuis le lien ou en cherchant LibAddonMenu dans Minion. Sans elle, cet addon ne se charge pas.  
**Nécessite aussi :** [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.21.07 ou plus récente), la bibliothèque partagée de tous les addons de Fury : leur apparence, leurs fenêtres et leurs pages de paramètres ; et [LibFoodDrinkBuff](https://www.esoui.com/downloads/info1902-LibFoodDrinkBuff.html) de Scootworks et Baertram (version 19 ou plus récente), pour que les fonctions de nourriture connaissent chaque nourriture et boisson. Dans Minion, cherchez LibFury et LibFoodDrinkBuff. Sans elles, cet addon ne se charge pas.  
**Nécessite aussi :** [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 ou plus récente), une bibliothèque de votan, Sharlikran et Dack. LibFury en a besoin, donc chaque addon de Fury aussi. Dans Minion, cherchez LibAsync. Sans elle, cet addon ne se charge pas.  

## Premiers pas

1. Tapez `/fqol` dans la discussion. La première fois sur une nouvelle installation, un court guide **Commencer ici** s'ouvre : une étape pour chaque chose que vous pourriez vouloir, avec les vrais interrupteurs. Ensuite, c'est la fenêtre principale qui s'ouvre : les fonctions à gauche en six groupes (Combat, Équipement et sacs, Groupes et donjons, Fenêtres et confirmations, Entretien, Monde et jeu), chacune marquée Activé ou Désactivé, avec un aperçu en premier. Choisissez-en une : ce qu'elle fait apparaît d'abord à droite, avec ses paramètres juste en dessous.
2. Trop de fonctions à faire défiler ? **Aller à**, sous le champ de recherche, amène la liste à un groupe. **Retour en haut**, sur chaque titre de groupe, la fait remonter.
3. Choisissez **Déconstruire** à gauche et activez **Boutons Tout sélectionner et Ne rien sélectionner**.
4. Ouvrez l'onglet Démontage d'un atelier d'artisanat et cliquez sur **Tout sélectionner**.

## Déconstruire

*Un seul interrupteur l'active partout. Il est désactivé au départ. Décochez un écran dans les paramètres pour l'y masquer.*  

- **Ateliers d'artisanat :**  L'onglet Démontage des ateliers de forge, de couture, de travail du bois et de joaillerie.
- **Tables d'enchantement :**  L'onglet Extraction, pour les glyphes.
- **Assistant de déconstruction :**  L'écran de déconstruction universelle de Giladil le Chiffonnier.

- Un clic sélectionne chaque objet de la liste à l'écran. L'onglet où vous êtes et « Inclure les objets en banque » comptent tous les deux : vous choisissez la liste et le bouton remplit l'emplacement.
- Le jeu prend jusqu'à 100 objets à la fois. Au-delà, déconstruisez et cliquez de nouveau sur Tout sélectionner.
- Après chaque clic, une ligne de discussion dit combien d'objets ont été sélectionnés et pourquoi les autres ont été laissés de côté, par exemple : 31 objets sélectionnés. 6 laissés de côté : 4 objets d'ensemble, 2 avec un trait à rechercher.
- **Ne rien sélectionner**, juste en dessous, vide de nouveau l'emplacement. Vous pouvez toujours ajouter ou retirer n'importe quel objet à la main.
- **Lister la sélection dans la discussion** (son propre interrupteur, désactivé au départ) : des lignes de discussion avec le lien de chaque objet ajouté.
- **Garder l'emplacement rempli** (son propre interrupteur, désactivé au départ) : après Tout sélectionner, chaque déconstruction est suivie du lot suivant, si bien qu'un sac plein ne demande que quelques appuis sur la touche Démonter. Il s'arrête quand la liste est vide, quand vous cliquez sur Ne rien sélectionner ou quand vous quittez l'atelier.

## Ce que Tout sélectionner laisse de côté

**Toujours**

- Les objets que vous avez verrouillés dans le jeu.
- Les objets que FCO ItemSaver ou Item Saver protègent de la déconstruction.

**Tant que vous ne l'autorisez pas dans les paramètres**

- **Objets d'ensemble :** l'équipement qui appartient à un ensemble d'objets.
- **Pièces d'ensemble pas encore collectionnées :** gardées à l'écart même quand les objets d'ensemble sont autorisés, pour que vous puissiez d'abord les lier.
- **Équipement avec un trait encore à rechercher** sur ce personnage.
- **Équipement et glyphes fabriqués :** l'équipement et les glyphes créés par un joueur, les glyphes faits pour une commande restent donc jusqu'à ce que vous les rendiez.
- **Équipement dans un archétype d'armurerie.**
- **Meilleure qualité à sélectionner :** les objets meilleurs que celle-ci sont laissés de côté. Elle commence à Supérieur (bleu). Les armures et armes, les bijoux et les glyphes ont chacun la leur ; les bijoux et les glyphes suivent les armures et armes tant que vous ne les réglez pas.

**Si vous les activez (chacun est désactivé au départ)**

- L'équipement que vous pouvez encore échanger avec votre groupe.
- L'équipement lié.
- L'équipement retraité.
- L'équipement reconstruit.
- L'équipement avec un trait que vous cochez dans **Traits à garder** (cochez-en autant que vous voulez : Orné, Nirnaffûté, Complexe ou n'importe quel autre ; rien n'est coché au départ).

**Déconstruction auto (son propre interrupteur, désactivé au départ)**

- Quand vous ouvrez un écran de déconstruction coché, tout ce que Tout sélectionner prendrait dans votre sac est déconstruit pour vous, un lot à la fois, et une ligne de discussion dit ce qui est parti.
- Une fenêtre demande d'abord, en listant chaque objet par son nom avec son type, son trait et son ensemble. Survolez-en un pour son infobulle, décochez ceux que vous voulez garder (vous pouvez désactiver la fenêtre). Elle a sa propre meilleure qualité, Raffiné (vert) au départ, et ne dépasse jamais celle de Tout sélectionner.
- L'équipement fabriqué est toujours laissé de côté (sa propre vérification), pour que les objets faits pour une commande survivent. **Déconstruire aussi depuis ma banque** (désactivé) ajoute votre banque.
- Il attend sauf si Démontage méticuleux est au maximum, la compétence passive d'extraction de l'artisanat est au maximum et votre sac a de la place. Chaque vérification peut être désactivée. Une commande pour cet artisanat passe toujours d'abord : tant qu'il reste des objets à fabriquer, il attend à l'atelier qu'ils soient faits. Quand une vérification l'arrête, une ligne de discussion rouge « non lancée » dit laquelle. Chaque visite se termine par une ligne qui dit s'il s'est lancé.

## Tout raffiner

*Deux interrupteurs. Les deux sont désactivés au départ.*  

- Un bouton **Tout raffiner** dans l'onglet Raffiner des ateliers de forge, de couture, de travail du bois et de joaillerie. Un clic place dans l'emplacement chaque matériau brut que vous avez en 10 exemplaires ou plus, si bien qu'un seul appui sur Raffiner les traite tous.
- Il ne fait que sélectionner : rien n'est raffiné tant que vous n'appuyez pas vous-même sur Raffiner. Les objets que vous avez verrouillés sont laissés de côté. **Ne rien sélectionner**, juste en dessous, vide de nouveau l'emplacement.
- **Raffinage auto** (son propre interrupteur, désactivé au départ) : quand vous ouvrez vous-même l'un de ces ateliers, les matériaux bruts de cet artisanat sont raffinés pour vous, un lot à la fois, et une ligne de discussion dit ce qui a été raffiné.
- Le raffinage auto attend sauf si Démontage méticuleux est au maximum, la compétence passive d'extraction de l'artisanat est au maximum et votre sac a de la place. Chaque vérification peut être désactivée. Une commande pour cet artisanat passe toujours d'abord : tant qu'il reste des objets à fabriquer, il attend à l'atelier qu'ils soient faits. Quand une vérification l'arrête, une ligne de discussion rouge « non lancé » dit laquelle. Chaque visite se termine par une ligne qui dit s'il s'est lancé.
- **Laisser de côté les grains de joaillerie** (désactivé au départ) : les grains de terne, d'iridium, de zircon et de chrome restent pour que vous les raffiniez à la main.
- Si vous avez un addon qui fait cela, désactivez-le pour éviter les conflits.

## Pêche

*Six interrupteurs. Tous sont désactivés au départ.*  

- **Alerte de touche :**  Un son et un éclair à l'écran dès qu'un poisson mord, pour que vous puissiez regarder ailleurs en attendant. C'est toujours vous qui ferrez. Choisissez le son, ou aucun, et essayez-le avec un bouton dans les paramètres.
- **Choisir le bon appât :**  Regarder un trou de pêche choisit l'appât qui convient à son eau. Si vous portez les deux appâts pour cette eau, celui que vous avez en plus grand nombre est utilisé.
- **Avertissement de sac presque plein :**  Quand un poisson mord et que votre sac a 5 emplacements libres ou moins, une ligne de discussion et un court son vous le signalent.
- **Annonce de poisson rare :**  Quand un poisson rare (ceux que comptent les succès de pêche) arrive dans votre sac, son nom s'affiche à l'écran et une ligne de discussion en donne le lien.
- **Bouton Tout fileter :**  Une entrée dans la barre des touches en bas de l'écran d'inventaire, qui filète chaque poisson de votre sac. Appuyez de nouveau pour arrêter. Aussi `/fqol fillet` et une touche que vous pouvez assigner.
- **Filetage auto :**  Chaque poisson est fileté dès qu'il arrive dans votre sac, sans bouton, une fois que vous arrêtez de pêcher et êtes hors combat. Les deux s'arrêtent au nombre d'emplacements libres réglé dans Conteneurs.

- **Eau croupie :** Rampants ou Œufs de poisson. **Rivières :** Morceaux d'insectes ou Alose. **Lacs :** Tripes ou Vairon. **Eau salée :** Vers ou Chevesne.
- Si aucun des deux appâts n'est dans le sac, l'appât simple est utilisé si vous en avez. Une ligne de discussion dit ce qui a été choisi.
- L'appât est choisi une fois chaque fois que vous regardez un trou. Un appât que vous choisissez ensuite à la main reste jusqu'à ce que vous regardiez ailleurs.
- L'eau est lue à partir du nom anglais du trou de pêche, donc le choix de l'appât nécessite le jeu en anglais.

## Alerte de file

*Un interrupteur. Désactivé au départ.*  
Quand la recherche de donjon, une file de champ de bataille ou une autre file de recherche de groupe vous demande si vous êtes prêt, un son et **Votre file d'attente est prête !** à l'écran vous préviennent, pour que vous ne la manquiez pas en regardant ailleurs. C'est toujours vous qui acceptez, sauf si Accepter la vérification de statut est activé. Elle a son propre choix de son et un bouton pour l'essayer.  

**Accepter la vérification de statut** (son propre interrupteur) : quand la file est prête, elle est acceptée pour vous après une courte attente, 3 secondes sauf si vous changez cela (0 à 10). Refusez-la pendant ce temps pour rester dehors. Elle attend pendant que vous êtes en combat, et une ligne de discussion dit quand elle a été acceptée. Fonctionne avec ou sans l'alerte. Désactivé au départ. Si d'autres addons ont une acceptation automatique activée, désactivez-la chez eux pour qu'un seul accepte.  

## Verrou d'armure

- **Verrouiller ce que je porte** pose le verrou du jeu sur chaque pièce d'équipement que porte le personnage, les deux barres d'armes comprises. Un objet verrouillé ne peut pas être déconstruit, vendu, échangé ni détruit, et Tout sélectionner ne le prend jamais.
- **Déverrouiller ce que je porte** retire de nouveau les verrous.
- Les deux sont des boutons dans les paramètres, `/fqol lock` et `/fqol unlock`, et des touches que vous pouvez assigner.
- Activez **Boutons sur l'écran d'inventaire** et les deux se trouvent aussi côte à côte sous votre équipement et vos statistiques, à gauche de l'écran d'inventaire. Désactivé au départ.
- Il verrouille ce qui est porté à ce moment-là. Après avoir changé d'équipement, cliquez de nouveau.

## Liste de la recherche de donjons

*Deux interrupteurs. Les deux sont désactivés au départ.*  

- **Donjons dans l'ordre de A à Z :** les listes de donjons normaux et vétérans de la recherche de donjon dans l'ordre de A à Z, selon les noms du jeu, donc cela fonctionne dans toutes les langues. Donjon aléatoire reste en haut.
- **Donjons de DLC en doré :** les donjons qui viennent avec un DLC ou un chapitre ressortent en doré.
- **Marquer les engagements du jour :** « (quotidien) » après les trois engagements des Indomptables du jour, pour que vous les voyiez avant de les prendre. `/fqol pledges` donne ceux d'aujourd'hui et de demain dans la discussion. L'ordre vient de la [page Undaunted Pledges sur l'UESP](https://en.uesp.net/wiki/Online:Undaunted_Pledges) (CC BY-SA 2.5). Noms de donjons en anglais.

## File Stickerbook

*Un interrupteur. Désactivé au départ.*  

- Une liste déroulante à côté du filtre de la liste de donjons de la recherche de donjon (Donjon spécifique). Choisissez une ou plusieurs listes et les donjons qu'elles couvrent sont cochés. C'est vous qui appuyez sur Rejoindre.
- Les listes : pièces d'ensemble manquantes (normal), casques de monstre manquants (vétéran), quêtes de donjon non faites (normal ou vétéran), et engagements du jour (normal ou vétéran).
- Il lit la Collection d'ensembles du jeu et vos quêtes terminées, les nouveaux donjons comptent donc sans mise à jour. Les engagements du jour viennent du calendrier des engagements (Marquer les engagements du jour). `/fqol stickerdebug` montre ce qu'il trouve pour chaque donjon.

## Changement de barre à Cloudrest

*Un interrupteur. Désactivé au départ.*  

- À Cloudrest, Voltaic Overload vous blesse à chaque changement de barre tant qu'il dure. Quand il vous touche, passez une fois sur votre barre la moins importante. Après ce changement, le changement de barre est verrouillé jusqu'à la fin de Voltaic Overload, un deuxième changement par habitude est donc impossible.
- Il n'écoute que dans Cloudrest. Partout ailleurs, il ne fait rien.

## Journal de combat

*Un interrupteur par lieu. Tous sont désactivés au départ.*  
Le journal de combat du jeu (`/encounterlog`) écrit chaque coup, soin et bonus d'un combat dans Documents\Elder Scrolls Online\live\Logs\Encounter.log, pour les sites de journaux de combat. Choisissez les lieux : donjons de groupe, épreuves, arènes, l'Archive infinie, maisons, champs de bataille, Cyrodiil, la Cité impériale. Le journal s'active quand vous arrivez et se désactive quand vous partez.  

- Seul un journal lancé par cet addon est désactivé. Un journal que vous avez lancé vous-même n'est pas touché.
- **Normal ou vétéran :** les donjons de groupe, les épreuves et les arènes ont chacun leur propre choix : les deux, vétéran seulement, ou normal seulement.
- **À votre arrivée :** Automatiquement, ou Demander à chaque fois (une petite fenêtre demande « Lancer le journal de combat ici ? »).
- **Repère LOG :** un petit repère déplaçable à l'écran pendant que le journal enregistre.
- `/fqol log` et une touche l'activent ou le désactivent à la main. Le paramètre « Apparaître anonyme » du jeu est là aussi.
- Le fichier grossit vite, des centaines de Mo sur une soirée d'épreuves. Supprimez les anciens journaux de temps en temps.

## @noms

*Trois interrupteurs. Tous sont désactivés au départ.*  
Affiche les @noms au lieu des noms de personnage dans la **fenêtre de groupe**, les **classements** et la **liste des empereurs**. Survolez un nom pour voir le nom du personnage.  

## Annonces de coffre et sac lourd

*Deux interrupteurs. Les deux sont désactivés au départ.*  
Les addons ne peuvent pas envoyer de message par eux-mêmes, donc ceux-ci ne font que remplir la zone de discussion de groupe : appuyez sur Entrée pour l'envoyer, ou sur Échap pour l'abandonner. Seulement quand vous êtes en groupe, jamais quand vous êtes déjà en train d'écrire, et jamais en plein combat.  

- **Coffres :** quand vous finissez de crocheter la serrure d'un coffre dans un donjon de groupe ou une épreuve, la zone s'ouvre avec « Coffre trouvé (Avancé) ». Elle attend que l'écran de crochetage se ferme. Son propre interrupteur ajoute les coffres des antres et du monde ouvert.
- **Sacs lourds :** quand vous fouillez un sac lourd, la zone s'ouvre avec « Sac lourd ici », une fois pour chaque sac. Nécessite le jeu en anglais.
- Changez les deux textes dans les paramètres. Dans le texte du coffre, %s est la serrure : Simple, Intermédiaire, Avancé ou Maître.

## Qui a engagé

*Désactivé au départ.*  
Dans les donjons de groupe, les épreuves et les arènes, quand vous entrez en combat, une ligne dans votre propre fenêtre de discussion nomme qui a engagé, avec son rôle et le boss s'il y en a un. Elle se base sur le premier rapport de dégâts qu'un membre du groupe partage via LibGroupCombatStats (bibliothèque optionnelle ; la plupart des joueurs d'épreuves ont un addon qui l'utilise, et activer ceci partage aussi vos propres chiffres de dégâts via elle). Quand aucun rapport n'arrive à temps, elle dit qu'il est impossible de le dire. Personne d'autre ne la voit. Interrupteurs : l'ignorer quand c'est un tank qui a engagé, seulement les combats de boss, masquer « impossible à dire ». Elle peut aussi s'afficher à l'écran, ou aller dans la zone de discussion de groupe une fois le combat fini, pour que vous l'envoyiez. Les rapports arrivent environ toutes les deux secondes, c'est donc approximatif, pas un arbitre.  

## Recherche de groupe

*Désactivé au départ.*  
Une petite fenêtre à l'écran qui liste les groupes de la recherche de groupe dès qu'ils paraissent, pour les rejoindre sans ouvrir la recherche de groupe. Double-cliquez sur un groupe pour postuler, clic droit pour plus d'options.

- La ligne du haut : la catégorie (cliquez pour la liste), Normal ou Vétéran (cliquez pour basculer), votre rôle (cliquez pour le changer) et le nombre de groupes trouvés. Les icônes tank, soins et dégâts coiffent les colonnes de comptes ; un rôle complet est grisé.
- Vert pour votre propre groupe, jaune pour un groupe auquel vous avez postulé. Clic droit sur un groupe pour chuchoter au chef, surveiller ce lieu (un son et un avis quand un nouveau groupe paraît), le masquer ou mettre le chef sur liste noire.
- **Outils d'annonce**: Une petite bande à gauche du panneau Créer de la recherche de groupe : votre dernière annonce et vos annonces enregistrées, Remplir, Republier, et les couleurs du titre et de la description. Remplit le formulaire du jeu avec l'annonce choisie. Modifiez ce que vous voulez, puis publiez-la.
- Dans les Commandes du jeu : afficher ou masquer la fenêtre, catégorie suivante, Normal ou Vétéran, et republier la dernière annonce. /fgroupfinder affiche ou masque aussi la fenêtre.

## Carte de score de partie

*Désactivé au départ.*  
À la fin d'un donjon, d'une épreuve, d'une arène ou d'une autre instance, une carte de score de la partie : temps total, temps de combat, ennemis tués, morts de chacun et où, dégâts et soins de chacun avec sa part du groupe, une section pour chaque combat de boss, et vos propres chiffres (plus gros coup, critiques, dégâts subis et bloqués).  

- **Combats de boss :** chaque boss a sa section. Un combat ne finit en wipe que quand tout le groupe est mort en même temps ; quelques morts, un combat qui s'arrête un instant ou un boss qui disparaît pendant une phase restent une seule tentative. Chaque wipe est sa propre tentative.
- **Chiffres du groupe :** les dégâts et soins des autres ne s'affichent que s'ils utilisent un addon qui les partage via LibGroupCombatStats (bibliothèque facultative). Vos propres chiffres s'affichent toujours.
- **L'afficher :** à la fin de la partie, ou seulement quand vous l'ouvrez. `/fqol lastrun` ou sa touche ouvre la fenêtre sur votre dernière partie à tout moment. La liste **Partie** choisit une plus ancienne ; **Parties à garder** fixe combien sont gardées.
- **Copier** affiche toute la carte en texte avec tabulations, déjà sélectionné : Ctrl+C, puis collez où vous voulez.
- La fenêtre se redimensionne par chaque bord ou coin et retient sa taille et sa place.
- Rien ne tourne hors des instances.

## Barres de compétences

*Désactivé au départ.*  

- Notre propre barre d'action sur deux rangées : votre barre principale en haut, votre barre secondaire en dessous, et une flèche verte sur la barre où vous êtes.
- Votre raccourci à gauche, et les deux ultimes à droite, celui de la barre principale en haut et celui de la secondaire en dessous.
- Chaque emplacement montre le temps restant de son effet. Vos points d'ultime peuvent s'afficher une fois, à droite des deux ultimes, et chaque ultime son coût : vert quand vous en avez assez, jaune à 90 %, rouge en dessous. Un ultime prêt reçoit un cadre plus épais.
- Avec leurs propres interrupteurs, les compétences montrent l'icône du style de compétence que vous avez équipé, et une compétence activable qui est active (comme une bannière ou une aura) reçoit un épais cadre doré avec une lueur et le tourbillon doré animé du jeu. Un ultime prêt peut aussi jouer l'animation verte d'ultime prêt du jeu. Aspect du minuteur choisit comment s'affiche le temps restant : Actuel, Vif, Grand ou Petit coin.
- En forme de loup-garou (ou avec Volendrung, la forme de feu follet de la Citadelle lucente ou toute autre barre que le jeu substitue), cette barre s'affiche dans la rangée du haut tant qu'elle est active.
- La barre où vous n'êtes pas est assombrie, ultime compris. Les noms des touches, le raccourci et les points avec le coût ont chacun leur propre interrupteur. Réglez sa taille dans les paramètres, déplacez-la avec **Déplacer mes fenêtres**, et masquez la barre de compétences du jeu si vous le souhaitez.
- Avec le curseur de la souris, faites glisser une compétence hors d'un emplacement ou vers un autre, ou faites un clic droit pour la retirer. **Verrouiller les compétences sur les barres** dans les paramètres le désactive.
- Vos touches déclenchent toujours les boutons du jeu, donc une compétence ou l'ultime de la barre secondaire demande d'abord un changement de barre.

## Cadres de groupe

*Désactivé au départ.*  
Nos propres cadres de groupe : une rangée par membre, les tanks d'abord, puis les soigneurs, puis les DPS. Chaque rangée a l'icône de rôle dans la couleur du rôle (pour ne jamais dépendre de la seule couleur), le @nom, les PC (ou le niveau), la santé max (comme 46.8k) et le pourcentage, et la barre se remplit dans la couleur du rôle. Jusqu'à 4 membres tiennent sur une colonne ; dans une épreuve (5 à 12), sur deux colonnes de 6. Avec leurs propres interrupteurs, un membre hors de portée de soutien s'estompe, une mort joue un son, et les cadres restent à l'écran quand vous n'êtes pas en groupe (votre propre rangée). La barre d'un membre mort devient noire, avec un crâne et « Mort ». La rangée du chef de groupe a une étoile, et un membre qui a en ce moment un bonus de cor (War Horn, Sturdy Horn ou Aggressive Horn) affiche l'icône de cor, pour que vous voyiez aussi qui était hors de portée. Survolez une rangée pour son nom de personnage, sa classe, son rôle, sa santé exacte et sa zone. Clic droit sur une rangée pour le menu de membre de groupe du jeu (chuchoter, voyager vers le joueur, ajouter en ami, renvoyer, promouvoir chef et le reste, comme dans la fenêtre de groupe). « Masquer les cadres de groupe du jeu » ne laisse que les nôtres à l'écran quand vous êtes en groupe. Déplaçable.  

## Cadres de groupe: Compagnons du groupe

*Désactivé au départ.*  
Chaque compagnon de votre groupe, le vôtre aussi, chacun avec le @nom de son propriétaire à côté de son nom, son niveau et sa santé. En solo, votre propre compagnon. La barre d'un compagnon à terre devient noire, avec un crâne et « À terre ». « Masquer le cadre de compagnon du jeu » ne laisse que les nôtres à l'écran. Déplaçable.  

## Barres de ressources

*Désactivé au départ.*  
Votre propre cadre : icône de classe, nom et points de champion en doré en haut, puis santé, magie et vigueur (toujours dans cet ordre), chacune avec la valeur actuelle et max à gauche et le pourcentage à droite. En dessous, une fine barre montre combien vous êtes proche de votre prochain point de champion (sous le niveau 50, de votre prochain niveau) ; survolez-la pour les chiffres. « Masquer les barres de ressources du jeu » ne laisse que les nôtres à l'écran. Déplaçable.  

## Panneau latéral

*Désactivé au départ.*  
Une petite barre verticale de six boutons sur l'écran de jeu, de A à Z. Assistant : cliquez pour un menu des types que vous possédez (banquier, marchand, chiffonnier pour la déconstruction, armurier, contrebandier) et choisissez-en un pour l'invoquer ; quel banquier, marchand, etc. est choisi dans les paramètres, sinon le premier que vous possédez. Compagnon : cliquez pour un menu des compagnons que vous possédez. Chacun montre celui que vous avez sorti, et choisir de nouveau celui-là le renvoie. Difficulté : affiche normal ou vétéran ; cliquez pour changer, quand le jeu vous le permet (seul ou en tant que chef de groupe, pas dans un donjon). Émotes : cliquez pour vos émotes favorites, de A à Z, et Toutes les émotes, qui ouvre la fenêtre Émotes du jeu ; faites-y un clic droit sur une émote et choisissez Ajouter aux favorites du panneau latéral, et un clic droit sur une favorite dans le menu pour la retirer. Rôle : affiche votre rôle de recherche de groupe ; cliquez pour en choisir un autre. Outils : cliquez pour un menu des outils que vous possédez dans Collections > Outils (comme l'Œil de l'antiquaire), de A à Z ; choisissez-en un pour l'utiliser. Les boutons nécessitent le curseur de la souris. Chaque bouton a une infobulle. Déplaçable.  

## Suivi des cumuls: Nombre de crux sur les compétences (Arcaniste)

*Désactivé au départ.*  
Pour les arcanistes : le nombre de crux que vous avez (1 à 3), en bas à droite de chaque compétence placée qui utilise les crux, comme Fatecarver et Remedy Cascade, sur la barre de compétences du jeu et sur Barres de compétences. Vert à 3.  

## Suivi des cumuls

*Désactivé au départ.*  

- Une petite rangée pour chaque cumul de classe que vous activez : crux de l'Arcaniste, Bound Armaments du Sorcier, Molten Whip (Seething Fury) du Chevalier-dragon, Grim Focus et ses transformations de la Lame noire, Flame Skull et ses transformations du Nécromancien, et Fetcher Infection du Gardien.
- Chaque rangée a une case par cumul qui s'allume avec l'icône de la compétence, se remplissant par le bas à mesure que le cumul arrive, avec un cadre doré quand elles sont toutes pleines. Une rangée s'affiche tant que sa compétence est placée sur l'une des barres, ou tant que vous avez des cumuls.
- Ses propres interrupteurs ajoutent le temps restant en chiffres, une barre de minuteur, un avertissement quand les cumuls vont expirer (rouge, pulsant, et un son si vous voulez), une pulsation ou un son quand ils sont pleins, et seulement en combat. Réglez sa taille dans les paramètres et déplacez-le avec **Déplacer mes fenêtres**.

## Style d'armurerie

*Désactivé au départ.*  

- Style d'armurerie se trouve ici, dans Quality of Life. [Fury's Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html) en a eu sa propre copie pendant quelques jours en décembre 2026 et ne l'a plus : si vous l'utilisiez là-bas, vos paramètres et apparences enregistrées reviennent tout seuls la première fois que les deux extensions sont activées. Tant que Fury's Armory Toolset enregistre une apparence avec chacune de ses variantes, « Enregistrer mon apparence » et ses interrupteurs sont grisés ici ; les ajouts de l'écran d'armurerie continuent de fonctionner.
- L'armurerie du jeu enregistre votre équipement, vos compétences et vos points de champion, mais pas votre apparence. Avec ceci activé, enregistrer un archétype enregistre aussi ce que vous avez sorti : déguisement, chapeau, coiffure, peau, polymorphe, marques, ornements, personnalité, monture et familier. Votre titre, votre rôle de recherche de groupe et les styles de compétence de vos compétences placées ont leurs propres interrupteurs.
- Charger l'archétype les remet un par un, en attendant que le jeu confirme chacun, et jamais en combat. Un familier ou une monture que vous ne pouvez pas utiliser là où vous êtes (une maison, Cyrodiil) revient quand vous arrivez ensuite là où c'est possible. Un archétype enregistré là où le jeu cache votre familier garde quand même ce familier.
- Le titre est enregistré par son nom, donc débloquer un nouveau titre ne peut pas le changer. Une ligne de discussion dit ce qui a été enregistré ou remis, et `/fqol styles` liste ce que garde chaque archétype.
- Avec son propre interrupteur, de petites icônes à droite de l'en-tête de l'archétype ouvert sur l'écran d'armurerie montrent ce que garde cet archétype (survolez-en une pour son nom et le titre enregistré).
- Avec son propre interrupteur, un verrou à côté de la flèche de l'archétype ouvert empêche d'écraser cet archétype par accident (Enregistrer est grisé) ; le chargement fonctionne toujours.
- Avec son propre interrupteur, « Tri : » en haut à droite de l'écran d'armurerie liste vos archétypes dans l'ordre du jeu, par nom, premier enregistrement, dernier enregistrement, dernier chargement ou rôle de groupe. Seul l'ordre de la liste change ; le jeu ne garde aucune date pour les archétypes, les durées comptent donc à partir du premier enregistrement ou chargement avec ceci activé.
- Avec son propre interrupteur, « Suggérer un nom » dans la fenêtre des réglages d'archétype de l'armurerie remplit un nom court à partir du rôle de l'archétype (Tank, Heal, DPS), des classes d'où viennent ses compétences (Arc, DK, NB, Sorc, Plar, Den, Necro) et jusqu'à trois ensembles d'équipement par leurs surnoms courants, par exemple « Tank Arc/DK/NB Null/Spat/Slime », raccourci pour tenir dans la limite de nom du jeu.
- Son propre interrupteur affiche « Archétype actuel : » avec l'icône et le nom de l'archétype en haut de l'écran d'armurerie (mode clavier) : l'archétype dont les compétences des deux barres et l'équipement correspondent à ce que vous portez maintenant, ou UNK si aucun ne correspond.

## Liaison Stickerbook

*Désactivé au départ.*  

- L'équipement qui se lie quand on l'équipe n'entre dans votre Collection d'ensembles qu'une fois lié. Un clic (bouton des paramètres, touche ou `/fqol bind`) lie chaque pièce de ce genre de votre sac que vous n'avez pas encore collectionnée, après une fenêtre qui dit combien.
- Les objets verrouillés et volés ne sont pas touchés, ni les objets ramassés en groupe qui peuvent encore être échangés, sauf si vous activez « Lier aussi le butin de groupe encore échangeable » (désactivé au départ). Seule la qualité la plus basse de chaque pièce est liée, et rien de meilleur qu'Épique sauf si vous changez cela.
- Les objets liés ne peuvent plus être échangés ni vendus à d'autres joueurs. « Lier au ramassage » le fait à mesure que de nouvelles pièces arrivent dans votre sac, sans demander, et parcourt le sac une fois de plus après Tout ouvrir. « Lier à l'ouverture d'un marchand » parcourt le sac chaque fois que vous ouvrez un marchand, pour que les pièces déjà dans votre sac soient liées aussi. Les deux sont désactivés au départ.

## Nourriture

*Désactivé au départ.*  

- **Repas auto :** quand votre bonus de nourriture ou de boisson a 5 minutes ou moins restantes (vous choisissez de 1 à 30), ou a expiré, la nourriture qui donne ce bonus est de nouveau mangée depuis votre sac. Mangez une autre nourriture et il suit la nouvelle. Sans bonus de nourriture, ou si cette nourriture est épuisée, il mange la nourriture par défaut choisie pour votre rôle. Sans nourriture par défaut, une ligne de discussion vous rappelle de manger, 3 fois au plus après chaque écran de chargement. En entrant ou en sortant d'un donjon ou d'une épreuve, il oublie ce que vous avez mangé avant, pour que chaque sortie reparte de zéro. `/fqol fooddebug` liste votre bonus de nourriture, celui que Repas auto maintient, et ce que donne chaque nourriture de votre sac.
- **Nourriture par défaut par rôle :** choisissez-en une pour tank, soigneur et dégâts dans une liste des nourritures et boissons de votre sac. C'est votre rôle dans la recherche de groupe qui compte.
- Les addons ne peuvent utiliser des objets qu'hors combat, il ne mange donc jamais pendant un combat ni quand vous êtes mort : il mange dès que le combat est fini. Une ligne de discussion dit ce qu'il a mangé, ou que la nourriture est épuisée. Les boissons d'expérience comme l'ambroisie psijique ne comptent jamais comme nourriture : Repas auto ne les touche pas.
- « Où manger » : une case par lieu (donjons de groupe, épreuves, arènes, l'Archive infinie, champs de bataille, partout ailleurs). « Quand un combat commence sans nourriture » vaut partout : la nourriture par défaut de votre rôle devient votre raccourci pendant 5 secondes et un message indique la touche à presser. Ensuite, ou dès que vous avez mangé, votre propre raccourci revient. Sans appui, il mange dès la fin de ce combat. Pour cela, hors combat, cette nourriture se place seule sur un emplacement libre de votre roue de raccourcis ; ce que vous y avez mis ne change pas, et les réglages signalent une roue pleine.
- **Avertissement sans nourriture** (son propre interrupteur) : quand vous arrivez dans l'un de ces lieux sans bonus de nourriture ou de boisson, **Aucun bonus de nourriture !** s'affiche une seconde avec un son, et une ligne de discussion le dit. Cela revient toutes les 3 minutes (vous choisissez de 1 à 15, ou 0 pour une seule fois), 3 fois au plus après chaque écran de chargement, jusqu'à ce que vous mangiez, mais jamais pendant un combat.
- Il connaît presque chaque nourriture et boisson dès la première bouchée, grâce à [LibFoodDrinkBuff](https://www.esoui.com/downloads/info1902-LibFoodDrinkBuff.html).
- Si un autre de vos addons mange pour vous, désactivez cela pour éviter les conflits.

## Réparation auto

*Désactivé au départ.*  

- Quand une pièce d'équipement que vous portez tombe à 25 % de durabilité (vous choisissez de 1 à 99), elle est réparée avec un nécessaire de réparation de votre sac : parmi les nécessaires ordinaires, le moins cher qui la ramène à 100 %. Une ligne de discussion dit ce qui a été réparé et combien de nécessaires il reste.
- Un nécessaire de réparation à couronnes (de la boutique à couronnes) répare tout ce que vous portez d'un coup. « Nécessaires à couronnes d'abord » les utilise avant les nécessaires ordinaires ; sinon ils ne sont utilisés que quand les nécessaires ordinaires sont épuisés. Les nécessaires de réparation de groupe ne sont jamais utilisés.
- Il attend pendant que vous êtes en combat ou mort. « Où réparer » : instances seulement ou partout.
- **L'équipement du sac aussi** (son propre interrupteur) : l'équipement endommagé de votre sac, comme l'équipement que vous avez retiré, est aussi réparé avec des nécessaires ordinaires. Un nécessaire de réparation à couronnes ne répare que ce que vous portez.
- **Réparer chez les marchands** (son propre interrupteur, fonctionne seul) : quand vous parlez à un marchand qui répare, tout ce que vous portez et ce qui est dans votre sac est réparé contre de l'or, et une ligne de discussion dit combien cela a coûté.
- **Avertissement plus de nécessaires** (son propre interrupteur) : quand l'équipement doit être réparé et que vous n'avez aucun nécessaire, ou que vous arrivez dans une instance sans aucun, **Plus de nécessaires de réparation !** s'affiche une seconde avec un son, et une ligne de discussion le dit.
- Si un autre de vos addons répare avec des nécessaires, désactivez cela pour éviter les conflits.

## Recharge auto des armes

*Désactivé au départ.*  

- Quand une arme enchantée que vous portez, sur la barre principale ou secondaire, descend à 20 % de charge (vous choisissez de 1 à 99), elle est rechargée avec une pierre d'âme remplie de votre sac : parmi les pierres d'âme remplies ordinaires, la plus petite qui la remplit. Une ligne de discussion indique ce qui a été rechargé et combien de pierres d'âme il reste.
- **Pierres d'âme à couronnes d'abord** (son propre interrupteur) : les pierres d'âme à couronnes (de la boutique à couronnes, des caisses à couronnes et des récompenses) passent avant les ordinaires. Désactivé, elles ne servent que lorsqu'il n'y a plus d'ordinaires.
- Il attend tant que vous êtes en combat ou mort, et recharge dès que le combat est fini. « Où recharger » : Instances seulement (au départ) ou Partout.
- `/fqol chargedebug` liste la charge de vos armes et vos pierres d'âme, et dit pourquoi il a rechargé ou non.
- `/fqol writcheck` liste chaque étape de vos commandes d'artisanat et celle qu'attendent Raffinage auto et Déconstruction auto.
- **Avertissement plus de pierres d'âme** (son propre interrupteur) : quand une arme a besoin d'une charge et que vous n'avez aucune pierre d'âme remplie, ou que vous arrivez dans une instance avec des armes enchantées et aucune, **Plus de pierres d'âme !** clignote une seconde avec un son, et une ligne de discussion le dit.
- Si un autre de vos addons recharge les armes, désactivez-le pour éviter les conflits.

## Rappels: Rappel de recherche

*Désactivé au départ.*  

- Quelques secondes après votre connexion, il vous signale quand ce personnage a un emplacement de recherche libre et a encore des traits à apprendre dans cet artisanat (forge, couture, travail du bois, joaillerie). Un artisanat dont tous les traits sont appris n'est jamais nommé. Quand une recherche se termine pendant que vous jouez, il dit laquelle et ce qui est libre maintenant.
- Chaque rappel s'affiche dans une petite fenêtre avec un bouton OK (« L'afficher à l'écran dans une fenêtre », activé au départ), ou comme ligne de discussion si la case est décochée. Jamais pendant un combat : il attend que le combat soit fini. À la connexion, les deux partagent une seule fenêtre. Tester l'affiche tout de suite.
- Fury's Character Toolset a ses propres alertes de recherche et d'équitation pour tous vos personnages. Si les deux sont activés, vous recevez deux rappels.

## Rappels: Rappel d'équitation

*Désactivé au départ.*  

- Quelques secondes après votre connexion, et de nouveau dès que l'attente se termine pendant que vous jouez, il vous signale quand ce personnage peut suivre une leçon d'équitation. Une fois la vitesse, l'endurance et la capacité de transport au maximum, il se tait pour de bon.
- Fenêtre ou ligne de discussion, comme pour le rappel de recherche.

## Renvoyer familiers et compagnons

*Désactivé au départ.*  

- Dans les épreuves (et, si vous les cochez, les donjons de groupe, les arènes et l'Archive infinie), votre familier d'apparat et votre compagnon sont renvoyés à votre arrivée. Celui que vous invoquez ensuite reste là. Familier et compagnon ont chacun leur propre interrupteur.
- Dans un groupe complet, le jeu ne fait que masquer votre compagnon, et il réapparaît quand quelqu'un part (par exemple en cas de déconnexion), puis provoque ou frappe ce qu'il ne faut pas. Ceci le renvoie vraiment, masqué ou non, pour qu'il ne puisse pas réapparaître. Si vous arrivez pendant un combat, il attend que le combat soit fini. Il ne peut renvoyer que votre propre compagnon, pas celui des autres joueurs.
- Quand vous partez ailleurs, le familier et le compagnon que vous aviez à votre arrivée reviennent (dès que vous êtes dans un lieu où ils sont autorisés, et hors combat). Celui que vous avez renvoyé vous-même reste absent. Les familiers attendent la fin d'un combat. Une ligne de discussion indique ce qui a été renvoyé ou rappelé.

## Supprimer le courrier sans demander

*Désactivé au départ.*  

- La suppression d'un courrier sans pièce jointe se fait aussitôt, sans la fenêtre « Supprimer ce courrier ? ». Un courrier qui contient encore des objets ou de l'or garde l'avertissement du jeu.
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Fenêtres Quitter le groupe et Grand groupe

*Désactivé au départ.*  

- **Quitter le groupe :** Quitter le groupe, depuis la fenêtre de groupe ou un menu, quitte aussitôt sans la fenêtre « Quitter le groupe ? ».
- Quitter à l'intérieur d'un donjon, d'une épreuve ou d'un champ de bataille vous en fait sortir, donc là il demande encore tant que « Demander quand même dans les donjons, épreuves et champs de bataille » est activé (il l'est au départ).
- Une touche Quitter le groupe sous Commandes > Fury's Addons > Fury's Quality of Life, non attribuée tant que vous ne la définissez pas.
- **Grand groupe :** inviter un cinquième joueur envoie l'invitation aussitôt, sans la fenêtre de conversion en grand groupe.
- Son propre interrupteur masque les lignes de discussion « Votre groupe est maintenant un grand groupe. » et « ...un petit groupe. »
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Voyager vers le chef de groupe

*Désactivé au départ.*  

- Quand vous rejoignez un groupe dont le chef est ailleurs, la demande « Voyager vers le chef de groupe ? » est masquée. Les groupes de la recherche de groupe utilisent le saut du jeu et ne sont pas touchés. Vous pouvez toujours voyager depuis la fenêtre de groupe.
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Lignes de connexion des amis

*Désactivé au départ.*  

- Masque les lignes de discussion qui disent qu'un ami s'est connecté ou déconnecté. Votre liste d'amis montre toujours qui est en ligne.
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Voyage par oratoire sans demander

*Désactivé au départ.*  

- À un oratoire, choisir un lieu sur la carte vous y emmène aussitôt, sans la fenêtre « Voyager vers ... ? ».
- Voyager depuis la carte loin d'un oratoire coûte de l'or, donc il demande encore, sauf si vous activez « Aussi depuis la carte partout ». Avec un temps de recharge de voyage, ou pas assez d'or, la fenêtre du jeu s'affiche comme toujours.
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Taper CONFIRMER pour moi

*Désactivé au départ.*  

- Quand vous améliorez, changez le trait ou enchantez un objet verrouillé, le jeu vous fait taper CONFIRMER. Ceci le tape pour vous. Vous appuyez toujours vous-même sur Accepter. Interface clavier uniquement.
- **Taper DETRUIRE à ma place:** Écrit le mot quand le jeu le demande avant de détruire un objet de valeur. Vous appuyez toujours sur le bouton. Un objet détruit est perdu pour de bon.
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Butin auto en furtivité

*Désactivé au départ.*  

- Tant que vous êtes caché (accroupi avec l'œil fermé, ou invisible), le paramètre du jeu « Butin volé auto » est activé, donc les objets volés sont ramassés comme le jeu ramasse le butin automatiquement. Dès que vous êtes vu ou que vous vous relevez, il est désactivé de nouveau. Il est aussi désactivé à la déconnexion et quand vous désactivez cette option, pour qu'il ne puisse jamais rester activé. Le « Butin auto » du jeu doit être activé pour que cela fonctionne. Prendre des objets volés peut vous valoir une prime si quelqu'un vous voit.
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Heures et copie de la discussion

*Désactivé au départ.*  

- Met l'heure devant chaque ligne de votre discussion et garde les lignes 14 jours, pour chaque compte séparément. Les dernières 24 heures reviennent dans votre discussion après une connexion ou un rechargement. Clic droit sur l'heure ou les mots d'une ligne pour copier le message, la ligne entière ou tout l'onglet que vous regardez.
- Votre discussion reçoit l'heure, un historique et un menu de copie au clic droit. Si vous l'activez en cours de jeu, l'historique revient à partir de la prochaine connexion ou du prochain rechargement.
- **Reprendre de votre addon de chat:** Apparaît seulement quand un addon de discussion dont cet addon peut lire les paramètres est activé. Copie ses paramètres et sa discussion enregistrée. Appuyez avant de le désactiver. Rien n'y change.
- **Copier la discussion :** Ouvre toute votre discussion enregistrée sous forme de texte. Choisissez le compte, les canaux, les langues de zone et les guildes, cherchez, puis sélectionnez et appuyez sur Ctrl+C. Clic droit sur l'heure ou les mots d'une ligne > la copie de l'onglet l'ouvre avec les canaux de cet onglet.
- **La discussion ne se cache jamais seule :** Le jeu replie la discussion dans le menu Échap, dans les réglages et sur d'autres grands écrans. Activé : elle y reste ouverte, vos fenêtres de discussion aussi. Elle peut cacher une partie d'un grand écran.
- **Même discussion sur tous les personnages :** Le jeu garde la place, la taille, les onglets, les canaux et les couleurs de la discussion pour chaque personnage. Activé : ils sont les mêmes sur tous les personnages de ce compte. Le personnage que vous jouez en ce moment les fixe. Ce que vous changez ensuite sur un personnage, les autres le reçoivent à leur prochaine connexion.
- **Voyager depuis le menu d'un nom :** Clic droit sur un nom dans la discussion : le voyage vers le joueur est proposé s'il est en ligne et fait partie de votre groupe, de vos amis ou d'une de vos guildes.
- **Signaler les nouvelles lignes en bas :** Quand vous êtes remonté dans la discussion, un petit panneau en bas de la discussion principale signale de nouvelles lignes. Cliquez dessus pour y descendre.
- **Adresses web cliquables :** Une adresse web dans la discussion s'affiche en bleu clair. Cliquez dessus et le jeu demande avant d'ouvrir votre navigateur. Le clic droit copie toujours la ligne.
- **Masquer les messages de zone répétés :** Le même message du même joueur ne s'affiche qu'une fois toutes les 3 minutes dans la discussion de zone. Les répétitions ne sont pas enregistrées non plus.
- **Chaque onglet retient son canal :** Cliquez sur un onglet et vous parlez dans le dernier canal que vous y avez utilisé, pour chaque compte séparément. Choisissez le canal une fois dans chaque onglet.
- **Mots qui s'illuminent :** Votre nom, par exemple. Séparez les mots par une virgule. Ils s'illuminent dans ce qu'écrivent les autres joueurs, en majuscules ou en minuscules, et seulement en mots entiers.
- **Un signe devant vos mots :** Un cercle jaune avec un point d'exclamation précède chacun de vos mots qui s'allume, pour le repérer vite.
- **Couleur de vos mots :** Ouvre le sélecteur de couleurs du jeu. Les nouvelles lignes prennent la nouvelle couleur.
- **Son pour vos mots :** Retentit quand un de vos mots s'illumine.
- **Son pour un message privé :** Retentit quand quelqu'un vous envoie un message privé.
- **Noms des joueurs :** Le nom des joueurs dans dire, crier, zone, groupe et messages privés. La discussion de guilde montre les noms de compte, sauf pour les guildes qui avaient un autre choix dans les paramètres que vous avez repris. Nouvelles lignes seulement.
- **Crochets autour des noms :** [@Nom] ou @Nom. Nouvelles lignes seulement.
- **Numéros de guilde :** Met le numéro de la guilde devant son nom, par exemple [1-Ma guilde]. Nouvelles lignes seulement.
- **Lignes courtes :** Retire les mots autour du nom dans dire, crier, zone, groupe et messages privés, par exemple « dit » et [Zone]. Nouvelles lignes seulement.
- **En venant d'un autre addon de discussion :** Quand vous reprenez vos paramètres, les couleurs des canaux du jeu prennent celles de cet addon, une fois pour chaque personnage ; ensuite, changez-les dans les paramètres du jeu ou ici.
- **Opacité du fond noir :** Assombrit le fond de la discussion principale, en pourcentage. 0 = comme sans ce réglage, 100 = noir opaque. Au-dessus de 0, il garde toujours cette opacité, même quand vous n'utilisez pas la discussion. 0 au départ.
- **Estomper les anciennes lignes :** Les lignes disparaissent après un moment, comme dans le chat du jeu, et reviennent quand la souris est sur le chat. Désactivé : toutes les lignes restent. Les fenêtres de chat qui s'estompent au repos suivent aussi ce réglage.
- **Secondes d'affichage d'une ligne :** Durée d'affichage d'une ligne avant qu'elle commence à s'estomper. Celle du jeu est de 25.
- **Secondes pour estomper une ligne :** Temps nécessaire pour que la ligne disparaisse. 0 : tout de suite. Celui du jeu est de 2.
- **Le fond s'estompe :** Le fond de la discussion revient à son opacité au repos quand la souris l'a quitté, comme dans le jeu. Désactivé : il reste sombre. Si l'obscurité du fond est au-dessus de 0, seuls les onglets et les boutons s'estompent.
- **Secondes où le fond reste sombre :** Durée pendant laquelle le fond du chat reste sombre après le départ de la souris. Celle du jeu est de 3.
- **Les réglages de discussion du jeu :** Ce sont les réglages du jeu lui-même, les mêmes que dans Paramètres > Social. Un changement ici se voit aussi là-bas.
- **Canal à colorer :** Choisissez un canal, puis appuyez sur le bouton pour changer sa couleur. La liste montre chaque canal dans sa couleur. Les lignes déjà affichées gardent l'ancienne jusqu'à la prochaine connexion ou au prochain rechargement.
- Tant que cette fonction est activée, vous pouvez agrandir le chat jusqu'à la taille de votre écran.

## Journal de discussion

*Désactivé au départ.*  

- Le jeu peut écrire toute votre discussion dans un fichier, live\Logs\ChatLog.log. Il y manque le compte et la guilde de chaque ligne, le nom des objets en lien et tous les messages système. Ceci les garde 14 jours, avec les événements que vous cochez ci-dessous.
- **Activer le journal de discussion du jeu:** Active le journal de discussion du jeu à la connexion, s'il est désactivé. Tapez /chatlog pour l'activer ou le désactiver à la main.
- **Laisser ce compte de côté:** N'enregistre rien pendant que vous jouez ce compte, seulement que de la discussion a été laissée de côté, sans le nom du compte. Le fichier du jeu reçoit quand même sa discussion tant que le journal du jeu est activé.
- **Succès, objets de collection, pistes et motifs:** Chaque succès, objet de collection, piste d'antiquité et page de motif que vous obtenez.
- **Morts:** Chaque fois que vous mourez, et ce qui vous a tué.
- **Donjons et épreuves:** Quand vous entrez dans un donjon, une épreuve ou une arène et en sortez, en normal ou vétéran, avec le score et le temps d'une épreuve.
- **Membres du groupe:** Qui rejoint et quitte vos groupes, et qui était là avant vous.
- **Événements de guilde:** Qui rejoint et quitte vos guildes, et les changements de rang, pendant que vous êtes en ligne.
- **Niveaux, points de champion et recherches:** Chaque nouveau niveau et point de champion, et chaque trait dont la recherche se termine.
- **Butin et or:** Ce que vous récupérez, et l'or et les autres monnaies que vous gagnez ou dépensez. Les dépôts et retraits à la banque sont laissés de côté.
- **Courrier:** Expéditeur, objet, or et pièces jointes de chaque courrier que vous ouvrez, et à qui vous en envoyez. Les ventes en boutique de guilde arrivent par courrier, elles sont donc ici aussi. Le texte d'un courrier n'est pas enregistré.
- **Lieux:** Chaque zone où vous allez.
- **Quêtes:** Chaque quête que vous commencez et terminez, les serments aussi.
- **Messages système:** Les lignes de votre discussion qui viennent du jeu et de vos addons.
- Le jeu écrit tout cela sur le disque quand vous vous déconnectez, quittez le jeu ou rechargez l'interface. Les 25 000 lignes les plus récentes sont gardées, tous comptes confondus.

## Fenêtres de discussion

*Désactivé au départ.*  

- Des fenêtres supplémentaires, chacune affichant un de vos onglets de discussion, que vous pouvez déplacer et redimensionner. Gardez par exemple Guilde et Messages privés à l'écran à côté de votre discussion principale.
- **Détacher un onglet :** Faites glisser un onglet hors de votre discussion principale et il devient une fenêtre : il quitte la discussion principale et garde ses canaux. Le premier onglet reste : faites-le glisser pour déplacer toute la discussion. Pour le remettre, faites glisser l'onglet de la fenêtre sur la discussion principale jusqu'à ce qu'elle s'illumine, ou clic droit dessus > Remettre dans la discussion principale. Une fenêtre choisie ci-dessous est au contraire une copie : son onglet reste aussi dans la discussion principale.
- Choisissez l'onglet de chaque fenêtre. La fenêtre affiche les canaux que vous avez choisis pour cet onglet dans les options de discussion du jeu.
- **Créez d'abord les onglets :** une fenêtre ne peut copier qu'un onglet de discussion que vous avez déjà. Clic droit sur un onglet de votre discussion > Créer un nouvel onglet, nommez-le, puis clic droit dessus > Options et cochez les canaux qu'il affiche.
- Chaque fenêtre est une copie : l'onglet reste aussi dans votre discussion principale et rien ne change dans la discussion principale, donc les addons de discussion continuent de fonctionner, et leur apparence (couleurs, horodatage) suit.
- Les liens d'objets, de succès et de noms fonctionnent. Vous tapez dans la discussion principale comme d'habitude.
- Les fenêtres semblent détachées de votre discussion principale : même onglet, même couleur de fond, même opacité et même taille de police. Clic droit sur l'onglet d'une fenêtre pour le menu d'onglet du jeu (Options choisit ses canaux).
- Faites glisser l'onglet pour déplacer une fenêtre et un bord pour la redimensionner, ou verrouillez-les. Chaque fenêtre a la barre de défilement de la discussion principale avec une flèche pour aller en bas. Comme la discussion principale, elles restent affichées derrière les autres fenêtres (inventaire, carte, paramètres). Comme la discussion du jeu, le fond et les lignes s'estompent en cas d'inactivité (un interrupteur).
- **Comme la discussion principale :** le fond ressemble à celui de votre fenêtre de discussion principale, même si une extension modifie celle-ci, et la suit (désactivé au départ).
- **Opacité du fond noir :** un curseur allant du fond transparent du jeu (0, au départ) au noir opaque (100). Le fond reste sombre quand la fenêtre s'estompe.
- **Historique :** les lignes des 3 dernières heures (vous choisissez, de 0 à 48) reviennent après un rechargement ou une connexion, 1 000 lignes au plus par onglet, gardées à part pour chaque compte.
- Si vous avez un addon qui fait cela, désactivez-le pour éviter les conflits.

## Fermer les livres

*Désactivé au départ.*  

- Les livres, notes et lettres que vous ouvrez dans le monde se ferment aussitôt. Vous les apprenez quand même : les livres de savoir et les livres de lignes de compétences comptent dès qu'ils s'ouvrent.
- Rouvrez le même livre dans les 10 secondes et il reste ouvert. Les livres lus depuis la Bibliothèque du savoir ou votre sac ne sont pas touchés.
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Fermer les livres: Fermer les livres de style

*Désactivé au départ.*  

- Quand vous apprenez un style d'artisanat depuis votre sac, la page de son livre se ferme aussitôt et vous revenez dans votre sac. Vous apprenez quand même le style.
- Tous les autres livres que vous lisez depuis votre sac s'ouvrent toujours, pour que vous puissiez lire les livres de savoir quand vous le voulez.
- Si vous avez un addon qui fait cela, désactivez-le pour éviter les conflits.

## Conteneurs

*Désactivé au départ.*  

- Une entrée dans la barre des touches en bas de l'écran d'inventaire : Tout ouvrir ouvre chaque conteneur de votre sac, l'un après l'autre, et prend ce qu'il contient. Le nombre affiché dessus indique combien il y en a dans votre sac.
- Appuyez de nouveau pour arrêter. Il s'arrête tout seul en combat, ou quand votre sac a 5 emplacements libres ou moins (vous choisissez le nombre). Les objets verrouillés sont ignorés. Un objet qui ne s'ouvre pas est ignoré après quelques secondes, et la dernière ligne de discussion le nomme. Les boîtes runiques de collections que vous possédez déjà ne sont pas touchées ni comptées. Une ligne de discussion à la fin indique ce qui a été fait.
- Aussi `/fqol openall` et une touche que vous pouvez attribuer. Tout fileter et Filetage auto se trouvent dans Pêche.
- **Ouvrir les conteneurs bonus dès leur arrivée** (son propre interrupteur) : Crow-Touched Clockwork Coffers, Mirri's Hidden Treasure Bags, Pelinal's Boon Boxes, Toxin Satchels, Wet Gunny Sacks, Zenithar's Bounty et Zenithar's Delightful Parcels s'ouvrent environ une seconde après leur arrivée dans votre sac, hors combat, chacun avec sa propre case. Nécessite le jeu en anglais.
- Si d'autres addons ont cette option activée, désactivez-la chez eux pour qu'un seul s'en charge.

## Commande d'artisanat

Une fenêtre qui lit une commande d'artisanat publiée par le bot Fury's Crafting sur Discord et place ses pièces dans la file de Dolgubon's Lazy Set Crafter. Copiez toute la commande dans Discord et collez-la dans la fenêtre avec Ctrl+V. Chaque pièce s'affiche comme un lien d'objet avec son trait, son glyphe et son style (ou ce qui ne va pas). Ajouter les place toutes dans la file de Lazy Set Crafter ; fabriquez-les aux ateliers comme d'habitude. Les pièces au style « au choix de l'artisan » utilisent le choix de style libre de Lazy Set Crafter. Nécessite Dolgubon's Lazy Set Crafter. Commandes acceptées garde chaque commande : clic droit pour envoyer ses pièces finies (jointes pour vous, 6 par courrier ; vous appuyez sur Envoyer), la marquer comme terminée ou la retirer.  
Ouvrez-la avec `/fcraftorder`, le bouton de son encadré de réglages ou une touche.

## Détruire les commandes d'événement

*Désactivé au départ.*  

- Activez **paramètres de Quality of Life > Détruire les commandes d'événement**. Une entrée apparaît dans la barre des touches en bas de l'écran d'inventaire, à côté de Tout ouvrir et Tout fileter, avec le nombre de commandes d'événement dans votre sac. Vous pouvez aussi lui attribuer une touche.
- Un seul appui détruit chaque commande d'événement de votre sac : les commandes de charité de Deep Winter, de l'événement impérial, de New Life et du Witches Festival. Une fenêtre les liste d'abord et demande.
- Les objets verrouillés ne sont pas touchés, votre banque non plus. Une ligne de discussion à la fin indique combien sont partis.
- Aussi **Détruire les commandes d'événement maintenant** dans les paramètres et `/fqol destroywrits`.

## Vérification de l'équipement

*Désactivé au départ.*  

- Quand vous arrivez dans un donjon de groupe, une épreuve ou une arène, une petite fenêtre liste tout ce qui semble anormal dans votre équipement : un emplacement vide, un ensemble à qui il manque des pièces pour son bonus (2 à 4 sur 5, ou 1 sur 2 sauf si vous cochez Une seule pièce de monstre est acceptable ; avec un mythique porté, un ensemble à qui il manque une pièce est normal) ou qui en a trop (6 sur 5), aucune pierre de Mundus. Quand rien ne cloche, vous ne voyez rien.
- **Poids d'armure pour mon rôle** (son propre interrupteur) : en tank, il avertit quand moins de 4 de vos 7 pièces d'armure sont lourdes ; en dégâts ou soigneur, quand 4 ou plus sont lourdes, et sinon il veut la plupart des pièces moyennes quand la Vigueur est votre caractéristique la plus haute, légères quand c'est la Magie.
- Aussi quand la file d'attente se déclenche, dans la discussion avec un bref clignotement. Il attend la fin d'un combat. `/fqol gearcheck` vérifie où que vous soyez. La vérification du Mundus nécessite le jeu en anglais.

## Suivi de quête en épreuve

*Désactivé au départ.*  

- Masque le suivi de quête pendant que vous êtes dans une épreuve, et avec son propre interrupteur dans les donjons de groupe et les arènes aussi. Il revient dès que vous partez.

## Sélecteur d'accès rapide

*Désactivé au départ.*  

- De petites cases sur l'écran de jeu, une pour chaque emplacement de votre roue des raccourcis, avec l'icône et le nombre de l'objet. Cliquez sur une case pour en faire votre raccourci. Il ne fait que le choisir : vous l'utilisez toujours avec votre propre touche.
- Deux par ligne : de haut en bas (2 de large) ou côte à côte (2 de haut). Taille, emplacements vides masqués, seulement dans les donjons de groupe, les épreuves et les arènes. Déplaçable.

## Affinité du compagnon

*Désactivé au départ.*  

- Une ligne de discussion chaque fois que votre compagnon aime ou n'aime pas quelque chose que vous avez fait : « Mirri a apprécié : relation +45 (1 250, Amical). »

## Défis des Tomes

*Désactivé au départ.*  

- Quand un défi des Tomes de Tamriel (hebdomadaire ou saisonnier) est accompli, ses points de Tome sont réclamés aussitôt, donc l'invite « réclamez votre récompense » ne reste pas à l'écran. Ce qui reste à réclamer quand vous vous connectez est réclamé aussi. Une ligne de discussion indique ce qui a été réclamé, par exemple « 2 défis des Tomes réclamés : 300 points de Tome. »

## Passer le premier dialogue

*Chaque interrupteur est désactivé au départ.*  

- Parler à un banquier, un marchand, un maître d'écurie, etc. ouvre aussitôt ce qu'il propose, sans sa salutation. Un interrupteur par service : Armure, Banque, Démontage, Receleur, Blanchiment, Marchand, Écuries. Les assistants comptent aussi.
- Maintenez Shift en commençant à parler pour voir le dialogue complet. Quelqu'un qui a une quête pour vous affiche toujours le dialogue.
- Quand une personne propose plus d'un service que vous avez activé, Banque passe en premier, puis Marchand, Receleur, Blanchiment, Armure, Démontage et Écuries.
- Si vous avez un addon qui fait cela, désactivez-le pour éviter les conflits.

## Retouches d'interface

*Désactivé au départ.*  

- **Listes plus hautes :** les fenêtres du jeu avec une liste utilisent toute la hauteur de l'écran : inventaire, banque, marchands, artisanat, compétences, journal, personnage, collections, guilde, courrier et d'autres. Elles commencent sous le menu du haut, ou près du haut de l'écran là où il n'y a pas de menu du haut, et finissent à la barre des touches. Le décor de fenêtre du jeu est étiré pour s'adapter.
- **Lignes plus fines :** les lignes de ces listes sont moins hautes, avec une icône et un nom plus petits. Un curseur règle la hauteur (52 dans le jeu).
- **Haut de l'inventaire plus court :** la ligne du titre et des onglets passe juste au-dessus de la fenêtre, la liste commence plus haut.
- **Les icônes gardent leur taille :** l'icône d'un objet ne grossit plus quand la souris est sur sa ligne.
- **Menus rapides :** les menus s'ouvrent et se ferment presque aussitôt, sans le fondu du jeu. Un curseur règle la durée.
- **Listes entièrement ouvertes :** tous les titres des listes du journal de quêtes et de la fenêtre des compétences sont ouverts en même temps, y compris pour votre compagnon.
- **Barre des touches plus petite :** La barre des touches en bas de l'écran est à peu près deux fois moins haute et son texte est plus petit. Listes plus hautes utilise la place ainsi libérée.
- **Boussole rouge en combat :** Le cadre de la boussole est rouge tant que vous êtes en combat.
- **Fonds sombres :** Les infobulles, les fenêtres de dialogue, l'indicateur d'images par seconde et de latence et les fenêtres de liste ont un fond sombre.
- **Chiffres courts sous le sac ** Place du sac et de la banque en icône avec des nombres, bonus de marchandage du receleur en pourcentage.
- **La fenêtre de butin s'adapte au butin ** La fenêtre de butin a la hauteur de son butin, et chaque ligne affiche sa valeur de vente. Elle s'ouvre tout de suite, et le déplacement des fenêtres a un cadre pour elle, pour la mettre où vous voulez.
- **Pas de rotation de caméra dans les menus ** La caméra reste où elle est quand vous ouvrez le sac, les compétences ou le journal.
- **Les menus n'interrompent pas ce que vous faites ** Ouvrir un menu n'arrête plus la pêche, la récolte ni une arme de siège.
- **Liste des extensions plus haute ** La liste des extensions du menu Échap utilise toute la hauteur de l'écran et affiche plus d'extensions.
- Chacun a son propre réglage ; le désactiver remet les tailles et les durées du jeu. Si un autre addon modifie les mêmes fenêtres, désactivez-le là-bas ou ici pour éviter les conflits.

## Invitation auto

Activez d'abord son interrupteur (fenêtre principale > Invitation auto). Avant cela, `/fautoinvite` dit seulement que la fonction est désactivée.  

Invitation par code, dans une petite fenêtre. Quiconque tape votre code dans une discussion que vous écoutez (vos guildes, et la discussion publique si vous la cochez), ou vous le chuchote, reçoit une invitation de groupe tant que vous menez le groupe ou êtes seul. Remplir jusqu'à indique jusqu'où cela va : Groupe dynamique garde le groupe complet, ou IA, Groupe ou Épreuve remplissent jusqu'à 2, 4 ou 12 puis la désactivent. Renvoyer les membres hors ligne libère la place de quiconque est hors ligne depuis trop longtemps. Elle est désactivée à chaque connexion et se désactive quand vous quittez le groupe. Si vous utilisez aussi Fury's Guild Toolset, son onglet Invitation auto est la même chose : un seul réglage pour les deux. `/fautoinvite` ou une touche l'ouvre.  

## Pistes

Activez d'abord son interrupteur (fenêtre principale > Pistes). Avant cela, `/fqol leads` dit seulement que la fonction est désactivée.  

*Désactivé au départ.*  

- Une fenêtre avec chaque piste d'antiquité : zone, entrées du codex encore manquantes, nombre d'excavations, type, et quand les pistes que vous détenez expirent.
- Affichez ce que vous pouvez encore trouver, les pistes que vous détenez, jamais excavées, le savoir manquant ou tout ; une zone, la zone où vous êtes, ou toutes ; cochez les types que vous voulez voir (aucun coché les affiche tous), ou tout un groupe en haut : Cartes anciennes, Ameublement, Éclairage, Apparences, Styles, Montures, Mythiques, Familiers, Trésors.
- **Masquer les trésors** masque chaque piste Trésors (les meubles et les chapitres de style restent), **Masquer le savoir terminé** masque les pistes dont le codex est complet, et **Masquer les pistes uniques déjà excavées** masque ce qui ne peut plus tomber.
- **Où trouver la piste :** où chaque piste tombe, d'après les [pages Antiquities by Zone de l'UESP](https://en.uesp.net/wiki/Online:Antiquities_by_Zone) (CC BY-SA 2.5 ; la liste de LeadSources.lua est partagée sous la même licence). Texte en anglais.
- La fenêtre se souvient de vos choix. Cliquez sur un en-tête pour trier ; survolez une ligne pour ses détails. Une piste qui donne un objet, comme un mythique, affiche l'infobulle du jeu pour celui-ci. `/fqol leads` ou une touche l'ouvre.
- Tout vient du jeu, donc cela fonctionne dans toutes les langues.

## Historique du butin

*Désactivé au départ.*  

- **Fury's Loot History :** une petite fenêtre qui liste ce que vous obtenez, comme un onglet de discussion. Le plus récent en bas, la molette de la souris remonte, et les noms d'objets sont des liens (survolez pour l'infobulle).
- **Ce qu'elle affiche :** les objets que vous obtenez (sac, sac d'artisanat et objets de quête) et l'or et les autres monnaies, les deux activés au départ. **Ce que ramassent les membres du groupe** ajoute ce que ramassent les personnes de votre groupe, avec leur @nom (désactivé au départ).
- **Quand il s'affiche :** toujours (derrière les menus, comme la discussion), ou seulement dans le monde.
- **Masquer la liste de butin du jeu :** désactive la liste de butin du jeu à droite de l'écran. C'est un paramètre du jeu lui-même (Réglages > Gameplay > Objets > Historique de butin), donc il reste désactivé même sans cet addon. Décochez pour la rétablir.
- **Apparence :** lignes à garder (200 au départ), taille du texte, l'heure sur chaque ligne, opacité du fond, verrouiller la fenêtre, et Réinitialiser la position de la fenêtre.
- **Comme la discussion principale :** le fond ressemble à celui de votre fenêtre de discussion principale, même si une extension modifie celle-ci, et la suit (désactivé au départ).
- Si vous avez un addon qui fait cela, désactivez-le pour éviter les conflits.

## Cartes de repérage

*Désactivé au départ.*  

- Une petite liste à l'écran de chaque zone pour laquelle vous détenez des rapports de repérage ou des cartes au trésor : types de repérage - rapports de repérage / cartes au trésor, dans votre propre format de ligne.
- Votre sac au départ. La banque et vos autres personnages ont leurs propres interrupteurs, et chaque zone indique alors où ils se trouvent (les autres personnages apparaissent après que vous les avez joués une fois avec cet interrupteur activé).
- La zone où vous êtes en premier, deux tris, des filtres pour les repérages et les cartes, affichée aussi avec la carte du monde, déplacer et verrouiller, `/fqol surveys` et une touche.
- À un lieu de repérage : un compteur de nœuds (sur 6), combien de rapports il reste pour ce lieu, et une alerte sur votre dernier (à l'écran et/ou un son, au premier ou au dernier nœud).
- Nécessite le jeu en anglais.

## Éditeur de maison

*Désactivé au départ.*  
Déplace le mobilier placé avec précision : un objet par des nombres ou de petits pas, un groupe d'objets ensemble, un groupe disposé selon un motif (sol, mur, pièce, rangée, escalier, cercle et plus), vos assistants et rangements installés devant vous, des sauvegardes de l'emplacement de tout, et des copies d'un groupe ou d'une maison entière à placer dans une autre maison. Fonctionne dans vos propres maisons et là où vous êtes décorateur.  

- Objet: Choisit l'objet que vous regardez dans l'éditeur de logement, ou celui que vous tenez. Où se trouve l'objet, en cm. Y est la hauteur. Tapez un nombre et appuyez sur Appliquer.
- Groupe: Ajoute chaque copie placée de l'objet que vous regardez, comme tous les mêmes panneaux de mur. Ajoute chaque objet placé dont le nom contient les mots de la case, comme mundus.
- Motif: Sol, Mur, Pièce, Rangée, Escalier, Cercle, Spirale, Pile, Éparpiller, Arc, Pont, Cube, Pyramide, Cône, Dôme, Sphère. Quel objet va où : dans l'ordre où vous les avez choisis, de A à Z par nom (bien pour les pierres de mundus), ou au hasard.
- Assistants: Un seul clic installe vos assistants (banquier, marchand, receleur, armurerie et les autres), coffres et malles de rangement et la chambre forte du mobilier en fer à cheval autour de vous, tournés vers vous. Ils y restent. Placez-vous d'abord où vous les voulez et regardez vers le milieu.
- Sauvegardes: Une sauvegarde retient où se trouve chaque objet de cette maison. Une est faite toute seule avant chaque déplacement de groupe, motif, installation ou restauration (au plus une toutes les 5 minutes ; les 3 dernières sont gardées). Sauvegardez les vôtres avec un nom pour les garder pour de bon.
- Autre maison: Enregistrez le groupe, ou tout ce qui est dans cette maison, comme copie avec un nom. Allez ensuite dans une autre maison, choisissez la copie ici et appuyez sur Placer. Une copie retient où se trouvent les choses, pas les choses elles-mêmes : elles viennent de vos sacs, de la banque, des coffres, de la chambre forte du mobilier ou de vos collections.
- Ouvre la fenêtre de l'éditeur de maison à côté de l'éditeur de logement du jeu, et la ferme quand vous le quittez. Ouvre la fenêtre de l'éditeur de maison. Aussi /fhouseeditor, et une touche dans Commandes.
- Nouveau dans 2026.12.23.01 : l'onglet Comment faire, des touches dans l'éditeur de logement (Choisir, Coller, Annuler, ajustements), des anneaux et des numéros sur les objets choisis, un aperçu des motifs, des motifs directement depuis vos sacs, Aligner / Espacer régulièrement / Retourner / Amener à moi, une petite fenêtre, et des sauvegardes qui replacent les objets ramassés.

## Lumières de la maison

*Deux boutons et deux touches. Rien ne tourne tant que vous n'en appuyez pas un.*  
Un appui allume chaque lumière et tout autre mobilier allumé/éteint de la maison où vous êtes : lampes, bougies, braseros, lanternes et autres. L'autre les éteint tous. Fonctionne dans vos maisons et là où vous êtes décorateur.  

- Les lumières à plusieurs étapes (comme la Null Arca) passent à leur première étape allumée, puis de nouveau à éteint. Un tapis de duel passe à inactif à l'extinction et, à l'allumage, à la portée choisie dans les paramètres (toutes, courte, moyenne ou longue ; toutes tant que vous ne changez rien). Un tapis réglé sur une autre portée compte comme éteint pour l'interrupteur.
- Les boîtes à musique changent aussi. Le mobilier à d'autres états, comme les bannières colorées, la météo ou l'heure du jour, passe à son premier état.
- Ils changent un par un, une grande maison prend donc quelques secondes. Une ligne de discussion dit combien ont changé, et pourquoi certains non. Pour 10 ou moins, elle donne leurs noms.
- **Interrupteur sur le panneau latéral :** avec le panneau latéral activé, un bouton interrupteur s'affiche dans les maisons où vous pouvez changer les lumières. Levier en haut et clair : tout est allumé ; en bas et terne : certaines sont éteintes. Cliquez pour tout allumer, ou tout éteindre si tout est déjà allumé. Survolez-le pour voir combien sont allumées.
- `/fqol lights` et `/fqol lightsoff` font de même. `/fqol lightsdebug` liste chaque mobilier ici qui a des états, avec leurs noms.

## Paramètres cachés du jeu

Quelques paramètres du jeu lui-même que ses menus n'affichent pas : la limite d'images par seconde (prend pleinement effet après une déconnexion vers la sélection de personnage), passer les logos au démarrage, les textures de détail et la langue du jeu (demande d'abord, puis recharge l'interface). Ils sont enregistrés par le jeu pour chaque personnage et restent comme vous les avez réglés même sans cet addon. Rien ne change tant que vous ne le changez pas.  

## Vérificateur d'addons (déplacé)

Le vérificateur d'addons ne fait plus partie de Quality of Life. C'est maintenant un addon à part, **Fury's Addon Test Bench** : dans Minion, cherchez Fury's Addon Test Bench, ou prenez-le sur [ESOUI](https://www.esoui.com/downloads/info5329-FurysAddonTestBench.html). À la première connexion avec lui, il reprend vos réglages et vos enregistrements. `/fchecker` l'ouvre toujours, `/fbench` aussi.

Le dossier `FurysQualityOfLifeChecker` reste dans ce téléchargement, mais rien n'y tourne. Il garde seulement ce que le vérificateur a enregistré, pour que le nouvel addon puisse le reprendre. Ensuite, vous pouvez le désactiver dans la liste des extensions du jeu.

## Paramètres, commandes et touches

**Fenêtre principale :** `/fqol` ou sa touche. Les fonctions sont listées à gauche en six groupes (Combat, Équipement et sacs, Groupes et donjons, Fenêtres et confirmations, Entretien, Monde et jeu), chacune marquée Activé ou Désactivé ; choisissez-en une et ce qu'elle fait vient en premier, avec ses paramètres juste en dessous. Un champ de recherche trouve une fonction par n'importe quel mot de son texte, de ses paramètres ou de ses infobulles. **Aller à**, sous le champ de recherche, déplace la liste vers un groupe, et **Retour en haut** sur chaque en-tête de groupe la remonte. **Page de paramètres :** l'engrenage en haut à droite de la fenêtre, ou `/fqol settings`, ouvre les mêmes paramètres dans Réglages > Extensions > Fury's Quality of Life. Un changement dans l'un apparaît dans l'autre. En haut de cette page, les liens **Aller à** vous mènent directement à un groupe, et chaque en-tête de groupe a un lien **Retour en haut**.  
**Touche :** appuyez sur Échap, cliquez sur **Commandes**, puis sur **Fury's Addons**. Sous **Fury's Quality of Life**, il y a des touches pour la fenêtre principale, Tout sélectionner, Verrouiller ce que je porte, Déverrouiller ce que je porte, Journal de combat activé/désactivé, Lier les pièces d'ensemble, Ouvrir tous les conteneurs, Fileter tous les poissons et Quitter le groupe. Elles démarrent sans touche.  

- `/fqol` ouvrir ou fermer la fenêtre principale
- `/fqol start` le guide Commencer ici (aussi le bouton Commencer ici dans la barre de titre de la fenêtre principale)
- `/fqol settings` les paramètres dans Réglages > Extensions du jeu
- `/fqol move` Déplacer mes fenêtres : placer chaque fenêtre que vous avez activée
- `/fqol select` Tout sélectionner sur l'écran de déconstruction ouvert
- `/fqol lock` et `/fqol unlock` verrouiller ou déverrouiller tout ce que vous portez
- `/fqol gearcheck` vérifier votre équipement maintenant, où que vous soyez
- `/flinkgear` met dans la zone de discussion le lien d'une pièce portée de chaque ensemble (les deux barres d'armes, l'ensemble de monstre et l'objet mythique aussi), dans le canal actuel ; Entrée pour envoyer. Environ quatre liens tiennent dans un message ; avec plus d'ensembles, le reste apparaît dans la zone de discussion après chaque Entrée : continuez d'appuyer sur Entrée jusqu'à ce que tout soit envoyé. Aussi **Lier mon équipement** dans le panneau latéral, et une touche dans Commandes
- `/fqol log` activer ou désactiver le journal de combat
- `/fqol bind` lier vos pièces d'ensemble non collectées (demande d'abord)
- `/fqol openall` et `/fqol fillet` ouvrir chaque conteneur ou fileter chaque poisson de votre sac
- `/fqol destroywrits` détruire chaque commande d'événement de votre sac (sans fenêtre de confirmation)
- `/fqol lights` et `/fqol lightsoff` allumer ou éteindre toutes les lumières de la maison
- `/fqol lastrun` ouvrir ou fermer la Carte de score de partie sur votre dernière partie
- `/fgroupfinder` afficher ou masquer la fenêtre de Recherche de groupe
- `/fqol styles` lister l'apparence enregistrée avec chaque archétype d'armurerie
- `/fqol surveys` afficher ou masquer la liste Cartes de repérage
- `/fqol leads` ouvrir ou fermer la fenêtre Pistes
- `/fautoinvite` ouvrir ou fermer la fenêtre Invitation auto (`/fautoinvite on`, `/fautoinvite off`)
- `/fcraftorder` ouvrir ou fermer la fenêtre Commande d'artisanat
- `/fqol pledges` les engagements des Indomptables d'aujourd'hui et de demain
- `/fqol stickerdebug` lister ce que File Stickerbook trouve pour chaque donjon
- `/fqol armorycheck` dire pourquoi chaque archétype d'armurerie correspond ou non à ce que vous portez
- `/fqol help` lister les commandes
- `/furyqol` fait la même chose, au cas où un autre addon utilise /fqol

## Questions

**Peut-il déconstruire quelque chose tout seul ?**  
Tout sélectionner ne le peut pas. Il ne fait que remplir l'emplacement : vous appuyez sur Démonter, et le jeu vous demande de confirmer quand il y a plus d'un objet dans l'emplacement. Déconstruction auto le peut, mais seulement si vous l'activez (elle est désactivée au départ), et une fenêtre liste d'abord chaque objet, sauf si vous désactivez cela aussi.  

**Pourquoi un objet a-t-il été laissé de côté ?**  
La ligne de discussion après chaque clic dit pourquoi. L'infobulle du bouton liste ce qui est laissé de côté avec vos paramètres actuels.  

**L'alerte de touche ferre-t-elle le poisson pour moi ?**  
Non. Elle vous signale qu'un poisson a mordu ; vous appuyez sur votre touche d'interaction.  

**Ai-je besoin de FCO ItemSaver ?**  
Non. Si vous l'utilisez, ce qu'il protège de la déconstruction n'est pas touché. Sans lui, le verrou d'objet du jeu fait le travail.  

**Envoie-t-il des messages dans la discussion pour moi ?**  
Non. Les addons ne le peuvent pas. Les annonces de coffre, de sac lourd et de qui a engagé ne font que remplir la zone de discussion de groupe ; vous appuyez sur Entrée.  

**J'utilise DungeonOrder, Armory Style Manager, AutoBind ou l'un des autres. Ai-je besoin des deux ?**  
Non. Activez l'interrupteur correspondant ici et désactivez l'autre addon, pour que les deux ne se gênent pas.  

**Et ensuite ?**  
D'autres petits conforts, chacun avec son propre interrupteur désactivé au départ. Les idées sont les bienvenues dans les commentaires.  

## Plus de Fury

- [**Fury's Account Sync**](https://www.esoui.com/downloads/info5106.html) : alignez vos autres comptes sur ce PC sur votre compte principal : réglages, raccourcis, réglages des addons et archétypes.
- [**Fury's Armory Toolset**](https://www.esoui.com/downloads/info5236-FurysArmory.html) : plus d'archétypes que l'armurerie n'a d'emplacements : des variantes illimitées de compétences, barres, caractéristiques, équipement et points de champion, chargées avec une liste de contrôle étape par étape.
- [**Fury's Character Toolset**](https://www.esoui.com/downloads/info5078.html) : tous vos personnages sur un seul tableau : lignes de compétences, artisanat, recherche, commandes quotidiennes, bourse et équipement.
- [**Fury's Command Center**](https://www.esoui.com/downloads/info5131.html) : une petite barre de compteurs en direct de tous vos addons Fury (candidatures, alertes de banque, commandes, place dans le sac et plus), et une fenêtre avec une carte pour chacun.
- [**Fury's Guild Toolset**](https://www.esoui.com/downloads/info5063.html) : la boîte à outils de l'officier : alertes de banque, rapports de membres et d'inactivité, totaux hebdomadaires du marchand, tombolas, inscriptions aux événements et recrutement.
- [**Fury's Inventory Toolset**](https://www.esoui.com/downloads/info5099.html) : chaque objet que vous possédez dans une seule liste, sur tous vos personnages, la banque et vos maisons, avec export vers Excel.
- [**Fury's Tank Toolset**](https://www.esoui.com/downloads/info5134-FurysTankTools.html) : pour les tanks : une alerte quand votre cible n'est pas provoquée, une liste de provocations avec minuteurs, un compteur, une page de votre atténuation face aux plafonds, et une analyse complète de chaque combat, à enregistrer.

Tous gratuits ici sur ESOUI et dans Minion.  

## Bogues, idées et code source

Les signalements de bogues et les idées sont les bienvenus dans les commentaires.  
Code source : [GitHub](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life)  

FURY'S ADDONS   [Account Sync](https://www.esoui.com/downloads/info5106.html)   |   [Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html)   |   [Character Toolset](https://www.esoui.com/downloads/info5078.html)   |   [Command Center](https://www.esoui.com/downloads/info5131.html)   |   [Guild Toolset](https://www.esoui.com/downloads/info5063.html)   |   [Inventory Toolset](https://www.esoui.com/downloads/info5099.html)   |   **Quality of Life**   |   [Tank Toolset](https://www.esoui.com/downloads/info5134-FurysTankTools.html)

## Contenu de ce dépôt

| Dossier | Contenu |
| --- | --- |
| `FurysQualityOfLife/` | L'addon, exactement tel qu'il est installé dans le dossier AddOns. |
| `downloads/` | Un zip prêt à l'emploi pour chaque version. |
| `FurysQualityOfLifeChecker/` | Ce qui reste du vérificateur d'addons, déplacé vers Fury's Addon Test Bench : aucun code, il garde seulement ce que le vérificateur a enregistré. |

## Licence

Licence : libre d'utilisation et de partage à des fins non commerciales sous la [PolyForm Noncommercial License 1.0.0](LICENSE). La vente, ou toute autre utilisation commerciale, nécessite une licence séparée de ma part : ouvrez une issue ici sur GitHub ou envoyez-moi un message privé sur ESOUI.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
