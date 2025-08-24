// Простейший HTTP-сервер без внешних зависимостей.
// Подходит для проверки Dockerfile: слушает порт из ENV PORT (по умолчанию 3000)
// и отвечает текстом/JSON, чтобы легко увидеть результат в браузере или curl.

const http = require('http');

const PORT = process.env.PORT ? Number(process.env.PORT) : 3000;
const HOST = '0.0.0.0'; // В контейнере слушаем на всех интерфейсах

const server = http.createServer((req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'ok', nodeEnv: process.env.NODE_ENV || 'unset' }));
    return;
  }
  res.writeHead(200, { 'Content-Type': 'text/plain; charset=utf-8' });
  res.end('Hello from Dockerized Node.js! \nПорт: ' + PORT + '\nNODE_ENV: ' + (process.env.NODE_ENV || 'unset'));
});

server.listen(PORT, HOST, () => {
  // Лог выводится в stdout контейнера
  console.log(`Server is listening on http://${HOST}:${PORT}`);
});
