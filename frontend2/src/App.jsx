import React from 'react';
import { useRealtime } from './hooks/useRealtime';
import { POOL_ABI, ALM_ABI } from './lib/abi';

const rpcUrl = import.meta.env.VITE_RPC_URL;
const chainId = import.meta.env.VITE_CHAIN_ID || '146';
const pool = import.meta.env.VITE_POOL;
const alm = import.meta.env.VITE_ALM;
const logsApi = import.meta.env.VITE_EXECUTOR_API || 'http://localhost:3333';

export default function App() {
  const s = useRealtime({ rpcUrl, chainId, pool, alm, poolAbi: POOL_ABI, almAbi: ALM_ABI, logsApi });

  return (
    <div style={{maxWidth:920, margin:'40px auto', fontFamily:'Inter, system-ui'}}>
      <h1>Shadow DEX ALM — Sonic Mainnet</h1>
      <div style={{border:'1px solid #eee', borderRadius:12, padding:16}}>
        {s.loading ? <p>Conectando a la red…</p> : (
          <>
            <p>Tick actual: <b>{s.tick}</b></p>
            <p>Rango mínimo activo: <b>{s.band}</b></p>
            <p>Position NFT ID: <b>{s.positionId}</b></p>
            <p>token0: <code>{s.token0}</code></p>
            <p>token1: <code>{s.token1}</code></p>
            <p><a href={`https://sonicscan.org/address/${alm}`} target="_blank">Ver ALM en Explorer</a> · <a href={`https://sonicscan.org/address/${pool}`} target="_blank">Ver Pool</a></p>
          </>
        )}
      </div>

      <div style={{marginTop:20}}>
        <h3>Rebalance logs (executor)</h3>
        <div style={{maxHeight:300, overflow:'auto', border:'1px solid #eee', padding:12}}>
          {s.logs.length === 0 ? <div>No logs yet</div> : s.logs.map((l, i) => (
            <div key={i} style={{padding:'6px 0', borderBottom:'1px solid #f4f4f4'}}>
              <div><b>{l.type}</b> — {new Date(l.ts).toLocaleString()}</div>
              {l.txHash && <div>Tx: <a href={`https://sonicscan.org/tx/${l.txHash}`} target="_blank">{l.txHash}</a></div>}
              {l.blockNumber && <div>Block: {l.blockNumber}</div>}
              {l.band && <div>Band: {l.band}</div>}
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
