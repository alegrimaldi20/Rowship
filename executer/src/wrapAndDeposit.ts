// src/wrapAndDeposit.ts
import dotenv from "dotenv";
dotenv.config();

import { ethers } from "ethers";
import { ALM_ABI } from "./abis"; // tu ABI de ALM

// --- Leer variables del .env ---
const PRIVATE_KEY = process.env.PRIVATE_KEY;
const RPC_URL = process.env.RPC_URL;
const ALM_ADDRESS = process.env.ALM_ADDRESS;
const TOKEN_ADDRESS = process.env.TOKEN_ADDRESS; // Token que quieres depositar
const AMOUNT = process.env.AMOUNT || "1"; // Cantidad de token a enviar (string)

// Validar variables
if (!PRIVATE_KEY || !RPC_URL || !ALM_ADDRESS || !TOKEN_ADDRESS) {
  throw new Error("❌ Falta PRIVATE_KEY, RPC_URL, ALM_ADDRESS o TOKEN_ADDRESS en .env");
}

// --- Configurar provider y wallet ---
const provider = new ethers.JsonRpcProvider(RPC_URL);
const wallet = new ethers.Wallet(PRIVATE_KEY, provider);

// --- Instanciar contratos ---
const alm = new ethers.Contract(ALM_ADDRESS, ALM_ABI, wallet);
const token = new ethers.Contract(TOKEN_ADDRESS, [
  "function approve(address spender, uint256 amount) external returns (bool)",
  "function balanceOf(address account) external view returns (uint256)",
], wallet);

async function main() {
  console.log("🚀 Conectando a Sonic Mainnet...");
  console.log("Wallet:", wallet.address);
  console.log("ALM:", ALM_ADDRESS);
  console.log("Token:", TOKEN_ADDRESS);

  // Leer balance
  const balance = await token.balanceOf(wallet.address);
  console.log(`💰 Balance actual: ${ethers.formatUnits(balance, 18)} tokens`);

  const amountWei = ethers.parseUnits(AMOUNT, 18);

  if (balance < amountWei) {
    throw new Error(`❌ No tienes suficiente balance. Tienes ${ethers.formatUnits(balance, 18)} tokens`);
  }

  // Aprobar ALM
  console.log(`⚡ Aprobando ALM para gastar ${AMOUNT} tokens...`);
  const approveTx = await token.approve(ALM_ADDRESS, amountWei);
  await approveTx.wait();
  console.log(`✅ Aprobado txHash: ${approveTx.hash}`);

  // Llamar deposit en ALM
  console.log(`💧 Depositando ${AMOUNT} tokens al ALM...`);
  const depositTx = await alm.deposit(amountWei, 0); // asumiendo token0 es TOKEN_ADDRESS
  const receipt = await depositTx.wait();
  console.log(`✅ Depositado txHash: ${depositTx.hash}, bloque: ${receipt.blockNumber}`);
}

main().catch(err => {
  console.error("❌ Error en el flujo:", err);
  process.exit(1);
});

