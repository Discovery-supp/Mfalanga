# MFALANGA Backend API

Backend API pour l'application MFALANGA - Fintech Mobile Money.

## Installation

```bash
npm install
```

## Configuration

Copiez le fichier `.env.example` vers `.env` et remplissez les variables d'environnement :

```bash
cp .env.example .env
```

## Développement

```bash
npm run dev
```

## Production

```bash
npm run build
npm start
```

## Structure

```
backend/
├── src/
│   ├── config/          # Configuration (database, env)
│   ├── controllers/     # Controllers (endpoints)
│   ├── services/        # Services métier
│   ├── middleware/      # Middleware Express
│   ├── utils/           # Utilitaires (encryption, logger)
│   └── index.ts         # Point d'entrée
├── tests/               # Tests
└── package.json
```

## Endpoints API

### Santé
- `GET /health` - Vérification de l'état du serveur

### Authentification
- `POST /api/v1/auth/register` - Inscription
- `POST /api/v1/auth/login` - Connexion
- `POST /api/v1/auth/otp/send` - Envoyer OTP
- `POST /api/v1/auth/otp/verify` - Vérifier OTP

### Transactions
- `POST /api/v1/transactions/send` - Envoyer de l'argent
- `POST /api/v1/transactions/deposit` - Recharger le portefeuille
- `POST /api/v1/transactions/withdraw` - Retirer de l'argent
- `GET /api/v1/transactions` - Liste des transactions
- `GET /api/v1/transactions/:id` - Détails d'une transaction

### KYC
- `POST /api/v1/kyc/upload` - Upload de documents KYC
- `GET /api/v1/kyc/status` - Statut KYC

### Agents
- `GET /api/v1/agents` - Liste des agents
- `GET /api/v1/agents/nearby` - Agents proches
- `GET /api/v1/agents/:id` - Détails d'un agent

### Notifications
- `GET /api/v1/notifications` - Liste des notifications
- `PUT /api/v1/notifications/:id/read` - Marquer comme lu

## Sécurité

- Chiffrement AES-256-GCM pour les données sensibles
- JWT pour l'authentification
- Rate limiting
- Helmet pour la sécurité HTTP
- CORS configuré
- Journalisation complète

## Tests

```bash
npm test
```

