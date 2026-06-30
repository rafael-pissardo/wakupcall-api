(function () {
  const voice = document.querySelector("[data-voice-bars]");
  if (!voice) return;

  const bars = Array.from(voice.querySelectorAll(".voice-bars__bar"));
  if (bars.length === 0) return;

  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (reducedMotion) return;

  let pointerX = window.innerWidth * 0.5;
  let pointerY = window.innerHeight * 0.5;
  let smoothX = pointerX;
  let smoothY = pointerY;
  let hasPointer = false;

  const SMOOTH = 0.12;
  const barCount = bars.length;

  function barScale(index) {
    const idle =
      0.52 + Math.sin(performance.now() / 420 + index * 0.55) * 0.22;

    const pointerNormX = smoothX / Math.max(1, window.innerWidth);
    const barNormX = (index + 0.5) / barCount;
    const horizontalDist = Math.abs(pointerNormX - barNormX);
    const influence = Math.max(0, 1 - horizontalDist / 0.24);

    const pointerNormY = smoothY / Math.max(1, window.innerHeight);
    const verticalEnergy = 0.72 + 0.28 * (1 - Math.abs(pointerNormY - 0.5) * 1.35);

    const boost = 0.5 + influence * 1.25 * verticalEnergy;
    return idle * boost;
  }

  function onPointerMove(event) {
    if (event.pointerType === "touch") return;

    pointerX = event.clientX;
    pointerY = event.clientY;
    hasPointer = true;
    voice.classList.add("hero__voice--live");
  }

  function render() {
    smoothX += (pointerX - smoothX) * SMOOTH;
    smoothY += (pointerY - smoothY) * SMOOTH;

    const rect = voice.getBoundingClientRect();
    const glowX = hasPointer
      ? Math.min(1.2, Math.max(-0.2, (smoothX - rect.left) / Math.max(1, rect.width)))
      : 0.5;
    const glowY = hasPointer
      ? Math.min(1.2, Math.max(-0.2, (smoothY - rect.top) / Math.max(1, rect.height)))
      : 0.5;

    voice.style.setProperty("--voice-x", glowX.toFixed(3));
    voice.style.setProperty("--voice-y", glowY.toFixed(3));

    bars.forEach((bar, index) => {
      const scale = barScale(index);
      bar.style.setProperty("--bar-scale", scale.toFixed(3));
    });

    requestAnimationFrame(render);
  }

  window.addEventListener("pointermove", onPointerMove, { passive: true });
  window.addEventListener("pointerdown", onPointerMove, { passive: true });

  voice.classList.add("hero__voice--live");
  render();
})();
