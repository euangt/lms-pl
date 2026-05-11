module.exports = {
  darkMode: "class",
  content: [
    "./app/views/**/*.erb",
    "./app/helpers/**/*.rb",
    "./app/javascript/**/*.js",
    "./app/components/**/*.{erb,rb}"
  ],
  theme: {
    extend: {
      colors: {
        pitch: {
          900: "#0b1f1a",
          800: "#123126",
          700: "#1a4b38"
        },
        club: {
          navy: "#0a1e4f",
          blue: "#1357d8",
          amber: "#f2b705",
          slate: "#142033"
        }
      },
      fontFamily: {
        display: ["Oswald", "ui-sans-serif", "system-ui"],
        body: ["Barlow", "ui-sans-serif", "system-ui"]
      },
      boxShadow: {
        card: "0 10px 25px -12px rgba(10, 30, 79, 0.45)"
      }
    }
  },
  plugins: []
}
