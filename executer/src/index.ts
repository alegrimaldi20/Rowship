import fs from 'fs';
import path from 'path';
import { ethers } from 'ethers';
import { cfg } from './config';
import { ALM_ABI, POOL_ABI } from './abis';

// === Validaciones ===
if (!cfg.rpc) throw new Error("❌ cfg.rpc (RPC URL) no está definido en config");
if (!cfg.pk) throw new Error("❌ cfg.pk (PRIVATE_KEY) no está definido en config");
if (!cfg.pool) throw new Error("❌ cfg.pool (POOL_ADDRESS) no está definido en config");
if (!cfg.alm) throw new Error("❌ cfg.alm (ALM_ADDRESS) no está definido en config");

// Validar formato de direcciones
const isAddress = (addr: string) => /^0x[a-fA-F0-9]{40}$/.test(addr);
if (!isAddress(cfg.pool)) throw new Error(`❌ cfg.pool no es una dirección válida: ${cfg.pool}`);
if (!isAddress(cfg.alm)) throw new Error(`❌ cfg.alm no es una dirección válida: ${cfg.alm}`);

const provider = new ethers.JsonRpcProvider(cfg.rpc);
const wallet = new ethers.Wallet(cfg.pk, provider);
const pool = new ethers.Contract(cfg.pool, POOL_ABI, provider);
const alm = new ethers.Contract(cfg.alm, ALM_ABI, wallet);

const logsPath = path.resolve(cfg.logsFile);

function appendLog(entry: any) {
  let arr = [];
  try {
    const raw = fs.readFileSync(logsPath, 'utf8');
    arr = JSON.parse(raw);
  } catch (_) {
    arr = [];
  }
  arr.unshift(entry); // newest first
  fs.writeFileSync(logsPath, JSON.stringify(arr.slice(0, 200), null, 2)); // keep last 200
}

async function computeBand() {
  const [, tick] = await pool.slot0();
  const spacing = Number(await pool.tickSpacing());
  const t = Number(tick);
  const aligned = Math.trunc(t / spacing) * spacing;
  const lower = aligned;
  const upper = aligned + spacing;
  return { t, lower, upper, key: `${lower}:${upper}` };
}

async function main() {
  console.log('🚀 Executor starting, connecting to Sonic mainnet...');
  console.log(`🔑 Wallet: ${wallet.address}`);
  console.log(`⚡ ALM: ${cfg.alm}`);
  console.log(`💧 Pool: ${cfg.pool}`);

  let lastBand = '';

  while (true) {
    try {
      const band = await computeBand();

      if (band.key !== lastBand) {
        console.log(`[rebalance] tick=${band.t} newBand=[${band.lower},${band.upper}] -> calling ALM.rebalance()`);
        const tx = await alm.rebalance();
        appendLog({
          type: 'rebalance_sent',
          txHash: tx.hash,
          band: band.key,
          tick: band.t,
          ts: Date.now()
        });
        const rc = await tx.wait();
        console.log(`✅ rebalance mined in ${rc.blockNumber}`);
        appendLog({
          type: 'rebalance_mined',
          txHash: tx.hash,
          blockNumber: rc.blockNumber,
          gasUsed: rc.gasUsed?.toString(),
          band: band.key,
          tick: band.t,
          ts: Date.now()
        });
        lastBand = band.key;
      } else {
        console.log(`[ok] still band ${band.key} tick=${band.t}`);
      }
    } catch (err: any) {
      console.error('loop error', err?.message || err);
      appendLog({ type: 'error', message: String(err?.message || err), ts: Date.now() });
    }

    await new Promise(r => setTimeout(r, cfg.pollMs));
  }
}

main().catch(err => {
  console.error('executor main failed', err);
});
