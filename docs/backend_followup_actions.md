# Backend Follow-Up Actions

Ce document regroupe les actions backend nécessaires pour le lot suivant :

- états métier numériques centralisés
- édition et désabonnement des abonnements
- récupération correcte des données sur un autre appareil

Les points `recherche transaction` et `traduction des catégories` sont purement mobiles.

## 1. Tables d’état

### `subscription_state`

Créer une table :

- `id smallint primary key`
- `code text unique not null`
- `label text not null`

Lignes minimales :

- `0 | subscribed | Subscribed`
- `1 | unsubscribed | Unsubscribed`

### `recurring_funding_state`

Créer une table :

- `id smallint primary key`
- `code text unique not null`
- `label text not null`

Lignes minimales :

- `0 | active | Active`
- `1 | inactive | Inactive`

## 2. Migration des colonnes `status`

### `subscriptions`

Vérifier ou ajouter :

- `status smallint not null default 0`
- `end_date timestamptz null`

FK recommandée :

- `subscriptions.status references subscription_state(id)`

Migration recommandée :

- `0 -> 0`
- `1 -> 1`
- `2 -> 1`
- `null -> 0`

### `recurring_fundings`

Vérifier ou ajouter :

- `status smallint not null default 0`

FK recommandée :

- `recurring_fundings.status references recurring_funding_state(id)`

Migration recommandée :

- `0 -> 0`
- `1 -> 1`
- `2 -> 1`
- `null -> 0`

## 3. Désabonnement et édition des abonnements

Le mobile envoie maintenant de vrais updates sur `subscriptions`.

Le backend doit autoriser la mise à jour de :

- `status`
- `end_date`
- `next_billing_date`
- `title`
- `amount`
- `currency`
- `frequency`
- `notes`
- `start_date`
- `category`
- `reference_currency_code`
- `converted_amount`
- `amount_cdf`
- `rate_to_cdf`
- `fx_rate_date`
- `fx_snapshot_id`

Quand l’utilisateur se désabonne :

- `status` doit passer à `1`
- `end_date` doit être renseigné

## 4. Lecture multi-appareils

Le correctif principal a été fait côté mobile :

- l’app force maintenant une hydratation distante initiale avant de s’appuyer sur les streams temps réel

Le backend doit rester aligné sur ces tables :

- `users`
- `friends`
- `transactions`
- `subscriptions`
- `account_funding`
- `recurring_fundings`

### Vérifications à faire

- les policies RLS doivent autoriser la lecture des lignes de l’utilisateur courant
- les tables finance doivent être présentes dans la publication Realtime si vous attendez des updates live
- `users.uid` reste la clé d’identité principale du compte connecté

## 5. SQL de seed recommandé

```sql
insert into subscription_state (id, code, label)
values
  (0, 'subscribed', 'Subscribed'),
  (1, 'unsubscribed', 'Unsubscribed')
on conflict (id) do update
set code = excluded.code,
    label = excluded.label;

insert into recurring_funding_state (id, code, label)
values
  (0, 'active', 'Active'),
  (1, 'inactive', 'Inactive')
on conflict (id) do update
set code = excluded.code,
    label = excluded.label;
```

## 6. Résumé

Backend requis pour ce lot :

- oui pour les tables d’état et la migration des colonnes `status`
- oui pour vérifier les droits de lecture cross-device et le realtime finance
- non pour la recherche transaction
- non pour la localisation des catégories
## Portefeuilles

La migration `20261202120000_wallet_delete.sql` ajoute le RPC
`public.delete_wallet(p_wallet_id)`, appliqué en production le 2 décembre 2026.
Il supprime les opérations créées par le propriétaire dans le portefeuille
(transferts internes inclus, dettes dont le principal s'y trouve avec leurs
remboursements), puis le portefeuille. Les opérations créées par un autre compte
perdent seulement leur référence (`ON DELETE SET NULL`). Le Principal et le
portefeuille d'un autre compte sont refusés ; un portefeuille inconnu est ignoré
pour qu'une relance hors ligne reste sans effet. Aucune politique `DELETE` n'est
ajoutée sur `wallets`.

Le lot de production du 28 novembre 2026 inclut la table `wallets`. Il crée les
portefeuilles privés, ajoute un portefeuille Principal dans la nouvelle table
pour chaque profil et ajoute des références facultatives sur les trois tables
d’opérations. Les opérations historiques conservent des références nulles. Le
RPC de reclassement contrôle le côté du participant. En production, le
traitement `bicount-wallet-recurring` sélectionne uniquement les plans inscrits
à leur création depuis le déploiement. Les plans antérieurs ne sont pas
inscrits et leurs échéances ne sont pas avancées automatiquement par ce
traitement. L’interface Flutter des portefeuilles est active par défaut.

La migration `wallet_mobile_operator` ajoute `wallets.mobile_operator`, un
code facultatif réservé au type Mobile Money. Les portefeuilles existants
gardent leur type et n'ont pas d'opérateur par défaut. La colonne est aussi
ajoutée aux caches SQLite existants à leur ouverture.

Logos Mobile Money utilisés pour identifier les opérateurs : [M-Pesa](https://commons.wikimedia.org/wiki/File:M-PESA_LOGO-01.svg),
[Orange Money](https://commons.wikimedia.org/wiki/File:Logo_Orange_Money.svg),
[Airtel Money](https://www.casinobankingmethods.com/wp-content/uploads/2021/02/Airtel-Money.svg)
et [Afrimoney](https://www.africell.ao/wp-content/uploads/2023/05/TERMOS-E-CONDICOES-DE-USO-DO-SERVICO-AFRIMONEY-CLIENTE-1.pdf)
(vectorisé à partir du logo du document officiel).

SQLite conserve une ligne par portefeuille et devise. Les liens de contacts
déclenchent la mise à jour des mouvements concernés. Les transferts internes
saisis dans l’application utilisent la même devise des deux côtés.

Vérifications locales : `python supabase/tests/preprod_wallet_api.py` et
`flutter test test/features/wallet`.

## Catégories de contacts dans Analyses

La table `public.analysis_contact_categories` stocke des préférences privées
par compte, contact (`friends.sid`) et graphique (`income` ou `expense`).
La migration `20261126104025_analysis_contact_categories.sql` est incluse dans le
lot de production du 28 novembre 2026. Chaque utilisateur gère les préférences de ses propres
contacts. La suppression d’un contact supprime ses préférences. La file
d’attente SQLite transmet les changements. Les autres appareils les récupèrent
pendant la synchronisation périodique via les lectures authentifiées.
