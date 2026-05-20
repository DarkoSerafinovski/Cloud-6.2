# ==================================================
# --- FAZA 1: Build aplikacije (Builder Stage) ---
# ==================================================
FROM node:18-alpine AS builder
WORKDIR /app

# Kopiramo package.json i package-lock.json da instaliramo pakete
COPY package*.json ./

# Instaliramo SVE pakete (ukljucujuci i razvojne alate poput TypeScript-a)
RUN npm install

# Kopiramo kompletan izvorni kod aplikacije unutar kontejnera
COPY . .

# Pokrecemo komandu koja TypeScript kod iz /src foldera prevodi u cist JavaScript u /dist folder
RUN npm run build


# ==================================================
# --- FAZA 2: Pokretanje aplikacije (Runner Stage) ---
# ==================================================
# Krecemo od potpuno ciste, minimalne Linux Node slike. 
# Sve iz Faze 1 se brise iz memorije, osim onoga sto eksplicitno kopiramo!
FROM node:18-alpine AS runner
WORKDIR /app

# Postavljamo varijablu okruzenja da je aplikacija u produkcionom modu
ENV NODE_ENV=production

# Kopiramo package fajlove ponovo
COPY package*.json ./

# Instaliramo SAMO pakete koji su neophodni za rad (BEZ TypeScript kompajlera i testnih alata)
RUN npm install --only=production

# KLJUČNA LINIJA: Iz Faze 1 (builder) kopiramo SAMO gotov /dist folder sa JavaScript kodom
COPY --from=builder /app/dist ./dist

# Otvaramo port 3000 za mrezni saobracaj
EXPOSE 3000

# Pokrecemo aplikaciju direktno iz kompajliranog JavaScript-a
CMD ["node", "dist/main"]