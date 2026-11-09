// PM2 processes for the SMKC server. Settings live in backend/.env.production and web .env files.
//   pm2 start deploy/ecosystem.config.js && pm2 save
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const apiPort = process.env.FIELDOPS_API_PORT || '3000';
const webPort = process.env.FIELDOPS_WEB_PORT || '3001';

module.exports = {
  apps: [
    {
      // Two or more instances are safe: a database lock runs each scheduled job once.
      // Each instance loads the face models (about 300 MB), so size instances to the RAM.
      name: 'fieldops-api',
      cwd: path.join(root, 'backend'),
      script: 'dist/main.js',
      exec_mode: 'cluster',
      instances: Number(process.env.FIELDOPS_API_INSTANCES || 2),
      max_memory_restart: '1500M',
      env: { NODE_ENV: 'production', PORT: apiPort },
    },
    {
      // One instance only, bound to this machine: refresh-token de-duplication is in its memory.
      name: 'fieldops-web',
      cwd: path.join(root, 'web', 'fieldops-next', '.next', 'standalone'),
      script: 'server.js',
      exec_mode: 'fork',
      instances: 1,
      max_memory_restart: '800M',
      env: {
        NODE_ENV: 'production',
        HOSTNAME: '127.0.0.1',
        PORT: webPort,
        API_INTERNAL_URL: `http://127.0.0.1:${apiPort}`,
      },
    },
  ],
};
