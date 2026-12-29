// GENERATED from design/simulations/watch.html: do not edit; change the simulator and regenerate.
// The watch simulator's script, whole, as a factory: window.SaunaWatch(env) runs it with the
// caller's document, window, localStorage, performance and requestAnimationFrame, so that a page can
// run it in a part of itself, hidden or shown, on its own clock. Its changes to the text: Barlow's
// numbers in Inconsolata, the watch's own, where the simulator stands in Ubuntu Mono, and the free
// edition called Sauna Lite, as the page calls it. tools/page-watch.py writes it, make check-page checks it.
// SaunaWatch.mount(host, options) fills a <form> (its own radio groups) with the simulator's bench,
// its ids prefixed, and its stylesheet, scoped under .sim and its tokens renamed --sim-*.
"use strict";
window.SaunaWatch = function (env) {
  const { document, window, localStorage, performance, requestAnimationFrame } = env;

// ---------- constants ----------
const W = 454, C = 227;
// The watch's faces, by the Font setting (design.md §5.7, §8): Sauuna draws labels and numbers alike; Barlow
// is Barlow Semi Condensed for labels and Ubuntu Mono, the stand-in for the watch's Inconsolata, for numbers.
const FACES = {
  sauuna: { label: '"Sauuna", sans-serif', mono: '"Sauuna", ui-monospace, monospace' },
  barlow: { label: '"Barlow Semi Condensed", "Arial Narrow", sans-serif', mono: '"Inconsolata", ui-monospace, Menlo, monospace' },
};
let FONT = FACES.sauuna.label, MONO = FACES.sauuna.mono;
function applyFont() { const f = FACES[cfg.font] || FACES.sauuna; FONT = f.label; MONO = f.mono; }
const K = { fg: '#F3F5F7', dim: '#8E98A2', dim2: '#535c65', sel: '#1c2126', track: '#161b1f', heat: '#FF8A3D', cold: '#56C2FF', rest: '#A9B3BC', ok: '#5ED38A', bad: '#FF6B5E' };
const KIND_COLOR = { heat: K.heat, cold: K.cold, rest: K.rest };
const PHASE_LABEL = { heat: 'Sauna', cold: 'Cold', rest: 'Rest' };
// The app's launcher icon, which the activity list shows (tools/launcher_icon.py, drawing 'icon'): the
// three waves of the Sauuna logo in the heat orange at 1.55, on no ground. Each stroke is
// [x1, y1, x2, y2, width] in the icon's 100-unit box, centred on the origin. A copy of the renderer's
// WAVES, which make check-icons holds it to; the heat icon's sign (HEAT_SIGN) is drawn from it too.
const LOGO_WAVES = [[-19.34, 12.15, -17.66, 11.07, 5.18], [-17.66, 11.07, -16.1, 9.99, 5.04], [-16.1, 9.99, -14.79, 8.91, 4.9], [-14.79, 8.91, -13.82, 7.83, 4.76], [-13.82, 7.83, -13.26, 6.75, 4.62], [-13.26, 6.75, -13.16, 5.67, 4.48], [-13.16, 5.67, -13.53, 4.59, 4.34], [-13.53, 4.59, -14.33, 3.51, 4.2], [-14.33, 3.51, -15.5, 2.43, 4.06], [-15.5, 2.43, -16.97, 1.35, 3.92], [-16.97, 1.35, -18.61, 0.27, 3.78], [-18.61, 0.27, -20.31, -0.81, 3.64], [-20.31, -0.81, -21.93, -1.89, 3.5], [-21.93, -1.89, -23.36, -2.97, 3.36], [-23.36, -2.97, -24.49, -4.05, 3.22], [-24.49, -4.05, -25.23, -5.13, 3.08], [-25.23, -5.13, -25.53, -6.21, 2.94], [-25.53, -6.21, -25.36, -7.29, 2.8], [-25.36, -7.29, -24.74, -8.37, 2.66], [-24.74, -8.37, -23.72, -9.45, 2.52], [-23.72, -9.45, -22.37, -10.53, 2.37], [-22.37, -10.53, -20.78, -11.61, 2.23], [-20.78, -11.61, -19.09, -12.69, 2.09], [-19.09, -12.69, -17.42, -13.77, 1.95], [-0.38, 12.15, 1.3, 11.07, 5.18], [1.3, 11.07, 2.86, 9.99, 5.04], [2.86, 9.99, 4.17, 8.91, 4.9], [4.17, 8.91, 5.14, 7.83, 4.76], [5.14, 7.83, 5.7, 6.75, 4.62], [5.7, 6.75, 5.8, 5.67, 4.48], [5.8, 5.67, 5.44, 4.59, 4.34], [5.44, 4.59, 4.63, 3.51, 4.2], [4.63, 3.51, 3.46, 2.43, 4.06], [3.46, 2.43, 1.99, 1.35, 3.92], [1.99, 1.35, 0.35, 0.27, 3.78], [0.35, 0.27, -1.35, -0.81, 3.64], [-1.35, -0.81, -2.97, -1.89, 3.5], [-2.97, -1.89, -4.4, -2.97, 3.36], [-4.4, -2.97, -5.53, -4.05, 3.22], [-5.53, -4.05, -6.27, -5.13, 3.08], [-6.27, -5.13, -6.57, -6.21, 2.94], [-6.57, -6.21, -6.4, -7.29, 2.8], [-6.4, -7.29, -5.78, -8.37, 2.66], [-5.78, -8.37, -4.76, -9.45, 2.52], [-4.76, -9.45, -3.4, -10.53, 2.37], [-3.4, -10.53, -1.82, -11.61, 2.23], [-1.82, -11.61, -0.13, -12.69, 2.09], [-0.13, -12.69, 1.54, -13.77, 1.95], [18.58, 12.15, 20.26, 11.07, 5.18], [20.26, 11.07, 21.82, 9.99, 5.04], [21.82, 9.99, 23.13, 8.91, 4.9], [23.13, 8.91, 24.1, 7.83, 4.76], [24.1, 7.83, 24.66, 6.75, 4.62], [24.66, 6.75, 24.76, 5.67, 4.48], [24.76, 5.67, 24.4, 4.59, 4.34], [24.4, 4.59, 23.6, 3.51, 4.2], [23.6, 3.51, 22.42, 2.43, 4.06], [22.42, 2.43, 20.95, 1.35, 3.92], [20.95, 1.35, 19.31, 0.27, 3.78], [19.31, 0.27, 17.61, -0.81, 3.64], [17.61, -0.81, 15.99, -1.89, 3.5], [15.99, -1.89, 14.56, -2.97, 3.36], [14.56, -2.97, 13.43, -4.05, 3.22], [13.43, -4.05, 12.69, -5.13, 3.08], [12.69, -5.13, 12.39, -6.21, 2.94], [12.39, -6.21, 12.56, -7.29, 2.8], [12.56, -7.29, 13.18, -8.37, 2.66], [13.18, -8.37, 14.2, -9.45, 2.52], [14.2, -9.45, 15.56, -10.53, 2.37], [15.56, -10.53, 17.14, -11.61, 2.23], [17.14, -11.61, 18.83, -12.69, 2.09], [18.83, -12.69, 20.5, -13.77, 1.95]];
const LAUNCHER_SCALE = 1.55;
// The Sauuna logo for dark grounds (wkusnierczyk/sauuna, logo/sauuna-logo-on-dark.svg; all rights reserved, the
// owner's): the wordmark, one stroked path in the ink, and the steam, one filled path in the heat orange, in the
// SVG's viewBox. The app shows it for 3 s when it starts (owner, 2026-12-28).
const LOGO = { box: [269.2, 41.0, 742.2, 347.2], width: 20.91, ink: '#efe9e2', heat: '#f2803f',
  word: 'M373.304 211.915C372.644 208.549 371.095 205.942 368.022 204.297C366.149 203.295 364.044 202.782 361.962 202.438C357.104 201.637 350.131 201.635 344.299 201.635C340.295 201.635 336.291 201.635 332.288 201.635C328.682 201.635 325.076 201.635 321.47 201.635C315.753 201.635 308.893 201.636 304.217 202.211C301.641 202.528 298.989 203.025 296.667 204.237C293.566 205.855 292.02 208.384 291.305 211.749C290.864 213.828 290.766 215.97 290.697 218.086C290.633 220.05 290.633 226.393 290.633 230.547C290.633 232.505 290.633 234.463 290.633 236.422C290.633 239.55 290.634 243.288 290.839 245.867C290.945 247.19 291.099 248.516 291.409 249.808C291.89 251.81 292.758 253.71 294.259 255.154C297.362 258.142 302.45 258.785 306.536 259.111C308.888 259.299 311.249 259.36 313.606 259.404C316.613 259.459 326.06 259.452 332.288 259.459C337.586 259.465 346.353 259.459 348.183 259.48C350.692 259.509 353.202 259.528 355.708 259.65C360.003 259.858 364.773 260.218 368.72 262.094C372.226 263.761 374.418 266.441 375.69 270.079C376.574 272.605 376.944 275.29 377.178 277.945C377.563 282.31 377.564 289.173 377.564 294.744C377.564 297.743 377.564 300.743 377.564 303.742C377.564 311.078 377.556 322.503 377.395 326.063C377.252 329.25 377.025 332.481 376.233 335.584C375.157 339.798 373.105 343.143 369.157 345.175C366.657 346.461 363.847 347.04 361.081 347.397C356.233 348.024 349.685 348.025 344.045 348.025C340.126 348.025 336.207 348.025 332.288 348.025C327.935 348.025 323.583 348.025 319.231 348.025C313.008 348.025 305.247 348.005 300.033 346.794C297.692 346.251 295.381 345.404 293.445 343.947C289.74 341.158 288.318 336.704 287.705 332.28M420.348 218.964C421.454 212.081 424.107 206.821 430.849 204.15C434.326 202.773 438.117 202.305 441.818 202.021C444.002 201.853 446.192 201.782 448.381 201.728C452.072 201.635 463.769 201.635 471.463 201.635C473.894 201.635 476.326 201.635 478.758 201.635C486.281 201.635 496.44 201.638 501.493 202.051C505.135 202.348 508.862 202.838 512.27 204.228C518.293 206.684 520.996 211.229 522.29 217.414C522.919 220.417 523.155 223.494 523.309 226.551C523.453 229.418 523.476 232.29 523.51 235.16C523.536 237.252 523.536 247.281 523.536 253.342L523.536 348.025L471.463 348.025M523.536 303.742L523.536 269.616C523.536 269.097 523.536 268.579 523.536 268.06C523.536 267.745 523.536 267.431 523.536 267.117C523.536 266.889 523.536 266.661 523.536 266.433C523.536 264.817 523.532 262.3 522.949 261.157C522.652 260.574 522.147 260.182 521.539 259.958C520.199 259.463 517.283 259.459 515.334 259.459C515.066 259.459 514.799 259.459 514.531 259.459C514.161 259.459 513.791 259.459 513.422 259.459C512.812 259.459 512.202 259.459 511.592 259.459L471.463 259.459C467.321 259.459 463.18 259.459 459.039 259.459C457.887 259.459 456.736 259.459 455.585 259.459C453.074 259.459 450.561 259.492 448.051 259.545C443.59 259.639 439.072 259.787 434.678 260.628C432.102 261.122 429.525 261.88 427.263 263.24C423.41 265.556 421.481 269.157 420.524 273.452C419.39 278.535 419.39 286.677 419.39 293.177C419.39 296.698 419.39 300.22 419.39 303.742C419.39 307.264 419.39 310.785 419.39 314.307C419.39 320.806 419.39 328.949 420.524 334.032C421.481 338.327 423.41 341.928 427.263 344.244C429.525 345.604 432.102 346.362 434.678 346.856C439.072 347.697 443.59 347.845 448.051 347.939C450.561 347.992 453.074 348.025 455.585 348.025C456.736 348.025 457.887 348.025 459.039 348.025C463.18 348.025 467.321 348.025 471.463 348.025L511.592 348.025C512.202 348.025 512.812 348.025 513.422 348.025C513.791 348.025 514.161 348.025 514.531 348.025C514.799 348.025 515.066 348.025 515.334 348.025C517.283 348.025 520.199 348.021 521.539 347.526C522.147 347.302 522.652 346.91 522.949 346.327C523.532 345.184 523.536 342.667 523.536 341.051C523.536 340.823 523.536 340.595 523.536 340.367C523.536 340.053 523.536 339.738 523.536 339.424C523.536 338.905 523.536 338.386 523.536 337.868L523.536 303.742ZM565.361 179.885L565.361 253.08C565.361 258.902 565.361 264.723 565.361 270.544C565.361 272.162 565.361 273.781 565.361 275.399C565.361 278.928 565.396 282.46 565.45 285.989C565.548 292.256 565.695 298.57 566.571 304.786C566.999 307.816 567.608 310.848 568.673 313.725C570.326 318.19 572.991 321.762 577.402 323.77C579.537 324.742 581.847 325.274 584.16 325.606C588.823 326.274 594.915 326.276 600.249 326.276C603.893 326.276 607.537 326.276 611.181 326.276L646.492 326.276C647.029 326.276 647.565 326.276 648.102 326.276C648.427 326.276 648.753 326.276 649.078 326.276C650.782 326.276 653.162 326.272 654.424 325.851C655.008 325.656 655.525 325.321 655.887 324.816C656.541 323.904 656.693 322.682 656.799 321.597C656.992 319.642 657.001 313.451 657.001 309.487L657.002 253.08M657.002 179.885L657.002 326.276L611.181 326.276M609.405 223.384L609.405 296.579C609.405 302.4 609.405 308.222 609.405 314.043C609.405 315.661 609.405 317.279 609.405 318.898C609.405 322.427 609.439 325.959 609.494 329.488C609.591 335.755 609.739 342.068 610.615 348.285C611.042 351.315 611.652 354.347 612.717 357.223C614.37 361.689 617.034 365.261 621.446 367.269C623.581 368.241 625.89 368.773 628.204 369.105C632.867 369.773 638.959 369.774 644.293 369.774C647.937 369.774 651.581 369.774 655.225 369.774L690.535 369.774C691.072 369.774 691.609 369.774 692.146 369.774C692.471 369.774 692.796 369.774 693.122 369.774C694.825 369.774 697.206 369.771 698.468 369.35C699.052 369.155 699.569 368.819 699.93 368.315C700.584 367.403 700.736 366.181 700.843 365.096C701.035 363.14 701.045 356.95 701.045 352.985L701.045 296.579M701.045 223.384L701.045 369.774L655.225 369.774M742.871 348.025L742.871 201.635L794.944 201.635M742.871 274.83L742.872 218.424C742.872 214.523 742.88 208.49 743.079 206.519C743.188 205.44 743.349 204.255 743.963 203.331C744.372 202.717 744.984 202.32 745.679 202.097C747.106 201.638 749.898 201.635 751.876 201.635C752.246 201.635 752.615 201.635 752.985 201.635C753.595 201.635 754.205 201.635 754.815 201.635L794.944 201.635C799.085 201.635 803.227 201.635 807.368 201.635C813.696 201.635 821.033 201.636 826.454 202.412C828.974 202.773 831.489 203.337 833.833 204.348C839.234 206.677 842.268 210.893 844.066 216.37C845.345 220.267 845.923 224.374 846.294 228.446C847.016 236.367 847.017 247.751 847.017 257.366C847.017 263.188 847.017 269.009 847.017 274.83L847.017 348.025M889.801 218.964C890.908 212.081 893.56 206.821 900.303 204.15C903.779 202.773 907.57 202.305 911.272 202.021C913.455 201.853 915.645 201.782 917.834 201.728C921.525 201.635 933.222 201.635 940.916 201.635C943.348 201.635 945.779 201.635 948.211 201.635C955.734 201.635 965.893 201.638 970.947 202.051C974.588 202.348 978.315 202.838 981.723 204.228C987.746 206.684 990.449 211.229 991.744 217.414C992.372 220.417 992.608 223.494 992.762 226.551C992.907 229.418 992.929 232.29 992.964 235.16C992.989 237.252 992.989 247.281 992.989 253.342L992.989 348.025L940.916 348.025M992.989 303.742L992.989 269.616C992.989 269.097 992.989 268.579 992.989 268.06C992.989 267.745 992.989 267.431 992.989 267.117C992.989 266.889 992.989 266.661 992.989 266.433C992.989 264.817 992.986 262.3 992.403 261.157C992.105 260.574 991.6 260.182 990.992 259.958C989.652 259.463 986.736 259.459 984.788 259.459C984.52 259.459 984.252 259.459 983.984 259.459C983.614 259.459 983.245 259.459 982.875 259.459C982.265 259.459 981.655 259.459 981.045 259.459L940.916 259.459C936.774 259.459 932.633 259.459 928.492 259.459C927.34 259.459 926.189 259.459 925.038 259.459C922.527 259.459 920.014 259.492 917.504 259.545C913.043 259.639 908.525 259.787 904.131 260.628C901.555 261.122 898.978 261.88 896.716 263.24C892.863 265.556 890.935 269.157 889.977 273.452C888.843 278.535 888.843 286.677 888.843 293.177C888.843 296.698 888.843 300.22 888.843 303.742C888.843 307.264 888.843 310.785 888.843 314.307C888.843 320.806 888.843 328.949 889.977 334.032C890.935 338.327 892.863 341.928 896.716 344.244C898.978 345.604 901.555 346.362 904.131 346.856C908.525 347.697 913.043 347.845 917.504 347.939C920.014 347.992 922.527 348.025 925.038 348.025C926.189 348.025 927.34 348.025 928.492 348.025C932.633 348.025 936.774 348.025 940.916 348.025L981.045 348.025C981.655 348.025 982.265 348.025 982.875 348.025C983.245 348.025 983.614 348.025 983.984 348.025C984.252 348.025 984.52 348.025 984.788 348.025C986.736 348.025 989.652 348.021 990.992 347.526C991.6 347.302 992.105 346.91 992.403 346.327C992.986 345.184 992.989 342.667 992.989 341.051C992.989 340.823 992.989 340.595 992.989 340.367C992.989 340.053 992.989 339.738 992.989 339.424C992.989 338.905 992.989 338.386 992.989 337.868L992.989 303.742Z',
  steam: 'M581.025 142.033C582.693 140.906 584.393 139.758 586.068 138.588C587.743 137.418 589.394 136.226 590.974 135.001C592.554 133.776 594.063 132.518 595.46 131.203C596.858 129.888 598.146 128.515 599.276 127.036C600.406 125.557 601.381 123.966 602.094 122.228C602.807 120.49 603.245 118.595 603.287 116.681C603.329 114.768 602.971 112.866 602.318 111.144C601.664 109.423 600.737 107.877 599.656 106.468C598.575 105.059 597.337 103.778 595.984 102.562C594.631 101.346 593.162 100.195 591.605 99.075C590.048 97.956 588.405 96.869 586.713 95.799C585.021 94.73 583.281 93.679 581.542 92.641C579.802 91.602 578.063 90.577 576.377 89.563C574.692 88.549 573.06 87.547 571.535 86.56C570.011 85.573 568.594 84.602 567.336 83.657C566.077 82.712 564.978 81.793 564.077 80.922C563.176 80.052 562.476 79.232 561.978 78.498C561.481 77.763 561.185 77.123 561.024 76.556C560.863 75.989 560.822 75.489 560.888 74.918C560.955 74.347 561.142 73.693 561.528 72.92C561.913 72.148 562.499 71.267 563.293 70.322C564.088 69.377 565.088 68.369 566.255 67.33C567.422 66.291 568.756 65.221 570.202 64.134C571.649 63.048 573.21 61.944 574.826 60.831C576.443 59.718 578.115 58.594 579.787 57.463C581.459 56.331 583.129 55.191 584.743 54.043C585.959 53.179 586.268 51.504 585.44 50.263C584.612 49.022 582.948 48.663 581.682 49.453C580.061 50.465 578.363 51.484 576.64 52.509C574.917 53.535 573.17 54.567 571.451 55.608C569.731 56.649 568.04 57.698 566.423 58.761C564.807 59.824 563.265 60.901 561.837 62.005C560.408 63.109 559.093 64.24 557.921 65.426C556.75 66.612 555.72 67.856 554.88 69.203C554.041 70.551 553.393 72.012 553.039 73.575C552.684 75.138 552.639 76.793 552.918 78.403C553.196 80.013 553.784 81.567 554.586 83.023C555.388 84.48 556.4 85.849 557.561 87.16C558.722 88.472 560.034 89.729 561.455 90.956C562.876 92.183 564.407 93.379 566.003 94.557C567.599 95.735 569.26 96.895 570.934 98.041C572.608 99.186 574.295 100.317 575.939 101.434C577.583 102.55 579.184 103.651 580.682 104.73C582.181 105.81 583.577 106.868 584.814 107.888C586.051 108.908 587.127 109.89 587.996 110.799C588.865 111.708 589.524 112.542 589.966 113.239C590.408 113.936 590.632 114.484 590.734 114.87C590.837 115.256 590.84 115.479 590.807 115.731C590.774 115.983 590.693 116.291 590.442 116.762C590.192 117.234 589.764 117.855 589.11 118.578C588.456 119.3 587.581 120.12 586.514 120.989C585.446 121.859 584.189 122.779 582.793 123.726C581.396 124.673 579.86 125.648 578.241 126.642C576.622 127.635 574.919 128.647 573.188 129.676C569.641 131.784 568.536 136.405 570.746 139.889C572.955 143.373 577.606 144.343 581.025 142.033ZM637.301 142.033C638.97 140.906 640.669 139.758 642.344 138.588C644.02 137.418 645.671 136.226 647.251 135.001C648.83 133.776 650.339 132.518 651.737 131.203C653.135 129.888 654.423 128.515 655.552 127.036C656.682 125.557 657.657 123.966 658.371 122.228C659.084 120.49 659.522 118.595 659.564 116.681C659.606 114.768 659.247 112.866 658.594 111.144C657.941 109.423 657.013 107.877 655.932 106.468C654.851 105.059 653.613 103.778 652.261 102.562C650.908 101.346 649.438 100.195 647.881 99.075C646.325 97.956 644.681 96.869 642.989 95.799C641.297 94.73 639.558 93.679 637.818 92.641C636.079 91.602 634.34 90.577 632.654 89.563C630.968 88.549 629.336 87.547 627.812 86.56C626.287 85.573 624.87 84.602 623.612 83.657C622.354 82.712 621.255 81.793 620.354 80.922C619.453 80.052 618.752 79.232 618.255 78.498C617.757 77.763 617.462 77.123 617.301 76.556C617.14 75.989 617.098 75.489 617.165 74.918C617.231 74.347 617.419 73.693 617.804 72.92C618.189 72.148 618.775 71.267 619.57 70.322C620.364 69.377 621.364 68.369 622.531 67.33C623.699 66.291 625.032 65.221 626.479 64.134C627.926 63.048 629.486 61.944 631.103 60.831C632.719 59.718 634.392 58.594 636.064 57.463C637.735 56.331 639.405 55.191 641.02 54.043C642.236 53.179 642.544 51.504 641.717 50.263C640.889 49.022 639.224 48.663 637.959 49.453C636.338 50.465 634.639 51.484 632.916 52.509C631.194 53.535 629.447 54.567 627.727 55.608C626.008 56.649 624.316 57.698 622.7 58.761C621.083 59.824 619.542 60.901 618.113 62.005C616.685 63.109 615.369 64.24 614.198 65.426C613.026 66.612 611.996 67.856 611.157 69.203C610.317 70.551 609.669 72.012 609.315 73.575C608.961 75.138 608.916 76.793 609.194 78.403C609.472 80.013 610.061 81.567 610.863 83.023C611.664 84.48 612.677 85.849 613.838 87.16C614.999 88.472 616.311 89.729 617.732 90.956C619.153 92.183 620.684 93.379 622.279 94.557C623.875 95.735 625.536 96.895 627.21 98.041C628.884 99.186 630.572 100.317 632.216 101.434C633.86 102.55 635.46 103.651 636.959 104.73C638.457 105.81 639.854 106.868 641.09 107.888C642.327 108.908 643.404 109.89 644.273 110.799C645.142 111.708 645.8 112.542 646.242 113.239C646.685 113.936 646.908 114.484 647.011 114.87C647.113 115.256 647.117 115.479 647.084 115.731C647.051 115.983 646.969 116.291 646.719 116.762C646.469 117.234 646.04 117.855 645.386 118.578C644.732 119.3 643.857 120.12 642.79 120.989C641.723 121.859 640.466 122.779 639.069 123.726C637.672 124.673 636.137 125.648 634.518 126.642C632.898 127.635 631.196 128.647 629.464 129.676C625.917 131.784 624.813 136.405 627.022 139.889C629.232 143.373 633.883 144.343 637.301 142.033ZM693.578 142.033C695.247 140.906 696.946 139.758 698.621 138.588C700.296 137.418 701.947 136.226 703.527 135.001C705.107 133.776 706.616 132.518 708.013 131.203C709.411 129.888 710.699 128.515 711.829 127.036C712.959 125.557 713.934 123.966 714.647 122.228C715.36 120.49 715.798 118.595 715.84 116.681C715.882 114.768 715.524 112.866 714.871 111.144C714.217 109.423 713.29 107.877 712.209 106.468C711.128 105.059 709.89 103.778 708.537 102.562C707.184 101.346 705.715 100.195 704.158 99.075C702.601 97.956 700.958 96.869 699.266 95.799C697.574 94.73 695.834 93.679 694.095 92.641C692.355 91.602 690.616 90.577 688.93 89.563C687.245 88.549 685.613 87.547 684.088 86.56C682.564 85.573 681.147 84.602 679.889 83.657C678.63 82.712 677.531 81.793 676.63 80.922C675.729 80.052 675.029 79.232 674.531 78.498C674.034 77.763 673.738 77.123 673.577 76.556C673.416 75.989 673.375 75.489 673.441 74.918C673.508 74.347 673.695 73.693 674.081 72.92C674.466 72.148 675.052 71.267 675.846 70.322C676.641 69.377 677.641 68.369 678.808 67.33C679.975 66.291 681.309 65.221 682.755 64.134C684.202 63.048 685.763 61.944 687.379 60.831C688.996 59.718 690.668 58.594 692.34 57.463C694.012 56.331 695.682 55.191 697.296 54.043C698.512 53.179 698.821 51.504 697.993 50.263C697.165 49.022 695.501 48.663 694.235 49.453C692.614 50.465 690.916 51.484 689.193 52.509C687.47 53.535 685.723 54.567 684.004 55.608C682.284 56.649 680.593 57.698 678.976 58.761C677.36 59.824 675.818 60.901 674.39 62.005C672.962 63.109 671.646 64.24 670.474 65.426C669.303 66.612 668.273 67.856 667.433 69.203C666.594 70.551 665.946 72.012 665.592 73.575C665.237 75.138 665.192 76.793 665.471 78.403C665.749 80.013 666.337 81.567 667.139 83.023C667.941 84.48 668.953 85.849 670.114 87.16C671.275 88.472 672.587 89.729 674.008 90.956C675.429 92.183 676.96 93.379 678.556 94.557C680.152 95.735 681.813 96.895 683.487 98.041C685.161 99.186 686.848 100.317 688.492 101.434C690.136 102.55 691.737 103.651 693.235 104.73C694.734 105.81 696.13 106.868 697.367 107.888C698.604 108.908 699.68 109.89 700.549 110.799C701.418 111.708 702.077 112.542 702.519 113.239C702.961 113.936 703.185 114.484 703.287 114.87C703.39 115.256 703.393 115.479 703.36 115.731C703.327 115.983 703.246 116.291 702.995 116.762C702.745 117.234 702.317 117.855 701.663 118.578C701.009 119.3 700.134 120.12 699.067 120.989C697.999 121.859 696.742 122.779 695.346 123.726C693.949 124.673 692.413 125.648 690.794 126.642C689.175 127.635 687.472 128.647 685.741 129.676C682.194 131.784 681.089 136.405 683.299 139.889C685.508 143.373 690.159 144.343 693.578 142.033Z' };
const SPLASH_MS = 3000;
// The wordmark's ink, top and bottom in the viewBox (its path's extent and half its stroke), which the splash
// centres: the steam weighs little, and centring the whole logo makes it sit low (owner, 2026-12-28).
const LOGO_TEXT = [169.43, 380.23];
// The heat icon's sign: the same waves, laid out as the development build's launcher icon (drawing
// 'dev': at 1.20 on a disc of radius 48), so 1.20 x 100 / 48 hundredths of the disc's radius a unit.
// Every three strokes of a wave are merged into one, from the first's start to the third's end at
// their mean width: 8 a wave, 24 in all, as few draw calls as the watch can spend on every frame
// while staying within about half a pixel of the curve. Whole hundredths, [x1, y1, x2, y2, width] in turn: the
// watch's Icons.HEAT_SIGN, which tools/launcher_icon.py writes from WAVES and make golden pins.
const HEAT_SIGN = (() => {
  const k = 1.2 * 100 / 48, out = [];
  for (let i = 0; i < LOGO_WAVES.length; i += 3) {
    const group = LOGO_WAVES.slice(i, i + 3), last = group[group.length - 1];
    const width = group.reduce((sum, s) => sum + s[4], 0) / group.length;
    out.push(...[group[0][0], group[0][1], last[2], last[3], width].map(v => Math.round(v * k)));
  }
  return out;
})();
const NEXT_PHASE = { heat: 'cold', cold: 'rest', rest: 'heat' };
const MENU_HOLD_MS = 1000;
// Garmin's zone colours: 1 grey, 2 blue, 3 green, 4 orange, 5 red. Index 0 is below zone 1.
const ZONE_RING = ['#5d666e', '#A3ADB6', '#3FA9F5', '#5ED38A', '#FF9F2E', '#FF4D4D'];
const ZONE_TEXT = ['#F3F5F7', '#A3ADB6', '#3FA9F5', '#5ED38A', '#FF9F2E', '#FF4D4D'];
const ZONE_PCT = [0.5, 0.6, 0.7, 0.8, 0.9];
// Heat response: plateau as a fraction of the reserve (max HR − rest) and how fast HR climbs.
// Strong overshoots max HR, so it crosses the zone 5 floor in about 8 minutes and the ceiling in about 13.
const RESPONSE = { mild: { gain: 0.52, tau: 480 }, typical: { gain: 0.65, tau: 420 }, strong: { gain: 1.08, tau: 300 } };
// Read at each frame, so that a change of the setting takes effect while the page is open.
const REDUCED = window.matchMedia ? window.matchMedia('(prefers-reduced-motion: reduce)') : { matches: false };
// Tracker phases have no planned length; one ring turn is this long until the phase runs over, then the ring rescales.
const REF_LEN = { heat: 15 * 60, cold: 3 * 60, rest: 15 * 60 };
const START_ANGLE = 55;
// What Garmin rates the watch for, °C: 45 for the owner's (epix Pro, fēnix 7X), 50 or 60 for some others.
const RATED_MAX = 45;

const KEYCODE = { LIGHT: 'KEY_LIGHT', UP: 'KEY_UP', DOWN: 'KEY_DOWN', START: 'KEY_ENTER', BACK: 'KEY_ESC' };
const BTN_ANGLE = { LIGHT: 305, UP: 262, DOWN: 222, START: 55, BACK: 125 };
const BTN_KEYS = { LIGHT: ['Q'], UP: ['↑', 'W'], DOWN: ['↓', 'S'], START: ['Enter', 'O'], BACK: ['Esc', 'L'] };
const KEYMAP = { q: 'LIGHT', w: 'UP', s: 'DOWN', o: 'START', l: 'BACK', arrowup: 'UP', arrowdown: 'DOWN', enter: 'START', escape: 'BACK', backspace: 'BACK' };

// ---------- settings ----------
const STORE = 'sauna-watch-sim-v1';
const cfg = { speed: '10', wear: 'wrist', maxHr: 175, response: 'typical', warnAt: 'z5', warnBpm: 165, zoneBar: 'cumulative', layout: 'large', noticed: false,
  edition: 'lite', zoneSource: 'watch', ownMax: 0, saunaType: 'finnish', saunaTemp: 85, recordAs: 'generic', listed: [0, 1, 2, 3, 4], font: 'sauuna' };
try { Object.assign(cfg, JSON.parse(localStorage.getItem(STORE) || '{}')); } catch (_) {}
function saveCfg() { try { localStorage.setItem(STORE, JSON.stringify(cfg)); } catch (_) {} }
// ---------- editions ----------
// Lite fixes most settings at their defaults and records nothing; Premium opens the settings and records the
// session as a Garmin activity (design.md §8, §13.1, §20.2). A value Lite does not offer reads as its default.
// Sauna Demo (#53, owner, 2026-12-28): a third app, public, that shows Premium's screens and settings on
// made-up data. It reads no sensors (the heart rate and the temperature are the model's, as everywhere in this
// page), records nothing (pause offers Resume and End, as Lite's), shows no notice of what the watch is rated
// for (it is not worn in a sauna), and plays at DEMO_SPEED, so that a program passes in a few minutes.
function demo() { return cfg.edition === 'demo'; }
const DEMO_SPEED = 20;
function premium() { return cfg.edition === 'premium' || demo(); }
function records() { return cfg.edition === 'premium'; }
function warnAt() { return cfg.warnAt === 'custom' && !premium() ? 'z5' : cfg.warnAt; }
function zoneBarOf() { return premium() ? cfg.zoneBar : 'cumulative'; }
// The maximum the zones are shares of: the profile's (cfg.maxHr, the simulated person's), or in Premium one of
// the wearer's own.
function zoneMax() { return premium() && cfg.zoneSource === 'max' && cfg.ownMax ? cfg.ownMax : cfg.maxHr; }
function cutoffs() { return ZONE_PCT.map(p => Math.round(p * zoneMax())); }
function zoneOf(h) { const c = cutoffs(); let z = 0; for (let i = 0; i < 5; i++) if (h >= c[i]) z = i + 1; return z; }
function warnLevel() {
  const at = warnAt();
  if (at === 'z5') return cutoffs()[4];
  if (at === 'max') return zoneMax();
  if (at === 'custom') return cfg.warnBpm;
  return null;
}

// The settings menu on the watch, the system's Menu2: one row per setting of the edition, its value under its
// name, START steps to the next value (design.md §8). Numbers step by five through the usual part of their range.
function stepAfter(v, lo, hi, by, zero) {
  if (v < lo) return lo;
  const n = (Math.floor(v / by) + 1) * by;
  return n > hi ? (zero ? 0 : lo) : n;
}
const SETTINGS = {
  wear: { label: 'Watch', values: { wrist: 'On the wrist', strap: 'Off the wrist, chest strap' } },
  zoneSource: { label: 'Heart rate zones', values: { watch: 'From Garmin Connect', max: 'From the max heart rate' } },
  ownMax: { label: 'Max heart rate', step: v => stepAfter(v, 140, 210, 5, true), show: v => (v ? `${v} bpm` : demo() ? "The demo person's" : 'From Garmin Connect') },
  warnAt: { label: 'Warn at', values: { off: 'Off', z5: 'Zone 5', max: 'Max heart rate', custom: 'A level of your own' } },
  warnBpm: { label: 'Your own warning level', step: v => stepAfter(v, 120, 200, 5, false), show: v => `${v} bpm` },
  zoneBar: { label: 'Zones in the summary', values: { cumulative: 'Time in each zone', timeline: 'Timeline', both: 'Both' } },
  layout: { label: 'Running screen', values: { large: 'Large', packed: 'Packed' } },
  saunaType: { label: 'Your usual sauna', values: { finnish: 'Finnish', loyly: 'Finnish, löyly', steam: 'Steam', infrared: 'Infrared' } },
  saunaTemp: { label: 'Its temperature', step: v => stepAfter(v, 40, 110, 5, false), show: v => `${v}°C` },
  recordAs: { label: 'Record as', values: { generic: 'Other', cardio: 'Cardio' } },
  font: { label: 'Font', values: { sauuna: 'Sauuna', barlow: 'Barlow' } },
  programs: { label: 'Programs', show: () => `${listedPrograms().length} of ${LIBRARY.length}` },
  about: { label: 'About' },
};
function menuRows() {
  return premium()
    ? ['wear', 'layout', 'zoneSource', 'ownMax', 'warnAt', 'warnBpm', 'zoneBar', 'saunaType', 'saunaTemp', 'recordAs', 'font', 'programs', 'about']
    : ['wear', 'layout', 'warnAt', 'font', 'about'];
}
// The demo's menu: Premium's, less what only a recording uses and the chest strap it cannot read.
function shownRows() {
  return demo() ? menuRows().filter(k => k !== 'recordAs' && k !== 'wear') : menuRows();
}
// Lite's Warn at offers no level of your own.
function choicesOf(key) {
  const all = Object.keys(SETTINGS[key].values);
  return key === 'warnAt' && !premium() ? all.filter(v => v !== 'custom') : all;
}
function shownOf(key) {
  const d = SETTINGS[key];
  // The demo's zones are its made-up person's, not Garmin Connect's.
  if (demo() && key === 'zoneSource' && cfg.zoneSource === 'watch') return "The demo person's";
  if (d.values) return d.values[key === 'warnAt' ? warnAt() : cfg[key]];
  return d.show ? d.show(cfg[key]) : null;
}
// What START does on a row: steps it, or says what it opens.
function stepSetting(key) {
  const d = SETTINGS[key];
  if (d.values) {
    const all = choicesOf(key), now = key === 'warnAt' ? warnAt() : cfg[key];
    cfg[key] = all[(all.indexOf(now) + 1) % all.length];
  } else {
    cfg[key] = d.step(cfg[key]);
  }
  saveCfg();
  return `${d.label}: ${shownOf(key)}`;
}

// ---------- program generator ----------
function mulberry(a) {
  return () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
}
function genPrograms(seed) {
  const r = mulberry(seed);
  const ri = (a, b) => a + Math.floor(r() * (b - a + 1));
  const pick = a => a[Math.floor(r() * a.length)];
  const step = kind => (label, min, detail) => ({ kind, label, dur: Math.round(min * 60), detail });
  const heat = step('heat'), cold = step('cold');
  const rest = (min, detail = 'Room air') => ({ kind: 'rest', label: 'Rest', dur: Math.round(min * 60), detail });
  const T = [
    () => { const s = ri(10, 15), t = ri(80, 90), c = ri(2, 6) / 2, w = ri(4, 10), z = ri(10, 15);
      return { name: pick(['Classic Finnish', 'Evening rounds', 'Three by Finnish']), rounds: ri(3, 4), round: () => [heat('Sauna', s, `${t}°C · Finnish`), cold('Plunge', c, `${w}°C water`), rest(z)] }; },
    () => { const s = ri(6, 8), t = ri(85, 95), c = ri(2, 4) / 2, w = ri(3, 8);
      return { name: pick(['Contrast sprint', 'Quick contrast', 'Hot-cold ladder']), rounds: ri(4, 6), round: () => [heat('Sauna', s, `${t}°C · Finnish`), cold('Plunge', c, `${w}°C water`), rest(1, 'Transition')] }; },
    () => { const s = ri(8, 10), t = ri(70, 75), c = ri(1, 2) / 2, w = ri(14, 18), z = ri(12, 15);
      return { name: pick(['Gentle start', 'First timer', 'Easy evening']), rounds: 2, round: () => [heat('Sauna', s, `${t}°C · Finnish`), cold('Cold shower', c, `${w}°C water`), rest(z)] }; },
    () => { const b = ri(7, 9), inc = ri(3, 4), t = ri(84, 90), c = ri(4, 6) / 2, w = ri(4, 8), z = ri(10, 12);
      return { name: pick(['Heat ladder', 'Löyly build', 'Rising rounds']), rounds: 3, round: i => [heat('Sauna', b + i * inc, `${t + i * 3}°C · löyly`), cold('Plunge', c, `${w}°C water`), rest(z)] }; },
    () => { const s = ri(20, 25), t = ri(50, 60), z = ri(8, 12);
      return { name: pick(['Infrared unwind', 'Slow infrared']), rounds: 2, round: () => [heat('Infrared', s, `${t}°C · infrared`), cold('Cold shower', 1, '18°C water'), rest(z)] }; },
    () => { const s = ri(10, 15), c = ri(2, 4) / 2, w = ri(8, 12), z = ri(8, 10);
      return { name: pick(['Steam and plunge', 'Hammam rounds']), rounds: 3, round: () => [heat('Steam', s, '46°C · 100% RH'), cold('Plunge', c, `${w}°C water`), rest(z)] }; },
  ];
  const order = [...T.keys()];
  for (let i = order.length - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [order[i], order[j]] = [order[j], order[i]]; }
  return order.slice(0, ri(3, 5)).map(k => {
    const p = T[k]();
    const steps = [];
    for (let i = 0; i < p.rounds; i++) for (const s of p.round(i)) steps.push(Object.assign(s, { round: i + 1 }));
    if (steps[steps.length - 1].detail === 'Transition') steps.pop();
    return { name: p.name, rounds: p.rounds, steps, total: steps.reduce((a, s) => a + s.dur, 0) };
  });
}
// genPrograms makes the golden values' program (tools/make-golden.mjs). The watch lists the built-in
// library: the first five in Lite, which has no others, and in Premium those of the ten the wearer
// switched on, up to eight, in the library's order (design.md §8, §10.5).
// BEGIN built-in programs -- GENERATED by tools/make-programs.py (make programs) from programs/*.json. Do not edit.
const BUILTINS = [
  { name: "Classic Finnish", steps: [
    ["heat", 720, 1, "Sauna", "85°C · Finnish", 85],
    ["cold", 90, 1, "Plunge", "8°C water", 8],
    ["rest", 720, 1, "Rest", "Room air", null],
    ["heat", 720, 2, "Sauna", "85°C · Finnish", 85],
    ["cold", 90, 2, "Plunge", "8°C water", 8],
    ["rest", 720, 2, "Rest", "Room air", null],
    ["heat", 720, 3, "Sauna", "85°C · Finnish", 85],
    ["cold", 90, 3, "Plunge", "8°C water", 8],
    ["rest", 720, 3, "Rest", "Room air", null]
  ] },
  { name: "First timer", steps: [
    ["heat", 480, 1, "Sauna", "70°C · Finnish", 70],
    ["cold", 60, 1, "Cold shower", "16°C water", 16],
    ["rest", 720, 1, "Rest", "Room air", null],
    ["heat", 480, 2, "Sauna", "70°C · Finnish", 70],
    ["cold", 60, 2, "Cold shower", "16°C water", 16],
    ["rest", 720, 2, "Rest", "Room air", null]
  ] },
  { name: "Quick contrast", steps: [
    ["heat", 420, 1, "Sauna", "90°C · Finnish", 90],
    ["cold", 60, 1, "Plunge", "8°C water", 8],
    ["rest", 60, 1, "Rest", "Transition", null],
    ["heat", 420, 2, "Sauna", "90°C · Finnish", 90],
    ["cold", 60, 2, "Plunge", "8°C water", 8],
    ["rest", 60, 2, "Rest", "Transition", null],
    ["heat", 420, 3, "Sauna", "90°C · Finnish", 90],
    ["cold", 60, 3, "Plunge", "8°C water", 8],
    ["rest", 60, 3, "Rest", "Transition", null],
    ["heat", 420, 4, "Sauna", "90°C · Finnish", 90],
    ["cold", 60, 4, "Plunge", "8°C water", 8]
  ] },
  { name: "Heat ladder", steps: [
    ["heat", 480, 1, "Sauna", "84°C · löyly", 84],
    ["cold", 120, 1, "Plunge", "6°C water", 6],
    ["rest", 600, 1, "Rest", "Room air", null],
    ["heat", 660, 2, "Sauna", "87°C · löyly", 87],
    ["cold", 120, 2, "Plunge", "6°C water", 6],
    ["rest", 600, 2, "Rest", "Room air", null],
    ["heat", 840, 3, "Sauna", "90°C · löyly", 90],
    ["cold", 120, 3, "Plunge", "6°C water", 6],
    ["rest", 600, 3, "Rest", "Room air", null]
  ] },
  { name: "Infrared unwind", steps: [
    ["heat", 1200, 1, "Infrared", "55°C · infrared", 55],
    ["cold", 60, 1, "Cold shower", "18°C water", 18],
    ["rest", 600, 1, "Rest", "Room air", null],
    ["heat", 1200, 2, "Infrared", "55°C · infrared", 55],
    ["cold", 60, 2, "Cold shower", "18°C water", 18],
    ["rest", 600, 2, "Rest", "Room air", null]
  ] },
  { name: "Steam and plunge", steps: [
    ["heat", 720, 1, "Steam", "46°C · steam", 46],
    ["cold", 90, 1, "Plunge", "10°C water", 10],
    ["rest", 480, 1, "Rest", "Room air", null],
    ["heat", 720, 2, "Steam", "46°C · steam", 46],
    ["cold", 90, 2, "Plunge", "10°C water", 10],
    ["rest", 480, 2, "Rest", "Room air", null],
    ["heat", 720, 3, "Steam", "46°C · steam", 46],
    ["cold", 90, 3, "Plunge", "10°C water", 10],
    ["rest", 480, 3, "Rest", "Room air", null]
  ] },
  { name: "Löyly rounds", steps: [
    ["heat", 600, 1, "Sauna", "80°C · löyly", 80],
    ["cold", 60, 1, "Plunge", "10°C water", 10],
    ["rest", 600, 1, "Rest", "Room air", null],
    ["heat", 600, 2, "Sauna", "80°C · löyly", 80],
    ["cold", 60, 2, "Plunge", "10°C water", 10],
    ["rest", 600, 2, "Rest", "Room air", null],
    ["heat", 600, 3, "Sauna", "80°C · löyly", 80],
    ["cold", 60, 3, "Plunge", "10°C water", 10],
    ["rest", 600, 3, "Rest", "Room air", null],
    ["heat", 600, 4, "Sauna", "80°C · löyly", 80],
    ["cold", 60, 4, "Plunge", "10°C water", 10],
    ["rest", 600, 4, "Rest", "Room air", null]
  ] },
  { name: "Slow evening", steps: [
    ["heat", 900, 1, "Sauna", "75°C · Finnish", 75],
    ["cold", 60, 1, "Cold shower", "14°C water", 14],
    ["rest", 900, 1, "Rest", "Room air", null],
    ["heat", 900, 2, "Sauna", "75°C · Finnish", 75],
    ["cold", 60, 2, "Cold shower", "14°C water", 14],
    ["rest", 900, 2, "Rest", "Room air", null],
    ["heat", 900, 3, "Sauna", "75°C · Finnish", 75],
    ["cold", 60, 3, "Cold shower", "14°C water", 14],
    ["rest", 900, 3, "Rest", "Room air", null]
  ] },
  { name: "Short break", steps: [
    ["heat", 600, 1, "Sauna", "85°C · Finnish", 85],
    ["cold", 60, 1, "Cold shower", "15°C water", 15],
    ["rest", 300, 1, "Rest", "Room air", null],
    ["heat", 600, 2, "Sauna", "85°C · Finnish", 85],
    ["cold", 60, 2, "Cold shower", "15°C water", 15],
    ["rest", 300, 2, "Rest", "Room air", null]
  ] },
  { name: "Heat and rest", steps: [
    ["heat", 600, 1, "Sauna", "80°C · Finnish", 80],
    ["rest", 600, 1, "Rest", "Room air", null],
    ["heat", 600, 2, "Sauna", "80°C · Finnish", 80],
    ["rest", 600, 2, "Rest", "Room air", null],
    ["heat", 600, 3, "Sauna", "80°C · Finnish", 80],
    ["rest", 600, 3, "Rest", "Room air", null]
  ] },
];
// END built-in programs
const LITE_PROGRAMS = 5, MOST_LISTED = 8;
const LIBRARY = BUILTINS.map(p => {
  const steps = p.steps.map(([kind, dur, round, label, detail]) => ({ kind, dur, round, label, detail }));
  return { name: p.name, rounds: Math.max(...steps.map(s => s.round)), steps, total: steps.reduce((a, s) => a + s.dur, 0) };
});
function listedPrograms() {
  if (!premium()) return LIBRARY.slice(0, LITE_PROGRAMS);
  return LIBRARY.filter((p, i) => cfg.listed.includes(i)).slice(0, MOST_LISTED);
}
// Premium's Programs menu: a switch per program; a ninth switches itself off again.
function toggleProgram(i) {
  const on = cfg.listed.includes(i);
  if (!on && cfg.listed.length >= MOST_LISTED) return null;
  cfg.listed = on ? cfg.listed.filter(k => k !== i) : cfg.listed.concat([i]).sort((a, b) => a - b);
  saveCfg();
  return !on;
}

// ---------- formatting ----------
const pad = n => String(n).padStart(2, '0');
function fmt(sec) {
  sec = Math.max(0, Math.floor(sec));
  const h = Math.floor(sec / 3600), m = Math.floor(sec % 3600 / 60), s = sec % 60;
  return h ? `${h}:${pad(m)}:${pad(s)}` : `${m}:${pad(s)}`;
}
function fmtShort(sec) { return sec % 60 ? `${Math.floor(sec / 60)}:${pad(sec % 60)}` : `${sec / 60}′`; }
function fmtMin(sec) { return `${Math.round(sec / 60)} min`; }

// ---------- state ----------
const S = {
  screen: 'face',
  sel: { acts: 0, sauna: 0, progs: 0, pause: 0, confirm: 0, settings: 0, progmenu: 0 }, menuFrom: 'sauna',
  prog: null, stepScroll: 0, page: 0, autoPage: null,
  session: null, summary: null,
  toast: null, banner: null,
};
const REST_HR = 62;
let hr = 64;            // model heart rate (the body)
// Display pipeline, as it would run on the watch:
// 1 Hz sensor samples with noise → exponential smoothing (HR_TAU s) → integer that only moves
// when the smoothed value is HR_STEP away → zone with HR_HYST bpm of hysteresis on the way down.
const HR_TAU = 6, HR_STEP = 0.8, HR_HYST = 2;
let hrRaw = 64, hrSmooth = 64, hrShown = 64, hrZone = 0, sensorAcc = 0;
// The warning reacts to a faster estimate (2 s) than the display (6 s), so it isn't delayed by the smoothing.
let hrFast = 64;
function zoneHyst(h, prev) {
  const c = cutoffs();
  let z = zoneOf(h);
  if (prev > 0 && z < prev && h >= c[prev - 1] - HR_HYST) z = prev;
  return z;
}
function sensorTick(h) {
  sensorAcc += h;
  while (sensorAcc >= 1) {
    sensorAcc -= 1;
    hrRaw = hr + (Math.random() + Math.random() + Math.random() - 1.5) * 2.2;
    hrSmooth += (hrRaw - hrSmooth) * (1 - Math.exp(-1 / HR_TAU));
    hrFast += (hrRaw - hrFast) * (1 - Math.exp(-1 / 2));
    if (Math.abs(hrSmooth - hrShown) >= HR_STEP) hrShown = Math.round(hrSmooth);
    hrZone = zoneHyst(hrShown, hrZone);
  }
}

// The system's activity list draws each activity as a coloured glyph on no ground, on the older
// interface (fēnix 7, epix Pro) and the newer (fēnix 8, Forerunner 965) alike; a Connect IQ app's
// launcher icon is its bitmap as it is. Every device in the manifest is of those families.
const ACTS = [
  { label: 'Run', icon: 'run', color: '#3FA9F5', bare: true },
  { label: 'Bike', icon: 'bike', color: '#3FA9F5', bare: true },
  { label: 'Hike', icon: 'hike', color: '#5ED38A', bare: true },
  { label: 'Sauna', icon: 'launcher', color: K.heat, app: true },
  { label: 'Strength', icon: 'strength', color: '#B38CFF', bare: true },
  { label: 'Pool Swim', icon: 'swim', color: '#3FA9F5', bare: true },
  { label: 'Breathwork', icon: 'breath', color: '#5ED38A', bare: true },
];

const LISTS = {
  acts: { key: 'acts', items: () => ACTS },
  sauna: { key: 'sauna', items: () => [
    { label: 'Tracker', sub: 'Time phases as you go', icon: 'tracker', color: K.heat },
    { label: 'Program', sub: `${listedPrograms().length} programs`, icon: 'program', color: K.heat },
  ] },
  progs: { key: 'progs', items: () => listedPrograms().map(p => ({ label: p.name, sub: `${p.rounds} rounds · ${fmtMin(p.total)}`, icon: 'program', color: K.heat })) },
  progmenu: { key: 'progmenu', items: () => LIBRARY.map((p, i) => (cfg.listed.includes(i)
    ? { label: p.name, sub: `On · ${p.rounds} rounds · ${fmtMin(p.total)}`, icon: 'save', color: K.ok }
    : { label: p.name, sub: `Off · ${p.rounds} rounds · ${fmtMin(p.total)}`, icon: 'discard', color: '#535c65' })) },
  // Premium saves or discards the session; Lite records nothing, so it only ends it.
  pause: { key: 'pause', items: () => (S.session && S.session.complete ? [] : [{ label: 'Resume', icon: 'resume', color: K.ok }])
    .concat(records() ? [{ label: 'Save', icon: 'save', color: K.ok }, { label: 'Discard', icon: 'discard', color: K.bad }]
      : [{ label: 'End', icon: 'save', color: K.ok }]) },
  settings: { key: 'settings', items: () => shownRows().map(k => ({ key: k, label: SETTINGS[k].label, sub: shownOf(k) })) },
  confirm: { key: 'confirm', items: () => [{ label: 'No', icon: 'back', color: '#6b757f' }, { label: 'Yes, discard', icon: 'discard', color: K.bad }] },
};

function go(screen) {
  S.screen = screen;
  renderLegend();
}

// ---------- session ----------
function curStep(s) {
  return s.mode === 'program' ? s.steps[s.idx] : { kind: s.kind, label: PHASE_LABEL[s.kind], detail: '' };
}
function startSession(mode, prog) {
  S.session = {
    mode, name: prog ? prog.name : 'Tracker', steps: prog ? prog.steps : null,
    idx: 0, stepT: 0, total: 0, kind: 'heat', lap: 1, laps: [],
    hrSum: 0, hrT: 0, hrMax: 0, kindT: { heat: 0, cold: 0, rest: 0 }, complete: false,
    zkey: null, zseg: [], zoneT: [0, 0, 0, 0, 0, 0], zhist: [], marks: [],
    warn: false, warnN: 0, warnT: 0, lastBuzz: 0,
  };
  S.page = 0; S.autoPage = null;
  go('run');
  vibrate();
  const st = curStep(S.session);
  // The first step opens like every later one: its page in the large layout, the banner in the packed one.
  if (cfg.layout === 'large') { S.autoPage = { back: 0, t: performance.now() }; S.page = 1; } else banner(st);
  return mode === 'program' ? `start program "${prog.name}"` : 'start tracker';
}
function closeLap(s) {
  const st = curStep(s);
  if (s.stepT < 1) return; // left in its first second: no lap, here or in the recording
  s.laps.push({ kind: st.kind, dur: s.stepT, round: st.round || 0 });
  s.marks.push(s.total);
}
function advance(s, manual) {
  closeLap(s);
  if (s.mode === 'program') {
    if (s.idx + 1 >= s.steps.length) {
      s.complete = true; s.stepT = s.steps[s.idx].dur;
      vibrate(); S.sel.pause = 0; go('pause');
      log('timer', '', `program complete, ${records() ? 'save or discard' : 'end'}`);
      return;
    }
    s.idx++; s.stepT = 0;
    if (!manual) log('timer', '', `step done → ${s.steps[s.idx].label}`);
  } else {
    s.kind = NEXT_PHASE[s.kind]; s.stepT = 0; s.lap++;
  }
  // Large layout: the step page shows itself for a while instead of the banner, then the page that
  // was showing comes back. Packed layout: the banner, as before.
  if (cfg.layout === 'large') { S.autoPage = { back: S.autoPage ? S.autoPage.back : S.page, t: performance.now() }; S.page = 1; }
  else banner(curStep(s));
  vibrate();
}
// Fast-forward runs the simulation through the skipped time in 1 s ticks, so heart rate, zones,
// the ring, warnings and totals come out as if the user had waited.
const FF_CAP = 4 * 3600;
function fastForward(toEnd) {
  const s = S.session;
  if (!s || s.complete) return;
  const t0 = s.total, startIdx = s.idx, startLap = s.lap;
  if (s.mode === 'program') {
    while (!s.complete && (toEnd || s.idx === startIdx) && s.total - t0 < FF_CAP) {
      tickSession(s, 1);
      if (s.stepT >= s.steps[s.idx].dur) advance(s, false);
    }
  } else {
    // Tracker phases have no planned end: run to the phase's reference length, then mark the next phase.
    const target = Math.max(REF_LEN[s.kind], s.stepT);
    while (s.stepT < target) tickSession(s, 1);
    if (s.lap === startLap) advance(s, false);
  }
  if (!s.complete && S.screen !== 'run' && S.screen !== 'pause') go('run');
  log('sim', '', `skipped ${fmt(s.total - t0)}${s.complete ? ', program complete' : ''}`);
}
function updateFF() {
  const s = S.session, live = !!(s && !s.complete);
  const next = document.getElementById('ff-next'), end = document.getElementById('ff-end');
  next.disabled = !live;
  end.disabled = !live || s.mode !== 'program';
  document.getElementById('ff-hint').textContent = !s
    ? 'Start a session to skip ahead.'
    : s.complete ? (records() ? 'Program complete. Save or discard on the watch.' : 'Program complete. End it on the watch.')
    : s.mode === 'program'
      ? 'Simulates the skipped time, so heart rate, zones and the ring fill in as if you had waited.'
      : 'Tracker phases have no planned end. Skipping runs the phase to its reference length (heat 15 min, cold 3, rest 15), then marks the next phase. A tracker session has no end to skip to.';
}
document.getElementById('notice-again').addEventListener('click', () => { cfg.noticed = false; saveCfg(); log('sim', '', 'the notice shows before the next session on the wrist'); });
document.getElementById('ff-next').addEventListener('click', () => fastForward(false));
document.getElementById('ff-end').addEventListener('click', () => fastForward(true));

function hrVisible(s) {
  if (!s || demo() || cfg.wear !== 'strap') return true;
  const st = curStep(s);
  return !(st.kind === 'cold' && s.stepT > 4 && (s.mode === 'tracker' || s.stepT < st.dur - 4));
}
function tickHR(h, s) {
  let target = REST_HR + 2, tau = 60;
  if (s) {
    const st = curStep(s), t = s.stepT;
    if (st.kind === 'heat') {
      // The demo's person responds strongly, so that a program shows zones 4 and 5 and the warning (#53).
      const r = RESPONSE[demo() ? 'strong' : cfg.response], kind = st.label === 'Infrared' ? 0.55 : st.label === 'Steam' ? 0.76 : 1;
      target = REST_HR + (cfg.maxHr - REST_HR) * r.gain * kind * (1 - Math.exp(-t / r.tau)); tau = 30;
    }
    else if (st.kind === 'cold') { target = t < 25 ? REST_HR + 46 : REST_HR + 8; tau = t < 25 ? 6 : 15; }
    else { target = REST_HR + 4; tau = 70; }
  }
  hr += (target - hr) * (1 - Math.exp(-h / tau));
}
function tickSession(s, h) {
  const st = curStep(s);
  const key = s.mode === 'program' ? s.idx : s.lap;
  if (s.zkey !== key) { s.zkey = key; s.zseg = []; }
  const t0 = s.stepT;
  s.stepT += h; s.total += h; s.kindT[st.kind] += h;
  tickHR(h, s);
  sensorTick(h);
  s.hrSum += hrShown * h; s.hrT += h; s.hrMax = Math.max(s.hrMax, hrShown);
  // Zone history for the ring: a new segment each time the displayed zone changes. -1 means no signal.
  const z = hrVisible(s) ? hrZone : -1;
  const lastSeg = s.zseg[s.zseg.length - 1];
  if (!lastSeg || lastSeg.z !== z) s.zseg.push({ t: t0, z });
  // Same history for the whole session, for the timeline strip.
  const lastH = s.zhist[s.zhist.length - 1];
  if (!lastH || lastH.z !== z) s.zhist.push({ t: s.total - h, z });
  if (z >= 0) s.zoneT[z] += h;
  // Warning: on at the threshold, off HR_HYST bpm below it.
  const thr = warnLevel();
  if (thr && z >= 0) {
    if (!s.warn && hrFast >= thr) { s.warn = true; s.warnN++; s.lastBuzz = 0; log('alert', '', `HR ${Math.round(hrFast)} ≥ ${thr}: warning on`); }
    else if (s.warn && hrFast < thr - HR_HYST) { s.warn = false; log('alert', '', `HR below ${thr - HR_HYST}: warning off`); }
  } else if (s.warn) s.warn = false;
  if (s.warn) s.warnT += h;
}
function finishSession() {
  const s = S.session;
  if (!s.complete) closeLap(s);
  const rounds = s.mode === 'program'
    ? Math.max(0, ...s.laps.filter(l => l.kind === 'heat').map(l => l.round))
    : s.laps.filter(l => l.kind === 'heat').length;
  S.summary = {
    name: s.name, mode: s.mode, total: s.total, laps: s.laps.length, rounds,
    heat: s.kindT.heat, cold: s.kindT.cold, rest: s.kindT.rest,
    avg: s.hrT ? Math.round(s.hrSum / s.hrT) : 0, max: Math.round(s.hrMax),
    zoneT: s.zoneT.slice(), warnN: s.warnN, warnT: s.warnT,
    zhist: s.zhist.slice(), marks: s.marks.slice(), kept: records(),
  };
  S.session = null;
  vibrate();
  go('summary');
  return S.summary.kept ? `ActivityRecording.save, ${S.summary.laps} laps` : 'session ended, nothing recorded';
}

// ---------- feedback ----------
const watchEl = document.getElementById('watch');
function vibrate() {
  watchEl.classList.remove('buzz');
  void watchEl.offsetWidth;
  watchEl.classList.add('buzz');
}
function banner(st) { S.banner = { st, t: performance.now() }; }
function toast(text) { S.toast = { text, t: performance.now() }; }

// ---------- input ----------
function press(btn) {
  const sc = S.screen;
  const list = LISTS[sc];
  if (list && (btn === 'UP' || btn === 'DOWN')) {
    const n = list.items().length, k = list.key;
    if (!n) return 'an empty list';
    S.sel[k] = (S.sel[k] + (btn === 'DOWN' ? 1 : -1) + n) % n;
    return btn === 'DOWN' ? 'next item' : 'previous item';
  }
  switch (sc) {
    case 'face':
      if (btn === 'START') { go('acts'); return 'open activities'; }
      return 'no action on the watch face';
    case 'acts': {
      if (btn === 'BACK') { go('face'); return 'back to watch face'; }
      const a = ACTS[S.sel.acts];
      if (a.app) { S.sel.sauna = S.sel.sauna || 0; S.splashAt = performance.now(); go('splash'); return 'launch Sauna app: the logo'; }
      toast(`${a.label} is not simulated`);
      return `${a.label}: not simulated`;
    }
    case 'splash':
      if (btn === 'BACK') { go('acts'); return 'exit app'; }
      if (btn === 'START') { go('sauna'); return 'past the logo'; }
      return 'logo';
    case 'sauna':
      if (btn === 'BACK') { go('acts'); return 'exit app'; }
      if (S.sel.sauna === 0) { go('pre'); return 'Tracker selected'; }
      S.sel.progs = Math.max(0, Math.min(S.sel.progs, listedPrograms().length - 1));
      go('progs'); return 'Program selected';
    case 'progs':
      if (btn === 'BACK') { go('sauna'); return 'back to modes'; }
      if (!listedPrograms().length) return 'no programs listed';
      S.prog = listedPrograms()[S.sel.progs]; S.stepScroll = 0;
      go('prog'); return `open "${S.prog.name}"`;
    case 'prog': {
      if (btn === 'BACK') { S.prog = null; go('progs'); return 'back to programs'; }
      // The list scrolls until the last step is the first row, just under the timeline.
      const max = S.prog.steps.length - 1;
      if (btn === 'UP') { S.stepScroll = Math.max(0, S.stepScroll - 1); return 'scroll steps'; }
      if (btn === 'DOWN') { S.stepScroll = Math.min(max, S.stepScroll + 1); return 'scroll steps'; }
      return begin('program', S.prog);
    }
    case 'pre':
      if (btn === 'BACK') { go('sauna'); return 'back to modes'; }
      if (btn === 'START') return begin('tracker');
      return 'no action';
    case 'notice':
      if (btn === 'START') { cfg.noticed = true; saveCfg(); return startSession(S.pending.mode, S.pending.prog); }
      if (btn === 'BACK') { go(S.pending.mode === 'program' ? 'prog' : 'pre'); return 'not started'; }
      if (btn === 'DOWN') { go('noticeMore'); return 'the details'; }
      return 'no action';
    case 'noticeMore':
      if (btn === 'START') { cfg.noticed = true; saveCfg(); return startSession(S.pending.mode, S.pending.prog); }
      if (btn === 'BACK') { go('notice'); return 'back to the notice'; }
      return 'no action';
    case 'run': {
      const s = S.session;
      if (btn === 'START') { S.sel.pause = 0; go('pause'); return 'pause timer'; }
      if (btn === 'UP' || btn === 'DOWN') {
        // A press takes over from the automatic step page.
        S.autoPage = null;
        const n = pageCount();
        S.page = (S.page + (btn === 'DOWN' ? 1 : -1) + n) % n;
        return `${PAGE_NAMES[cfg.layout][S.page]} page`;
      }
      advance(s, true);
      return s.mode === 'program' ? 'lap: skip to next step' : `lap: phase → ${PHASE_LABEL[s.kind]}`;
    }
    case 'pause': {
      const s = S.session;
      if (btn === 'BACK') {
        if (s.complete) return records() ? 'program complete: choose Save or Discard' : 'program complete: choose End';
        go('run'); return 'resume';
      }
      const item = LISTS.pause.items()[S.sel.pause].label;
      if (item === 'Resume') { go('run'); return 'resume'; }
      if (item === 'Save' || item === 'End') return finishSession();
      S.sel.confirm = 0; go('confirm'); return 'confirm discard';
    }
    case 'confirm':
      if (btn === 'BACK' || S.sel.confirm === 0) { go('pause'); return 'keep session'; }
      S.session = null; toast('Session discarded'); go('face');
      return 'session discarded';
    case 'summary':
      if (btn === 'START' || btn === 'BACK') {
        const kept = S.summary.kept;
        S.summary = null; go('face');
        return kept ? 'back to watch face' : 'back to watch face: nothing of the session is kept';
      }
      return 'no action';
    case 'settings': {
      if (btn === 'BACK') { go(S.menuFrom); return 'close the settings'; }
      const key = shownRows()[S.sel.settings];
      if (key === 'about') { go('about'); return 'About: the version and the build'; }
      if (key === 'programs') { S.sel.progmenu = 0; go('progmenu'); return 'Programs: a switch for each of the ten'; }
      const said = stepSetting(key);
      settingsChanged();
      return said;
    }
    case 'about':
      if (btn === 'BACK') { go('settings'); return 'back to the settings'; }
      return 'no action';
    case 'progmenu': {
      if (btn === 'BACK') { go('settings'); return 'back to the settings'; }
      const p = LIBRARY[S.sel.progmenu], on = toggleProgram(S.sel.progmenu);
      settingsChanged();
      if (on === null) { toast(`At most ${MOST_LISTED} on`); return `${p.name}: a ninth switches itself off again`; }
      return `${p.name}: ${on ? 'listed' : 'not listed'}`;
    }
  }
  return 'no action';
}
// Before the first session with the watch on the wrist: what Garmin rates it for (design.md §18).
function begin(mode, prog) {
  if (demo() || cfg.wear !== 'wrist' || cfg.noticed) return startSession(mode, prog);
  S.pending = { mode, prog };
  go('notice');
  return 'show what the watch is rated for';
}
function menu() {
  if (['sauna', 'progs', 'prog', 'pre'].includes(S.screen)) {
    S.menuFrom = S.screen; S.sel.settings = 0; go('settings');
    return `the settings, ${demo() ? 'the demo' : premium() ? 'Premium' : 'Lite'}'s`;
  }
  return 'ignored on this screen';
}

// ---------- event log ----------
const logEl = document.getElementById('log');
const LOG = [];
const t0 = performance.now();
function log(type, key, note) {
  LOG.unshift({ t: (performance.now() - t0) / 1000, type, key: key || '', note: note || '' });
  if (LOG.length > 12) LOG.length = 12;
  logEl.innerHTML = '';
  for (const e of LOG) {
    const li = document.createElement('li');
    li.innerHTML = '<span class="t"></span><span class="ev"></span><span></span><span class="n"></span>';
    li.children[0].textContent = e.t.toFixed(2);
    li.children[1].textContent = e.type;
    li.children[2].textContent = e.key;
    li.children[3].textContent = e.note;
    li.title = `${e.type} ${e.key} ${e.note}`;
    logEl.append(li);
  }
}

// ---------- firmware model ----------
const phys = {};
function physDown(btn) {
  if (phys[btn]) return;
  const p = phys[btn] = { menuFired: false, timer: 0 };
  btnEls[btn].classList.add('down');
  labelEls[btn].classList.add('on');
  if (btn === 'LIGHT') { log('system', 'LIGHT', 'backlight, never reaches the app'); return; }
  if (btn === 'UP') p.timer = setTimeout(() => { p.menuFired = true; log('onMenu', '', menu()); }, MENU_HOLD_MS);
}
function physUp(btn) {
  const p = phys[btn];
  if (!p) return;
  delete phys[btn];
  clearTimeout(p.timer);
  btnEls[btn].classList.remove('down');
  labelEls[btn].classList.remove('on');
  if (btn === 'LIGHT') return;
  if (p.menuFired) { log('onKeyReleased', KEYCODE[btn], 'long press already sent onMenu'); return; }
  log('onKey', KEYCODE[btn], press(btn));
}
function releaseAll() { for (const b of Object.keys(phys)) physUp(b); }

// ---------- bezel buttons and labels ----------
const deviceEl = document.getElementById('device');
const btnEls = {}, labelEls = {};
for (const btn of Object.keys(BTN_ANGLE)) {
  const b = document.createElement('button');
  b.type = 'button';
  b.className = 'hw';
  b.dataset.btn = btn;
  b.style.setProperty('--a', BTN_ANGLE[btn] + 'deg');
  b.setAttribute('aria-label', `${btn} button`);
  let pointerAt = -Infinity;
  b.addEventListener('pointerdown', e => { pointerAt = e.timeStamp; e.preventDefault(); try { b.setPointerCapture(e.pointerId); } catch (_) {} physDown(btn); });
  const up = e => { pointerAt = e.timeStamp; physUp(btn); };
  b.addEventListener('pointerup', up);
  b.addEventListener('pointercancel', up);
  b.addEventListener('lostpointercapture', up);
  b.addEventListener('contextmenu', e => e.preventDefault());
  b.addEventListener('keydown', e => { if ((e.key === 'Enter' || e.key === ' ') && !e.repeat) { e.preventDefault(); e.stopPropagation(); heldKeys[e.key] = btn; physDown(btn); } });
  // The button the key went down on, which need not be the one that has the focus when it comes up.
  b.addEventListener('keyup', e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); e.stopPropagation(); const held = heldKeys[e.key] || btn; delete heldKeys[e.key]; physUp(held); } });
  // Assistive technology may activate a button with a click alone: a short press. The click that follows a pointer's
  // press is that press, already sent; the keys' clicks are prevented above.
  b.addEventListener('click', e => { if (e.timeStamp - pointerAt < 500 || phys[btn]) return; physDown(btn); physUp(btn); });
  watchEl.append(b);
  btnEls[btn] = b;
  const l = document.createElement('div');
  l.className = 'blabel';
  deviceEl.append(l);
  labelEls[btn] = l;
}

function help(btn) {
  if (btn === 'LIGHT') return 'Backlight, system';
  const sc = S.screen, s = S.session;
  const list = { UP: 'Previous', DOWN: 'Next' };
  const T = {
    face: { START: 'Activities', BACK: '–', UP: '–', DOWN: '–' },
    acts: { START: 'Open', BACK: 'Watch face', ...list },
    splash: { START: 'Open the app', BACK: 'Exit app', UP: '–', DOWN: '–' },
    sauna: { START: 'Select mode', BACK: 'Exit app', UP: 'Previous · hold: settings', DOWN: 'Next' },
    progs: { START: 'Open program', BACK: 'Modes', UP: 'Previous · hold: settings', DOWN: 'Next' },
    prog: { START: 'Begin', BACK: 'Programs', UP: 'Scroll steps · hold: settings', DOWN: 'Scroll steps' },
    pre: { START: 'Begin', BACK: 'Modes', UP: 'Hold: settings', DOWN: '–' },
    notice: { START: 'Wear it, begin', BACK: 'Back', UP: '–', DOWN: 'More' },
    noticeMore: { START: 'Wear it, begin', BACK: 'The notice', UP: '–', DOWN: '–' },
    run: { START: 'Pause', BACK: s && s.mode === 'program' ? 'Lap: skip step' : 'Lap: next phase', UP: 'Previous page', DOWN: 'Next page' },
    pause: { START: 'Select', BACK: s && s.complete ? '–' : 'Resume', ...list },
    confirm: { START: 'Select', BACK: 'Keep session', ...list },
    summary: { START: 'Done', BACK: 'Done', UP: '–', DOWN: '–' },
    settings: { START: 'Next value · open', BACK: 'Close', ...list },
    about: { START: '–', BACK: 'Settings', UP: '–', DOWN: '–' },
    progmenu: { START: 'Switch on or off', BACK: 'Settings', ...list },
  };
  return T[sc][btn];
}
const SCREEN_NAME = { face: 'Watch face', acts: 'Activity list', splash: 'Sauna: logo', sauna: 'Sauna: mode', progs: 'Sauna: programs', prog: 'Sauna: program detail', pre: 'Sauna: tracker ready', notice: 'Sauna: rated temperature', noticeMore: 'Sauna: rated temperature, details', run: 'Sauna: running', pause: 'Sauna: paused', confirm: 'Sauna: discard?', summary: 'Sauna: summary', settings: 'Sauna: settings', about: 'Sauna: about', progmenu: 'Sauna: settings, programs' };

function placeLabels() {
  const size = watchEl.getBoundingClientRect().width;
  const padL = parseFloat(getComputedStyle(deviceEl).paddingLeft) || 0;
  const cx = padL + size / 2, cy = size / 2, rr = size / 2 + 30;
  for (const btn of Object.keys(BTN_ANGLE)) {
    const a = BTN_ANGLE[btn] * Math.PI / 180;
    const x = cx + Math.sin(a) * rr, y = cy - Math.cos(a) * rr;
    const l = labelEls[btn], left = Math.sin(a) < 0;
    l.classList.toggle('l', left);
    l.style.top = y + 'px';
    l.style.left = (left ? x - 104 : x) + 'px';
  }
}
function renderLegend() {
  const tb = document.querySelector('#legend tbody');
  tb.innerHTML = '';
  document.getElementById('legend-now').textContent = 'On ' + SCREEN_NAME[S.screen].toLowerCase();
  for (const btn of ['START', 'BACK', 'UP', 'DOWN', 'LIGHT']) {
    const name = btn[0] + btn.slice(1).toLowerCase();
    const act = help(btn);
    const tr = document.createElement('tr');
    if (btn === 'LIGHT') tr.className = 'sys';
    tr.innerHTML = '<td></td><td></td><td></td>';
    tr.children[0].textContent = name;
    for (const k of BTN_KEYS[btn]) { const kb = document.createElement('kbd'); kb.textContent = k; tr.children[1].append(kb); }
    tr.children[2].textContent = act;
    tb.append(tr);
    const l = labelEls[btn];
    l.innerHTML = '<b></b><span></span>';
    l.firstChild.textContent = `${name} · ${BTN_KEYS[btn].join(' ')}`;
    l.lastChild.textContent = act;
    tr.children[2].title = act;
  }
  placeLabels();
}
window.addEventListener('resize', placeLabels);

// The button legend stays under the watch while the sticky column still fits the window; otherwise it moves to the top of
// the rail, as a card. In one column it is always under the watch, and nothing is sticky.
const TWO_COLUMNS = window.matchMedia('(min-width: 881px)');
function placeLegend() {
  const box = document.getElementById('legend-box'), stage = document.querySelector('.stage'), rail = document.querySelector('.rail');
  if (box.parentElement !== stage) { stage.append(box); box.classList.remove('card'); }
  // The column's gap above it (12px), and the page's padding below it (36px), which it cannot enter at the page's end.
  if (TWO_COLUMNS.matches && stage.getBoundingClientRect().height > window.innerHeight - 48) {
    rail.prepend(box); box.classList.add('card');
  }
  placeLabels();
}
window.addEventListener('resize', placeLegend);

// keyboard
const heldKeys = {};
let lastPointer = false;
document.addEventListener('pointerdown', () => { lastPointer = true; }, true);
document.addEventListener('keydown', () => { lastPointer = false; }, true);
window.addEventListener('keydown', e => {
  if (e.metaKey || e.ctrlKey || e.altKey) return;
  const tg = e.target;
  if (tg && tg.closest && (tg.closest('input, select, textarea') || (tg.closest('button') && e.key === 'Enter'))) return;
  const b = KEYMAP[e.key.toLowerCase()];
  if (!b) return;
  e.preventDefault();
  if (e.repeat || heldKeys[e.key]) return;
  heldKeys[e.key] = b;
  physDown(b);
});
window.addEventListener('keyup', e => {
  const b = heldKeys[e.key];
  if (!b) return;
  delete heldKeys[e.key];
  physUp(b);
});
// A release the page will not see counts as made: the window loses focus, or the page is hidden. releaseKeys lets go of the
// keys alone, for a page that holds the simulator in a part of itself, when focus leaves that part.
function releaseKeys() { for (const [k, b] of Object.entries(heldKeys)) { delete heldKeys[k]; physUp(b); } }
function letGo() { releaseKeys(); releaseAll(); }
window.addEventListener('blur', letGo);
document.addEventListener('visibilitychange', () => { if (document.hidden) letGo(); });

// ---------- canvas drawing ----------
const cv = document.getElementById('cv');
const ctx = cv.getContext('2d');

function setFont(size, weight, fam) { ctx.font = `${weight || 600} ${size}px ${fam || FONT}`; }
function txt(s, x, y, size, color, weight, align, spacing, fam) {
  setFont(size, weight, fam);
  try { ctx.letterSpacing = (spacing || 0) + 'px'; } catch (_) {}
  ctx.fillStyle = color;
  ctx.textAlign = align || 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText(s, x, y);
  try { ctx.letterSpacing = '0px'; } catch (_) {}
}
function fit(s, size, weight, maxW) {
  setFont(size, weight);
  if (ctx.measureText(s).width <= maxW) return s;
  while (s.length > 1 && ctx.measureText(s + '…').width > maxW) s = s.slice(0, -1);
  return s + '…';
}
// Numbers that tick (clock, timers, totals) use a monospaced face so digits never shift sideways.
function num(s, x, y, size, color, align) { txt(s, x, y, size, color, 700, align, 0, MONO); }
function fitSize(s, size, weight, maxW, fam) {
  setFont(size, weight, fam);
  const w = ctx.measureText(s).width;
  return w > maxW ? Math.floor(size * maxW / w) : size;
}
function rrect(x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y); ctx.arcTo(x + w, y, x + w, y + h, r); ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r); ctx.arcTo(x, y, x + w, y, r); ctx.closePath();
}
function heart(x, y, s, color) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s / 20, s / 20); ctx.fillStyle = color;
  ctx.beginPath(); ctx.moveTo(0, 8);
  ctx.bezierCurveTo(-12, 0, -11, -11, -5, -10); ctx.bezierCurveTo(-2, -10, 0, -7, 0, -6);
  ctx.bezierCurveTo(0, -7, 2, -10, 5, -10); ctx.bezierCurveTo(11, -11, 12, 0, 0, 8);
  ctx.fill(); ctx.restore();
}
function bezelArc(angleDeg, span, color, width, r) {
  const a = (angleDeg - 90) * Math.PI / 180, h = span * Math.PI / 360;
  ctx.beginPath(); ctx.arc(C, C, r || 221, a - h, a + h);
  ctx.strokeStyle = color; ctx.lineWidth = width || 6; ctx.lineCap = 'round'; ctx.stroke();
}

// The launcher icon, its 100-unit box drawn 2r wide. Dimmed by mixing its colour with the list's black
// rather than with globalAlpha, under which the strokes' overlapping round caps would show.
function launcherIcon(x, y, r, alpha) {
  const k = 2 * r / 100 * LAUNCHER_SCALE, a = alpha == null ? 1 : alpha;
  const rgb = [1, 3, 5].map(i => Math.round(parseInt(K.heat.slice(i, i + 2), 16) * a));
  ctx.save();
  ctx.strokeStyle = `rgb(${rgb.join(',')})`; ctx.lineCap = 'round';
  for (const [x1, y1, x2, y2, w] of LOGO_WAVES) {
    ctx.beginPath(); ctx.moveTo(x + x1 * k, y + y1 * k); ctx.lineTo(x + x2 * k, y + y2 * k);
    ctx.lineWidth = w * k; ctx.stroke();
  }
  ctx.restore();
}

// A white glyph on a coloured disc (the app's own menus), or, bare, the glyph alone in the colour and
// larger, filling about what the launcher icon fills (the system's activity list).
function icon(kind, x, y, r, color, alpha, bare) {
  if (kind === 'launcher') { launcherIcon(x, y, r, alpha); return; }
  ctx.save();
  ctx.globalAlpha = alpha == null ? 1 : alpha;
  const u = bare ? r * 1.5 : r, ink = bare ? color : '#ffffff';
  if (!bare) { ctx.fillStyle = color; ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2); ctx.fill(); }
  ctx.strokeStyle = ink; ctx.fillStyle = ink;
  ctx.lineWidth = Math.max(2, u * 0.13); ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  ctx.beginPath();
  switch (kind) {
    case 'heat': {
      // The logo's waves, each stroke at its own width (they taper), never under 1 px. Drawn opaque
      // in the white that globalAlpha would mix over the disc, under which the strokes' overlapping
      // round caps would show.
      const a = ctx.globalAlpha;
      const rgb = [1, 3, 5].map(i => Math.round(255 * a + parseInt(color.slice(i, i + 2), 16) * a * (1 - a)));
      ctx.globalAlpha = 1; ctx.strokeStyle = `rgb(${rgb.join(',')})`;
      for (let i = 0; i < HEAT_SIGN.length; i += 5) {
        const [x1, y1, x2, y2, w] = HEAT_SIGN.slice(i, i + 5);
        ctx.beginPath(); ctx.moveTo(x + x1 * u / 100, y + y1 * u / 100); ctx.lineTo(x + x2 * u / 100, y + y2 * u / 100);
        ctx.lineWidth = Math.max(1, w * u / 100); ctx.stroke();
      }
      break;
    }
    case 'cold':
      for (let i = 0; i < 3; i++) {
        const a = i * Math.PI / 3;
        ctx.moveTo(x - Math.cos(a) * 0.5 * u, y - Math.sin(a) * 0.5 * u);
        ctx.lineTo(x + Math.cos(a) * 0.5 * u, y + Math.sin(a) * 0.5 * u);
      }
      ctx.stroke(); break;
    case 'rest':
      ctx.arc(x, y, 0.42 * u, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = color; ctx.beginPath(); ctx.arc(x + 0.22 * u, y - 0.16 * u, 0.36 * u, 0, Math.PI * 2); ctx.fill();
      break;
    case 'run':
      ctx.moveTo(x - 0.4 * u, y - 0.35 * u); ctx.lineTo(x - 0.05 * u, y); ctx.lineTo(x - 0.4 * u, y + 0.35 * u);
      ctx.moveTo(x + 0.05 * u, y - 0.35 * u); ctx.lineTo(x + 0.4 * u, y); ctx.lineTo(x + 0.05 * u, y + 0.35 * u);
      ctx.stroke(); break;
    case 'bike':
      ctx.arc(x - 0.36 * u, y + 0.16 * u, 0.24 * u, 0, Math.PI * 2);
      ctx.moveTo(x + 0.6 * u, y + 0.16 * u); ctx.arc(x + 0.36 * u, y + 0.16 * u, 0.24 * u, 0, Math.PI * 2);
      ctx.moveTo(x - 0.36 * u, y + 0.16 * u); ctx.lineTo(x - 0.05 * u, y - 0.3 * u); ctx.lineTo(x + 0.36 * u, y + 0.16 * u);
      ctx.stroke(); break;
    case 'hike':
      ctx.moveTo(x - 0.55 * u, y + 0.38 * u); ctx.lineTo(x - 0.12 * u, y - 0.36 * u); ctx.lineTo(x + 0.12 * u, y + 0.04 * u);
      ctx.lineTo(x + 0.28 * u, y - 0.16 * u); ctx.lineTo(x + 0.55 * u, y + 0.38 * u); ctx.closePath();
      ctx.stroke(); break;
    case 'swim':
      for (const dy of [-0.18, 0.2]) {
        ctx.moveTo(x - 0.5 * u, y + dy * u);
        ctx.quadraticCurveTo(x - 0.25 * u, y + (dy - 0.18) * u, x, y + dy * u);
        ctx.quadraticCurveTo(x + 0.25 * u, y + (dy + 0.18) * u, x + 0.5 * u, y + dy * u);
      }
      ctx.stroke(); break;
    case 'strength':
      ctx.moveTo(x - 0.5 * u, y); ctx.lineTo(x + 0.5 * u, y);
      ctx.moveTo(x - 0.32 * u, y - 0.28 * u); ctx.lineTo(x - 0.32 * u, y + 0.28 * u);
      ctx.moveTo(x + 0.32 * u, y - 0.28 * u); ctx.lineTo(x + 0.32 * u, y + 0.28 * u);
      ctx.stroke(); break;
    case 'breath':
      ctx.arc(x, y, 0.42 * u, 0, Math.PI * 2); ctx.stroke();
      ctx.beginPath(); ctx.arc(x, y, 0.14 * u, 0, Math.PI * 2); ctx.fill(); break;
    case 'tracker':
      ctx.arc(x, y + 0.08 * u, 0.4 * u, 0, Math.PI * 2);
      ctx.moveTo(x, y - 0.32 * u); ctx.lineTo(x, y - 0.5 * u);
      ctx.moveTo(x, y + 0.08 * u); ctx.lineTo(x + 0.2 * u, y - 0.1 * u);
      ctx.stroke(); break;
    case 'program':
      for (let i = -1; i <= 1; i++) {
        ctx.moveTo(x - 0.12 * u, y + i * 0.3 * u); ctx.lineTo(x + 0.46 * u, y + i * 0.3 * u);
      }
      ctx.stroke();
      for (let i = -1; i <= 1; i++) { ctx.beginPath(); ctx.arc(x - 0.36 * u, y + i * 0.3 * u, 0.08 * u, 0, Math.PI * 2); ctx.fill(); }
      break;
    case 'resume':
      ctx.moveTo(x - 0.22 * u, y - 0.38 * u); ctx.lineTo(x + 0.4 * u, y); ctx.lineTo(x - 0.22 * u, y + 0.38 * u); ctx.closePath(); ctx.fill(); break;
    case 'save':
      ctx.moveTo(x - 0.38 * u, y + 0.02 * u); ctx.lineTo(x - 0.1 * u, y + 0.3 * u); ctx.lineTo(x + 0.4 * u, y - 0.26 * u); ctx.stroke(); break;
    case 'discard':
      ctx.moveTo(x - 0.3 * u, y - 0.3 * u); ctx.lineTo(x + 0.3 * u, y + 0.3 * u);
      ctx.moveTo(x + 0.3 * u, y - 0.3 * u); ctx.lineTo(x - 0.3 * u, y + 0.3 * u); ctx.stroke(); break;
    case 'back':
      ctx.moveTo(x + 0.1 * u, y - 0.36 * u); ctx.lineTo(x - 0.26 * u, y); ctx.lineTo(x + 0.1 * u, y + 0.36 * u); ctx.stroke(); break;
  }
  ctx.restore();
}

function scrollbar(n, sel) {
  if (n < 2) return;
  const span = 56, a0 = -span / 2;
  const toRad = d => d * Math.PI / 180;
  ctx.lineCap = 'round';
  ctx.beginPath(); ctx.arc(C, C, 214, toRad(a0), toRad(a0 + span));
  ctx.strokeStyle = K.dim2; ctx.lineWidth = 4; ctx.stroke();
  const seg = span / n;
  ctx.beginPath(); ctx.arc(C, C, 214, toRad(a0 + sel * seg + 1), toRad(a0 + (sel + 1) * seg - 1));
  ctx.strokeStyle = K.fg; ctx.lineWidth = 6; ctx.stroke();
}

function drawList(title, items, sel, titleColor) {
  if (title) txt(title, C, 66, 26, titleColor || K.dim, 600, 'center', 2);
  const cy = 240, gap = 104;
  for (let d = -1; d <= 1; d++) {
    const i = sel + d;
    if (i < 0 || i >= items.length) continue;
    const it = items[i], y = cy + d * gap, big = d === 0;
    if (big) { rrect(44, y - 48, 366, 96, 48); ctx.fillStyle = K.sel; ctx.fill(); }
    const r = big ? 30 : 20, ix = big ? 96 : 116;
    if (it.icon) icon(it.icon, ix, y, r, it.color || K.heat, big ? 1 : 0.5, it.bare);
    const lx = it.icon ? ix + r + 18 : 78, maxW = 400 - lx;
    if (big && it.sub) {
      txt(fit(it.label, 36, 600, maxW), lx, y - 14, 36, K.fg, 600, 'left');
      txt(fit(it.sub, 23, 500, maxW), lx, y + 20, 23, K.dim, 500, 'left');
    } else {
      const sz = big ? 40 : 30;
      txt(fit(it.label, sz, 600, maxW - 10), lx, y, sz, big ? K.fg : K.dim, 600, 'left');
    }
  }
  scrollbar(items.length, sel);
}

function timeline(steps, x, y, w, h, upto) {
  const total = steps.reduce((a, s) => a + s.dur, 0), gap = 2;
  const avail = w - gap * (steps.length - 1);
  let cx = x;
  steps.forEach((s, i) => {
    const sw = Math.max(2, avail * s.dur / total);
    ctx.globalAlpha = s.kind === 'rest' ? 0.45 : 1;
    if (upto != null && i < upto) ctx.globalAlpha *= 0.35;
    ctx.fillStyle = KIND_COLOR[s.kind];
    ctx.fillRect(cx, y, sw, h);
    cx += sw + gap;
  });
  ctx.globalAlpha = 1;
}

// Where step i's segment lies on a timeline drawn by timeline(steps, x, y, w, h): its left edge and width.
function timelineSpan(steps, x, w, i) {
  const total = steps.reduce((a, s) => a + s.dur, 0), gap = 2;
  const avail = w - gap * (steps.length - 1);
  let cx = x;
  for (let k = 0; k < i; k++) cx += Math.max(2, avail * steps[k].dur / total) + gap;
  return { x: cx, w: Math.max(2, avail * steps[i].dur / total) };
}

function hrText(s) {
  return hrVisible(s) ? String(hrShown) : '--';
}

function drawFace() {
  const now = new Date();
  const days = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
  const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
  txt(`${days[now.getDay()]} ${now.getDate()} ${months[now.getMonth()]}`, C, 132, 30, K.dim, 600, 'center', 3);
  num(`${pad(now.getHours())}:${pad(now.getMinutes())}`, C, 232, 136, K.fg);
  heart(C - 38, 330, 24, K.bad);
  num(hrText(null), C - 18, 331, 34, K.fg, 'left');
  txt('82%', C, 392, 24, K.dim, 500);
}

// The program before it begins: its name, its timeline, and its steps three at a time, large. A red triangle
// under the timeline points at the segment of the step in the first row; the list scrolls until the last step
// is that row (owner, 2026-12-27, #44). The step's name says its kind, so the rows carry no dot or round.
function drawProgDetail() {
  const p = S.prog;
  txt(fit(p.name, 34, 600, 300), C, 80, 34, K.fg, 600);
  txt(`${p.rounds} rounds · ${fmtMin(p.total)}`, C, 118, 28, K.dim, 500);
  timeline(p.steps, 77, 160, 300, 12);
  // The marker: a red triangle pointing up at the centre of the first row's segment (the owner's pick).
  const seg = timelineSpan(p.steps, 77, 300, S.stepScroll), mid = seg.x + seg.w / 2;
  ctx.fillStyle = K.bad;
  ctx.beginPath(); ctx.moveTo(mid, 176); ctx.lineTo(mid + 8, 189); ctx.lineTo(mid - 8, 189); ctx.closePath(); ctx.fill();
  const rows = 3, y0 = 226, dy = 54, left = 80, right = 374;
  for (let k = 0; k < rows; k++) {
    const i = S.stepScroll + k, st = p.steps[i];
    if (!st) break;
    const y = y0 + k * dy;
    const dur = fmtShort(st.dur);
    setFont(36, 600);
    const dw = ctx.measureText(dur).width;
    const label = fit(st.label, 36, 600, right - left - dw - 16);
    txt(label, left, y, 36, K.fg, 600, 'left');
    setFont(36, 600);
    const lw = ctx.measureText(label).width;
    // The detail only where it can show more than its first letters.
    const room = right - left - lw - dw - 28;
    // A detail too long for its room keeps its first part whole ("85°C" of "85°C · Finnish") before it
    // is cut short.
    if (room >= 60) {
      setFont(24, 500);
      const cut = st.detail.indexOf(' · ');
      const detail = cut > 0 && ctx.measureText(st.detail).width > room ? st.detail.slice(0, cut) : st.detail;
      txt(fit(detail, 24, 500, room), left + lw + 10, y + 3, 24, K.dim, 500, 'left');
    }
    txt(dur, right, y, 36, K.fg, 600, 'right');
  }
  scrollbar(p.steps.length, S.stepScroll);
  bezelArc(START_ANGLE, 16, K.heat);
}

// The splash: the logo alone, 0.62 of the screen wide, its wordmark centred, the steam above it. START opens the app at once, BACK leaves it;
// otherwise the mode list follows after SPLASH_MS.
let logoPaths = null;
function drawSplash() {
  if (!logoPaths) logoPaths = { word: new Path2D(LOGO.word), steam: new Path2D(LOGO.steam) };
  const [bx, by, bw, bh] = LOGO.box, k = W * 0.62 / bw;
  ctx.save();
  const ty = (LOGO_TEXT[0] + LOGO_TEXT[1]) / 2;
  ctx.translate(C - bw * k / 2, C - (ty - by) * k); ctx.scale(k, k); ctx.translate(-bx, -by);
  ctx.strokeStyle = LOGO.ink; ctx.lineWidth = LOGO.width; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  ctx.stroke(logoPaths.word);
  ctx.fillStyle = LOGO.heat; ctx.fill(logoPaths.steam);
  ctx.restore();
}

function drawPre() {
  icon('tracker', C, 108, 32, K.heat);
  txt('Tracker', C, 178, 44, K.fg, 600);
  txt('Sauna · Cold · Rest', C, 220, 24, K.dim, 500);
  txt('BACK marks the next phase', C, 252, 22, K.dim2, 500);
  heart(C - 46, 310, 26, K.bad);
  num(hrText(null), C - 24, 312, 40, ZONE_TEXT[hrZone], 'left');
  const wrist = demo() || cfg.wear === 'wrist';
  ctx.fillStyle = K.ok; ctx.beginPath(); ctx.arc(C - 92, 356, 6, 0, Math.PI * 2); ctx.fill();
  txt(demo() ? 'Demo HR ready' : wrist ? 'Wrist HR ready' : 'Chest strap ready', C - 78, 357, 23, K.dim, 500, 'left');
  txt('START to begin', C, 400, 22, K.heat, 600);
  bezelArc(START_ANGLE, 16, K.heat);
}

// Text centred line by line from y, each line as long as the round screen allows there.
function paragraph(text, y, step, size, color) {
  let line = '';
  setFont(size, 500);
  const room = at => { const off = Math.abs(at - C) + 12; return off < 206 ? 2 * Math.sqrt(206 * 206 - off * off) : 0; };
  for (const word of text.split(' ')) {
    const longer = line ? line + ' ' + word : word;
    if (line && ctx.measureText(longer).width > room(y)) { txt(line, C, y, size, color, 500); setFont(size, 500); y += step; line = word; }
    else line = longer;
  }
  if (line) txt(line, C, y, size, color, 500);
}

// The notice is short and large (owner, 2026-12-19, #26); DOWN shows the details. Text in the watch's
// LARGE (36) and MEDIUM (28) labels only: SMALL (23) is hard to read here.
function drawNotice() {
  icon('heat', C, 66, 24, K.heat);
  txt(`Watch rated to ${RATED_MAX}°C`, C, 124, 36, K.fg, 600);
  txt('A sauna is hotter, and', C, 180, 28, K.fg, 500);
  txt('heat can harm the watch.', C, 214, 28, K.fg, 500);
  txt('DOWN for more', C, 268, 28, K.dim, 500);
  txt('START to wear it anyway', C, 336, 28, K.heat, 600);
  txt('BACK to go back', C, 374, 28, K.dim, 500);
  bezelArc(START_ANGLE, 16, K.heat);
  bezelArc(BTN_ANGLE.DOWN, 12, K.dim);
}

// A line step of 31 from 98: room for eight lines above START's, which Sauuna's bitmaps need on the watch.
function drawNoticeMore() {
  paragraph(`Garmin rates this watch for up to ${RATED_MAX}°C (owner's manual, Specifications). A sauna is hotter, and heat can damage the watch. You can leave it outside and wear a chest strap: see settings.`, 98, 31, 28, K.fg);
  txt('START to wear it anyway', C, 350, 28, K.heat, 600);
  txt('BACK to go back', C, 388, 28, K.dim, 500);
  bezelArc(START_ANGLE, 16, K.heat);
}

function zoneRing(s, st) {
  const R = 217, Wd = 16, a0 = -Math.PI / 2, TAU = Math.PI * 2;
  ctx.lineCap = 'butt';
  ctx.beginPath(); ctx.arc(C, C, R, 0, TAU); ctx.strokeStyle = K.track; ctx.lineWidth = Wd; ctx.stroke();
  // Program: one turn is the planned step. Tracker: one turn is a reference length, rescaled once the phase runs over.
  const scale = s.mode === 'program' ? st.dur : Math.max(REF_LEN[st.kind], s.stepT);
  const segs = s.zseg;
  segs.forEach((g, i) => {
    const t1 = Math.min(i + 1 < segs.length ? segs[i + 1].t : s.stepT, scale);
    if (t1 <= g.t) return;
    ctx.beginPath();
    ctx.arc(C, C, R, a0 + g.t / scale * TAU, a0 + t1 / scale * TAU + 0.004);
    ctx.strokeStyle = g.z < 0 ? K.dim2 : ZONE_RING[g.z]; ctx.lineWidth = Wd; ctx.stroke();
  });
  // Now marker
  const a = a0 + Math.min(1, s.stepT / scale) * TAU;
  ctx.beginPath(); ctx.moveTo(C + Math.cos(a) * (R - 12), C + Math.sin(a) * (R - 12)); ctx.lineTo(C + Math.cos(a) * (R + 9), C + Math.sin(a) * (R + 9));
  ctx.strokeStyle = K.fg; ctx.lineWidth = 3; ctx.lineCap = 'round'; ctx.stroke();
}

function hrBlock(s, y) {
  const h = hrText(s), vis = h !== '--', z = vis ? hrZone : -1;
  const col = vis ? ZONE_TEXT[z] : K.dim;
  // A fixed box sized for the widest case (heart + three digits + zone badge) is centred once.
  // Content is right-aligned in it, so the digits and badge never move; only the heart steps
  // left when the reading gains a third digit. The badge slot stays reserved below zone 1.
  setFont(58, 700, MONO);
  const HEART = 34, GAP = 10, PILL = 52, PGAP = 12;
  const maxW = ctx.measureText('188').width, hw = ctx.measureText(h).width;
  const boxR = C + (HEART + GAP + maxW + PGAP + PILL) / 2;
  const pillX = boxR - PILL, digitsR = pillX - PGAP;
  heart(digitsR - hw - GAP - HEART / 2, y, HEART, vis ? (z > 0 ? col : K.bad) : K.dim2);
  num(h, digitsR, y + 2, 58, col, 'right');
  if (z > 0) {
    rrect(pillX, y - 19, PILL, 38, 10); ctx.fillStyle = col; ctx.fill();
    num('Z' + z, pillX + PILL / 2, y + 1, 30, '#000', 'center');
  }
  if (!vis) txt('no signal', C, y + 38, 20, K.dim, 500);
}

function zoneBar(zoneT, x, y, w, h) {
  const tot = zoneT.reduce((a, b) => a + b, 0);
  if (!tot) return;
  let cx = x;
  zoneT.forEach((t, z) => {
    if (!t) return;
    const sw = w * t / tot;
    ctx.fillStyle = ZONE_RING[z]; ctx.fillRect(cx, y, sw, h);
    cx += sw;
  });
}

function zoneTimeline(src, x, y, w, h) {
  const tot = src.total, hist = src.zhist;
  if (!tot || !hist.length) return;
  hist.forEach((g, i) => {
    const t1 = i + 1 < hist.length ? hist[i + 1].t : tot;
    ctx.fillStyle = g.z < 0 ? K.dim2 : ZONE_RING[g.z];
    ctx.fillRect(x + w * g.t / tot, y, Math.max(1, w * (t1 - g.t) / tot) + 0.5, h);
  });
  // Phase changes as notches
  ctx.fillStyle = '#000';
  for (const m of src.marks) if (m > 0 && m < tot - 0.5) ctx.fillRect(Math.round(x + w * m / tot) - 1, y, 2, h);
}

// Strips span the same left and right margins as the metric rows above them. y is the strip block's centre.
function zoneStrips(src, y, x0, x1) {
  const w = x1 - x0;
  const bar = zoneBarOf();
  if (bar === 'both') { zoneTimeline(src, x0, y - 14, w, 12); zoneBar(src.zoneT, x0, y + 3, w, 12); }
  else if (bar === 'timeline') zoneTimeline(src, x0, y - 8, w, 16);
  else zoneBar(src.zoneT, x0, y - 8, w, 16);
}

function drawRun(now) {
  const s = S.session, st = curStep(s), col = KIND_COLOR[st.kind];
  // Warning flash: 2 Hz, under the 3 flashes per second photosensitivity limit. Steady with reduced motion.
  if (s.warn && (REDUCED.matches || Math.floor(now / 250) % 2 === 0)) {
    ctx.fillStyle = REDUCED.matches ? 'rgba(255,40,40,0.3)' : 'rgba(255,40,40,0.5)';
    ctx.fillRect(0, 0, W, W);
  }
  zoneRing(s, st);
  if (S.autoPage && now - S.autoPage.t > AUTO_PAGE_MS) { S.page = S.autoPage.back; S.autoPage = null; }
  // page dots
  const n = pageCount();
  if (S.page >= n) S.page = 0;
  for (let i = 0; i < n; i++) {
    ctx.fillStyle = i === S.page ? K.fg : K.dim2;
    ctx.beginPath(); ctx.arc(30, C - 9 * (n - 1) + i * 18, 4, 0, Math.PI * 2); ctx.fill();
  }
  if (S.page === n - 1) { drawTotals(s); return; }
  if (cfg.layout === 'large') { if (S.page === 0) drawLargeNow(s, st); else drawLargeStep(s, st, now); return; }


  txt(st.label.toUpperCase(), C, 84, 34, col, 700, 'center', 2);
  if (s.mode === 'program') {
    txt(fit(st.detail, 24, 500, 280), C, 120, 24, K.dim, 500);
    const rem = st.dur - s.stepT;
    const big = fmt(rem), sz = fitSize(big, 124, 700, 330, MONO);
    num(big, C, 210, sz, K.fg);
    txt(`Round ${st.round}/${S.session.steps[S.session.steps.length - 1].round} · step ${s.idx + 1}/${s.steps.length}`, C, 288, 24, K.dim, 500);
  } else {
    txt(`Lap ${s.lap}`, C, 120, 24, K.dim, 500);
    const big = fmt(s.stepT), sz = fitSize(big, 124, 700, 330, MONO);
    num(big, C, 210, sz, K.fg);
    txt('Total', C - 8, 288, 24, K.dim, 500, 'right');
    num(fmt(s.total), C + 2, 289, 27, K.dim, 'left');
  }
  if (s.warn) {
    rrect(C - 118, 102, 236, 38, 19); ctx.fillStyle = K.bad; ctx.fill();
    txt('HIGH HEART RATE', C, 122, 22, '#000', 700, 'center', 1);
  }
  hrBlock(s, 340);
  if (s.mode === 'program') {
    const n = s.steps[s.idx + 1];
    txt(n ? `Next  ${n.label} ${fmtShort(n.dur)}` : 'Last step', C, 398, 23, K.dim, 500);
  } else {
    txt(`Next  ${PHASE_LABEL[NEXT_PHASE[s.kind]]}`, C, 398, 23, K.dim, 500);
  }
}

// ---------- large layout ----------
// For a fogged glass and eyes without glasses: few things per page, each large.
const AUTO_PAGE_MS = 6000;
const PAGE_NAMES = { large: ['timer and heart rate', 'step', 'session totals'], packed: ['phase', 'session totals'] };
function pageCount() { return PAGE_NAMES[cfg.layout].length; }
function nextText(s, st) {
  if (s.mode === 'program') { const n = s.steps[s.idx + 1]; return n ? `Next: ${n.label} ${fmtShort(n.dur)}` : 'Last step'; }
  return `Next: ${PHASE_LABEL[NEXT_PHASE[s.kind]]}`;
}
// Page 1: the timer and the heart rate, the same size, one above the other.
function drawLargeNow(s, st) {
  const col = KIND_COLOR[st.kind];
  if (s.warn) { rrect(C - 118, 52, 236, 40, 20); ctx.fillStyle = K.bad; ctx.fill(); txt('HIGH HEART RATE', C, 73, 22, '#000', 700, 'center', 1); }
  else txt(st.label.toUpperCase(), C, 74, 36, col, 700, 'center', 2);
  const t = fmt(s.mode === 'program' ? st.dur - s.stepT : s.stepT);
  // The watch's fixed cuts (§5.7): the timer at 116, or at the long timer's 94 when it does not fit (an hour on).
  setFont(116, 700, MONO);
  const tsz = ctx.measureText(t).width <= 360 ? 116 : 94;
  setFont(tsz, 700, MONO);
  const tw = ctx.measureText(t).width;
  const h = hrText(s), vis = h !== '--', z = vis ? hrZone : -1, hc = vis ? ZONE_TEXT[z] : K.dim;
  // The zone, as a pill in its colour, stands to the left of the digits, and there is no heart (owner,
  // 2026-12-28): below zone 1 a Z0 pill, light text on the ring's dark grey for that zone; with no signal no
  // pill, "--" and "no signal" under it. The timer and the heart rate line (the pill and the digits) are
  // right-aligned on one edge, the two centred as a block: the owner's pick over a fixed box, a centred
  // group, and the line right-aligned to a centred timer. So the block re-centres when the wider line
  // changes width; between those changes nothing moves.
  setFont(116, 700, MONO);
  const PILL = 66, GAP = 16, hw = ctx.measureText(h).width;
  const lineW = (vis ? PILL + GAP : 0) + hw, right = C + Math.max(tw, lineW) / 2;
  num(t, right, 168, tsz, K.fg, 'right');
  ctx.fillStyle = K.dim2; ctx.fillRect(C - 120, 234, 240, 2);
  if (vis) {
    const px = right - hw - GAP - PILL;
    rrect(px, 280, PILL, 44, 11); ctx.fillStyle = z > 0 ? hc : ZONE_RING[0]; ctx.fill();
    // In the watch's small number cut (31 at 454).
    num('Z' + Math.max(0, z), px + PILL / 2, 302, 31, z > 0 ? '#000' : ZONE_TEXT[0], 'center');
  }
  num(h, right, 304, 116, hc, 'right');
  if (!vis) txt('no signal', right, 380, 24, K.dim, 500, 'right');
}
// Page 2: what this step is, where in the session, and what comes next, in large type.
function drawLargeStep(s, st, now) {
  const col = KIND_COLOR[st.kind], auto = !!S.autoPage;
  if (auto) {
    // The page's frame lights in the step colour while it is showing by itself.
    // At 203, just inside the zone ring (its inner edge at 209), so it crosses none of the page's lines.
    ctx.beginPath(); ctx.arc(C, C, 203, 0, Math.PI * 2); ctx.strokeStyle = col; ctx.lineWidth = 3; ctx.stroke();
  }
  // A warning stays in view on this page too: the badge above the step, as on page 1.
  if (s.warn) { rrect(C - 118, 34, 236, 38, 19); ctx.fillStyle = K.bad; ctx.fill(); txt('HIGH HEART RATE', C, 54, 22, '#000', 700, 'center', 1); }
  // The watch's fixed cuts (§5.7): the step's name at 57, or at the lines' 38 when it does not fit in 300 (inside
  // the frame at that height), cut short only then; each line at 38, or at the medium label's 28, then cut.
  const name = st.label.toUpperCase();
  setFont(57, 700);
  const nsz = ctx.measureText(name).width <= 300 ? 57 : 38;
  txt(fit(name, nsz, 700, 300), C, 118, nsz, col, 700, 'center', nsz === 57 ? 2 : 1);
  const detail = s.mode === 'program' ? (st.detail || '') : `Lap ${s.lap}`;
  const line = (text, y, color, maxW) => { setFont(38, 600); const sz = ctx.measureText(text).width <= maxW ? 38 : 28; txt(fit(text, sz, 600, maxW), C, y, sz, color, 600); };
  if (detail) line(detail, 186, K.fg, 340);
  const where = s.mode === 'program'
    ? `Round ${st.round} of ${s.steps[s.steps.length - 1].round}`
    : `Total ${fmt(s.total)}`;
  line(where, 250, K.fg, 340);
  line(nextText(s, st), 318, K.dim, 340);
  const t = fmt(s.mode === 'program' ? st.dur - s.stepT : s.stepT);
  num(t, C, 382, 33, K.dim, 'center');
}

function drawTotals(s) {
  txt('SESSION', C, 74, 26, K.dim, 600, 'center', 2);
  const rows = [
    ['Total', fmt(s.total), K.fg],
    ['Heat', fmt(s.kindT.heat), K.heat],
    ['Cold', fmt(s.kindT.cold), K.cold],
    ['Rest', fmt(s.kindT.rest), K.rest],
    ['Max HR', s.hrMax ? String(Math.round(s.hrMax)) : '--', K.fg],
  ];
  rows.forEach(([k, v, c], i) => {
    const y = 128 + i * 54;
    txt(k, 96, y, 26, K.dim, 500, 'left');
    num(v, 358, y, 36, c, 'right');
  });
}

function drawSummary() {
  const m = S.summary;
  icon('save', C, 70, 22, K.ok);
  // One line: "Saved:" (Premium) or "Ended:" (Lite, which records nothing) in white, the session name in grey,
  // centred as a unit.
  setFont(30, 600);
  const head = m.kept ? 'Saved: ' : 'Ended: ', hw = ctx.measureText(head).width;
  const name = fit(m.name, 30, 500, 300 - hw);
  setFont(30, 500);
  const nw = ctx.measureText(name).width, hx = C - (hw + nw) / 2;
  txt(head, hx, 120, 30, K.fg, 600, 'left');
  txt(name, hx + hw, 120, 30, K.dim, 500, 'left');
  const rows = [
    ['Time', fmt(m.total), K.fg],
    [m.mode === 'program' ? 'Rounds' : 'Heat laps', String(m.rounds), K.fg],
    ['Heat', fmt(m.heat), K.heat],
    ['Cold', fmt(m.cold), K.cold],
    ['Avg/max HR', m.avg ? `${m.avg}/${m.max}` : '--', K.fg],
  ];
  if (m.warnN) rows[1] = ['Warnings', `${m.warnN}× ${fmt(m.warnT)}`, K.bad];
  const L = 98, R = 356;
  rows.forEach(([k, v, c], i) => {
    const y = 170 + i * 40;
    setFont(30, 700, MONO);
    const vw = ctx.measureText(v).width;
    // The label gets whatever space the value leaves, so the two can never overlap.
    txt(fit(k, 24, 500, R - vw - 14 - L), L, y, 24, K.dim, 500, 'left');
    num(v, R, y, 30, c, 'right');
  });
  zoneStrips(m, 374, L, R);
  bezelArc(START_ANGLE, 16, K.ok);
}

// The About page: the name of the edition, its version and the build it came from.
function drawAbout() {
  txt(demo() ? 'Sauna Demo' : premium() ? 'Sauna Premium' : 'Sauna', C, 66, 36, K.heat, 600);
  txt('Version 0.1.0', C, 108, 30, K.fg, 600);
  txt('Build 0000000', C, 140, 23, K.dim, 500);
  // The credit names the three typefaces the app carries, whichever is set, and keeps Barlow's face: Sauuna
  // 0.1.0 has no ł or ś for its own author's name (design.md §5.7).
  FONT = FACES.barlow.label;
  paragraph('Fonts: Sauuna, Copyright 2026 Wacław Kuśnierczyk. Barlow Semi Condensed, Copyright 2017 The Barlow Project Authors. Inconsolata, Copyright 2006 The Inconsolata Project Authors. As bitmaps, under the SIL Open Font License 1.1: openfontlicense.org', 184, 27, 21, K.dim);
  applyFont();
}

function drawOverlays(now) {
  const b = S.banner;
  if (b && now - b.t < 2200 && S.screen === 'run') {
    const col = KIND_COLOR[b.st.kind];
    rrect(72, 158, 310, 138, 24);
    ctx.fillStyle = 'rgba(8,10,12,0.94)'; ctx.fill();
    ctx.strokeStyle = col; ctx.lineWidth = 4; ctx.stroke();
    icon(b.st.kind, 122, 210, 24, col);
    txt(fit(b.st.label.toUpperCase(), 36, 700, 200), 158, 210, 36, K.fg, 700, 'left', 1);
    const sub = b.st.dur ? `${fmtShort(b.st.dur)}${b.st.detail ? ' · ' + b.st.detail : ''}` : 'Phase started';
    txt(fit(sub, 22, 500, 270), C, 260, 22, K.dim, 500);
  }
  const t = S.toast;
  if (t && now - t.t < 1800) {
    setFont(24, 600);
    const w = Math.min(340, ctx.measureText(t.text).width + 40);
    rrect(C - w / 2, 376, w, 44, 22);
    ctx.fillStyle = '#2a3036'; ctx.fill();
    txt(fit(t.text, 24, 600, w - 30), C, 399, 24, K.fg, 600);
  }
}

// The watch's own screens (the face, the activity list, and the settings menus, Menu2) draw in the system's
// font whatever the Font setting; only the app's screens follow it. Barlow stands in for the system's font.
const SYSTEM_SCREENS = ['face', 'acts', 'settings', 'progmenu'];
function draw(now) {
  ctx.fillStyle = '#000';
  ctx.fillRect(0, 0, W, W);
  if (SYSTEM_SCREENS.includes(S.screen)) { FONT = FACES.barlow.label; MONO = FACES.barlow.mono; } else applyFont();
  switch (S.screen) {
    case 'face': drawFace(); break;
    case 'splash': drawSplash(); break;
    case 'acts': drawList('ACTIVITIES', ACTS, S.sel.acts); bezelArc(START_ANGLE, 16, K.heat); break;
    case 'sauna': drawList('SAUNA', LISTS.sauna.items(), S.sel.sauna, K.heat); bezelArc(START_ANGLE, 16, K.heat); break;
    case 'progs':
      if (LISTS.progs.items().length) drawList('PROGRAMS', LISTS.progs.items(), S.sel.progs, K.heat);
      else { txt('PROGRAMS', C, 66, 26, K.heat, 600, 'center', 2); txt('No programs chosen', C, 220, 30, K.fg, 600); txt('Hold UP for settings', C, 256, 23, K.dim, 500); }
      bezelArc(START_ANGLE, 16, K.heat); break;
    case 'progmenu': drawList('PROGRAMS', LISTS.progmenu.items(), S.sel.progmenu, K.dim); break;
    case 'prog': drawProgDetail(); break;
    case 'pre': drawPre(); break;
    case 'notice': drawNotice(); break;
    case 'noticeMore': drawNoticeMore(); break;
    case 'run': drawRun(now); break;
    case 'pause': {
      const s = S.session;
      drawList(s.complete ? 'COMPLETE' : `PAUSED · ${fmt(s.total)}`, LISTS.pause.items(), S.sel.pause, s.complete ? K.ok : K.dim);
      bezelArc(START_ANGLE, 16, K.heat);
      break;
    }
    case 'confirm': drawList('DISCARD SESSION?', LISTS.confirm.items(), S.sel.confirm, K.bad); bezelArc(START_ANGLE, 16, K.heat); break;
    case 'summary': drawSummary(); break;
    case 'settings': drawList('SETTINGS', LISTS.settings.items(), S.sel.settings, K.dim); break;
    case 'about': drawAbout(); break;
  }
  drawOverlays(now);
}

// ---------- side panel ----------
// The edition's programs: Lite's five, or Premium's ten, each with its switch, at most eight on.
function renderPrograms() {
  const ul = document.getElementById('progs');
  ul.innerHTML = '';
  document.getElementById('progs-hint').textContent = premium()
    ? `The ten built-in programs. Those switched on are listed on the watch, at most ${MOST_LISTED}: switch them here, or in the watch's settings under Programs. ${listedPrograms().length} on.`
    : 'The first five built-in programs, listed on the watch, fixed. Lite has no others.';
  const all = premium() ? LIBRARY : LIBRARY.slice(0, LITE_PROGRAMS);
  all.forEach((p, i) => {
    const li = document.createElement('li');
    const head = document.createElement('div'); head.className = 'ph';
    const n = document.createElement(premium() ? 'label' : 'span'); n.className = 'pn';
    if (premium()) {
      const box = document.createElement('input'); box.type = 'checkbox';
      box.checked = cfg.listed.includes(i);
      box.disabled = !box.checked && cfg.listed.length >= MOST_LISTED;
      box.addEventListener('change', () => {
        const on = toggleProgram(i);
        if (on !== null) log('settings', '', `${p.name}: ${on ? 'listed' : 'not listed'}`);
        settingsChanged();
      });
      const name = document.createElement('span'); name.textContent = p.name;
      n.append(box, name);
    } else {
      n.textContent = p.name;
    }
    const m = document.createElement('span'); m.className = 'pm'; m.textContent = `${p.rounds} rounds · ${fmtMin(p.total)}`;
    head.append(n, m);
    const bar = document.createElement('div'); bar.className = 'pbar';
    bar.setAttribute('aria-hidden', 'true');
    for (const s of p.steps) { const i = document.createElement('i'); i.className = 'k-' + s.kind; i.style.flexGrow = s.dur; bar.append(i); }
    const d = document.createElement('div'); d.className = 'pd';
    const byRound = [];
    for (const s of p.steps) (byRound[s.round - 1] = byRound[s.round - 1] || []).push(`${s.label} ${fmtShort(s.dur)}${s.kind === 'heat' ? ' at ' + s.detail.split(' · ')[0] : ''}`);
    const same = byRound.every(r => r.join() === byRound[0].join());
    d.textContent = same
      ? `${p.rounds} × ${byRound[0].join(', ')}`
      : byRound.map((r, i) => `Round ${i + 1}: ${r.join(', ')}`).join('. ');
    if (!same) d.textContent += '.';
    li.append(head, bar, d);
    ul.append(li);
  });
}
function renderZones() {
  const c = cutoffs(), t = document.getElementById('zones');
  t.innerHTML = '';
  for (let z = 5; z >= 1; z--) {
    const lo = c[z - 1], hi = z < 5 ? c[z] - 1 : zoneMax();
    const tr = document.createElement('tr');
    tr.innerHTML = '<td class="sw"><i></i></td><td></td><td></td><td></td>';
    tr.children[0].firstChild.style.background = ZONE_RING[z];
    tr.children[1].textContent = `Zone ${z}`;
    tr.children[2].textContent = `${lo}–${hi} bpm`;
    tr.children[3].textContent = `${ZONE_PCT[z - 1] * 100}–${z < 5 ? ZONE_PCT[z] * 100 : 100}%`;
    t.append(tr);
  }
}
const maxIn = document.getElementById('max-hr');
maxIn.value = cfg.maxHr;
maxIn.addEventListener('change', () => {
  const v = Math.round(+maxIn.value);
  cfg.maxHr = Number.isFinite(v) ? Math.min(220, Math.max(120, v)) : 175;
  maxIn.value = cfg.maxHr;
  saveCfg(); renderZones(); renderWarn();
  log('profile', '', `max HR ${cfg.maxHr}, zones updated`);
});
const warnIn = document.getElementById('warn-bpm');
warnIn.value = cfg.warnBpm;
warnIn.addEventListener('change', () => {
  const v = Math.round(+warnIn.value);
  cfg.warnBpm = Number.isFinite(v) ? Math.min(220, Math.max(100, v)) : 165;
  warnIn.value = cfg.warnBpm;
  saveCfg(); renderWarn();
});
function renderWarn() {
  const thr = warnLevel();
  document.getElementById('warn-custom').disabled = !premium();
  for (const v of ['timeline', 'both']) document.getElementById('zbar-' + v).disabled = !premium();
  for (const inp of document.querySelectorAll('input[name="warnAt"], input[name="zoneBar"]')) {
    inp.checked = inp.value === (inp.name === 'warnAt' ? warnAt() : zoneBarOf());
  }
  warnIn.disabled = warnAt() !== 'custom';
  warnIn.closest('label').style.opacity = warnIn.disabled ? 0.45 : 1;
  document.getElementById('warn-hint').textContent = thr
    ? `Starts at ${thr} bpm, stops below ${thr - HR_HYST}. While on, the watch vibrates every few seconds and the screen flashes red.`
    : 'No heart rate warning.';
}
for (const name of ['edition', 'speed', 'wear', 'response', 'warnAt', 'zoneBar', 'layout', 'font']) {
  for (const inp of document.querySelectorAll(`input[name="${name}"]`)) {
    inp.checked = cfg[name] === inp.value;
    inp.addEventListener('change', () => {
      if (inp.checked && name === 'edition' && S.session) { settingsChanged(); return; }
      if (inp.checked) {
        cfg[name] = inp.value; saveCfg(); settingsChanged();
        if (name === 'edition') log('sim', '', `${demo() ? 'Demo' : premium() ? 'Premium' : 'Lite'}: ${demo() ? 'Premium\'s screens on made-up data, nothing recorded' : premium() ? 'every setting, the session recorded' : 'Watch, Running screen, Warn at and Font, nothing recorded'}`);
      }
      if (lastPointer) inp.blur();
    });
  }
}
// Whatever changed a setting, here or in the watch's menu: the side panel and the menu follow.
// The running screen's pages differ between layouts, so a change of layout starts again on page 1.
let shownLayout = cfg.layout;
function settingsChanged() {
  if (cfg.layout !== shownLayout) { shownLayout = cfg.layout; S.page = 0; S.autoPage = null; S.banner = null; }
  for (const inp of document.querySelectorAll('input[name="wear"], input[name="edition"], input[name="layout"], input[name="font"]')) inp.checked = cfg[inp.name] === inp.value;
  applyFont();
  S.sel.settings = Math.min(S.sel.settings, shownRows().length - 1);
  // A program opened before the change may no longer be listed (another edition, or switched off): it
  // is closed, as on the watch, from its detail or from the notice before it starts, and the list
  // starts again at its top. One still listed stays open and selected (design.md §8).
  const listed = listedPrograms();
  S.sel.progs = Math.max(0, Math.min(S.sel.progs, listed.length - 1));
  if (S.prog && listed.includes(S.prog)) S.sel.progs = listed.indexOf(S.prog);
  if (S.prog && !listed.includes(S.prog)) {
    S.prog = null; S.sel.progs = 0;
    if (S.screen === 'prog') go('progs');
    if (S.menuFrom === 'prog') S.menuFrom = 'progs';
  }
  if ((S.screen === 'notice' || S.screen === 'noticeMore') && S.pending && S.pending.prog && !listed.includes(S.pending.prog)) {
    S.pending = null; S.prog = null; S.sel.progs = 0;
    go('progs');
  }
  // Lite has no Programs menu: switched to Lite inside Premium's, the watch shows Lite's settings.
  if (S.screen === 'progmenu' && !premium()) { S.sel.settings = 0; go('settings'); }
  renderPrograms();
  S.sel.pause = Math.min(S.sel.pause, LISTS.pause.items().length - 1);
  warnIn.value = cfg.warnBpm;
  renderEdition(); renderZones(); renderWarn(); renderLegend();
}
// The watch switches editions only before a session: the switch is locked while one is under way.
function lockEdition() {
  const lock = !!S.session;
  for (const inp of document.querySelectorAll('input[name="edition"]')) inp.disabled = lock;
  document.getElementById('ed-lock').hidden = !lock;
}
function renderEdition() {
  document.getElementById('ed-hint').textContent = demo()
    ? `Sauna Demo, a free app of its own. Premium's screens, settings and programs, on made-up data: it reads no sensors, shows no notice, records nothing (pause offers Resume and End), and plays ${DEMO_SPEED} times faster than real time, so a program passes in a few minutes. Hold UP before a session for its settings menu.`
    : premium()
    ? 'Sauna Premium. Every setting, all ten programs with up to eight listed, and the session recorded as a Garmin activity: pause offers Resume, Save and Discard. Hold UP before a session for its settings menu.'
    : 'Sauna Lite, free. Four settings, Watch, Running screen (large or packed), Warn at (off, zone 5, the max heart rate) and Font; the rest are fixed at their defaults, the first five programs listed. It records nothing: pause offers Resume and End, and the session ends on the summary, on the watch only. Hold UP before a session for its settings menu.';
}

const tel = {
  screen: document.getElementById('t-screen'), mode: document.getElementById('t-mode'), phase: document.getElementById('t-phase'),
  step: document.getElementById('t-step'), total: document.getElementById('t-total'), hr: document.getElementById('t-hr'),
};
function updateTelemetry() {
  const s = S.session;
  tel.screen.textContent = SCREEN_NAME[S.screen];
  tel.mode.textContent = s ? (s.mode === 'program' ? 'Program' : 'Tracker') : '–';
  if (s) {
    const st = curStep(s);
    tel.phase.textContent = s.mode === 'program' ? `${st.label}, step ${s.idx + 1}/${s.steps.length}` : `${st.label}, lap ${s.lap}`;
    tel.step.textContent = s.mode === 'program' ? `${fmt(s.stepT)} of ${fmt(st.dur)}` : fmt(s.stepT);
    tel.total.textContent = fmt(s.total) + (S.screen === 'run' ? ` (${demo() ? DEMO_SPEED : cfg.speed}×)` : ' paused');
  } else {
    tel.phase.textContent = tel.step.textContent = tel.total.textContent = '–';
  }
  tel.hr.textContent = hrVisible(s)
    ? `${hrShown} shown, ${Math.round(hrRaw)} raw · ${hrZone ? 'zone ' + hrZone : 'below zone 1'}`
    : `-- (strap, ${hrShown} bpm)`;
}

// ---------- loop ----------
let last = performance.now(), lastTel = 0;
function frame(now) {
  const dt = Math.min(0.25, (now - last) / 1000);
  last = now;
  const s = S.session;
  if (s && S.screen === 'run') {
    let rem = dt * (demo() ? DEMO_SPEED : +cfg.speed);
    while (rem > 0 && S.screen === 'run') {
      const h = Math.min(rem, 1);
      rem -= h;
      tickSession(s, h);
      if (s.mode === 'program' && s.stepT >= s.steps[s.idx].dur) advance(s, false);
    }
  } else {
    tickHR(dt, null);
    sensorTick(dt);
  }
  if (S.screen === 'splash' && now - S.splashAt >= SPLASH_MS) go('sauna');
  if (s && s.warn && S.screen === 'run' && now - s.lastBuzz > 2500) { vibrate(); s.lastBuzz = now; }
  draw(now);
  if (now - lastTel > 200) { updateTelemetry(); updateFF(); lockEdition(); lastTel = now; }
  requestAnimationFrame(frame);
}

renderPrograms();
renderEdition();
renderZones();
renderWarn();
renderLegend();
log('app', '', 'watch face shown, press START');
const boot = () => { placeLegend(); requestAnimationFrame(frame); };
applyFont();
if (document.fonts && document.fonts.ready) Promise.all([document.fonts.ready, document.fonts.load('20px "Sauuna"')]).then(boot, boot); else boot();
  return { S, cfg, frame, draw, go, press, physDown, physUp, releaseAll, releaseKeys, startSession, finishSession, tickSession, advance, fastForward, settingsChanged, LIBRARY, listedPrograms, curStep, KIND_COLOR, BTN_ANGLE, placeLabels, placeLegend };
};
SaunaWatch.STORE = "sauna-watch-sim-v1";
SaunaWatch.BENCH = "<div class=\"page\">\n  <header>\n    <h1>Sauna Watch Simulator</h1>\n    <p>A browser model of the Connect IQ sauna app on a 5-button round watch. It starts on the watch face. Press START to open the activity list, scroll to Sauna, then pick Tracker or Program. Keys: <kbd>\u2191</kbd> <kbd>\u2193</kbd> for UP and DOWN, <kbd>Enter</kbd> for START, <kbd>Esc</kbd> for BACK. <kbd>Q</kbd> <kbd>W</kbd> <kbd>S</kbd> <kbd>O</kbd> <kbd>L</kbd> press the physical buttons directly, as in the Asteroids simulator. Holding UP for one second sends <code>onMenu</code>: before a session, it opens the app's settings menu. The Edition card switches between Lite and Premium, which differ in their settings and in how a session ends.</p>\n  </header>\n\n  <div class=\"bench\">\n    <section class=\"stage\" aria-label=\"Simulated watch\">\n      <div class=\"device\" id=\"device\">\n        <div class=\"watch\" id=\"watch\">\n          <div class=\"screen\"><canvas id=\"cv\" width=\"454\" height=\"454\" aria-label=\"Watch screen\"></canvas></div>\n        </div>\n      </div>\n      <div class=\"legend-box\" id=\"legend-box\">\n      <table class=\"legend\" id=\"legend\" aria-label=\"Button actions on the current screen\">\n        <thead><tr><th>Button</th><th>Key</th><th id=\"legend-now\">Now</th></tr></thead>\n        <tbody></tbody>\n      </table>\n      <p class=\"hint keyhint\">Actions fire on <code>onKey</code>, after release, as in the Asteroids model. UP waits for release so a long press can become <code>onMenu</code> without also scrolling.</p>\n      </div>\n    </section>\n\n    <aside class=\"rail\">\n      <section class=\"card\" aria-labelledby=\"h-ed\">\n        <h3 id=\"h-ed\">Edition</h3>\n        <div class=\"seg\" role=\"radiogroup\" aria-labelledby=\"h-ed\">\n          <input type=\"radio\" name=\"edition\" id=\"ed-lite\" value=\"lite\"><label for=\"ed-lite\">Sauna Lite, free</label>\n          <input type=\"radio\" name=\"edition\" id=\"ed-premium\" value=\"premium\"><label for=\"ed-premium\">Sauna Premium</label>\n          <input type=\"radio\" name=\"edition\" id=\"ed-demo\" value=\"demo\"><label for=\"ed-demo\">Demo</label>\n        </div>\n        <p class=\"hint\" id=\"ed-hint\"></p>\n        <p class=\"hint\" id=\"ed-lock\" hidden>The watch switches only before a session: end this one first.</p>\n      </section>\n\n      <section class=\"card\" aria-labelledby=\"h-sim\">\n        <h3 id=\"h-sim\">Simulation</h3>\n        <div class=\"field\">\n          <span id=\"lbl-speed\">Session clock</span>\n          <div class=\"seg\" role=\"radiogroup\" aria-labelledby=\"lbl-speed\">\n            <input type=\"radio\" name=\"speed\" id=\"speed-1\" value=\"1\"><label for=\"speed-1\">Real time</label>\n            <input type=\"radio\" name=\"speed\" id=\"speed-10\" value=\"10\"><label for=\"speed-10\">10\u00d7</label>\n            <input type=\"radio\" name=\"speed\" id=\"speed-60\" value=\"60\"><label for=\"speed-60\">60\u00d7</label>\n          </div>\n          <div class=\"btnrow\">\n            <button type=\"button\" class=\"tool\" id=\"ff-next\">Skip to next phase</button>\n            <button type=\"button\" class=\"tool\" id=\"ff-end\">Skip to end</button>\n          </div>\n          <p class=\"hint\" id=\"ff-hint\">Start a session to skip ahead.</p>\n        </div>\n        <div class=\"field\">\n          <span id=\"lbl-wear\">Watch</span>\n          <div class=\"seg\" role=\"radiogroup\" aria-labelledby=\"lbl-wear\">\n            <input type=\"radio\" name=\"wear\" id=\"wear-wrist\" value=\"wrist\"><label for=\"wear-wrist\">On wrist</label>\n            <input type=\"radio\" name=\"wear\" id=\"wear-strap\" value=\"strap\"><label for=\"wear-strap\">Off wrist, chest strap</label>\n          </div>\n          <p class=\"hint\">Off wrist, the strap's ANT+ signal drops while you are under water, so the cold phase shows no heart rate. Before the first session on the wrist, the watch says what Garmin rates it for.</p>\n          <button type=\"button\" class=\"tool\" id=\"notice-again\">Show the notice again</button>\n        </div>\n        <div class=\"field\">\n          <span id=\"lbl-font\">Font</span>\n          <div class=\"seg\" role=\"radiogroup\" aria-labelledby=\"lbl-font\">\n            <input type=\"radio\" name=\"font\" id=\"font-sauuna\" value=\"sauuna\"><label for=\"font-sauuna\">Sauuna</label>\n            <input type=\"radio\" name=\"font\" id=\"font-barlow\" value=\"barlow\"><label for=\"font-barlow\">Barlow</label>\n          </div>\n          <p class=\"hint\">A setting in both editions, on the phone and on the watch. Sauuna, made for reading a watch through fog, by default; Barlow, narrower, fits more on a line. The watch face, the activity list and the settings menus are the watch's own and keep its font.</p>\n        </div>\n      </section>\n\n      <section class=\"card\" aria-labelledby=\"h-zones\">\n        <h3 id=\"h-zones\">Heart rate zones</h3>\n        <label class=\"inline\" for=\"max-hr\">Max heart rate <input type=\"number\" id=\"max-hr\" min=\"120\" max=\"220\" step=\"1\"> bpm</label>\n        <table class=\"zones\" id=\"zones\" aria-label=\"Zone cutoffs\"></table>\n        <p class=\"hint\">Cutoffs follow Garmin's default method, a percentage of max heart rate. On the watch the app would read the user's own zones with <code>UserProfile.getHeartRateZones()</code>, so changes made in Garmin Connect carry over. Sauna-specific cutoffs can override them later.</p>\n        <div class=\"field\">\n          <span id=\"lbl-resp\">Heat response (simulated person)</span>\n          <div class=\"seg\" role=\"radiogroup\" aria-labelledby=\"lbl-resp\">\n            <input type=\"radio\" name=\"response\" id=\"resp-mild\" value=\"mild\"><label for=\"resp-mild\">Mild</label>\n            <input type=\"radio\" name=\"response\" id=\"resp-typical\" value=\"typical\"><label for=\"resp-typical\">Typical</label>\n            <input type=\"radio\" name=\"response\" id=\"resp-strong\" value=\"strong\"><label for=\"resp-strong\">Strong</label>\n          </div>\n        </div>\n        <div class=\"field\">\n          <span id=\"lbl-layout\">Running screen</span>\n          <div class=\"seg\" role=\"radiogroup\" aria-labelledby=\"lbl-layout\">\n            <input type=\"radio\" name=\"layout\" id=\"layout-large\" value=\"large\"><label for=\"layout-large\">Large, three pages</label>\n            <input type=\"radio\" name=\"layout\" id=\"layout-packed\" value=\"packed\"><label for=\"layout-packed\">Packed, two pages</label>\n          </div>\n          <p class=\"hint\">Large is the default: in the sauna the glass fogs and nobody wears glasses. Page 1 holds the timer and heart rate at the same size, page 2 the step, round and next step; page 2 shows by itself for a few seconds at each step change. Both editions.</p>\n        </div>\n        <div class=\"field\">\n          <span id=\"lbl-zbar\">Zone strip on the summary</span>\n          <div class=\"seg\" role=\"radiogroup\" aria-labelledby=\"lbl-zbar\">\n            <input type=\"radio\" name=\"zoneBar\" id=\"zbar-cumulative\" value=\"cumulative\"><label for=\"zbar-cumulative\">Time per zone</label>\n            <input type=\"radio\" name=\"zoneBar\" id=\"zbar-timeline\" value=\"timeline\"><label for=\"zbar-timeline\">Timeline</label>\n            <input type=\"radio\" name=\"zoneBar\" id=\"zbar-both\" value=\"both\"><label for=\"zbar-both\">Both</label>\n          </div>\n          <p class=\"hint\">Time per zone sorts the session by zone, like a histogram laid end to end. Timeline keeps the order, start to end, with a notch at each phase change. Both stacks the timeline above the time per zone. A Premium setting: Lite always shows the time per zone.</p>\n        </div>\n        <div class=\"field\">\n          <span id=\"lbl-warn\">Warn (vibrate and flash) at</span>\n          <div class=\"seg\" role=\"radiogroup\" aria-labelledby=\"lbl-warn\">\n            <input type=\"radio\" name=\"warnAt\" id=\"warn-off\" value=\"off\"><label for=\"warn-off\">Off</label>\n            <input type=\"radio\" name=\"warnAt\" id=\"warn-z5\" value=\"z5\"><label for=\"warn-z5\">Zone 5 floor</label>\n            <input type=\"radio\" name=\"warnAt\" id=\"warn-max\" value=\"max\"><label for=\"warn-max\">Max HR</label>\n            <input type=\"radio\" name=\"warnAt\" id=\"warn-custom\" value=\"custom\"><label for=\"warn-custom\">Custom</label>\n          </div>\n          <label class=\"inline\" for=\"warn-bpm\">Custom level (Premium) <input type=\"number\" id=\"warn-bpm\" min=\"100\" max=\"220\" step=\"1\"> bpm</label>\n          <p class=\"hint\" id=\"warn-hint\"></p>\n        </div>\n      </section>\n\n      <section class=\"card\" aria-labelledby=\"h-progs\">\n        <h3 id=\"h-progs\">Programs on the watch</h3>\n        <p class=\"hint\" id=\"progs-hint\"></p>\n        <ul class=\"progs\" id=\"progs\"></ul>\n        <div class=\"keyrow\"><span><i class=\"k-heat\"></i>Heat</span><span><i class=\"k-cold\"></i>Cold</span><span><i class=\"k-rest\"></i>Rest</span></div>\n      </section>\n\n      <section class=\"card\" aria-labelledby=\"h-tel\">\n        <h3 id=\"h-tel\">Session</h3>\n        <dl class=\"stats\">\n          <div><dt>Screen</dt><dd id=\"t-screen\">\u2013</dd></div>\n          <div><dt>Mode</dt><dd id=\"t-mode\">\u2013</dd></div>\n          <div><dt>Phase</dt><dd id=\"t-phase\">\u2013</dd></div>\n          <div><dt>Phase time</dt><dd id=\"t-step\">\u2013</dd></div>\n          <div><dt>Session time</dt><dd id=\"t-total\">\u2013</dd></div>\n          <div><dt>Heart rate</dt><dd id=\"t-hr\">\u2013</dd></div>\n        </dl>\n        <p class=\"hint\">Heart rate is a simple model: it climbs in the heat, spikes on cold shock, then settles while resting. The sensor samples it once a second with noise. The watch shows a smoothed value that changes only when it has moved by about one beat, and drops a zone only 2 bpm below the cutoff.</p>\n      </section>\n\n      <section class=\"card\" aria-labelledby=\"h-log\">\n        <h3 id=\"h-log\">Firmware events</h3>\n        <ol class=\"log\" id=\"log\"></ol>\n      </section>\n    </aside>\n  </div>\n</div>";
SaunaWatch.CSS = ".sim {background: var(--sim-bg); color: var(--sim-ink); font-family: var(--sim-font-ui); font-size: 15px; line-height: 1.45;}\n.sim .page {max-width: 1100px; margin: 0 auto; padding-inline: 16px; padding-block: 22px 36px; display: grid; gap: 18px;}\n.sim header {display: grid; gap: 4px;}\n.sim header h1 {margin: 0; font-size: 30px; font-weight: 700; letter-spacing: 0.01em; text-wrap: balance;}\n.sim header p {margin: 0; color: var(--sim-muted); max-width: 72ch;}\n.sim kbd {font-family: var(--sim-font-mono); font-size: 12px; padding: 1px 5px; border: 1px solid var(--sim-line); border-bottom-width: 2px; border-radius: 4px; background: var(--sim-panel); color: var(--sim-ink); white-space: nowrap;}\n.sim .bench {display: grid; grid-template-columns: minmax(0, 1fr) 360px; gap: 18px; align-items: start;}\n@media (max-width: 880px) {\n.sim .bench {grid-template-columns: minmax(0, 1fr);}\n}\n.sim .stage {min-width: 0; background: var(--sim-panel); border: 1px solid var(--sim-line); border-radius: 14px; padding-inline: 16px; padding-block: 34px 18px; display: grid; justify-items: center; gap: 22px;}\n@media (min-width: 881px) {\n.sim .stage {position: sticky; top: 12px;}\n.sim .bench .watch {--size: min(330px, calc(100vh - 110px), 40vw); --size: min(330px, calc(100dvh - 110px), 40vw);}\n}\n.sim .legend-box {box-sizing: border-box; width: 100%; max-width: 460px; display: grid; gap: 22px; justify-items: center;}\n.sim .rail .legend-box {max-width: none;}\n.sim .device {position: relative; padding-inline: 118px;}\n@media (max-width: 640px), (min-width: 881px) and (max-width: 1010px) {\n.sim .device {padding-inline: 0;}\n.sim .blabel {display: none;}\n}\n.sim .watch {--size: min(330px, 72vw);\n  position: relative; width: var(--size); height: var(--size); border-radius: 50%;\n  background: radial-gradient(circle at 34% 28%, var(--sim-bezel-a), var(--sim-bezel-b) 72%);\n  box-shadow: 0 14px 34px rgba(0, 0, 0, 0.32), inset 0 0 0 2px rgba(255, 255, 255, 0.07);}\n.sim .watch::after {content: \"\"; position: absolute; inset: 3.5%; border-radius: 50%;\n  background: repeating-conic-gradient(from 0deg, rgba(255,255,255,0.18) 0 0.6deg, transparent 0.6deg 6deg);\n  -webkit-mask: radial-gradient(circle, transparent 66%, #000 67%, #000 70%, transparent 71%);\n          mask: radial-gradient(circle, transparent 66%, #000 67%, #000 70%, transparent 71%);\n  pointer-events: none;}\n.sim .screen {position: absolute; inset: 9%; border-radius: 50%; overflow: hidden; background: #000; box-shadow: 0 0 0 3px #050607, 0 0 0 5px #2c3237;}\n.sim .screen canvas {display: block; width: 100%; height: 100%;}\n.sim .hw {position: absolute; left: 50%; top: 50%; width: 58px; height: 36px; margin: -18px 0 0 -29px;\n  border: 0; padding: 0; background: transparent; cursor: pointer; touch-action: none; -webkit-tap-highlight-color: transparent;\n  transform: rotate(var(--a)) translateY(calc(var(--size) / -2 - 5px));}\n.sim .hw::before {content: \"\"; position: absolute; left: 9px; right: 9px; top: 12px; height: 12px; border-radius: 4px;\n  background: linear-gradient(var(--sim-btn-hi), var(--sim-btn)); box-shadow: 0 1px 2px rgba(0,0,0,0.5);\n  transition: transform 60ms, background 60ms;}\n.sim .hw.down::before {background: var(--sim-press); transform: translateY(4px);}\n.sim .hw[data-btn=\"LIGHT\"]::before {background: linear-gradient(#85807c, #4d4946);}\n.sim .hw:focus-visible {outline: 2px solid var(--sim-accent); outline-offset: 2px; border-radius: 6px;}\n.sim .blabel {position: absolute; width: 104px; font-size: 13px; line-height: 1.2; color: var(--sim-muted); transform: translateY(-50%); pointer-events: none;}\n.sim .blabel b {display: block; font-weight: 600; color: var(--sim-ink);}\n.sim .blabel.l {text-align: right;}\n.sim .blabel.on b {color: var(--sim-accent);}\n@keyframes buzz-s { 0%,100% { transform: translate(0,0) } 25% { transform: translate(2px,-1px) } 50% { transform: translate(-2px,1px) } 75% { transform: translate(1px,1px) } }\n.sim .watch.buzz {animation: buzz-s 90ms linear 3;}\n@media (prefers-reduced-motion: reduce) {\n.sim .watch.buzz {animation: none; box-shadow: 0 0 0 3px var(--sim-accent), 0 14px 34px rgba(0,0,0,0.32);}\n}\n.sim .legend {width: 100%; max-width: 460px; border-collapse: collapse; font-size: 14px; table-layout: fixed;}\n.sim .legend th, .sim .legend td {white-space: nowrap; overflow: hidden; text-overflow: ellipsis;}\n.sim .legend th:first-child {width: 80px;}\n.sim .legend th {text-align: left; font-weight: 600; font-size: 12px; text-transform: uppercase; letter-spacing: 0.06em; color: var(--sim-muted); padding: 0 8px 6px 0; border-bottom: 1px solid var(--sim-line);}\n.sim .legend td {padding: 5px 8px 5px 0; border-bottom: 1px solid var(--sim-line); vertical-align: top;}\n.sim .legend th:nth-child(2) {width: 110px;}\n.sim .legend kbd + kbd {margin-left: 4px;}\n.sim .legend tr:last-child td {border-bottom: 0;}\n.sim .legend .sys {color: var(--sim-muted);}\n.sim .keyhint {width: 100%; max-width: 460px;}\n.sim .rail {display: grid; gap: 14px; min-width: 0;}\n.sim .card {background: var(--sim-panel); border: 1px solid var(--sim-line); border-radius: 14px; padding-inline: 16px; padding-block: 14px 16px; display: grid; gap: 12px; min-width: 0;}\n.sim .card h3 {margin: 0; font-size: 13px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.08em; color: var(--sim-muted);}\n.sim .field {display: grid; gap: 5px;}\n.sim .field > span {font-size: 14px; font-weight: 500;}\n.sim .seg {display: flex; flex-wrap: wrap; border: 1px solid var(--sim-line); border-radius: 8px; overflow: hidden;}\n.sim .seg input {position: absolute; opacity: 0; pointer-events: none;}\n.sim .seg label {flex: 1 1 auto; text-align: center; padding: 5px 9px; font-size: 13.5px; cursor: pointer; border-left: 1px solid var(--sim-line); user-select: none; white-space: nowrap;}\n.sim .seg label:first-of-type {border-left: 0;}\n.sim .seg input:checked + label {background: var(--sim-accent); color: var(--sim-accent-ink); font-weight: 600;}\n.sim .seg input:focus-visible + label {outline: 2px solid var(--sim-accent); outline-offset: -3px;}\n.sim .seg input:disabled + label {opacity: 0.45; cursor: not-allowed;}\n.sim .hint {font-size: 13px; color: var(--sim-muted); margin: 0;}\n.sim .tool {justify-self: start; font: inherit; font-size: 14px; font-weight: 600; padding: 6px 12px; border-radius: 8px; border: 1px solid var(--sim-line); background: var(--sim-bg); color: var(--sim-ink); cursor: pointer;}\n.sim .tool:hover:not(:disabled) {border-color: var(--sim-accent);}\n.sim .tool:disabled {opacity: 0.45; cursor: not-allowed;}\n.sim .btnrow {display: flex; flex-wrap: wrap; gap: 8px;}\n.sim .tool:active {transform: translateY(1px);}\n.sim .tool:focus-visible {outline: 2px solid var(--sim-accent); outline-offset: 2px;}\n.sim .progs {list-style: none; margin: 0; padding: 0; display: grid; gap: 12px;}\n.sim .progs li {display: grid; gap: 4px; min-width: 0;}\n.sim .progs .ph {display: flex; justify-content: space-between; gap: 8px; align-items: baseline;}\n.sim .progs .pn {font-weight: 600; font-size: 15px; display: inline-flex; align-items: center; gap: 6px;}\n.sim .progs .pn input {margin: 0; accent-color: var(--sim-accent);}\n.sim .progs .pm {font-family: var(--sim-font-mono); font-size: 12px; color: var(--sim-muted); font-variant-numeric: tabular-nums; white-space: nowrap;}\n.sim .progs .pd {font-size: 13px; color: var(--sim-muted); overflow-wrap: anywhere;}\n.sim .pbar {display: flex; gap: 2px; height: 8px; border-radius: 3px; overflow: hidden;}\n.sim .pbar i {display: block; min-width: 2px;}\n.sim .k-heat {background: var(--sim-heat);}\n.sim .k-cold {background: var(--sim-cold);}\n.sim .k-rest {background: var(--sim-rest); opacity: 0.55;}\n.sim .keyrow {display: flex; flex-wrap: wrap; gap: 12px; font-size: 12.5px; color: var(--sim-muted);}\n.sim .keyrow span {display: inline-flex; align-items: center; gap: 5px;}\n.sim .keyrow i {width: 10px; height: 10px; border-radius: 2px; display: inline-block;}\n.sim .inline {display: flex; align-items: center; gap: 8px; font-size: 14px;}\n.sim .inline input {font: inherit; font-family: var(--sim-font-mono); font-size: 14px; width: 5.5em; padding: 4px 8px; border: 1px solid var(--sim-line); border-radius: 8px; background: var(--sim-bg); color: var(--sim-ink);}\n.sim .inline input:focus-visible {outline: 2px solid var(--sim-accent); outline-offset: 1px;}\n.sim .zones {width: 100%; border-collapse: collapse; font-size: 13.5px;}\n.sim .zones td {padding: 4px 6px 4px 0; border-bottom: 1px solid var(--sim-line); font-variant-numeric: tabular-nums;}\n.sim .zones tr:last-child td {border-bottom: 0;}\n.sim .zones td:nth-child(3), .sim .zones td:nth-child(4) {font-family: var(--sim-font-mono); font-size: 12.5px; text-align: right;}\n.sim .zones .sw {width: 14px;}\n.sim .zones .sw i {display: block; width: 12px; height: 12px; border-radius: 3px;}\n.sim .stats {display: grid; grid-template-columns: 1fr 1fr; gap: 10px 14px; margin: 0;}\n.sim .stats div {min-width: 0;}\n.sim .stats dt {font-size: 12px; color: var(--sim-muted); text-transform: uppercase; letter-spacing: 0.06em;}\n.sim .stats dd {margin: 0; font-family: var(--sim-font-mono); font-size: 13.5px; font-variant-numeric: tabular-nums; overflow-wrap: anywhere;}\n.sim .log {list-style: none; margin: 0; padding: 0; font-family: var(--sim-font-mono); font-size: 12px; display: grid; gap: 3px; min-height: 12em; overflow-x: auto;}\n.sim .log li {display: grid; grid-template-columns: 4.3em 7.6em 6.6em minmax(0, 1fr); gap: 6px; white-space: nowrap; font-variant-numeric: tabular-nums;}\n.sim .log .t {color: var(--sim-muted);}\n.sim .log .ev {color: var(--sim-accent);}\n.sim .log .n {color: var(--sim-muted); overflow: hidden; text-overflow: ellipsis;}";
SaunaWatch.mount = function (host, o) {
  if (!document.getElementById("sauna-watch-css")) {
    const st = document.createElement("style");
    st.id = "sauna-watch-css"; st.textContent = SaunaWatch.CSS;
    document.head.prepend(st);
  }
  const p = o.prefix;
  host.classList.add("sim");
  host.innerHTML = SaunaWatch.BENCH;
  for (const el of host.querySelectorAll("[id]")) el.id = p + el.id;
  for (const el of host.querySelectorAll("label[for]")) el.htmlFor = p + el.htmlFor;
  for (const el of host.querySelectorAll("[aria-labelledby]"))
    el.setAttribute("aria-labelledby", el.getAttribute("aria-labelledby").split(" ").map(i => p + i).join(" "));
  host.addEventListener("submit", e => e.preventDefault());
  const device = host.querySelector("#" + p + "device");
  const sel = s => s.replace(/#([A-Za-z][\w-]*)/g, (_, id) => "#" + p + id);
  const keys = new Set(["keydown", "keyup"]);
  const store = { [SaunaWatch.STORE]: JSON.stringify(o.seed || {}) };
  const env = {
    document: {
      getElementById: id => host.querySelector("#" + p + id),
      querySelector: s => host.querySelector(sel(s)),
      querySelectorAll: s => host.querySelectorAll(sel(s)),
      createElement: t => document.createElement(t),
      addEventListener: (t, f, c) => (t === "visibilitychange" ? document : host).addEventListener(t, f, c),
      get hidden() { return document.hidden; },
      get fonts() { return document.fonts; },
    },
    // Keys reach the watch only from inside it (its bench, or its device wherever the page puts it),
    // never from the rest of the page; the window's resize and blur stay the window's.
    window: {
      matchMedia: q => window.matchMedia(q),
      addEventListener: (t, f, c) => (keys.has(t) ? [host, device] : [window]).forEach(el => el.addEventListener(t, f, c)),
    },
    localStorage: { getItem: k => (k in store ? store[k] : null), setItem: (k, v) => { store[k] = String(v); } },
    performance: o.clock ? { now: o.clock } : window.performance,
    requestAnimationFrame: o.raf || (cb => window.requestAnimationFrame(cb)),
  };
  const api = window.SaunaWatch(env);
  // Focus that leaves the simulator takes the keys' releases with it: the keys held are let go.
  const inside = el => !!el && (host.contains(el) || device.contains(el));
  for (const el of [host, device]) el.addEventListener("focusout", e => { if (!inside(e.relatedTarget)) api.releaseKeys(); });
  api.host = host; api.device = device;
  api.watch = host.querySelector("#" + p + "watch");
  api.canvas = host.querySelector("#" + p + "cv");
  return api;
};
