# Site de la Faculté des Sciences – UMBB

Site web avec une base de données : les départements et les annonces s'affichent depuis PostgreSQL, et un administrateur peut ajouter, modifier et supprimer des annonces.

Technologies : Flask (Python), PostgreSQL, HTML/CSS/JavaScript, Docker.

Le même projet est déployé de deux façons :
- sur une VM Ubuntu avec Docker ;
- sur Render.

## Structure

```
university-app/
├── backend/        le serveur (Python) et la base de données
├── frontend/       le site (pages HTML, css, js, images)
├── Dockerfile      fabrique l'image de l'application
├── docker-compose.yml   lance l'application + la base sur la VM
├── render.yaml     configuration du déploiement sur Render
└── .env.example    modèle du fichier de mots de passe (.env)
```

## Lancer sur la VM Ubuntu

1. Installer Docker :
   ```bash
   sudo apt update && sudo apt install -y docker.io docker-compose-v2 git
   sudo usermod -aG docker $USER
   ```
   Puis se déconnecter et se reconnecter.

2. Créer le fichier `.env` et mettre ses propres mots de passe :
   ```bash
   cd university-app
   cp .env.example .env
   nano .env
   ```

3. Démarrer :
   ```bash
   docker compose up -d --build
   docker compose ps
   ```

4. Ouvrir `http://<adresse-ip-de-la-vm>:8000` dans le navigateur.
   Pour connaître l'adresse : `ip -4 addr show`.

Pour arrêter : `docker compose down`
(n'ajoute jamais `-v`, cela supprimerait les données de la base).

## Déployer sur Render

1. Mettre le projet sur GitHub.
2. Sur Render : **New → Blueprint**, choisir le dépôt.
3. Saisir le mot de passe admin quand Render le demande.
4. Ouvrir l'adresse `https://....onrender.com` une fois le déploiement terminé.

## Se connecter en administrateur

Aller sur `/login.html` avec l'identifiant et le mot de passe définis dans `.env` (ou sur Render).

Pour changer le mot de passe :
```bash
docker compose exec web python create_admin.py admin
```

## Lancer sans Docker (Windows)

Il faut Python et PostgreSQL, avec une base vide `universitydb`. Dans PowerShell, à la racine du projet :

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r backend\requirements.txt
cd backend
$env:POSTGRES_HOST="localhost"
$env:POSTGRES_DB="universitydb"
$env:POSTGRES_USER="votre-utilisateur"
$env:POSTGRES_PASSWORD="votre-mot-de-passe"
$env:SECRET_KEY="une-longue-chaine-au-hasard"
$env:ADMIN_USERNAME="admin"
$env:ADMIN_PASSWORD="votre-mot-de-passe-admin"
python init_db.py
python -m flask --app app run --port 8000
```

Puis ouvrir `http://localhost:8000`.
