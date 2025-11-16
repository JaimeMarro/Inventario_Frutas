import 'dotenv/config';
import app from '../app.js';

const PORT = process.env.PORT || 3000;

(async () => {
  app.listen(PORT, () => {
    console.log(`API escuchando en http://localhost:${PORT}`);
  });
})();
