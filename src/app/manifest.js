export default function manifest() {
  return {
    id: "/",
    name: "KING SABLON ERP",
    short_name: "KSC ERP",
    description: "Sistem ERP King Sablon Nusantara",
    start_url: "/dashboard",
    scope: "/",
    display: "standalone",
    display_override: ["standalone", "minimal-ui"],
    background_color: "#111111",
    theme_color: "#111111",
    categories: ["business", "productivity"],
    icons: [
      {
        src: "/pwa-icon-192.png",
        sizes: "192x192",
        type: "image/png",
        purpose: "any",
      },
      {
        src: "/pwa-icon-512.png",
        sizes: "512x512",
        type: "image/png",
        purpose: "any maskable",
      },
    ],
  };
}
