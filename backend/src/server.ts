import app from "./app";
import { env } from "./config/env";

const PORT = env.PORT ?? 3000;

app.listen(PORT, "0.0.0.0", () => {
  console.log(`🚀 Server running on port ${PORT}`);
  console.log(`Environment: ${env.NODE_ENV}`);
});