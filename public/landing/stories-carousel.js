(function () {
  const root = document.querySelector("[data-stories-carousel]");
  if (!root) return;

  const viewport = root.querySelector(".stories-carousel__viewport");
  const slides = Array.from(root.querySelectorAll("[data-story-slide]"));
  const steps = Array.from(root.querySelectorAll("[data-stories-step]"));
  const stepsRow = root.querySelector(".stories-carousel__steps");
  const progress = root.querySelector("[data-stories-progress]");
  const hookEl = root.querySelector("[data-stories-hook]");
  const prevBtn = root.querySelector("[data-stories-prev]");
  const nextBtn = root.querySelector("[data-stories-next]");

  if (!viewport || slides.length === 0) return;

  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  let index = 0;

  function scrollActiveStepIntoView() {
    const activeStep = steps[index];
    if (!activeStep || !stepsRow) return;

    const rowRect = stepsRow.getBoundingClientRect();
    const stepRect = activeStep.getBoundingClientRect();
    const offset = stepRect.left - rowRect.left - rowRect.width / 2 + stepRect.width / 2;

    stepsRow.scrollTo({
      left: stepsRow.scrollLeft + offset,
      behavior: reducedMotion ? "auto" : "smooth",
    });
  }

  function setActive(nextIndex, { force = false } = {}) {
    const next = Math.max(0, Math.min(nextIndex, slides.length - 1));
    if (next === index && !force) return;

    index = next;

    slides.forEach((slide, i) => {
      slide.classList.toggle("is-active", i === index);
    });

    steps.forEach((step, i) => {
      const active = i === index;
      step.classList.toggle("is-active", active);
      step.setAttribute("aria-selected", active ? "true" : "false");
    });

    const mood = slides[index]?.dataset.storyMood;
    if (hookEl && mood) hookEl.textContent = mood;

    if (progress) {
      progress.style.width = `${((index + 1) / slides.length) * 100}%`;
    }

    if (prevBtn) prevBtn.disabled = index === 0;
    if (nextBtn) nextBtn.disabled = index === slides.length - 1;

    scrollActiveStepIntoView();
  }

  function stepBy(delta) {
    setActive(index + delta);
  }

  prevBtn?.addEventListener("click", () => stepBy(-1));
  nextBtn?.addEventListener("click", () => stepBy(1));

  steps.forEach((step) => {
    step.addEventListener("click", () => setActive(Number(step.dataset.storiesStep)));
  });

  let touchStartX = 0;
  let touchStartY = 0;

  viewport.addEventListener(
    "touchstart",
    (event) => {
      touchStartX = event.touches[0].clientX;
      touchStartY = event.touches[0].clientY;
    },
    { passive: true }
  );

  viewport.addEventListener(
    "touchend",
    (event) => {
      const dx = event.changedTouches[0].clientX - touchStartX;
      const dy = event.changedTouches[0].clientY - touchStartY;
      if (Math.abs(dx) < 50 || Math.abs(dx) < Math.abs(dy)) return;
      stepBy(dx < 0 ? 1 : -1);
    },
    { passive: true }
  );

  setActive(0, { force: true });
})();
