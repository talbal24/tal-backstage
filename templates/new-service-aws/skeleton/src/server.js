import { createServer } from 'node:http';
import { greeting } from './app.js';

const port = process.env.PORT ?? 8080;
createServer((_req, res) => res.end(greeting())).listen(port, () =>
  console.log(`listening on ${port}`),
);
