# 024 – Au déverrouillage de Windows, la fenêtre recréée perd les réglages de l'application

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367. Le ticket n° 20671 est toujours ouvert. La demande n° 20668, ouverte aussi, retouche `restart` ; d'après sa description, elle ne traite pas la perte des réglages.
- **Pour reproduire** : [024/reproduire.st](024/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo. **À déposer en commentaire du ticket n° 20671** (« Move restart out of OSWorldRenderer », ouvert le 22/12/2026), qui prévoit de revoir ce redémarrage ; pas de nouveau ticket.
- **Doublons** : le 27/12/2026, recherches « OSWorldRenderer restart », « handleWTSessionChange », « windowCloseAction ». Les tickets trouvés ne parlent pas de ces réglages.
- **Contournement** : `EbiosRMDeploiement class>>#fenetreRemplacee`, prévenu par l'événement `#aboutToLeaveWorld`. Essai : `outils/essai-verrouillage.sh`.
- **Trouvé** : en cherchant pourquoi l'icône de Pharo revenait (W4). **Reproduit sous Linux** en appelant `OSWorldRenderer restart` ; sous Windows, seule l'icône changée a été vue.

## Texte proposé (en anglais)

One more point for this redesign: today the restart also loses what an application has set on its window. This matters for deployed applications, because on Windows it runs each time the session is unlocked (`SDLWindowsPlatform>>#handleWTSessionChange:`), not only from the menu.

`OSWorldRenderer class>>#restart` creates a new renderer, so these go back to their defaults:

- `windowCloseAction`: the most harmful one. An application that asks to save before closing no longer does: after an unlock, closing the window quits at once.
- the window icon and title (Pharo's icon, the path of the image);
- the minimum size, position and maximized state of the window.

The user also sees an "OSWorldRenderer class restarted" notification.

To reproduce on any platform (checked in Pharo 14 build 830 and Pharo 15 build 367):

```smalltalk
World worldState worldRenderer windowCloseAction: [ self inform: 'Save first?' ].
UIManager default defer: [ OSWorldRenderer restart ].
```

Then close the window: Pharo quits without the message.

Could the new renderer take over `windowCloseAction`, icon, title and geometry from the old one, or could an announcement tell the application that its window was replaced? We now listen to `#aboutToLeaveWorld` and set everything again in a deferred block, which works but is fragile.
