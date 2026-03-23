/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#faf7f2',
          100: '#f5ede0',
          200: '#ebe0c8',
          300: '#DED2A0',
          400: '#CE9F54',
          500: '#826040',
          600: '#6b4d33',
          700: '#573d29',
          800: '#442f20',
          900: '#35251a',
        },
        gold: {
          start: '#826040',
          middle: '#CE9F54',
          end: '#DED2A0',
        }
      },
    },
  },
  plugins: [],
}
