import 'dotenv/config';

export const cfg = {
  rpc: process.env.RPC_URL || 'https://rpc.soniclabs.com',
  pk: process.env.PRIVATE_KEY || '',
  alm: process.env.ALM_ADDRESS || '',
  pool: process.env.POOL_ADDRESS || '',
  pollMs: Number(process.env.POLL_MS || 15000),
  logsFile: process.env.LOGS_FILE || 'rebalances.json',
  httpPort: Number(process.env.HTTP_PORT || 3333)
};
