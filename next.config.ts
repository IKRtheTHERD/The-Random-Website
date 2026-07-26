import type { NextConfig } from 'next';

const nextConfig: NextConfig = {
  reactStrictMode: true,
  eslint: {
    ignoreDuringBuilds: true,
  },
  typescript: {
    ignoreBuildErrors: false,
  },
  // Allow remote images from Unsplash (product images) and picsum (placeholders)
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: 'images.unsplash.com',
        port: '',
        pathname: '/**',
      },
      {
        protocol: 'https',
        hostname: 'picsum.photos',
        port: '',
        pathname: '/**',
      },
    ],
  },
  // NOTE: For Cloudflare Pages, use @cloudflare/next-on-pages adapter.
  // For Cloudflare Workers (full SSR), use @opennextjs/cloudflare.
  // Remove 'standalone' — that was for Google Cloud Run.
  transpilePackages: ['motion'],
};

export default nextConfig;
