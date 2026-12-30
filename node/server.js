'use strict';

const fs = require('fs');
const http = require('http');

const port = Number(process.env.PORT || 18404);
const commit = fs.readFileSync('COMMIT', 'utf8').trim();
const body = JSON.stringify({ status: 'ok', language: 'node', commit, runtime: process.version }) + '\n';
http.createServer((req, res) => {
  const path = req.url.split('?')[0];
  if (req.method !== 'GET') return res.writeHead(405).end();
  if (path !== '/' && path !== '/health' && path !== '/healthz') return res.writeHead(404).end();
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(body);
}).listen(port, '127.0.0.1', () => {
  console.log(`node ${commit} listening on 127.0.0.1:${port}`);
});
