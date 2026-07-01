(function () {
  const section = document.getElementById("showcase");
  const track = document.querySelector("[data-showcase-scroll-track]");
  const root = document.querySelector("[data-phone-scroll]");
  if (!section || !track || !root) return;

  const strip = root.querySelector("[data-scroll-strip]");
  const panels = Array.from(root.querySelectorAll(".phone-scroll__panel"));
  const steps = Array.from(root.querySelectorAll("[data-scroll-step]"));
  const hookEl = root.querySelector("[data-scroll-hook]");
  const progress = root.querySelector("[data-scroll-progress]");
  const hint = root.querySelector("[data-scroll-hint]");
  const prevBtn = root.querySelector("[data-scroll-prev]");
  const nextBtn = root.querySelector("[data-scroll-next]");
  const cards = Array.from(document.querySelectorAll(".showcase-story-card"));

  if (!strip || panels.length === 0) return;

  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const scrollMode =
    !reducedMotion &&
    window.matchMedia("(pointer: fine) and (min-width: 960px)").matches;

  let index = 0;
  let ticking = false;

  function cardIndexForSlide(slideIndex) {
    if (slideIndex <= 1) return 0;
    if (slideIndex <= 3) return 1;
    return 2;
  }

  function panelWidth() {
    return panels[0]?.getBoundingClientRect().width || 304;
  }

  function applyStripPosition() {
    strip.style.transform = `translate3d(-${index * panelWidth()}px, 0, 0)`;
  }

  function setActive(nextIndex, { force = false } = {}) {
    const next = Math.max(0, Math.min(nextIndex, panels.length - 1));
    if (next === index && !force) return;

    index = next;
    applyStripPosition();

    panels.forEach((panel, i) => {
      panel.classList.toggle("is-active", i === index);
    });

    steps.forEach((step, i) => {
      const active = i === index;
      step.classList.toggle("is-active", active);
      step.setAttribute("aria-selected", active ? "true" : "false");
    });

    const hook = panels[index]?.dataset.hook;
    if (hookEl && hook) hookEl.textContent = hook;

    if (progress) {
      progress.style.width = `${((index + 1) / panels.length) * 100}%`;
    }

    cards.forEach((card) => {
      const cardIdx = Number(card.dataset.showcaseCard);
      card.classList.toggle("is-active", cardIdx === cardIndexForSlide(index));
    });

    if (hint) {
      hint.classList.toggle("is-hidden", index >= panels.length - 1);
    }

    if (prevBtn) prevBtn.disabled = index === 0;
    if (nextBtn) nextBtn.disabled = index === panels.length - 1;
  }

  function scrollRange() {
    return Math.max(1, track.offsetHeight - window.innerHeight);
  }

  function slideFromScroll() {
    const rect = track.getBoundingClientRect();
    const scrolled = Math.max(0, -rect.top);
    const progress = Math.min(1, scrolled / scrollRange());
    return Math.min(panels.length - 1, Math.floor(progress * panels.length));
  }

  function scrollToSlide(targetIndex) {
    if (!scrollMode) {
      setActive(targetIndex);
      return;
    }

    const clamped = Math.max(0, Math.min(targetIndex, panels.length - 1));
    const progress = (clamped + 0.5) / panels.length;
    const top = track.offsetTop + progress * scrollRange();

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

  function stepBy(delta) {
    scrollToSlide(index + delta);
  }

  window.addEventListener("resize", () => {
    applyStripPosition();
    onScroll();
  }, { passive: true });

  if (scrollMode) {
    window.addEventListener("scroll", onScroll, { passive: true });
    section.classList.add("showcase--scroll-driven");
  } else {
    section.classList.add("showcase--static");
  }

  prevBtn?.addEventListener("click", () => stepBy(-1));
  nextBtn?.addEventListener("click", () => stepBy(1));

  steps.forEach((step) => {
    step.addEventListener("click", () => scrollToSlide(Number(step.dataset.scrollStep)));
  });

  cards.forEach((card) => {
    const activate = () => {
      const cardIdx = Number(card.dataset.showcaseCard);
      const targetSlide = cardIdx === 0 ? 1 : cardIdx === 1 ? 2 : 4;
      scrollToSlide(targetSlide);
    };
    card.addEventListener("click", activate);
    card.addEventListener("keydown", (event) => {
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        activate();
      }
    });
  });

  const viewport = root.querySelector(".phone-scroll__viewport");
  let touchStartX = 0;
  let touchStartY = 0;

  viewport?.addEventListener(
    "touchstart",
    (event) => {
      touchStartX = event.touches[0].clientX;
      touchStartY = event.touches[0].clientY;
    },
    { passive: true }
  );

  viewport?.addEventListener(
    "touchend",
    (event) => {
      const dx = event.changedTouches[0].clientX - touchStartX;
      const dy = event.changedTouches[0].clientY - touchStartY;
      if (Math.abs(dx) < 50 || Math.abs(dx) < Math.abs(dy)) return;
      stepBy(dx < 0 ? 1 : -1);
    },
    { passive: true }
  );

  setActive(0);
  if (scrollMode) updateFromGlobalScroll();
})();
