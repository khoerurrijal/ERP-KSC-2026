import { Inter } from "next/font/google";
import NextTopLoader from 'nextjs-toploader';
import "./globals.css";
import PwaRegister from '@/components/PwaRegister';

const inter = Inter({
  subsets: ["latin"],
  variable: "--font-inter",
});
export const metadata = {
  title: "KING SABLON ERP",
  description: "Internal ERP System for King Sablon Nusantara",
  applicationName: "KING SABLON ERP",
  manifest: "/manifest.webmanifest",
  icons: {
    icon: [
      { url: "/pwa-icon.svg", type: "image/svg+xml" },
      { url: "/pwa-icon-192.png", sizes: "192x192", type: "image/png" },
      { url: "/pwa-icon-512.png", sizes: "512x512", type: "image/png" },
    ],
    apple: "/apple-touch-icon.png",
  },
  appleWebApp: {
    capable: true,
    title: "KSC ERP",
    statusBarStyle: "black-translucent",
  },
};

export const viewport = {
  themeColor: "#111111",
  colorScheme: "dark",
};

import { ThemeProvider } from "@/components/ThemeProvider";
import { CustomAlertProvider } from "@/components/CustomAlertProvider";

export default function RootLayout({ children }) {
  return (
    <html lang="id" suppressHydrationWarning>
      <body className={`${inter.variable} antialiased min-h-screen bg-background`}>
        <PwaRegister />
        <ThemeProvider
          attribute="class"
          defaultTheme="dark"
          enableSystem={false}
          disableTransitionOnChange
        >
          <CustomAlertProvider>
            <NextTopLoader color="#a855f7" showSpinner={false} height={3} />
            {children}
          </CustomAlertProvider>
        </ThemeProvider>
      </body>
    </html>
  );
}
