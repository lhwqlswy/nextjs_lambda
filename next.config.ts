import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: "standalone",
  /* config options here */
  // outputFileTracingRoot: path.resolve(process.cwd(), '../../'),
  experimental: {
    serverActions: {
      allowedOrigins: [process.env.NEXT_PUBLIC_ALLOWED_ORIGIN || ""],
    },
  },
};

export default nextConfig;
