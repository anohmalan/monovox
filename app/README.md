# MariaPHP

Un micro-framework PHP pour créer des applications web avec une base MySQL/MariaDB. À utiliser à vos risques et périls sur le web.

- Routage basé sur les fichiers
- Session/authentification
- Requêtes base de données

## Démarrer un projet

Initialisez un dépôt Git pour pouvoir récupérer facilement les mises à jour.

```
git init my-project
```

Puis récupérez le code du framework

```
git clone https://github.com/anohmalan/my_monovox.git
```

Utilisez la même commande pour récupérer les mises à jour du framework. Vérifiez les conflits potentiels lors d’une fusion.

## Structure du projet

```bash
├── _assets # Ressources statiques : css, js, images, etc.
│   │
│   └── style.css
│
├── actions # Fichiers PHP pour la logique applicative uniquement, ne PAS rendre du HTML. ex : action de formulaire
│   │
│   └── _helpers.php # Variables globales et fonctions ici
│
├── pages   # Fichiers PHP qui rendent le HTML
│   │
│   └── home.php # Page d’exemple, ouvrir http://localhost:8080/pages/home
│
├── webroot
│   ├── assets    # ../_assets est lié ici (symlink)
│   │
│   ├── includes  # Helpers du framework
│   │   │
│   │   ├── 404.php     # Fichier affiché quand l’URL ne référence aucun fichier valide
│   │   │
│   │   ├── config.php  # ../../CONFIG.php est lié ici (symlink)
│   │   │
│   │   ├── footer.php  # Fermeture des balises du body HTML
│   │   │
│   │   ├── header.php  # Ouverture du head/body HTML
│   │   │
│   │   ├── helpers.php # ../../actions/_helpers.php est lié ici (symlink)
│   │   │
│   │   ├── mariadb.php # Helper base de données du framework
│   │   │
│   │   └── server.php  # Helper http/web du framework
│   │
│   └── index.php # Point d’entrée, helper de routage du framework
│
├── CONFIG.php # Variables de configuration : identifiants DB, redirections
│
└── README.md  # Ce fichier
```

## Bien démarrer

- Ne modifiez PAS la hiérarchie des fichiers/dossiers, sauf dans `_assets/`, `actions/` et `pages/`
- Définissez les variables de configuration dans `CONFIG.php`
- Les ressources statiques (images, css, js, etc.) doivent être dans `_assets`. Elles sont accessibles via l’URL `/assets/...`
- Créez des fichiers `.php` dans les dossiers _pages_ et _actions_
  - _pages_ doit contenir les fichiers qui rendent le HTML
  - _actions_ doit contenir les fichiers qui fournissent la logique applicative
  - Vous pouvez aussi organiser des sous-dossiers dans ces répertoires
  - L’URL `/{ pages | actions }/[ sous-dossier, ... ]/{filename}`, ex : `/pages/login` référence le fichier `/pages/login.php`
- `webroot/includes/` contient `header.php` et `footer.php` pour bâtir la structure HTML des pages. Il peut être utile d’éditer ces fichiers pour ajouter des éléments répétés dans le header/footer.
- `actions/_helpers` permet de déclarer des variables et fonctions globales

## Session

Une session est un stockage créé pour chaque navigateur qui se connecte à l’application. La session est valide jusqu’à la fermeture du navigateur. Elle est utile pour conserver des données entre deux rafraîchissements ou redirections.

```php
// Stocker des données dans la Session
set_session('key', 'value');
set_session('request_timestamp', time());

// Lire depuis la Session
get_session('key'); // Retourne NULL si 'key' n’existe pas
get_session('request_time');
```

**Flash**

Un flash est un type spécial de données stockées uniquement pour le cycle de requête courant. Une fois la réponse envoyée au navigateur, le flash est effacé. C’est utile pour stocker des informations contextuelles, par exemple un message d’erreur à afficher après une redirection.

```php
// Stocker des données dans le Flash
set_flash('key', 'value');
set_flash('error_message', 'Invalid username/password!');

// Lire depuis le Flash
get_flash('key'); // Retourne NULL si 'key' n’existe pas
get_flash('error_message');
```

## Authentification

La fonction `auth_valid()` dans `/actions/_helpers.php` renvoie un booléen indiquant si un utilisateur est authentifié. Par exemple, vous pouvez stocker le nom d’utilisateur dans la Session lors du login, puis `return get_session('username');` dans la fonction.

Pour identifier les **pages protégées** de l’application, insérez `.auth` dans le nom du fichier, ex : `profile.auth.php`. Si `auth_valid()` renvoie false lors de l’accès à la page, l’utilisateur sera redirigé vers l’URL fournie dans CONFIG.php.

Si une page ne doit pas être accessible **quand l’utilisateur est déjà authentifié**, comme connexion ou inscription, insérez `.auth-redirect` dans le nom du fichier ex : `login.auth-redirect.php`, l’utilisateur sera redirigé vers l’URL fournie dans CONFIG.php.

Si une page doit être accessible que l’authentification soit valide ou non, n’ajoutez rien au nom du fichier, ex : `about.php`.

## Helpers de requêtes SQL

Deux fonctions utilitaires sont disponibles pour exécuter des requêtes SQL : `sql_statement()` et `sql_select()`. Utilisez statement quand vous n’avez pas besoin du jeu de résultats, sinon utilisez select.

```php
sql_statement("INSERT INTO users VALUES (DEFAULT, 'dave');");

sql_select("DELETE FROM users WHERE id = 1 RETURNING name;");
sql_select("SELECT * FROM users;");
```

Quelle que soit la fonction utilisée, le format de retour est le suivant

```
[
  'success' => boolean,
  'result'  => string | [] | NULL
]
```

`success` sera _false_ s’il y a une erreur lors de l’exécution de la requête et `result` contiendra la chaîne d’erreur (syntaxe ou contraintes/pk/fk).

Quand `success` est true et que select a été utilisé, result contiendra un tableau de toutes les lignes, ex :

```
[
  'success' => true,
  'result'  => [
    ['id' => 1, 'name' => 'alice'],
    ['id' => 2, 'name' => 'bob'],
    ['id' => 3, 'name' => 'charlie']
  ]
]
```

Si vous utilisez `sql_statement` avec une requête qui retourne des lignes OU `sql_select` avec une requête qui ne peut pas en retourner, `result` sera NULL.

Quand vous devez personnaliser une requête avec des paramètres issus de PHP, utilisez des _requêtes paramétrées_ pour intégrer des variables sans être vulnérable aux injections SQL.

```php
$firstname = get_param('firstname');
$lastname = get_param('lastname');
$age = get_param('age');

sql_statement("INSERT INTO users VALUES (DEFAULT, ?, ?, ?);", [
  ['s' => $firstname],
  ['s' => $lastname],
  ['i' => $age]
]);
```

Vous devez préciser le type de chaque paramètre avec

- `i` pour entier
- `d` pour double (floating point)
- `s` pour chaîne

Ensuite, dans la requête, chaque `?` sera remplacé par l’élément correspondant dans le tableau. Il est important d’utiliser un tableau imbriqué pour autoriser les valeurs dupliquées pour les types.

## Helpers serveur

Rediriger uniquement depuis actions/...

## Serveur de dev

Démarrer le serveur PHP local

```
php -S localhost:8080 webroot/index.php
```

Si vous voulez l’auto-reload avec [browser-sync](https://browsersync.io/), exécutez aussi

```
browser-sync start --proxy "localhost:8080" --files "**/*"
```

## Serveur prod

Définir le DocumentRoot d’Apache sur `webroot`
