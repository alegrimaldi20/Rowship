import * as React from 'react';
import { createPublicClient, http, getContract } from 'viem';

export function useRealtime({ rpcUrl, chainId, pool, alm, poolAbi, almAbi, logsApi }) {
  const [state, setState] = React.useState({
    loading: true, tick: 0, band: '-', positionId: '0', token0: '', token1: '', logs: []
  });

  const client = React.useMemo(() => createPublicClient({
    transport: http(rpcUrl),
    chain: { id: Number(chainId), name: 'Sonic', nativeCurrency: { name:'S', symbol:'S', decimals:18 }, rpcUrls: { default: { http: [rpcUrl] } } }
  }), [rpcUrl, chainId]);

  React.useEffect(() => {
    let timer;
    const poll = async () => {
      try {
        const poolC = getContract({ address: pool, abi: poolAbi, client });
        const almC  = getContract({ address: alm,  abi: almAbi,  client });

        const [slot0, spacing, posId, info] = await Promise.all([
          poolC.read.slot0(),
          poolC.read.tickSpacing(),
          almC.read.positionId(),
          almC.read.info()
        ]);

        const tick = Number(slot0[1]);
        const s = Number(spacing);
        const aligned = Math.trunc(tick / s) * s;
        const band = `[${aligned}, ${aligned + s}]`;
        const token0 = info[0];
        const token1 = info[1];

        setState(st => ({ ...st, loading:false, tick, band, positionId: String(posId), token0, token1 }));
      } catch (e) {
        setState(st => ({ ...st, loading:false, error: String(e) }));
      } finally {
        timer = setTimeout(poll, 10_000);
      }
    };
    poll();

    // fetch logs from executor
    let logTimer;
    const pollLogs = async () => {
      try {
        const res = await fetch(`${logsApi}/logs`);
        const json = await res.json();
        if (json.ok) setState(st => ({ ...st, logs: json.data }));
      } catch (_) {}
      logTimer = setTimeout(pollLogs, 10_000);
    };
    if (logsApi) pollLogs();

    return () => { clearTimeout(timer); clearTimeout(logTimer); };
  }, [client, pool, alm, poolAbi, almAbi, logsApi]);

  return state;
}
