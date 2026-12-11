import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import path from "path";

import notesRoutes from "./routes/notesRoutes.js";
import { connectDB } from "./config/db.js";
import rateLimiter from "./middleware/rateLimiter.js";
dotenv.config();
const app = express();
const PORT = process.env.PORT || 5001;
const __dirname = path.resolve();

console.log("check upstash" + process.env.UPSTASH_REDIS_REST_URL);

// middleware
if (process.env.NODE_ENV !== "production") {
  app.use(
    cors({
      origin: "http://localhost:5173",
    })
  );
}

//Kubernetes health check endpoint
app.get("/api/health", (req, res) => {
  res.status(200).json({
    status: "ok",
    pod: process.env.HOSTNAME || "local",
  });
});

app.use(express.json()); // this middleware will parse JSON bodies: req.body
app.use("/api/notes", notesRoutes);

connectDB().then(() => {
  app.listen(PORT, () => {
    console.log("Server started on PORT:", PORT);
  });
});