// app/assets/tailwind.config.js
import colors from "tailwindcss/colors";

export default {
  content: [
    "./app/views/**/*.{erb,html}",
    "./app/helpers/**/*.rb",
    "./app/javascript/**/*.js",
  ],
  theme: {
    extend: {
      colors: {
        gray: colors.gray,
        indigo: colors.indigo,
        red: colors.red,
      },
    },
  },
  plugins: [],
};
