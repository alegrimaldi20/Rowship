# 📜 ALM Smart Contracts

Este módulo contiene los **contratos inteligentes** del proyecto Rowship, desarrollados en **Solidity**.  
Su objetivo es proveer la lógica central en la blockchain para la gestión y ejecución de operaciones descentralizadas.

---

## 📦 Tecnologías principales
- [Solidity](https://soliditylang.org/) – Lenguaje para contratos inteligentes
- [Foundry](https://book.getfoundry.sh/) – Framework de desarrollo, testing y deployment
- [ethers.js](https://docs.ethers.io/) – Para interactuar con los contratos desde scripts o frontend
- [dotenv](https://github.com/motdotla/dotenv) – Variables de entorno

---

## ⚙️ Instalación y configuración

Clona el repositorio e instala Foundry:

```bash
# Clonar el proyecto
git clone https://github.com/alegrimaldi20/Rowship

# Entrar al directorio de contratos
cd rowship/contracts

# Instalar Foundry (si no lo tienes)
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

Instala dependencias de Solidity (si usas librerías externas via git submodules o `remappings.txt`):

```bash
forge install
```

---

## 🛠️ Comandos útiles

Compilar contratos:
```bash
forge build
```

Ejecutar tests:
```bash
forge test
```

Desplegar contratos (ejemplo para Sepolia):
```bash
forge script script/Deploy.s.sol:Deploy --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast
```

---

## ⚡ Variables de entorno

Crea un archivo `.env` con las credenciales necesarias:

```env
PRIVATE_KEY=tu_clave_privada
RPC_URL=https://tu_rpc_url
ETHERSCAN_API_KEY=tu_api_key
```

---



# 🚀 Frontend

Este es el **frontend del proyecto Rowship**, construido con **React 18** y empaquetado con **Vite 5**.  
Su propósito es ofrecer una aplicación rápida, moderna y fácil de mantener.

---

## 📦 Tecnologías principales
- [React 18](https://react.dev/) – Librería de interfaces de usuario
- [Vite 5](https://vitejs.dev/) – Herramienta de build y dev server ultrarrápido
- [viem](https://viem.sh/) – Librería para interactuar con Web3/Ethereum

---

## ⚙️ Instalación y ejecución

Clona el repositorio e instala las dependencias:

```bash
# Clonar el proyecto
git clone https://github.com/usuario/rowship.git

# Entrar al directorio del frontend
cd rowship/frontend2

# Instalar dependencias
npm install
```

Ejecuta en modo desarrollo:

```bash
npm run dev
```

Construye la aplicación para producción:

```bash
npm run build
```

Previsualiza el build:

```bash
npm run preview
```

---

## ✨ Características
- ⚡️ Hot Module Replacement (HMR) con Vite
- 📦 Build optimizado para producción
- 🔗 Integración con blockchain mediante `viem`
- 🛠️ Configuración sencilla y modular

---








# 🤖 ALM Executor

Este es el **bot executor** del proyecto Rowship, desarrollado en **Node.js + TypeScript**.  
Se encarga de manejar procesos automatizados, interactuar con **Ethereum** mediante `ethers.js` y exponer endpoints a través de **Express**.

---

## 📦 Tecnologías principales
- [Node.js](https://nodejs.org/) – Entorno de ejecución
- [TypeScript](https://www.typescriptlang.org/) – Tipado estático
- [Express](https://expressjs.com/) – Framework web para APIs
- [Ethers.js](https://docs.ethers.io/) – Librería para interacción con Ethereum
- [dotenv](https://github.com/motdotla/dotenv) – Manejo de variables de entorno
- [CORS](https://expressjs.com/en/resources/middleware/cors.html) – Middleware de seguridad

---

## ⚙️ Instalación y ejecución

Clona el repositorio e instala las dependencias:

```bash
# Clonar el proyecto
git clone https://github.com/usuario/rowship.git

# Entrar al directorio del executor
cd rowship/executor

# Instalar dependencias
npm install
```

Ejecutar el bot:

```bash
npm start
```

Ejecutar el servidor Express:

```bash
npm run start:server
```

---

## ⚡ Variables de entorno

Crea un archivo `.env` en la raíz del proyecto con la configuración necesaria:

```env
PRIVATE_KEY=
RPC_URL=https://rpc.soniclabs.com/
EXPLORER=https://sonicscan.org/
POOL_ADDRESS=
ALM_ADDRESS=
AMOUNT=
TOKEN_ADDRESS=
```

---


## ✨ Características
- 🚀 Ejecución directa con `ts-node`
- 🌐 API REST con Express
- 🔑 Soporte para claves privadas y conexiones RPC vía `.env`
- 🔗 Interacción con blockchain usando `ethers.js`

---

