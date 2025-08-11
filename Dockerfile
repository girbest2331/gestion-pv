# Stage 1: Base - Installe les dépendances de base
FROM node:18-slim AS base
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable

# Installer uniquement les dépendances système nécessaires
# LibreOffice est retiré pour la simplicité. Si la conversion de documents est essentielle,
# elle devrait être gérée par un microservice dédié.
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-client \
    curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Stage 2: Dépendances - Installe les dépendances npm
FROM base AS deps
COPY package.json package-lock.json* ./
# Utiliser npm pour installer les dépendances de manière fiable
RUN npm install --frozen-lockfile --production=false

# Stage 3: Build - Construit l'application Next.js
FROM base AS build
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Générer le client Prisma
RUN npx prisma generate

# Construire l'application.
# Les vérifications TypeScript et ESLint sont activées par défaut.
# Si le build échoue, cela indique des problèmes dans le code source qui doivent être corrigés.
RUN npm run build

# Stage 4: Runner - Image de production finale
FROM base AS runner
WORKDIR /app

# Copier les dépendances de production
COPY --from=deps /app/node_modules ./node_modules
# Copier les fichiers de l'application buildée
COPY --from=build /app/.next ./.next
COPY --from=build /app/public ./public
COPY --from=build /app/package.json .

# Copier le script d'initialisation
COPY docker-init.sh /docker-init.sh
RUN chmod +x /docker-init.sh

EXPOSE 3000

# Définir la commande de démarrage avec le script d'initialisation
ENTRYPOINT ["/docker-init.sh"]
CMD ["npm", "start"]
