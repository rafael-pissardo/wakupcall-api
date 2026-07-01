(function () {
  const section = document.getElementById("casos-de-uso");
  const track = document.querySelector("[data-stories-scroll-track]");
  const root = document.querySelector("[data-stories-carousel]");
  if (!section || !track || !root) return;

  const viewport = root.querySelector(".stories-carousel__viewport");
  const strip = root.querySelector("[data-stories-strip]");
  const slides = Array.from(root.querySelectorAll("[data-story-slide]"));
  const steps = Array.from(root.querySelectorAll("[data-stories-step]"));
  const stepsRow = root.querySelector(".stories-carousel__steps");
  const progress = root.querySelector("[data-stories-progress]");
  const hookEl = root.querySelector("[data-stories-hook]");
  const hint = root.querySelector("[data-stories-hint]");

  if (!viewport || !strip || slides.length === 0) return;

  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const scrollMode =
    !reducedMotion &&
    window.matchMedia("(pointer: fine) and (min-width: 960px)").matches;

  let index = 0;
  let ticking = false;

  function slideWidth() {
    return viewport.clientWidth || 720;
  }

  function syncLayout() {
    const width = slideWidth();
    slides.forEach((slide) => {
      slide.style.flexBasis = `${width}px`;
      slide.style.width = `${width}px`;
    });
    applyStripPosition();
  }

  function applyStripPosition() {
    strip.style.transform = `translate3d(-${index * slideWidth()}px, 0, 0)`;
  }

  function scrollActiveStepIntoView() {
    const activeStep = steps[index];
    if (!activeStep || !stepsRow) return;

    const rowRect = stepsRow.getBoundingClientRect();
    const stepRect = activeStep.getBoundingClientRect();
    const offset = stepRect.left - rowRect.left - (rowRect.width / 2) + (stepRect.width / 2);

    stepsRow.scrollTo({
      left: stepsRow.scrollLeft + offset,
      behavior: reducedMotion ? "auto" : "smooth",
    });
  }

  function setActive(nextIndex, { force = false } = {}) {
    const next = Math.max(0, Math.min(nextIndex, slides.length - 1));
    if (next === index && !force) return;

    index = next;
    applyStripPosition();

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

    if (hint) {
      hint.classList.toggle("is-hidden", index >= slides.length - 1);
    }

    scrollActiveStepIntoView();
  }

  function scrollRange() {
    return Math.max(1, track.offsetHeight - window.innerHeight);
  }

  function slideFromScroll() {
    const rect = track.getBoundingClientRect();
    const scrolled = Math.max(0, -rect.top);
    const scrollProgress = Math.min(1, scrolled / scrollRange());
    return Math.min(slides.length - 1, Math.floor(scrollProgress * slides.length));
  }

  function scrollToSlide(targetIndex) {
    if (!scrollMode) {
      setActive(targetIndex);
      return;
    }

    const clamped = Math.max(0, Math.min(targetIndex, slides.length - 1));
    const scrollProgress = (clamped + 0.5) / slides.length;
    const top = track.offsetTop + scrollProgress * scrollRange();

    window.scrollTo({ top, behavior: "smooth" });
  }

  function updateFromGlobalScroll() {
    if (!scrollMode) return;
    setActive(slideFromScroll());
  }

  function onScroll() {
    if (!ticking) {
      ticking = true;
      requestAnimationFrame(() => {
        updateFromGlobalScroll();
        ticking = false;
      });
    }
  }

  window.addEventListener("resize", () => {
    syncLayout();
    onScroll();
  }, { passive: true });

  if (scrollMode) {
    window.addEventListener("scroll", onScroll, { passive: true });
    section.classList.add("use-cases--scroll-driven");
  } else {
    section.classList.add("use-cases--static");
  }

  function stepBy(delta) {
    scrollToSlide(index + delta);
  }

  steps.forEach((step) => {
    step.addEventListener("click", () => scrollToSlide(Number(step.dataset.storiesStep)));
  });

  if (reducedMotion) {
    strip.style.transition = "none";
  }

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

  syncLayout();
  setActive(0, { force: true });
  if (scrollMode) updateFromGlobalScroll();
})();
