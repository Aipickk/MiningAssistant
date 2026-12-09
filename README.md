# Mining Assistant

**For World of Warcraft: Forever.** A small window that tells you where to mine to level Mining from 1 to 300, which veins give points at your skill, what each vein gives and where to find it, the veins of your zone, how to level by smelting, which pick and gear to use, and the color of a vein right in its tooltip.

## Features

- Detects your Mining skill and shows the current step of the route: where to mine for your faction and how many points are left.
- Lists the veins of the step zones that give points at your skill, with their color (orange, yellow, green), best first.
- Shows the smelting alternative for your skill (up to 185): which bar to smelt, how many, and how much ore you have in your bags and bank. It also tells you that no smelting gives points from 140 to 155.
- Shows your effective skill (your skill plus the bonus of your gear) when you have a bonus.
- **Your mining gear**: your Mining Pick (or where to buy one if you have none) and the next upgrade you can get at your level, with where to get it.
- Reminds you to train the next rank when you reach it, with the Mining trainers of your faction.
- **Veins tab**: all 19 kinds of veins, from Copper Vein to the obsidian chunks of Silithus, with the skill they need and when they turn yellow, green and gray, what they give (ore, stones, gems and the new Scarce materials, with their chance), what the ore becomes at a forge, and the zones with the most veins. Your color for each vein is next to its name.
- **Here tab**: the veins of the zone you are in (46 zones, dungeons included), with how many Wowhead found on its map and their color for you. A drop-down list lets you pick any other zone.
- **Gear tab**: every mining item your faction can get (Mining Pick, Miner's Cape, Twilight Mine Light, Goblin Mining Helmet, the two gloves enchantments, Smelting Pants, Rockslicer, Mining for Dummies, the Lodestone taught at skill 20 and the two camp blueprints), with its bonus, the level or skill it needs, where to get it (vendor and zone, monster with zone and level, quest with zone and level) and whether you have it. A button hides what you already have.
- **Vein tooltips**: hover a vein to see its color for you (orange, yellow, green, gray, or too high) and what it gives. You can turn this off in the settings.
- Opens next to the profession window when you open Mining (smelting), and closes when you switch to another profession or close it. Once you have moved the window, it always reopens where you left it. You can turn this off in the settings.
- Item and zone names come from the game, so they appear in your client's language. Vein names are in English or French. The interface is in English and French.
- **Your veins on the maps**: every vein you mine is saved where you mined it. Open the world map to see them as icons, with a border in their color for your skill; hover one to see how many times you mined it there and when. The veins around you also show on the minimap. Veins are recognised by their game object, so it works in every language, and nothing is saved in dungeons.
- **Rank cap warning**: when your skill reaches the top of its rank (75, 150 or 225), a message tells you which rank to train and where, because the next veins won't raise your skill.

## Commands

- `/mine` or `/minage`: show or hide the window
- `/mine veins` or `/minage filons`: open the veins tab
- `/mine here` or `/minage ici`: open the veins of the zone
- `/mine gear` or `/minage equipement`: open the gear tab
- `/mine tooltip` or `/minage infobulle`: turn the vein tooltips on or off
- `/mine reset`: move the window back to its default position
- `/mine minimap` or `/minage minicarte`: show or hide the minimap button
- `/mine map` or `/minage carte`: show or hide the veins you mined on the world map and the minimap
- `/mine clear` or `/minage effacer`: erase the veins saved on the maps
- `/mine help` or `/minage aide`: list the commands

## Minimap button and settings

- A button sits around the minimap: left click opens or closes the window, right click opens the settings, and you can drag it around the minimap.
- Mining Assistant has its own page in the game menu: Options > AddOns > Mining Assistant. It has a checkbox for the minimap button, one for opening the window automatically, one for the vein tooltips, one each for the veins on the world map and on the minimap, and one for the rank cap warning.

## Notes

- The bank is only counted after you have opened it once in the session.
- The route follows Wowhead's Mining guide for WoW Forever from 1 to 225 (updated 21 November 2026); from 225 to 300 the zones are the ones with the most veins on Wowhead's maps (30 November 2026).
- Vein colors follow the guide: orange from the skill a vein needs, yellow at +25, green at +65 and gray at +100. Each vein gives at most one point.
- What each vein gives comes from the "Mining" tab of Wowhead's WoW Forever object pages, and the number of veins per zone from their maps (30 November 2026).

## License

MIT. Made by Aipickk.

## Names in French

On a French client, the names of vendors, trainers, monsters, quests and containers are shown in French. They come from the French World of Warcraft Classic database of pfQuest (github.com/shagu/pfQuest, MIT license). Names that WoW Forever added since Classic stay in English for now.

## Fonts

The window uses Alegreya SC and Inter, under the SIL Open Font License (license files in Media/Fonts).

---

# Assistant Minage

**Pour World of Warcraft: Forever.** Une petite fenêtre qui te dit où miner pour monter le Minage de 1 à 300, quels filons donnent des points à ta compétence, ce que donne chaque filon et où le trouver, les filons de ta zone, comment monter par la fonte, quelle pioche et quel équipement utiliser, et la couleur d'un filon directement dans son infobulle.

## Fonctions

- Détecte ta compétence de Minage et affiche l'étape actuelle de la route : où miner selon ta faction et combien de points il reste.
- Liste les filons des zones de l'étape qui donnent des points à ta compétence, avec leur couleur (orange, jaune, vert), les meilleurs en premier.
- Affiche l'alternative par la fonte pour ta compétence (jusqu'à 185) : quelle barre fondre, combien, et combien de minerai tu as dans tes sacs et ta banque. Elle te dit aussi qu'aucune fonte ne donne de points de 140 à 155.
- Affiche ta compétence effective (ta compétence plus le bonus de ton équipement) quand tu as un bonus.
- **Ton équipement de minage** : ta Pioche de mineur (ou où en acheter une si tu n'en as pas) et la prochaine amélioration que tu peux obtenir à ton niveau, avec où la trouver.
- Te rappelle d'apprendre le rang suivant au bon moment, avec les maîtres de Minage de ta faction.
- **Onglet Filons** : les 19 sortes de filons, du Filon de cuivre aux morceaux d'obsidienne de Silithus, avec la compétence demandée et quand ils passent au jaune, au vert et au gris, ce qu'ils donnent (minerai, pierres, gemmes et les nouveaux matériaux rares, avec leur chance), ce que devient le minerai à une forge, et les zones où il y en a le plus. Ta couleur pour chaque filon est à côté de son nom.
- **Onglet Ici** : les filons de ta zone (46 zones, donjons compris), avec combien Wowhead en a trouvé sur sa carte et leur couleur pour toi. Une liste déroulante permet de choisir n'importe quelle autre zone.
- **Onglet Équipement** : tous les objets de minage que ta faction peut obtenir (Pioche de mineur, Cape de mineur, Lueur de mine du Crépuscule, Casque de mineur gobelin, les deux enchantements de gants, Pantalon de fusion, Fend-le-roc, Le Minage pour les nuls, la Magnétite apprise à 20 de compétence et les deux plans de camp), avec leur bonus, le niveau ou la compétence demandés, où les trouver (vendeur et zone, monstre avec zone et niveau, quête avec zone et niveau) et si tu les as. Un bouton masque ce que tu as déjà.
- **Infobulles des filons** : passe la souris sur un filon pour voir sa couleur pour toi (orange, jaune, vert, gris ou trop haut) et ce qu'il donne. Tu peux le désactiver dans les réglages.
- S'ouvre à côté de la fenêtre de métier quand tu ouvres le Minage (la fonte), et se ferme quand tu passes à un autre métier ou que tu la fermes. Une fois que tu as déplacé la fenêtre, elle se rouvre toujours là où tu l'as laissée. Tu peux le désactiver dans les réglages.
- Les noms des objets et des zones viennent du jeu, dans la langue de ton client. Les noms des filons sont en français ou en anglais. L'interface est en français et en anglais.
- **Tes filons sur les cartes** : chaque filon que tu mines est enregistré à l'endroit où tu l'as miné. Ouvre la carte du monde pour les voir sous forme d'icônes, avec un bord de leur couleur pour ta compétence ; passe la souris sur l'un d'eux pour voir combien de fois tu l'as miné là et quand. Les filons autour de toi s'affichent aussi sur la minicarte. Les filons sont reconnus par leur objet de jeu, donc ça marche dans toutes les langues, et rien n'est enregistré dans les donjons.
- **Alerte de plafond** : quand ta compétence atteint le maximum de son rang (75, 150 ou 225), un message te dit quel rang apprendre et où, car les filons suivants ne la feront plus monter.

## Commandes

- `/minage` ou `/mine` : afficher ou cacher la fenêtre
- `/minage filons` ou `/mine veins` : ouvrir l'onglet des filons
- `/minage ici` ou `/mine here` : ouvrir les filons de la zone
- `/minage equipement` ou `/mine gear` : ouvrir l'onglet équipement
- `/minage infobulle` ou `/mine tooltip` : activer ou désactiver les infobulles des filons
- `/minage reset` : replacer la fenêtre à sa position de départ
- `/minage minicarte` ou `/mine minimap` : afficher ou cacher le bouton de la minicarte
- `/minage carte` ou `/mine map` : afficher ou cacher les filons minés sur la carte du monde et la minicarte
- `/minage effacer` ou `/mine clear` : effacer les filons enregistrés sur les cartes
- `/minage aide` ou `/mine help` : lister les commandes

## Bouton de la minicarte et réglages

- Un bouton se trouve autour de la minicarte : clic gauche pour ouvrir ou fermer la fenêtre, clic droit pour les réglages, et tu peux le faire glisser autour de la minicarte.
- Assistant Minage a sa page dans le menu du jeu : Options > AddOns > Assistant Minage. Elle contient une case pour le bouton de la minicarte, une pour l'ouverture automatique, une pour les infobulles des filons, une pour les filons sur la carte du monde, une pour ceux de la minicarte et une pour l'alerte de plafond.

## Remarques

- La banque n'est comptée qu'après l'avoir ouverte une fois dans la session.
- La route suit le guide du Minage de Wowhead pour WoW Forever de 1 à 225 (mis à jour le 21 novembre 2026) ; de 225 à 300, les zones sont celles qui ont le plus de filons sur les cartes de Wowhead (30 novembre 2026).
- Les couleurs des filons suivent le guide : orange dès la compétence demandée, jaune à +25, vert à +65 et gris à +100. Chaque filon donne au plus un point.
- Ce que donne chaque filon vient de l'onglet « Minage » des pages d'objets WoW Forever de Wowhead, et le nombre de filons par zone de leurs cartes (30 novembre 2026).

## Licence

MIT. Fait par Aipickk.

## Noms en français

Sur un client français, les noms des vendeurs, des maîtres, des monstres, des quêtes et des coffres sont en français. Ils viennent de la base française de World of Warcraft Classic de pfQuest (github.com/shagu/pfQuest, licence MIT). Les noms que WoW Forever a ajoutés depuis Classic restent en anglais pour l'instant.

## Polices

La fenêtre utilise Alegreya SC et Inter, sous licence SIL Open Font License (fichiers de licence dans Media/Fonts).
