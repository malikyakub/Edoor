import type { Config } from 'tailwindcss';

const config: Config = {
  content: [
    './pages/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
    './app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      colors: {
        primary: '#0046FF',
        secondary: '#DC0000',
        accent: '#0C2B4E',
        black: '#000000',
        white: '#FFFFFF',
      },
    },
  },
  plugins: [],
};

export default config;
