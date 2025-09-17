import express, { Request, Response } from 'express';
import cors from 'cors';
import fs from 'fs';
import path from 'path';
import { cfg } from './config';

const app = express();
app.use(cors());

app.get('/logs', (req: Request, res: Response) => {
  const p = path.resolve(cfg.logsFile);
  try {
    const raw = fs.readFileSync(p, 'utf8');
    const data = JSON.parse(raw);
    res.json({ ok: true, data });
  } catch (e) {
    res.json({ ok: false, data: [] });
  }
});

const port = cfg.httpPort || 3333;
app.listen(port, () => {
  console.log(`Executor logs server listening at http://localhost:${port}`);
});

